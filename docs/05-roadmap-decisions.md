# 05 — Roadmap & Decision Log

> **Status:** Active  
> **Owner:** Shared (human prioritizes milestones; updated together as decisions evolve)

## Milestones

### Milestone 0 — Foundation & Spec
- [x] Godot 4.7.2 + `gdtoolkit` cloud environment setup
- [x] Living design doc structure (`docs/`) & agent contract (`AGENTS.md`)
- [x] Public repo + GitHub Pages enabled for plug-and-play browser playtesting
- [x] Core Vision, Core Loop, Player Movement (with Wall-Kick), and Teleport Node v1 specs completed

### Milestone 1 — Movement & Teleport Gym (Vertical Slice)
- [x] Godot project initialized (Compatibility / WebGL2 renderer) following [`docs/04-dev-strategy.md`](04-dev-strategy.md)
- [x] GitHub Actions Web Export workflow deploying playable builds automatically to GitHub Pages
- [x] Core player movement (run, jump, wall-slide, wall-kick) backed by `PlayerMovementConfig` `.tres`
- [x] Core Teleport Node (anywhere placement, consumed on warp, strict `(vx, vy)` momentum conservation) backed by `TeleportNodeConfig` `.tres`
- [x] Interactive Movement & Teleport Gym + live parameter slider UI (with Copy Preset) + velocity/arc telemetry overlay
- [ ] Human playtest & feel sign-off (plus optional prototype test of surface-normal redirection)

### Milestone 1.5 — Combat Sandbox & Boss Studio
- [x] Station 5 Combat Sandbox (melee energy blade + cursor-aimed plasma blaster + telegraphed Slammer & Charger)
- [x] Boss Studio Phase 1: Per-move JSON schema (`warden_mk1`), 60 FPS Move & Hitbox Timeline Editor, wireframe/art/composite views, live arena `Loop This Move` / `Fight Full Boss`, implicit `Ask AGY` context + Scope Receipt validator
- [ ] Boss Studio Phase 2: Visual Move Tree & Phase Graph Editor (`GraphEdit`) + live execution highlighter + AI dry-run simulator
- [ ] Boss Studio Phase 3: Named arena anchors, weak-point hurtboxes, custom GDScript move hooks, and AGY sprite-sheet pipeline

### Milestone 2 — First Section & Signature Boss Encounter
- [ ] Level-building workflow / tooling ready for rapid room & arena authoring
- [ ] Section 1 traversal/skirmish rooms + signature multi-phase Boss #1 authored in Boss Studio

### Milestone 3 — Expansion & Polish
- [ ] Evaluate multi-node (2+ nodes) and surface-redirection mechanics for later sections
- [ ] Art, audio, camera polish, and full campaign

---

## Creative & Design Decision Log

_Record major design pivots, cuts, or direction choices here so future sessions understand **why** the game is the way it is._

| Date | Topic | Decision | Why |
| :--- | :--- | :--- | :--- |
| 2026-12-09 | Spec format | Use Git Markdown in `docs/` instead of Google Docs | Atomic spec + code PRs, native Mermaid diagrams, exact diffs, zero API sync friction. |
| 2026-12-09 | Playtest delivery | Public repo + free GitHub Pages with Godot 4 Web Export | Zero local Git/Godot setup; supports cloud & mobile iteration from any browser. |
| 2026-12-09 | Core mechanic | Anywhere-placed Teleport Node (1 active, consumed on warp) conserving raw `(vx, vy)` velocity | Enables emergent organic tricks like the pseudo double-jump while honoring strict, consistent physics. |
| 2026-12-09 | Movement & level-reading tenet | Include Wall-Slide/Wall-Kick; design spaces so players explore how *any* element (walls, ledges, boosters) can be used to their advantage | Gives strong organic velocity verbs while letting interactive level pieces combine naturally under consistent physics rather than acting as one-note gimmicks. |
| 2026-12-09 | Level pacing & theme | Mix bite-sized puzzle rooms, larger scrolling stages, and section capstone/"boss" screens; placeholder futuristic astronaut on alien planet theme | Balances focused puzzle discovery with multi-beat mastery finales while giving a clean sci-fi home for teleport beacons. |
| 2027-01-01 | Combat & Boss Encounters pillar | Elevate Combat (melee + ranged) and Deliberate Boss Encounters to a core pillar, with Teleport Node as the player's pre-planned defensive dodge | Playtesting showed enemy pressure turns node placement from a slow pause into thrilling proactive spatial flow. |
| 2027-01-01 | Boss Studio & AGY scoping | Build an in-engine Boss Studio backed by per-move JSON files, implicit editor context capture, opt-in track padlocks, and factual Scope Receipts | Enables rapid boss authoring and high-confidence scoped AGY collaboration without upfront checkbox bureaucracy. |
