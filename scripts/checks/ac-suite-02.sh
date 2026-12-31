#!/usr/bin/env bash
# AC-SUITE-02: every open issue on the uFawkes board (project 1) is routed: it carries
# exactly one of goal, model:nemotron-3-ultra and model:mimo-v2.6-flash, or none of
# those and exactly one exec-track label (fawkes; uFawkes.dev#295).
#
# Reads $STATUS_ITEMS_JSON, the Project items suite-status.sh already fetched,
# so this check and the dashboard always look at the same data.
set -euo pipefail

items="${STATUS_ITEMS_JSON:?STATUS_ITEMS_JSON is not set; run this through scripts/suite-status.sh}"

bad="$(jq -r '
  def routing: [.labels[] | select(. == "goal" or . == "model:nemotron-3-ultra" or . == "model:mimo-v2.6-flash")];
  def track: [.labels[] | select(startswith("exec-track:"))];
  .[] | select(.state == "OPEN")
  | select((routing | length) != 1 and ((routing | length) != 0 or (track | length) != 1))
  | "\(.repo)#\(.number) has \(routing | length) routing and \(track | length) exec-track labels: \(.title[0:60])"' "$items")"

if [[ -n "$bad" ]]; then
  # Line 1 names every one: the status page keeps only the first three lines.
  refs="$(sed 's/ has .*//' <<< "$bad" | paste -sd, - | sed 's/,/, /g')"
  echo "$(wc -l <<< "$bad" | tr -d ' ') open issues need exactly one routing label: $refs"
  printf '%s\n' "$bad"
  exit 1
fi
echo "$(jq '[.[] | select(.state == "OPEN")] | length' "$items") open issues, each routed"
