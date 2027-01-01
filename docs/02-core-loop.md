# 02 — Core Loop & Progression

> **Status:** Active (v2 — Combat & Boss Encounters Integrated)  
> **Owner:** Human-led (consult before changing)

## Moment-to-Moment Loops

The game weaves together two loops powered by the exact same movement, physics, and Teleport Node rules:

### 1. Boss & Combat Encounter Loop (Planned-Dodge Dance)
```mermaid
flowchart LR
    Read["Read Arena & Boss Telegraph"] --> Anchor["Plant Safety or Flank Anchor"]
    Anchor --> Commit["Commit: Melee Slash / Ranged Pressure"]
    Commit --> Warp["Warp Out Before Impact (Conserve Momentum)"]
    Warp --> Recharge["Touch Ground or Land Melee Hit to Recharge"]
    Recharge --> Read
```

### 2. Traversal & Momentum Puzzle Loop
```mermaid
flowchart LR
    Explore["Explore Level Space"] --> Plan["Form Momentum Hypothesis"]
    Plan --> Place["Place Teleport Node (Ground or Air)"]
    Place --> Build["Generate Velocity (Movement & Level Pieces)"]
    Build --> Warp["Teleport (Conserve Momentum, Consume Node)"]
    Warp --> Execute["Land / Chain / Reach Exit"]
    Execute -->|Experiment or Retry| Explore
```

## Failure, Death & Checkpoints

- **What causes failure?** Depleting health from enemy/boss attacks or hazards — plus an explicit quick-reset key (`R`) so players can restart an attempt immediately.
- **Respawn time & friction:** Near-instant respawn at the room/arena entrance with full health and a freshly charged beacon, zero tedious walk-backs.
- **Checkpoint cadence:**
  - **Boss encounters:** Instant retry directly at the arena door (and during development, Boss Studio lets you jump straight to Phase 2/3 or loop a single move).
  - **Traversal rooms & scrolling stages:** Room entrances and clean mid-stage checkpoints.

## Progression & World Structure

The overall balance between traversal stages and boss encounters remains intentionally flexible as we prototype, organized into thematic **sections (chapters)**:

1. **Focused Traversal & Skirmish Rooms:** Compact spaces introducing movement verbs, arena geometry, and telegraphed alien enemies.
2. **Scrolling Stages:** Larger connected spaces chaining momentum traversal and combat positioning.
3. **Section Boss Encounters (Centerpiece Capstones):** Multi-phase, handcrafted boss duels in terrain-rich arenas (wall-kick pillars, anchor perches, flanking ledges) authored and tuned in [`docs/tools/boss-studio.md`](tools/boss-studio.md).

### Future Mechanic Escalation (Design Space)

- **Multi-Node Systems (Later Sections — TBD):** Players start with **1 active node** (consumed on teleport; requires touching ground or landing a melee hit to recharge). Later chapters may explore carrying **2+ nodes** once single-node mastery is established.
- **Surface-Based Velocity Redirection (Prototype Candidate):** Pure `(vx, vy)` momentum conservation is the baseline rule; surface-normal redirection remains an opt-in Movement Gym experiment.

## Win Conditions & Session Pacing

- **Boss fights:** Deliberate 1–3 minute multi-phase duels where learning telegraphs and arena positioning feels fair and thrilling.
- **Completion:** Defeating a section boss or reaching a stage exit unlocks the next chapter/encounter.
