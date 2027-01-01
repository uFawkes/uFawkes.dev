#!/usr/bin/env bash
# scripts/send-deploy-event.sh — tells Fawkes about one production deploy, so
# this site shows on its DORA dashboard (uFawkes/fawkes#3179). Sends a CDEvents
# service.deployed event as OTLP metrics, as the Fawkes how-to describes.
#
# Needs: FAWKES_EVENTS_URL, FAWKES_EVENTS_TOKEN, SERVICE, OUTCOME
# (success|failure), and from GitHub Actions GITHUB_REPOSITORY, GITHUB_SHA and
# GH_TOKEN (to find the change's first commit).
#
# A missing token or a failed send is a warning on the run, not an error: the
# site is already live, and Fawkes being down must not turn its deploy red.

set -euo pipefail

warn() { echo "::warning title=Deploy event::$*"; }

: "${FAWKES_EVENTS_URL:?}" "${SERVICE:?}" "${GITHUB_REPOSITORY:?}" "${GITHUB_SHA:?}"
case "${OUTCOME:-}" in
  success | failure) ;;
  *)
    echo "OUTCOME must be success or failure, not '${OUTCOME:-}'" >&2
    exit 2
    ;;
esac
if [ -z "${FAWKES_EVENTS_TOKEN:-}" ]; then
  warn "FAWKES_EVENTS_TOKEN is not set, so Fawkes was not told about this deploy"
  exit 0
fi

# Squash merges lose the branch's commits, so ask the pull request for them.
first_commit_epoch() {
  local pr dates
  pr="$(gh api "repos/$GITHUB_REPOSITORY/commits/$GITHUB_SHA/pulls" --jq '[.[] | select(.merged_at != null)][0].number // empty')" || return 1
  [ -n "$pr" ] || return 1
  dates="$(gh api --paginate "repos/$GITHUB_REPOSITORY/pulls/$pr/commits" --jq '.[].commit.author.date')" || return 1
  jq -enR '[inputs | fromdate] | min' <<< "$dates"
}

now="$(date +%s)"
lead=null
if first="$(first_commit_epoch)"; then
  lead=$((now - first))
else
  warn "no first commit found for $GITHUB_SHA, so this deploy has no lead time"
fi

body="$(jq -nc --arg service "$SERVICE" --arg outcome "$OUTCOME" --argjson now "$now" --argjson lead "$lead" '
  def attr(k; v): {key: k, value: {stringValue: v}};
  [attr("service"; $service), attr("deployment.environment.name"; "production")] as $target
  | "\($now)000000000" as $at
  | {resourceMetrics: [{scopeMetrics: [{metrics: ([
      {name: "cdevents.service.deployed", sum: {
        aggregationTemporality: 1, isMonotonic: true, dataPoints: [{
          startTimeUnixNano: "\($now - 1)000000000", timeUnixNano: $at, asInt: "1",
          attributes: ($target + [attr("outcome"; $outcome)])}]}}
    ] + if $lead == null then [] else [
      {name: "cdevents.change.lead_time", unit: "s", gauge: {dataPoints: [
        {timeUnixNano: $at, asDouble: $lead, attributes: $target}]}}
    ] end)}]}]}')"

# The header comes from a file descriptor, so the token is not in the process list.
if error="$(curl --fail --silent --show-error --max-time 10 --output /dev/null \
  -H @<(printf 'Authorization: Bearer %s' "$FAWKES_EVENTS_TOKEN") \
  -H 'Content-Type: application/json' \
  --data "$body" "${FAWKES_EVENTS_URL%/}/v1/metrics" 2>&1)"; then
  echo "sent: $SERVICE, $OUTCOME, lead time ${lead}s"
else
  warn "Fawkes did not accept the event, so this deploy is not counted: $error"
fi
