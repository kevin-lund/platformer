# Mechanic: Player Movement

> **Status:** Implemented (v1 — Movement Gym)  
> **Owner:** Human-led design / Agent-implemented  
> **Tuning Resources:** [`game/resources/player_movement_default.tres`](../../game/resources/player_movement_default.tres) *(also [`heavy`](../../game/resources/player_movement_heavy.tres), [`floaty`](../../game/resources/player_movement_floaty.tres))*

## Player Feel Target

Tight, responsive, and **physically consistent**. Every movement verb should feel snappy enough for precision platforming while generating clean, readable velocity vectors that pair naturally with [`teleport-node.md`](teleport-node.md).

Movement should give players strong, organic ways to build horizontal, vertical, and diagonal momentum — starting with **Run, Jump, Wall-Slide, and Wall-Kick** — while preserving higher velocities cleanly when launched by wall-kicks, teleports, or interactive level elements like boosters.

## State Diagram / Flow

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Run : Horizontal input
    Run --> Idle : Stop / zero speed
    Idle --> Jump : Jump pressed
    Run --> Jump : Jump pressed
    Jump --> Fall : Apex reached / Jump released
    Fall --> Idle : Land (no input)
    Fall --> Run : Land (with input)
    Jump --> WallSlide : Touch wall while falling/pushing
    Fall --> WallSlide : Touch wall while falling/pushing
    WallSlide --> Fall : Leave wall / release
    WallSlide --> Idle : Touch floor
    WallSlide --> WallJump : Jump pressed (within wall coyote)
    WallJump --> Fall : Lock window ends / apex reached
    WallJump --> WallSlide : Touch opposite wall
```

*(Note: Triggering a [Teleport Node](teleport-node.md) can happen from **any** state and preserves the player's current `(vx, vy)` velocity vector directly into the matching airborne/grounded state at the destination.)*

## Rules & Edge Cases

- **Ground movement (accel / decel / turn-around):**
  - High responsiveness on start, stop, and reversal so players can precisely build or halt runway speed before warping.
  - **High-speed preservation (critical for momentum puzzles):** If the player arrives from a teleport or wall-kick traveling *faster* than `max_run_speed` in the direction they are holding, air/ground steering must **not** abruptly clamp them back down to `max_run_speed` on frame 1 — momentum decays smoothly via tunable drag/friction so carried speed stays meaningful and consistent.
- **Jump (variable height, apex hang time, fall gravity multiplier):**
  - Holding jump reaches full jump height; releasing jump early applies a jump-cut multiplier for crisp short hops.
  - Optional subtle apex hang-time reduction makes mid-air node placement at peak height feel readable and controllable (crucial for the **pseudo double-jump**).
  - Terminal fall speed cap keeps long drops controllable and consistent across rooms.
- **Wall-Slide & Wall-Kick (organic diagonal momentum):**
  - Touching a vertical wall while airborne and moving downward (or pressing toward the wall) engages a controlled wall-slide capped at `wall_slide_max_speed`.
  - Pressing Jump during a wall-slide (or within a brief **wall coyote window** after leaving the wall) launches the player diagonally away from the wall with crisp `(wall_jump_vx, wall_jump_vy)` velocity — an essential organic momentum source for **wall-kick carries** through a teleport node.
  - Brief horizontal input lock / smooth blend after wall-kick prevents accidentally steering straight back into the same wall while still allowing clean mid-kick teleports.
- **Forgiveness helpers:**
  - **Coyote time:** Brief grace window to jump after walking off a ledge.
  - **Jump buffer:** Brief window before landing (or before touching a wall) where pressing Jump triggers immediately on contact.
  - **Corner correction:** Gentle vertical/horizontal nudge if the player's head barely clips the outer edge of a ceiling corner during an upward jump.

## Tunable Parameters (Live UI Exposure)

_All core movement parameters must be live-tunable via sliders in the Movement Gym UI and exportable/persistable as `.tres` presets._

| Parameter | What it controls | Live Tuner Slider? |
| :--- | :--- | :--- |
| Max Run Speed | Top steady-state horizontal ground speed | Yes |
| Ground Acceleration / Deceleration | Snappiness of starting, stopping, and turning | Yes |
| Air Acceleration / Deceleration | Mid-air horizontal control | Yes |
| Overspeed Air/Ground Drag | How smoothly carried momentum above `max_run_speed` decays | Yes |
| Jump Height / Time to Apex | Primary jump arc and reach | Yes |
| Fall Gravity Multiplier | Snappier descent vs. floaty descent | Yes |
| Max Fall Speed | Terminal falling velocity cap | Yes |
| Jump Cut Multiplier | Short-hop responsiveness on early button release | Yes |
| Apex Gravity Multiplier / Threshold | Hang-time readability at jump peak (helps mid-air node drops) | Yes |
| Wall-Slide Max Speed | Controlled descent speed along vertical walls | Yes |
| Wall-Kick Horizontal & Vertical Impulse | Diagonal launch velocity for wall-jumps & wall-kick teleports | Yes |
| Wall-Kick Control Lock Time | Brief window before full horizontal steering resumes | Yes |
| Coyote Time / Wall Coyote Time | Ledge and wall jump grace windows | Yes |
| Jump Buffer | Early jump press forgiveness before floor or wall contact | Yes |

## Acceptance Criteria

- [ ] Movement parameters load from a typed `.tres` Resource (`PlayerMovementConfig`) with zero hardcoded feel constants in scripts
- [ ] Every core movement parameter above can be adjusted live in the Movement Gym UI with immediate effect
- [ ] Carried velocity above `max_run_speed` (e.g., from wall-kicks or teleports) is respected consistently rather than hard-clamped on frame 1
- [ ] Automated headless tests verify state transitions (including `WallSlide` and `WallJump`), coyote time, jump buffer, and overspeed preservation
