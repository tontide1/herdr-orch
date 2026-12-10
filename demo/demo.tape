# VHS recording of demo/run-demo.sh inside a real Herdr TUI session.
# Usage: vhs demo/demo.tape      (from the repo root)
# Output: demo/demo-raw.mp4 — post-processed into assets/demo.gif by demo/render.sh
Output demo/demo-raw.mp4
Set Shell bash
Set FontSize 15
Set Width 1800
Set Height 1000
Set Padding 4
Set TypingSpeed 18ms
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
Type "cd /tmp/herdr-orch-demo && clear"
Enter
Sleep 1s
Show

Type "herdr --session herdr-orch-demo"
Enter
Sleep 9s
Type "bash ~/Work/herdr-orch/demo/run-demo.sh"
Enter
Sleep 300s
