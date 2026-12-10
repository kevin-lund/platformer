# 04 — Dev Strategy & Architecture

> **Status:** Active  
> **Owner:** Agent-maintained technical architecture, audited by human via PR summaries and the ADR log below.

## 1. Collaboration & Decision Model

- **Creative & player-experience decisions** (vision, feel, aesthetics, mechanics, level identity) are **human-led**. Agents propose options with trade-offs and wait for direction.
- **Technical implementation** (Godot scene composition, GDScript architecture, resource schemas, tests, tooling plumbing) is **agent-owned** under the hood.
- **Confidence without micromanagement:** Every architectural milestone is documented concisely in the [Architecture Decision Log](#5-architecture-decision-log-adrs) below, and every code PR includes a brief *Architecture & Extensibility* note explaining module boundaries and how new mechanics/levels plug in.

## 2. Iteration Tooling Strategy (First-Class Deliverables)

Because game feel is the soul of a platformer, internal tooling is built to production-grade usability rather than ad-hoc debug prints:

- **Interactive Movement Gym & Live Parameter Tuner:** A dedicated test playground with a clean UI overlay exposing sliders/numeric inputs for live physics tuning (gravity, jump height/cut, acceleration, air control, coyote time, jump buffer, etc.), plus preset save/load/reset backed directly by Godot `.tres` resource files.
- **Real-Time Feel Telemetry:** Optional toggles for jump-arc trails, velocity/state readouts, hitbox/ledge-forgiveness visualization, and input history so feel issues are immediately visible.
- **Level-Building Support:** Structured tile/entity authoring workflow (and dedicated in-game or editor level-builder tooling as level complexity grows) so layouts can be iterated and playtested in seconds.
- **Strict Decoupling:** All tuning panels, overlays, and sandbox controllers live in an isolated `tools/` layer and observe/mutate gameplay via typed `Resource` objects and signals — never by tangling debug UI logic into core gameplay scripts.

## 3. Godot 4 Architectural Principles

To keep the codebase clean and extensible without costly redesigns:

1. **Composition over deep inheritance:** Entities (player, enemies, interactive props) are composed from focused, reusable child nodes/components (e.g., movement state machine, hitbox/hurtbox, health, visual controller).
2. **Signals up, method calls down:** Child nodes emit typed signals upward; parent controllers coordinate children downward. Avoid fragile cross-tree `get_node("../../...")` references.
3. **Data separated from behavior (`.tres` Resources):** Tunable gameplay parameters live in typed custom `Resource` classes (e.g., `PlayerMovementConfig`) serialized as human-readable `.tres` files so live tuning UIs, designers, and Git diffs all operate on the same data.
4. **Explicit state machines:** Player movement and complex entities use explicit state nodes/classes with well-defined transitions rather than sprawling boolean flags (`is_dashing`, `is_wall_sliding`, etc.).
5. **Strict static typing:** Enable and follow typed GDScript throughout (`var speed: float`, typed returns, typed arrays/signals) so errors surface early during headless checks.

### Target Project Layout (when Godot project is initialized)

```text
game/                       # Godot project root (project.godot)
├── core/                   # Shared systems (state machine base, events, scene flow, save/config)
├── entities/               # Player, enemies, interactive objects (scene + scripts + resources)
├── levels/                 # Playable levels, room templates, tilesets
├── resources/              # Tunable .tres configs (movement presets, camera presets, etc.)
├── ui/                     # Player-facing HUD, menus, pause screens
├── tools/                  # Dev-only iteration UIs (tuning panel, gym, level builder, telemetry)
└── tests/                  # Automated headless tests (physics, state transitions, smoke tests)
```

## 4. Verification & Quality Gates

- **Formatting & Linting:** `gdformat --check` and `gdlint` (`gdtoolkit 4.5.0`) on all `.gd` files.
- **Headless Smoke & Unit Tests:** Executed via `godot --headless` in CI and before PRs to validate scene loading, state-machine invariants, and physics helpers without requiring a display.

## 5. Architecture Decision Log (ADRs)

| ID | Date | Decision | Rationale & Extensibility Impact |
| :--- | :--- | :--- | :--- |
| ADR-001 | 2026-12-09 | **Godot `4.7.2-stable` + `gdtoolkit` `4.5.0`** pinned in `.agents/environment.json` | Reproducible headless CLI + linting across all cloud sessions and collaborators. |
| ADR-002 | 2026-12-09 | **Git Markdown (`docs/`) for behavioral specs; `.tres`/`.tscn` for numeric & spatial data** | Keeps spec and code versioned together in atomic PRs while preventing prose-vs-code tuning drift. |
