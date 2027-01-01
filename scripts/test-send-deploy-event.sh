#!/usr/bin/env bash
# scripts/test-send-deploy-event.sh — proves scripts/send-deploy-event.sh sends
# the deploy event Fawkes counts, offline: a loopback server records each
# request and `gh` is a stub. Needs python3 and jq only.
# Exit 0 = every check passed.

set -euo pipefail
cd "$(dirname "$0")/.."

SEND="$PWD/scripts/send-deploy-event.sh"
work="$(mktemp -d)"
trap 'kill "${server:-}" 2> /dev/null || true; rm -rf "$work"' EXIT
passed=0
failed=0
ok() { # ok <label> <command...>
  local label="$1"
  shift
  if "$@" > /dev/null 2>&1; then
    passed=$((passed + 1))
    echo "  ✅ $label"
  else
    failed=$((failed + 1))
    echo "  ❌ $label"
  fi
}

mkdir "$work/bin"
cat > "$work/bin/gh" << 'EOF_GH'
#!/usr/bin/env bash
# stub: applies the caller's --jq to fixture JSON, as gh does
[ -z "${GH_BROKEN:-}" ] || exit 1
for last; do :; done
case "$*" in
  *commits/abc123/pulls*) json='[{"number": 7, "merged_at": "2026-12-31T12:00:00Z"}]' ;;
  *pulls/7/commits*) json='[{"commit":{"author":{"date":"2026-12-31T11:00:00Z"}}},{"commit":{"author":{"date":"2026-12-31T10:00:00Z"}}}]' ;;
  *) echo "unexpected gh call: $*" >&2; exit 1 ;;
esac
jq -r "$last" <<< "$json"
EOF_GH
chmod +x "$work/bin/gh"

# The path's first part is the status to answer with, e.g. /401/v1/metrics.
cat > "$work/server.py" << 'EOF_PY'
import http.server, json, sys
work = sys.argv[1]
class H(http.server.BaseHTTPRequestHandler):
    def do_POST(self):
        body = self.rfile.read(int(self.headers["Content-Length"])).decode()
        with open(f"{work}/request.json", "w") as f:
            json.dump({"path": self.path, "auth": self.headers.get("Authorization"), "body": json.loads(body)}, f)
        self.send_response(int(self.path.split("/")[1]))
        self.end_headers()
    def log_message(self, *args):
        pass
server = http.server.HTTPServer(("127.0.0.1", 0), H)
with open(f"{work}/port", "w") as f:
    f.write(str(server.server_port))
server.serve_forever()
EOF_PY
"${PYTHON:-python3}" "$work/server.py" "$work" &
server=$!
for _ in $(seq 50); do
  [ -s "$work/port" ] && break
  sleep 0.1
done
base="http://127.0.0.1:$(cat "$work/port")"

export PATH="$work/bin:$PATH" GITHUB_REPOSITORY=acme/site GITHUB_SHA=abc123
export FAWKES_EVENTS_URL="$base/200" FAWKES_EVENTS_TOKEN=test-token SERVICE=site OUTCOME=success

run() { # run [VAR=value...]: sets rc, output and request
  rm -f "$work/request.json"
  rc=0
  output="$(env "$@" bash "$SEND" 2>&1)" || rc=$?
  request="$(cat "$work/request.json" 2> /dev/null || echo null)"
}
req() { jq -e "$1" <<< "$request"; }
says() { grep -q -- "$1" <<< "$output"; }

METRIC='.body.resourceMetrics[0].scopeMetrics[0].metrics[]'
DEPLOY="[$METRIC | select(.name == \"cdevents.service.deployed\")][0].sum"
LEAD="[$METRIC | select(.name == \"cdevents.change.lead_time\")]"
ATTRS='(.attributes | map({(.key): .value.stringValue}) | add)'

echo "== a good deploy =="
run A=1
ok "exits 0" test "$rc" -eq 0
ok "posts to /v1/metrics with the token" req '.path == "/200/v1/metrics" and .auth == "Bearer test-token"'
ok "one delta of 1" req "$DEPLOY | .aggregationTemporality == 1 and .isMonotonic and (.dataPoints | length) == 1 and .dataPoints[0].asInt == \"1\""
ok "names the service, production and the outcome" req \
  "$DEPLOY.dataPoints[0] | $ATTRS == {service: \"site\", \"deployment.environment.name\": \"production\", outcome: \"success\"}"
ok "lead time runs from the PR's earliest commit" req \
  "$DEPLOY.dataPoints[0].timeUnixNano as \$t | ${LEAD}[0] | .unit == \"s\" and .gauge.dataPoints[0].asDouble == ((\$t | tonumber / 1e9 | round) - 1798711200)"
ok "never prints the token" bash -c '! grep -q test-token <<< "$1"' _ "$output"

echo "== a failed deploy =="
run OUTCOME=failure
ok "says failure" req "$DEPLOY.dataPoints[0] | $ATTRS.outcome == \"failure\""

echo "== problems that must not fail a deploy, but must show =="
run GH_BROKEN=1
ok "unknown first commit: still counts the deploy" req "$DEPLOY.dataPoints[0].asInt == \"1\""
ok "unknown first commit: sends no lead time, and warns" bash -c 'jq -e "$1 == []" <<< "$2" && grep -q "::warning.*lead time" <<< "$3"' _ "$LEAD" "$request" "$output"
run FAWKES_EVENTS_URL="$base/401"
ok "rejected: exits 0 and warns with the status" bash -c '[ "$1" -eq 0 ] && grep -q "::warning.*401" <<< "$2"' _ "$rc" "$output"
run FAWKES_EVENTS_URL=http://127.0.0.1:1
ok "unreachable: exits 0 and warns" bash -c '[ "$1" -eq 0 ] && grep -q "::warning" <<< "$2"' _ "$rc" "$output"
run FAWKES_EVENTS_TOKEN=
ok "no token: sends nothing, exits 0 and warns" bash -c '[ "$1" -eq 0 ] && [ "$2" = null ] && grep -q "::warning.*FAWKES_EVENTS_TOKEN" <<< "$3"' _ "$rc" "$request" "$output"

echo "== a wrong call =="
run OUTCOME=skipped
ok "unknown outcome: fails and sends nothing" bash -c '[ "$1" -ne 0 ] && [ "$2" = null ] && grep -q OUTCOME <<< "$3"' _ "$rc" "$request" "$output"

echo "== the deploy workflow =="
job="$(sed -n '/^  deploy-event:/,$p' .github/workflows/deploy.yml)"
in_job() { grep -qF -- "$1" <<< "$job"; }
ok "runs for pushes only, after a good or failed deploy" in_job \
  "if: \${{ !cancelled() && github.event_name == 'push' && contains(fromJSON('[\"success\", \"failure\"]'), needs.deploy.result) }}"
ok "calls the script" in_job "run: bash scripts/send-deploy-event.sh"

echo
echo "$passed passed, $failed failed"
[ "$failed" -eq 0 ]
