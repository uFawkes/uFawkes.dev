#!/usr/bin/env bash
# AC-SUITE-04: every copy of a DORA event schema matches uFawkesObs.
#
# Finds each deployment-, pr-, incident- and rework-event.schema.json on a suite
# repo's main and compares it with uFawkesObs's dora/events/ at its latest
# release: the property names, each property's rules, and `required`.
# Descriptions, examples and order may differ. A repo with no copy is fine.
#
# CHECK_RAW_BASE overrides https://raw.githubusercontent.com/uFawkes (tests).
set -euo pipefail

RAW="${CHECK_RAW_BASE:-https://raw.githubusercontent.com/uFawkes}"
REPOS=(uFawkes.dev uFawkesAI uFawkesObs uFawkesPipe uFawkesDevX uFawkesDojo)

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

release="$(gh api repos/uFawkes/uFawkesObs/releases/latest --jq .tag_name)" \
  || {
    echo "cannot read uFawkesObs's latest release"
    exit 1
  }

shape() { # shape <file>: only what decides whether an event is valid
  jq -S '{required: ((.required // []) | sort),
          properties: ((.properties // {}) | map_values(del(.description, .examples, .title)))}' "$1"
}

bad=0
copies=0
for repo in "${REPOS[@]}"; do
  paths="$(gh api "repos/uFawkes/$repo/git/trees/main?recursive=1" --jq '.tree[].path')" \
    || {
      echo "$repo: cannot list the files on main"
      bad=1
      continue
    }
  while read -r path; do
    [[ "$path" =~ (deployment|pr|incident|rework)-event\.schema\.json$ ]] || continue
    [[ "$repo/$path" == uFawkesObs/dora/events/* ]] && continue
    copies=$((copies + 1))
    event="${BASH_REMATCH[1]}"
    want="$WORK/$event.json"
    # Ask for the file too: curl 8.14.1 exits 0 when --retry meets a missing file:// path, as in the tests.
    if [[ ! -s "$want" ]] && { ! curl -fsS --retry 3 --max-time 30 -o "$want" "$RAW/uFawkesObs/$release/dora/events/$event-event.schema.json" 2> /dev/null || [[ ! -s "$want" ]]; }; then
      echo "cannot read uFawkesObs $release dora/events/$event-event.schema.json"
      exit 1
    fi
    if ! curl -fsS --retry 3 --max-time 30 -o "$WORK/copy.json" "$RAW/$repo/main/$path" 2> /dev/null; then
      echo "$repo: cannot read $path"
      bad=1
      continue
    fi
    diff="$(jq -nr --slurpfile w <(shape "$want") --slurpfile h <(shape "$WORK/copy.json") '
      ($w[0]) as $w | ($h[0]) as $h
      | [ (($w.properties | keys) - ($h.properties | keys) | select(length > 0) | "missing " + join(", ")),
          (($h.properties | keys) - ($w.properties | keys) | select(length > 0) | "extra " + join(", ")),
          ([$w.properties | to_entries[] | select($h.properties[.key] != null and $h.properties[.key] != .value) | .key]
            | select(length > 0) | "changed " + join(", ")),
          (select($w.required != $h.required) | "required list differs") ] | join("; ")')"
    if [[ -n "$diff" ]]; then
      echo "$repo: $path differs from uFawkesObs $release: $diff"
      bad=1
    fi
  done <<< "$paths"
done
[[ "$bad" -eq 0 ]] && echo "$copies copies match uFawkesObs $release"
exit "$bad"
