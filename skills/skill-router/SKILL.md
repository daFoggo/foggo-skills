---
name: skill-router
description: On-demand router for 142 specialist skills (135 top-level) (Expo/EAS/RN/Swift/Gluestack, SEO, GSAP/SVG/web animation, Better Auth, Neon, Payload CMS, React/Vercel, UI/slides/diagrams/data-viz, generative art/docs/MCP, desktop/browser automation, principles). Use when a task or SDLC stage needs a specialist skill not in the active list.
---

# Skill Router

142 specialist skills (135 top-level) live in `~/.agents/skills-library/` instead of global startup context to save ~10k+ tokens per session.

## When to use
- The user asks for a domain listed above, OR
- An SDLC stage / task requires a specialist skill not loaded in the current session.

## How to load on demand
1. Read `~/.agents/skills-library/INDEX.md` (compact catalog of all archived skills grouped by domain).
2. Pick only the **1–3 skills** that directly match the current task.
3. Read `~/.agents/skills-library/<name>/SKILL.md` and follow its instructions.
4. Never load unrelated skills.
