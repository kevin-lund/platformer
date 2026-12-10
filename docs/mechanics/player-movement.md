# Mechanic: Player Movement

> **Status:** Draft  
> **Owner:** Human-led design / Agent-implemented  
> **Tuning Resource:** _TBD (e.g., `game/resources/player_movement_default.tres`)_

## Player Feel Target

_TBD — Target movement feel (e.g., snappy precision like Celeste, momentum-heavy like Mario/Sonic, tight air control vs. committed arcs)._

## State Diagram / Flow

_TBD — Will be finalized once movement abilities (run, jump, wall-slide, dash, crouch, etc.) are chosen._

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Run : Horizontal input
    Run --> Idle : Stop
    Idle --> Jump : Jump pressed
    Run --> Jump : Jump pressed
    Jump --> Fall : Apex reached / Jump released
    Fall --> Idle : Land (no input)
    Fall --> Run : Land (with input)
```

## Rules & Edge Cases

- **Ground movement (accel / decel / turn-around):** _TBD_
- **Jump (variable height, apex hang time, fall gravity multiplier):** _TBD_
- **Forgiveness helpers (coyote time, jump buffer, corner correction):** _TBD_
- **Additional movement verbs (wall jump, dash, double jump, etc.):** _TBD_

## Tunable Parameters (Live UI Exposure)

_All core movement parameters should be live-tunable via sliders in the Movement Gym UI and persistable to `.tres` presets._

| Parameter | What it controls | Live Tuner Slider? |
| :--- | :--- | :--- |
| Max Run Speed | Top horizontal ground speed | Yes |
| Ground Acceleration / Deceleration | Snappiness of starting and stopping | Yes |
| Air Acceleration / Deceleration | Mid-air horizontal control | Yes |
| Jump Height / Time to Apex | Primary jump feel and reach | Yes |
| Fall Gravity Multiplier | Snappier descent vs. floaty descent | Yes |
| Jump Cut Multiplier | Short-hop responsiveness on early button release | Yes |
| Coyote Time | Grace window after walking off a ledge | Yes |
| Jump Buffer | Early jump press forgiveness before landing | Yes |

## Acceptance Criteria

- [ ] Movement parameters load from a typed `.tres` Resource with zero hardcoded feel constants in scripts
- [ ] Every core movement parameter above can be adjusted live in the Movement Gym UI with immediate effect
- [ ] Automated headless tests verify state transitions, coyote time, and jump buffer behavior
