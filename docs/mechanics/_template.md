# Mechanic: <Name>

> **Status:** Draft  
> **Owner:** Human-led design / Agent-implemented  
> **Tuning Resource:** _Link to `.tres` file once created_

## Player Feel Target

_What should this mechanic feel like in the player's hands? (Crisp, weighty, snappy, forgiving, high-skill?)_

## State Diagram / Flow

```mermaid
stateDiagram-v2
    [*] --> StateA
    StateA --> StateB : Trigger
    StateB --> StateA : Exit condition
```

## Rules & Edge Cases

- **Core rule:** _TBD_
- **Input buffering / forgiveness:** _TBD_
- **Interactions with other mechanics:** _TBD_
- **Edge cases:** _TBD_

## Tunable Parameters (Live UI Exposure)

_List the conceptual parameters that should be exposed in the live tuning UI (exact numeric values live in the linked `.tres` resource)._

| Parameter | What it controls | Live Tuner Slider? |
| :--- | :--- | :--- |
| _TBD_ | _TBD_ | Yes / No |

## Acceptance Criteria

- [ ] _Behavioral check 1_
- [ ] _Behavioral check 2_
- [ ] _Playtestable in the Movement Gym with live tuning controls_
