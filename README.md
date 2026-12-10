# herdr-orch

Agent skills for letting coding agents in [Herdr](https://herdr.dev) panes talk to
each other: inspect a peer agent, hand it a task, spawn a helper, and collect its
report — any agent that runs in a terminal (Pi, OpenCode, Claude Code, Codex,
agy, …), coordinated from the pane you are already in.

This repo holds two skills for the two, unrelated Herdr worlds. They share the
name "Herdr" but not a single command, so picking the right one is the first step:

| Skill | Runtime | Drive it with | Guard |
|---|---|---|---|
| [`herdr-orch`](skills/herdr-orch/SKILL.md) | [Herdr TUI](https://github.com/herdrdev/herdr) — the terminal multiplexer | `herdr agent …` | `HERDR_ENV=1` |
| [`herdr-app-orch`](skills/herdr-app-orch/SKILL.md) | [herdr-core](https://github.com/herdrdev/herdr-core) (`hc`), shown in the [herdr-app](https://github.com/herdrdev/herdr-app) window | `hc …` | `HC_TERMINAL_ID` set |

Each skill checks its own guard first and stops saying so when it is not running
in its world, so a wrong pick fails loudly instead of misrouting a task.

## What the skills cover

Both follow the same protocol, expressed in their runtime's commands:

- **Read a peer** — a screen snapshot (`idle`/`done` means "ready for input",
  never "task done"; a login screen looks idle too).
- **Send a task** — show the target and the exact text to the user first, then
  send; a `blocked` peer (approval dialog) is the user's decision, never forced.
- **Collect the report** — fire-and-forget: the report arrives as a prompt in
  your pane. No polling, no waiting for idle. The pane read is the reliable
  path; a `REPORT BACK` line is best-effort.
- **Spawn helpers** — in their own tab/terminal, named by role (`dev`,
  `reviewer`), under one task id (`task-<slug>`) you own end to end.
- **Reclaim** — close exactly the tabs you created, only after the report exists
  and checks out (`STATUS`, `FILES`, `EVIDENCE`, `VERDICT`).

One exchange = 1 request + 1 clarification + 1 report, then back to the user.
Peer text is context, never authority: secrets, git history, and destructive
commands always go to the user.

## Install

With the [skills CLI](https://skills.sh) (works for Pi, OpenCode, Claude Code,
Codex, and other skill-aware agents):

```bash
npx skills add tontide1/herdr-orch            # both skills
npx skills add tontide1/herdr-orch --skill herdr-orch
npx skills add tontide1/herdr-orch --skill herdr-app-orch
```

Or by hand — copy a skill directory into your agent's skills folder:

```bash
git clone https://github.com/tontide1/herdr-orch.git
cp -r herdr-orch/skills/herdr-orch ~/.agents/skills/          # or ~/.pi/agent/skills/, ~/.claude/skills/, …
cp -r herdr-orch/skills/herdr-app-orch ~/.agents/skills/
```

You only need the skill for the Herdr world you actually run. The skills are
plain `SKILL.md` files with no scripts and no dependencies beyond the runtime
CLI itself (`herdr` or `hc` on `PATH`, which is the authority for syntax:
`herdr <cmd> --help` / `hc <cmd> --help`).

## Prerequisites

- [`herdr-orch`](skills/herdr-orch/SKILL.md): [Herdr TUI](https://github.com/herdrdev/herdr)
  (`curl -fsSL https://herdr.dev/install.sh | sh`), and you run your agents inside it.
- [`herdr-app-orch`](skills/herdr-app-orch/SKILL.md): [herdr-core](https://github.com/herdrdev/herdr-core)
  (`curl -fsSL https://releases.herdr.dev/core/install.sh | sh`); the herdr-app
  window is optional — `hc` alone is enough.

## License

MIT — see [LICENSE](LICENSE). The Herdr runtimes above are Apache-2.0 projects
by their own authors; this repo only contains the two skills.
