# foggo-skills

Backup of `~/.agents` (single hub for Claude Code, Codex, Antigravity skills).

- `skills/` - core global skills, always listed by the host
- `skills-library/` - on-demand skills + `INDEX.md`, generated from `skills-taxonomy.json`
- `skills-taxonomy.json` - one line per skill: category, tier (P1 read first, P2 only when the task names its topic) and a "Use when" line; line order is the reading order. Add a line when you add a skill, then run `sync-skills.ps1 -Apply`
- `.skill-lock.json` - `npx skills` manifest (source + hash per skill)
- `sync-skills.ps1` - links `skills/` into `~/.claude/skills`, `~/.gemini/antigravity/skills`, and `~/.codex/skills` (junctions), moves library skills that `npx skills update -g` reinstalled into the hub back to `skills-library/` (newer copy wins), prunes dangling links, and rebuilds `skills-library/INDEX.md`; dry-run by default, `-Apply` to change

How agents find library skills: the library is not listed by the host. The `sdlc` plugin (>= 0.6.0) routes by stack
(`hooks/stacks.json`, optional override `~/.agents/skills-map.json`) and by a repo's `.claude/sdlc.json` `skills`, names the
absolute `SKILL.md` path to Read, and traces every decision (`node <sdlc plugin>/hooks/sdlc.mjs trace`). A repo that wants
a library skill always available can link it into `<repo>/.claude/skills` (junction, hide it with `.git/info/exclude`).

Optional per-project pack linking (creates junctions into `<project>/.agents/skills/`):
```powershell
powershell -File ~/.agents/sync-skills.ps1 -Project D:\path\to\repo -Pack mobile-build -Apply
```
A pack is a category of `skills-taxonomy.json` (`mobile-build`, `seo`, `animation`, ...).

Update skills: `powershell -File ~/.agents/sync-skills.ps1 -Update` (runs `npx skills update -g -y`, then syncs). A plain `npx skills update -g` is also fixed by the Claude Code SessionStart hook, which runs `sync-skills.ps1 -Apply` at every session start.

Restore on a new machine:
1. `git clone https://github.com/daFoggo/foggo-skills.git ~/.agents`
2. `powershell -File ~/.agents/sync-skills.ps1 -Apply`
