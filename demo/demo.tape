# VHS recording: opencode as the main agent, orchestrating peers with herdr-orch.
#
# The main agent (opencode) gets one short English request. It reads the skill,
# spawns pi (fix) and opencode (audit) in their own tabs, assigns both tasks and
# waits. While they work, demo/tour.sh moves the recorded view through each peer's
# pane and back to the main agent for their reports. The main agent then spawns a
# pi reviewer, and finally reclaims every tab it created.
#
# Usage: vhs demo/demo.tape      (from the repo root)
# Output: demo/demo-raw.mp4 — post-processed by demo/render.sh
Output demo/demo-raw.mp4
Set Shell bash
Set FontSize 15
Set Width 1800
Set Height 1000
Set Padding 4
Set TypingSpeed 12ms
Set CursorBlink false
Sleep 400ms

Hide
Type "unset HERDR_ENV HERDR_PANE_ID HERDR_WORKSPACE_ID HERDR_SESSION HERDR_TAB_ID HERDR_SOCKET_PATH"
Enter
Sleep 300ms
Type "herdr session stop herdr-orch-demo >/dev/null 2>&1; herdr session delete herdr-orch-demo >/dev/null 2>&1; true"
Enter
Sleep 500ms
Type "bash demo/seed.sh"
Enter
Sleep 800ms
Type "setsid herdr --session herdr-orch-demo server >/tmp/herdr-orch-demo-server.log 2>&1 &"
Enter
Sleep 3s
Type "herdr --session herdr-orch-demo workspace create --cwd /tmp/herdr-orch-demo --label herdr-orch-demo --no-focus >/dev/null"
Enter
Sleep 2s
# opencode is the main agent here; it is the one that will use the skill.
Type "herdr --session herdr-orch-demo agent start main --kind opencode --pane w1:p1 -- --auto >/dev/null"
Enter
Sleep 6s
# The pane tour waits for each peer to start working, then shows it and returns.
Type "setsid bash demo/tour.sh herdr-orch-demo >/tmp/tour.log 2>&1 &"
Enter
Sleep 1s
Type "clear"
Enter
Sleep 1s
Show

# The recorded view: the main agent's pane, ready for one short request.
Type "herdr --session herdr-orch-demo"
Enter
Sleep 9s
Type "Use the herdr-orch skill on /tmp/herdr-orch-demo: pi fixes price.py money rounding, opencode does a short read-only audit (max 3 findings). Both write reports under ~/.herdr-orch/herdr-orch-demo/. Spawn both peers first, then assign; never use --wait, poll herdr agent list instead. Do not stop until you have read both reports, spawned a pi reviewer to check them, read its verdict, and closed every tab you created. English."
Sleep 800ms
Enter

# demo/tour.sh is walking the peers' panes in this window.
Sleep 600s
