# Agent Guidelines (`platformer`)

This repository uses **spec-driven development** for a Godot 4 platforming game. The living game design document lives in [`docs/`](docs/README.md).

## 1. Human-Led Creativity, Autonomous Engineering

- **Consult the human on creative & player-facing choices:** Vision, pillars, art/audio direction, narrative/theme, core mechanics, level identity, and game-feel goals are human-led. Never unilaterally invent or change creative direction. When creative choices arise, present concise options with clear trade-offs and let the human decide.
- **Own the technical nuts and bolts under the hood:** Implement Godot scenes, scripts, resource schemas, state machines, internal tooling, tests, and refactors autonomously without asking the user to micromanage low-level engineering details.

## 2. Iteration Tooling Is a First-Class Deliverable

Game feel is the soul of a platformer. Build and maintain clean, robust in-game/editor tools that make rapid experimentation effortless:

- **Externalize feel parameters:** Put tunable values (movement physics, jump curves, camera damping, timings) in Godot `.tres` `Resource` files — never bury feel constants deep inside scripts.
- **Support live tuning & testing:** Prefer real, usable UIs (e.g., an interactive movement gym with live parameter sliders, preset save/load/reset, debug telemetry overlays, and dedicated level-building tools) over hardcoded scratch tests.
- **Keep tooling clean and modular:** Dev/tuning UIs must be cleanly decoupled from gameplay simulation so they can be toggled or stripped from release builds without touching core gameplay code.

## 3. Architecture Quality & Confidence Without Micromanagement

The user is an experienced software engineer who wants high confidence in long-term extensibility without weighing in on every technical detail. Earn that confidence proactively:

- **Follow the architectural standards in [`docs/04-dev-strategy.md`](docs/04-dev-strategy.md):**
  - Favor **composition over deep inheritance** (small, focused nodes/components).
  - Keep gameplay systems **decoupled via signals and typed interfaces**; avoid tangled `get_node("../../...")` scene-tree assumptions.
  - Keep **data separate from behavior** (typed Godot `Resource` configs in `.tres` files).
  - Use **strict static typing** in GDScript (`var x: float`, typed return values, typed signals).
- **Document major structural choices as ADRs:** Whenever introducing or changing a core subsystem, scene convention, or data format, add a concise entry to the Architecture Decision Log in [`docs/04-dev-strategy.md`](docs/04-dev-strategy.md).
- **Include an "Architecture & Extensibility" summary in PRs:** Every code PR should briefly state what boundaries were introduced/preserved and how future mechanics or levels plug into it cleanly.

## 4. Spec-Driven Workflow (`docs/`)

- **Read before building:** Before implementing a feature or level, read [`docs/01-vision.md`](docs/01-vision.md) and the relevant spec under `docs/mechanics/` or `docs/levels/`.
- **Avoid a shadow codebase:** `docs/` is the behavioral source of truth (*intent, rules, edge cases, acceptance criteria, player feel*). Godot `.tres` resources and `.tscn` scenes are the exact numeric/spatial source of truth. Link from `docs/` to `.tres` files rather than duplicating raw floats by hand.
- **Keep docs synchronized:** Update the relevant `docs/` file(s) in the same PR whenever player-facing behavior or architecture changes, or reconcile at milestone boundaries and record intentional pivots in [`docs/05-roadmap-decisions.md`](docs/05-roadmap-decisions.md).

## 5. Verification & CI-Gated Delivery

When modifying GDScript or Godot scenes:
- Run `gdformat --check` and `gdlint` on modified `.gd` files.
- Run headless Godot validation / automated tests (`godot --headless ...`) to verify there are no parse, load, or runtime errors.
- **PR & Auto-Merge Flow:** Open a PR with a brief *Architecture & Extensibility* summary, wait for the GitHub Actions `verify` check to pass, and squash-merge directly (`gh pr merge --squash --delete-branch`) so GitHub Pages deploys automatically for zero-friction playtesting (while still consulting the human in chat before making unapproved creative direction changes).
