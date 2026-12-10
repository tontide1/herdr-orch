# herdr-orch

Minimal agent skills to orchestrate other coding agents across
[Herdr](https://herdr.dev) panes: read a peer, hand it a task, spawn a helper,
and get its report back — Pi, OpenCode, Claude Code, Codex, agy, any agent in a
terminal. Just a `SKILL.md` each; no scripts, no dependencies beyond the Herdr
CLI itself.

Two skills, for the two unrelated Herders — pick the one you run:

| Skill | For | CLI |
|---|---|---|
| [`herdr-orch`](skills/herdr-orch/SKILL.md) | [Herdr TUI](https://github.com/herdrdev/herdr) | `herdr agent …` |
| [`herdr-app-orch`](skills/herdr-app-orch/SKILL.md) | [herdr-core](https://github.com/herdrdev/herdr-core) (`hc`), in the herdr-app window | `hc …` |

Each skill checks its environment first and stops if it's in the wrong world.

## Demo

![herdr-orch demo](assets/demo.gif)

The main agent (`pi`) does the whole orchestration itself with this skill, in one
Herdr tab: it reads the skill, spawns `pi` as `dev` and `opencode` as `reviewer` in
their own tabs, writes the task lease, assigns both tasks, waits, receives their
reports as prompts in its own pane, reads both panes, summarises the verdicts, and
reclaims exactly the two tabs it created. The peers are not scripted: they really
edit, test and write their report files under `~/.herdr-orch/<project>/<task>/`.

GIF is 2x speed; full recording at 1.5x: [assets/demo.mp4](assets/demo.mp4).
Regenerate with `vhs demo/demo.tape && demo/render.sh` — the recorded request lives in
[`demo/demo.tape`](demo/demo.tape), state is reset by [`demo/seed.sh`](demo/seed.sh).

## Install

Clone the repo and copy the skill you need into your agent's skills folder:

```bash
git clone https://github.com/tontide1/herdr-orch.git
cp -r herdr-orch/skills/herdr-orch ~/.agents/skills/        # or ~/.pi/agent/skills/, ~/.claude/skills/, …
cp -r herdr-orch/skills/herdr-app-orch ~/.agents/skills/
```

> TODO: publish to npm later.

## Prerequisites

- `herdr-orch`: [Herdr TUI](https://github.com/herdrdev/herdr) — `curl -fsSL https://herdr.dev/install.sh | sh`
- `herdr-app-orch`: [herdr-app](https://github.com/herdrdev/herdr-app) + [herdr-core](https://github.com/herdrdev/herdr-core) (`hc`)
  - app: `curl -fsSL https://releases.herdr.dev/app/install.sh | sh` (also installs core if missing)
  - core only: `curl -fsSL https://releases.herdr.dev/core/install.sh | sh`

## License

[MIT](LICENSE)
