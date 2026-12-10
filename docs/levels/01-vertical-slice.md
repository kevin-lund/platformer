# Level: 01 — Vertical Slice / Movement Gym

> **Status:** Draft  
> **Owner:** Human-led design  
> **Scene File:** _TBD (e.g., `game/tools/movement_gym/movement_gym.tscn`)_

## Purpose

A dedicated interactive playground built to test, tune, and sign off on core player movement feel before building full narrative/campaign levels.

## Test Stations to Include

- **Flat Sprint Track:** Marked tile ruler to gauge run speed, acceleration, deceleration, and turn-around skid.
- **Jump Height & Gap Gauntlet:** Stepped platforms of increasing heights (1–5 tiles) and horizontal gaps to verify minimum/maximum jump reach, short hops, and coyote time.
- **Ledge & Corner Forgiveness Test:** Tight ceilings and ledge edges to verify corner correction and jump buffering.
- **Vertical / Wall / Ability Zone:** _TBD once secondary movement verbs (wall jump, dash, etc.) are defined._

## Integrated Live-Tuning UI

- Side/collapsible tuning panel bound directly to the active `PlayerMovementConfig` `.tres` resource.
- Controls for live slider adjustments, preset switching, **Copy / Export Preset** (for browser-to-repo saving), and one-click reset.
- Toggleable debug overlays (current state, velocity vector, jump-arc trail, coyote/buffer timers) and optional on-screen touch controls for quick mobile playtesting.

## Playtest Notes & Iterations

| Date | Observation | Follow-up Action |
| :--- | :--- | :--- |
| _TBD_ | _TBD_ | _TBD_ |
