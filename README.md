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

## Install

```bash
npx skills add tontide1/herdr-orch                            # both
npx skills add tontide1/herdr-orch --skill herdr-orch         # just one
```

Or copy a `skills/<name>/` directory into your agent's skills folder by hand.

## Prerequisites

- `herdr-orch`: [Herdr TUI](https://github.com/herdrdev/herdr) — `curl -fsSL https://herdr.dev/install.sh | sh`
- `herdr-app-orch`: [herdr-app](https://github.com/herdrdev/herdr-app) + [herdr-core](https://github.com/herdrdev/herdr-core) (`hc`)
  - app: `curl -fsSL https://releases.herdr.dev/app/install.sh | sh` (also installs core if missing)
  - core only: `curl -fsSL https://releases.herdr.dev/core/install.sh | sh`

## License

[MIT](LICENSE)
