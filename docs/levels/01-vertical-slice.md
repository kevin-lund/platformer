# Level: 01 — Vertical Slice / Movement Gym

> **Status:** Implemented (v1 — Ready for Playtest)  
> **Owner:** Human-led design  
> **Scene File:** [`game/tools/movement_gym/movement_gym.tscn`](../../game/tools/movement_gym/movement_gym.tscn)

## Purpose

A dedicated interactive playground built to test, tune, and sign off on **core player movement + momentum-conserving teleportation feel** in the browser (via GitHub Pages Web Export) before designing campaign levels.

## Test Stations to Include

1. **Flat Sprint Track & Runway-to-Perch Gap:**
   - Marked tile ruler to gauge run speed, acceleration, deceleration, and turn-around feel.
   - A tiny elevated perch next to a wide gap so players can place a node on the perch, sprint on the flat runway below, and warp to the perch at top speed to clear the gap.
2. **Jump Height & Pseudo Double-Jump Tower:**
   - Stepped ledges (1–6 tiles high) to test single-jump height, short hops, coyote time, and corner correction.
   - High ledges specifically spaced for the **Pseudo Double-Jump** (jump to apex → drop mid-air node → land → jump → warp immediately at full upward velocity).
3. **Wall-Kick Shaft & Wall-Kick Carry Gallery:**
   - Vertical chimney and single walls to tune wall-slide friction, wall-kick impulse, and wall coyote time.
   - A nearby open gap/high platform designed to test placing a mid-air node, kicking off an innocuous wall, and warping mid-kick to carry diagonal momentum into the target.
4. **Drop-Shaft & Velocity Conservation Pit:**
   - High drop and overhanging ledge to observe vertical falling momentum carried cleanly across a warp (and verify consistent physics with zero hidden damping).

## Integrated Live-Tuning UI

- Side/collapsible tuning panel bound directly to typed `.tres` resources:
  - **`PlayerMovementConfig`** (run, jump, apex hang, overspeed drag, wall-slide, wall-kick, coyote/buffer timers)
  - **`TeleportNodeConfig`** (placement/teleport cooldowns, hitstop, camera warp transition, experimental flags)
- Controls for live slider adjustments, preset switching, **Copy / Export Preset** (for browser-to-repo saving), and one-click reset.
- Toggleable debug overlays:
  - Current movement state + active node status
  - Live velocity readout `(vx, vy)` & magnitude + vector arrow (makes momentum conservation visibly verifiable!)
  - Jump/warp arc trails (color-coded before vs. after teleport)
  - Optional on-screen touch controls for quick mobile playtesting

## Playtest Notes & Iterations

| Date | Observation | Follow-up Action |
| :--- | :--- | :--- |
| _TBD_ | _TBD_ | _TBD_ |
