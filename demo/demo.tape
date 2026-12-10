# VHS recording of a main agent (pi) orchestrating peers with the herdr-orch skill.
# Usage: vhs demo/demo.tape      (from the repo root)
# Output: demo/demo-raw.mp4 — post-processed into assets/demo.gif + assets/demo.mp4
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
Type "herdr --session herdr-orch-demo agent start main --kind pi --pane w1:p1 -- --thinking medium >/dev/null"
Enter
Sleep 6s
Type "clear"
Enter
Sleep 1s
Show

# The recorded view: pi (the main agent) in its pane, about to get the job.
Type "herdr --session herdr-orch-demo"
Enter
Sleep 9s
# One-line request: pi assigns the work, collects the reports, reviews, reclaims.
Type "Use the herdr-orch skill end to end, no questions. In /tmp/herdr-orch-demo: spawn dev (kind pi) and reviewer (kind opencode, args -- --auto) in their own tabs named task-demo-dev and task-demo-reviewer; assign dev to round total() in price.py to 2 decimals and report to ~/.herdr-orch/herdr-orch-demo/task-demo/dev.md; assign reviewer a read-only audit of money bugs reporting to ~/.herdr-orch/herdr-orch-demo/task-demo/review.md; wait for both, read both reports and both panes, then summarize the verdicts for me and close only the tabs you created."
Sleep 1s
Enter
Sleep 300s
