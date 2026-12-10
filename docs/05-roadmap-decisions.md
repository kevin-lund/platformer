# 05 — Roadmap & Decision Log

> **Status:** Draft  
> **Owner:** Shared (human prioritizes milestones; updated together as decisions evolve)

## Milestones

### Milestone 0 — Foundation & Spec
- [x] Godot 4.7.2 + `gdtoolkit` cloud environment setup
- [x] Living design doc structure (`docs/`) & agent contract (`AGENTS.md`)
- [ ] Core Vision, Pillars, and Player Movement spec completed

### Milestone 1 — Movement Gym & Feel Vertical Slice
- [ ] Godot project initialized following [`docs/04-dev-strategy.md`](04-dev-strategy.md)
- [ ] Core player movement implemented with `.tres`-backed parameters
- [ ] Interactive Movement Gym + live parameter slider UI + telemetry overlay
- [ ] Human playtest & feel sign-off

### Milestone 2 — Core Mechanics & Level Tooling
- [ ] _TBD based on Vision & Core Loop_

### Milestone 3 — Playable Levels & Polish
- [ ] _TBD_

---

## Creative & Design Decision Log

_Record major design pivots, cuts, or direction choices here so future sessions understand **why** the game is the way it is._

| Date | Topic | Decision | Why |
| :--- | :--- | :--- | :--- |
| 2026-12-09 | Spec format | Use Git Markdown in `docs/` instead of Google Docs | Atomic spec + code PRs, native Mermaid diagrams, exact diffs, zero API sync friction. |
