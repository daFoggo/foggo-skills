---
name: skill-router
description: Read the on-demand skill catalog and pick 1-3 specialist skills (Expo/EAS, SEO, web and GSAP animation, UI design, Better Auth, Payload, MCP, browser or desktop automation, agent principles, office themes). Use when a task needs a specialist skill not in the active list.
---

# Skill Router

Specialist skills live in `~/.agents/skills-library/` instead of global startup context to save ~10k+ tokens per session.

## When to use
- The user asks for a domain listed above, OR
- An SDLC stage / task requires a specialist skill not loaded in the current session.

## How to load on demand
1. Read `~/.agents/skills-library/INDEX.md` (compact catalog of all archived skills grouped by category, [P1] first).
2. Pick only the **1–3 skills** that directly match the current task.
3. Read `~/.agents/skills-library/<name>/SKILL.md` and follow its instructions.
4. Never load unrelated skills.
