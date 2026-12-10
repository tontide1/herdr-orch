#!/usr/bin/env bash
# Live demo of the herdr-orch protocol: one orchestrator, two peers (pi + opencode).
# Run from a Herdr TUI pane of a scratch session. It splits its own tab, spawns
# the peers, gives them parallel work, collects the reports from disk, runs a
# review round, and hands control back to the user.
set -uo pipefail

TASK=task-parallel-review
DIR="$HOME/.herdr-orch/herdr-orch-demo/$TASK"
PROJECT=/tmp/herdr-orch-demo
ORCH="$HERDR_PANE_ID"
SHORT="${DIR/#$HOME/~}"

say()  { printf '\n\033[1;33m── %s\033[0m\n' "$*"; sleep 0.9; }
cmd()  { printf '\033[36m$ %s\033[0m\n' "$*"; sleep 0.3; }
note() { printf '  %s\n' "$*"; sleep 0.6; }
j()    { jq -r "$1"; }

clear
say "task lease: $SHORT"
cmd "head -6 $SHORT/task.md"
head -6 "$DIR/task.md"
sleep 1.5

say "1/6 split this tab: orchestrator here, dev and reviewer beside it"
cmd "herdr pane split --pane \$HERDR_PANE_ID --direction right --ratio 0.5"
right=$(herdr pane split --pane "$ORCH" --direction right --ratio 0.5 | j .result.pane.pane_id)
cmd "herdr pane split --pane $right --direction down --ratio 0.5"
bottom=$(herdr pane split --pane "$right" --direction down --ratio 0.5 | j .result.pane.pane_id)
note "layout: orchestration=$ORCH  dev=$right  reviewer=$bottom"
sleep 1

say "2/6 spawn peers, named by role"
cmd "herdr agent start dev --kind pi --pane $right"
dev_state=$(herdr agent start dev --kind pi --pane "$right" | j '.result.agent.agent_status')
cmd "herdr agent start reviewer --kind opencode --pane $bottom -- --auto"
rev_state=$(herdr agent start reviewer --kind opencode --pane "$bottom" -- --auto | j '.result.agent.agent_status')
note "dev=pi ($dev_state)   reviewer=opencode ($rev_state)"
sleep 1.5

say "3/6 check before sending: read the peer's screen, never its session file"
cmd "herdr agent read dev --source visible --lines 5"
herdr agent read dev --source visible --lines 5 | sed 's/[[:space:]]*$//' | grep -v '^$' | tail -4 | sed 's/^/  /'
sleep 1.5

say "4/6 same time, two tasks: dev fixes, reviewer audits"
P_DEV="[herdr-orch] from $ORCH id=$TASK-dev
TASK: round total() in $PROJECT/price.py to 2 decimals so money has no float noise.
REPORT: write $DIR/dev.md with STATUS, FILES, EVIDENCE, VERDICT."
P_REV="[herdr-orch] from $ORCH id=$TASK-rev
TASK: read-only audit of $PROJECT for money bugs: rounding, negative totals, float drift. Do not edit.
REPORT: write $DIR/review.md with STATUS, FILES, EVIDENCE, VERDICT."
cmd "herdr agent prompt dev \"[herdr-orch] id=$TASK-dev ...\"   # fix the rounding"
herdr agent prompt dev "$P_DEV" >/dev/null
cmd "herdr agent prompt reviewer \"[herdr-orch] id=$TASK-rev ...\"   # audit, read-only"
herdr agent prompt reviewer "$P_REV" >/dev/null
sleep 2
cmd "herdr agent list"
herdr agent list | j '.result.agents[] | "  \(.name)  \(.agent)  \(.agent_status)"'
sleep 2

say "5/6 collect: wait on state, then read the report from disk"
cmd "herdr agent wait dev --timeout 300000"
herdr agent wait dev --until idle --timeout 300000 >/dev/null
note "dev idle — report landed"
cmd "sed -n '1,13p' $SHORT/dev.md"
printf '\033[2m'; sed -n '1,13p' "$DIR/dev.md"; printf '\033[0m'
sleep 2
cmd "herdr agent wait reviewer --timeout 300000"
herdr agent wait reviewer --until idle --timeout 300000 >/dev/null
cmd "sed -n '/FINDINGS/,+4p' $SHORT/review.md"
printf '\033[2m'; sed -n '/FINDINGS/,+4p' "$DIR/review.md"; printf '\033[0m'
sleep 2.5

say "6/6 respond: hand the finding back to dev"
FINDING=$(sed -n '/FINDINGS/,+3p' "$DIR/review.md")
cmd "herdr agent prompt dev \"reviewer says: ... fix and append round 2\""
herdr agent prompt dev "[herdr-orch] from $ORCH id=$TASK-dev-r2
TASK: reviewer says: $FINDING
Fix it in $PROJECT/price.py without changing behaviour for normal input, then append a round 2 section to $DIR/dev.md." >/dev/null
cmd "herdr agent wait dev --timeout 300000"
herdr agent wait dev --until idle --timeout 300000 >/dev/null
note "dev idle — resolution on disk"
sleep 1.5

say "7/7 re-review the resolution"
cmd "herdr agent prompt reviewer \"re-review the diff, append round 2, one VERDICT line\""
herdr agent prompt reviewer "[herdr-orch] from $ORCH id=$TASK-rev-r2
TASK: re-review $PROJECT/price.py against your findings (git diff). Append a round 2 section to $DIR/review.md ending with a single VERDICT line." >/dev/null
cmd "herdr agent wait reviewer --timeout 300000"
herdr agent wait reviewer --until idle --timeout 300000 >/dev/null
cmd "tail -8 $SHORT/review.md"
printf '\033[2m'; tail -8 "$DIR/review.md"; printf '\033[0m'
sleep 1.5

say "done: reports on disk, agents idle, nothing closed for you"
cmd "ls -1 $SHORT && herdr agent list"
ls -1 "$DIR" | sed 's/^/  /'
herdr agent list | j '.result.agents[] | "  \(.name)  \(.agent)  \(.agent_status)"'
printf '\n\033[1;32mone orchestrator, two peers, 4 agent turns, 3 files — user decides what happens next.\033[0m\n'
