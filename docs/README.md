# Platformer — Living Design Document

This directory is the human-readable behavioral source of truth for the game. It is organized like tabs — each document owns a distinct slice of the design so both humans and agents can read and update one area at a time.

> **Source-of-Truth Rule:** `docs/` captures **intent, feel targets, rules, edge cases, and acceptance criteria**. Exact tuned physics numbers and level geometry live in Godot `.tres` resources and `.tscn` scenes, linked from the relevant specs below.

## Document Map

| Section | Purpose | Status |
| :--- | :--- | :--- |
| [01 — Vision & Pillars](01-vision.md) | Core fantasy, design pillars (including Boss Encounters & Planned-Dodge Combat), non-goals | `Active (v2)` |
| [02 — Core Loop & Progression](02-core-loop.md) | Boss encounter & traversal loops, fast retries, section progression | `Active (v2)` |
| [03 — Art, Audio & Juice](03-art-audio-juice.md) | Placeholder astronaut/alien visual direction, camera, momentum juice, audio | `Draft` |
| [04 — Dev Strategy & Architecture](04-dev-strategy.md) | Godot architecture, iteration/tuning tooling strategy, Web Export CI, ADR log | `Active` |
| [05 — Roadmap & Decision Log](05-roadmap-decisions.md) | Milestones and creative/design decision history | `Active` |

## Mechanics (`docs/mechanics/`)

- [Mechanic Spec Template](mechanics/_template.md)
- [Player Movement](mechanics/player-movement.md) — `Active (v1)` *(Run, Jump, Wall-Slide, Wall-Kick)*
- [Teleport Node](mechanics/teleport-node.md) — `Active (v1)` *(Anywhere placement, consumed on warp, ground recharge, strict momentum conservation)*

## Iteration Tools (`docs/tools/`)

- [Boss Studio](tools/boss-studio.md) — `Active (Phase 1)` *(Per-move JSON editor, 60 FPS timeline & hitboxes, wireframe/art views, implicit AGY scoping)*

## Levels (`docs/levels/`)

- [Level Spec Template](levels/_template.md)
- [01 — Vertical Slice / Movement Gym](levels/01-vertical-slice.md) — `Active (v1)`
