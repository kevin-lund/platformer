# Tool Spec: Boss Studio

> **Status:** Active — Phase 1 Implemented  
> **Owner:** Human-led UX & Creative Goals / Agent-owned Engineering  
> **Implementation:** [`game/tools/boss_studio/`](../../game/tools/boss_studio/) · [`game/resources/bosses/`](../../game/resources/bosses/)

## Purpose

Boss encounters are a core pillar of the game. **Boss Studio** is a first-class, browser-playable authoring workspace built directly inside Godot 4 so designing a boss, tuning frame-accurate telegraphs and hitboxes, importing art, collaborating with Antigravity, and **fighting that boss live in the arena** happen in a single 0.1-second loop.

## Core Design Principles

1. **Zero-Friction Edit ↔ Fight Loop:** Edit a move's windup, hitbox, or projectile fan and click **`▶ Loop This Move`** or **`⚔ Fight Full Boss`** to test it immediately with the real Player, Teleport Node, and arena physics.
2. **One File per Move + Clean Tracks (Natural Scoping):**
   ```text
   game/resources/bosses/<boss_id>/
   ├── boss.json                 # Stats, body dimensions, phases & move tree graph
   └── moves/
       ├── <move_a>.json         # Self-contained tracks: timing, motion, telegraph, hitboxes, projectiles, art, locked_tracks
       └── <move_b>.json
   ```
3. **Zero-Checkbox Antigravity Scoping + Factual Scope Receipts:**
   - Clicking **Ask AGY** captures lightweight implicit `editor_context` automatically (`active_boss`, `selected_moves`, `recently_viewed_moves`, `active_track`, `playhead_frame`, `locked_tracks`) — no upfront forms or checkboxes required.
   - AGY infers the narrowest file/track scope from context + natural language (escalating only when truly ambiguous), respects any DAW-style track padlocks (`locked_tracks`), and prints a **machine-computed Scope Receipt** via [`tools/verify_boss_scope.py`](../../tools/verify_boss_scope.py) showing exact files and JSON tracks modified vs. untouched.
4. **Full Manual Art Control + AI Assist:**
   - Supports direct manual PNG import (browser file picker on Web + local path) alongside AI-generated concept/sprite sheets stored as standard PNGs under `game/assets/bosses/<boss_id>/`.
   - Switch instantaneously between **Wireframe**, **Art**, and **Composite + Onion Skin** views so hitboxes always stay honest to visuals.
5. **Extensible Beyond Templates:**
   - Composable timeline tracks cover ~85% of attacks visually; custom GDScript move hooks (Phase 3) plug directly into any move for unique one-off boss mechanics.

---

## Phased Rollout

### Phase 1 — Move Timeline, Hitbox Editor & Live Arena Loop *(Implemented)*
- [x] Per-move JSON schema (`BossDefinition` + `BossMoveDefinition`) and starter boss **`warden_mk1`** (`shockwave_slam`, `crimson_rush`, `plasma_fan`, `leap_crash`)
- [x] Data-driven **`BossActor`** executing any `BossDefinition` at exact 60 FPS with `LOOP_SINGLE_MOVE`, `FULL_FIGHT`, and `IDLE_DUMMY` modes
- [x] Interactive **Boss Studio** workspace inside the browser app (`Boss Studio (F2)` top-bar toggle):
  - Move list (`+ New Move`, `Clone Move`) + instant **`▶ Loop This Move`** / **`⚔ Fight Full Boss`** + **`0.5x Slow-Mo`** / **`God Mode`** playtest toggles
  - Interactive **Stage Canvas** with `Wireframe` / `Art` / `Composite` view modes, **Onion Skin**, **Ghost Player + Teleport Node** preview, and **direct mouse drag-to-position hitboxes**
  - **60 FPS Timeline Bar** with `Play/Pause`, `±1f` stepping, color-coded Windup/Active/Recovery spans, hitbox/projectile markers, track focus selection, and **🔒 track padlocks**
  - Automatic **Fairness & Punish-Window Badge** (`Telegraph`, `Active`, `Punish` durations in seconds & frames)
  - Track Inspector for `timing`, `telegraph`, `motion`, `hitboxes` (including `disrupts_teleport_node`), `projectiles`, and `art` (including browser PNG import)
  - 1-click **`Ask AGY (Copy Context)`** exporting implicit editor context + move JSON
- [x] Automated Scope Receipt script ([`tools/verify_boss_scope.py`](../../tools/verify_boss_scope.py)) and `.agents/skills/boss-brief/SKILL.md`

### Phase 2 — Visual Move Tree & Phase Graph Editor *(Next)*
- [ ] Godot `GraphEdit` phase & move tree visualizer/editor with drag-and-drop edges
- [ ] Rich edge conditions (distance bands, player airborne, **Teleport Node active/proximity**, cooldowns, weights, anti-repeat, combo follow-ups)
- [ ] Live execution highlighter during arena playtests + 100-cycle Move Tree dry-run simulator

### Phase 3 — Power Tools, Custom Hooks & Art Pipeline
- [ ] Named Arena Anchors (`CENTER_PERCH`, `LEFT_WALL`, etc.) & arena coupling
- [ ] Weak-point / armored hurtbox regions
- [ ] Custom GDScript move hooks with auto-generated `@export` inspector sliders
- [ ] Multi-frame sprite sheet slicer & 1-click AGY art sheet pipeline
