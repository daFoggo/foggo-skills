# foggo-skills

Backup of `~/.agents` (single hub for Claude Code, Codex, Antigravity skills).

- `skills/` - core global skills (~11 skills, including `skill-router`, always loaded)
- `skills-library/` - on-demand specialist skills (135 skills) + auto-generated `INDEX.md`
- `.skill-lock.json` - `npx skills` manifest (source + hash per skill)
- `sync-skills.ps1` - links `skills/` into `~/.claude/skills`, `~/.gemini/antigravity/skills`, and `~/.codex/skills` (junctions), moves library skills that `npx skills update -g` reinstalled into the hub back to `skills-library/` (newer copy wins), prunes dangling links, and rebuilds `skills-library/INDEX.md`; dry-run by default, `-Apply` to change

Optional per-project pack linking (creates junctions into `<project>/.agents/skills/`):
```powershell
powershell -File ~/.agents/sync-skills.ps1 -Project D:\path\to\repo -Pack expo -Apply
```
Valid packs: `expo`, `seo`, `gsap`, `animation`, `neon`, `auth`, `payload`, `react`, `design`.

Update skills: `powershell -File ~/.agents/sync-skills.ps1 -Update` (runs `npx skills update -g -y`, then syncs). A plain `npx skills update -g` is also fixed by the Claude Code SessionStart hook, which runs `sync-skills.ps1 -Apply` at every session start.

Restore on a new machine:
1. `git clone https://github.com/daFoggo/foggo-skills.git ~/.agents`
2. `git clone https://github.com/alchaincyf/huashu-design.git ~/.agents/skills-library/huashu-design`
3. `powershell -File ~/.agents/sync-skills.ps1 -Apply`
