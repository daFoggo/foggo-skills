# foggo-skills

Backup of `~/.agents` (single hub for Claude Code, Codex, Antigravity skills).

- `skills/` - the skill folders (hub, real dirs)
- `.skill-lock.json` - `npx skills` manifest (source + hash per skill)
- `sync-skills.ps1` - links hub skills into `~/.claude/skills` and `~/.gemini/antigravity/skills` (junctions); dry-run by default, `-Apply` to change

Restore on a new machine:
1. `git clone https://github.com/daFoggo/foggo-skills.git ~/.agents`
2. `git clone https://github.com/alchaincyf/huashu-design.git ~/.agents/skills/huashu-design`
3. `powershell -File ~/.agents/sync-skills.ps1 -Apply`
