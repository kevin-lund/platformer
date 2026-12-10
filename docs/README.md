# Platformer — Living Design Document

This directory is the human-readable behavioral source of truth for the game. It is organized like tabs — each document owns a distinct slice of the design so both humans and agents can read and update one area at a time.

> **Source-of-Truth Rule:** `docs/` captures **intent, feel targets, rules, edge cases, and acceptance criteria**. Exact tuned physics numbers and level geometry live in Godot `.tres` resources and `.tscn` scenes, linked from the relevant specs below.

## Document Map

| Section | Purpose | Status |
| :--- | :--- | :--- |
| [01 — Vision & Pillars](01-vision.md) | Core fantasy, design pillars, target feel, reference games, non-goals | `Draft` |
| [02 — Core Loop & Progression](02-core-loop.md) | Moment-to-moment loop, failure/checkpoints, progression, world structure | `Draft` |
| [03 — Art, Audio & Juice](03-art-audio-juice.md) | Visual direction, camera behavior, game feel polish, audio, UI/HUD | `Draft` |
| [04 — Dev Strategy & Architecture](04-dev-strategy.md) | Godot architecture, iteration/tuning tooling strategy, testing, ADR log | `Active` |
| [05 — Roadmap & Decision Log](05-roadmap-decisions.md) | Milestones and creative/design decision history | `Draft` |

## Mechanics (`docs/mechanics/`)

- [Mechanic Spec Template](mechanics/_template.md)
- [Player Movement](mechanics/player-movement.md) — `Draft`

## Levels (`docs/levels/`)

- [Level Spec Template](levels/_template.md)
- [01 — Vertical Slice / Movement Gym](levels/01-vertical-slice.md) — `Draft`
