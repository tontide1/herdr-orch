#!/usr/bin/env bash
# Demo helper: while the peers work, walk the recorded client's view through
# each peer's pane, then back to the main agent. Used by demo/demo.tape.
#
# The view is moved with `herdr tab focus` instead of the prefix key because VHS
# cannot send this config's prefix (ctrl+space, a NUL byte). The visual result is
# the same: the client switches to the pane that shows the agent at work.
set -uo pipefail
SESSION=${1:-herdr-orch-demo}
DWELL=${DWELL:-8}
WAIT=${WAIT:-600}
S="herdr --session $SESSION"

main_tab=$($S agent list | jq -r '.result.agents[] | select(.name=="main") | .tab_id')
[ -n "$main_tab" ] || { echo "no main agent in $SESSION" >&2; exit 1; }

# Tab of the first working agent whose name matches the pattern.
working_tab() {
  $S agent list | jq -r --arg p "$1" '
    .result.agents[] | select(.name | test($p; "i")) | select(.agent_status == "working") | .tab_id
  ' | head -1
}

tour() { # <name pattern> <dwell seconds>
  local pat=$1 dwell=$2 deadline=$((SECONDS + WAIT)) tab=""
  while [ $SECONDS -lt $deadline ]; do
    tab=$(working_tab "$pat")
    [ -n "$tab" ] && break
    sleep 2
  done
  [ -n "$tab" ] || { echo "never saw a working $pat peer" >&2; return 0; }
  printf '%s: focus %s for %ss\n' "$(date +%T)" "$tab" "$dwell"
  $S tab focus "$tab" >/dev/null 2>&1
  sleep "$dwell"
  $S tab focus "$main_tab" >/dev/null 2>&1
}

tour dev 12
tour audit 12
tour review 12
tour review 12
echo "tour done at $(date +%T)"
