---
name: web-animation
description: Add or review motion on the web without GSAP (CSS, WAAPI, motion / framer-motion). Use when a React or web UI needs transitions, enter/exit, press or layout animation and gsap is not in package.json.
---

# Web animation (CSS, motion / framer-motion)

Use what the project already has (`motion`, `framer-motion` or plain CSS). Never add a library for a fade or a press state.

## 1. Should it move?
- Used 100+ times a day (keyboard actions, tab switches, command menus): no animation.
- Tens of times a day (hover, press, list selection): under 150 ms or nothing.
- Occasional (modal, drawer, toast): standard. Rare (success, onboarding): may delight.

Name the purpose in one word (feedback, continuity, state, explanation, delight). No word, no animation.

## 2. Cheapest tool that works
| Need | Tool |
|---|---|
| Hover, press, toggle, colour | CSS `transition` |
| Mount animation, loop | CSS `@keyframes`, `@starting-style` |
| Exit before unmount, shared element, layout reflow | `AnimatePresence`, `layoutId`, `layout` |
| Drag, velocity, interruption | motion `drag` / spring |
| Scroll-linked, page change | scroll-driven animations or View Transitions (check support with `modern-web-guidance`) |

## 3. Values
- Animate `transform` and `opacity`. Never `transition: all`. Never enter from `scale(0)`: start at 0.95 with opacity 0.
- Enter and exit: `cubic-bezier(0.23, 1, 0.32, 1)`. Moving on screen: `cubic-bezier(0.77, 0, 0.175, 1)`. Never ease-in on UI.
- Press 100-150 ms (`scale(0.97)`), small state 150-200 ms, modal or drawer 200-300 ms.
- A finger or a drag is involved: spring, e.g. `{ type: "spring", duration: 0.4, bounce: 0 }`; bounce only after a flick.
- Popovers grow from their trigger (`transform-origin`), modals from the centre.

## 4. Always
- Reduced motion ships with it: `prefers-reduced-motion` / `useReducedMotion()`: keep opacity, drop movement.
- Hover effects only under `@media (hover: hover) and (pointer: fine)`.
- Interruptible: a transition or spring retargets; a keyframe restarts.
- Check in the running app, including a fast repeat of the trigger.
