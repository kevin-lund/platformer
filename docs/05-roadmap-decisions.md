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
- [ ] Godot project initialized (Compatibility / WebGL2 renderer) following [`docs/04-dev-strategy.md`](04-dev-strategy.md)
- [ ] GitHub Actions Web Export workflow deploying playable builds automatically to GitHub Pages
- [ ] Core player movement (run, jump, wall-slide, wall-kick) backed by `PlayerMovementConfig` `.tres`
- [ ] Core Teleport Node (anywhere placement, consumed on warp, strict `(vx, vy)` momentum conservation) backed by `TeleportNodeConfig` `.tres`
- [ ] Interactive Movement & Teleport Gym + live parameter slider UI (with Copy Preset) + velocity/arc telemetry overlay
- [ ] Human playtest & feel sign-off (plus optional prototype test of surface-normal redirection)

### Milestone 2 — First Section (Bite-Sized Rooms → Scrolling Stage → Capstone)
- [ ] Level-building workflow / tooling ready for rapid room authoring
- [ ] Section 1 puzzle rooms teaching exploratory level-reading and momentum conservation
- [ ] Section 1 scrolling stage and longer capstone/"boss" screen

### Milestone 3 — Expansion & Polish
- [ ] Evaluate multi-node (2+ nodes) and surface-redirection mechanics for later sections
- [ ] Art, audio, camera polish, and full level campaign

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
