---
name: boss-brief
description: Handles scoped Boss Studio briefs from the user — infers narrowest move/track scope from implicit editor_context + natural language, enforces track padlocks, and outputs a factual machine-computed Scope Receipt.
---
# Boss Studio Brief Workflow

Use this skill whenever the user pastes an **Ask AGY** context block from Boss Studio or asks to modify, differentiate, balance, or generate moves for a boss under `game/resources/bosses/`.

## 1. Resolve Scope From Context + Natural Language

- Read the `editor_context` block if present (`active_boss`, `selected_moves`, `recently_viewed_moves`, `active_track`, `playhead_frame`, `locked_tracks`).
- Resolve pronouns like *"this move"* or *"these two moves"* strictly to the exact move slugs in `selected_moves` / `recently_viewed_moves`.
- **Default to the narrowest scope that satisfies the prompt:**
  - Example: *"Differentiate the telegraphs of these two moves"* -> modify **only** the `telegraph` track inside those exact two `moves/<slug>.json` files. Do **not** touch `hitboxes`, `motion`, `timing`, `projectiles`, `boss.json`, or other moves unless explicitly requested.
- **Honor Track Padlocks (`locked_tracks`):** Never edit any track listed in a move's `locked_tracks` array unless the user explicitly asks to unlock/override it.
- **Escalate only when genuinely ambiguous:** If a prompt is broad (e.g., *"make Phase 2 feel less unfair"*), state the exact proposed moves/tracks you plan to modify (or ask one concise clarifying question) before making broad multi-move edits.

## 2. Edit Cleanly & Validate

- Keep each move self-contained in `game/resources/bosses/<boss_id>/moves/<move_id>.json`.
- Run headless Godot validation & tests:
  ```bash
  gdformat --check game/ && gdlint game/ && godot --headless --path game --script res://tests/run_tests.gd
  ```
- Run the **Scope Receipt Validator** before committing:
  ```bash
  python3 tools/verify_boss_scope.py --base HEAD
  ```
  *(Pass `--allow-tracks telegraph` or `--allow-moves move_a,move_b` when verifying a strict narrow-scope edit; the script exits non-zero if any locked track or disallowed move/track was modified!)*

## 3. Report a Factual Scope Receipt

Always include the machine-computed **Scope Receipt** from `tools/verify_boss_scope.py` in your reply and PR description so the human can confirm in one glance exactly which files and JSON tracks changed and which remained untouched.
