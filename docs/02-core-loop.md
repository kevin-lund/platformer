# 02 — Core Loop & Progression

> **Status:** Active (v1)  
> **Owner:** Human-led (consult before changing)

## Moment-to-Moment Loop

Each room or challenge plays like a tactile kinetic puzzle: read the terrain, form a momentum plan, set your beacon, build velocity organically, and warp at the right instant.

```mermaid
flowchart LR
    Read["Read Innocuous Geometry"] --> Plan["Form Momentum Hypothesis"]
    Plan --> Place["Place Teleport Node (Ground or Air)"]
    Place --> Build["Generate Velocity (Run / Jump / Wall-Kick / Fall)"]
    Build --> Warp["Teleport (Conserve Momentum, Consume Node)"]
    Warp --> Execute["Land / Chain / Reach Exit"]
    Execute -->|Experiment or Retry| Read
```

## Failure, Death & Checkpoints

- **What causes failure?** Hazards (e.g., spikes, pits, alien hazards) or getting stuck in an unrecoverable spot — plus an explicit quick-reset key so players can restart a puzzle attempt anytime without waiting to die.
- **Respawn time & friction:** Near-instant respawn at the current room entrance or last checkpoint, resetting any placed node cleanly so iterating on a solution feels effortless.
- **Checkpoint cadence:**
  - **Bite-sized rooms:** Room entry acts as the automatic checkpoint.
  - **Larger scrolling stages & capstone screens:** Thoughtfully placed checkpoints between distinct puzzle/platforming phrases so players repeat tough sequences without tedious backtracking.

## Progression & World Structure

The game blends focused puzzle rooms with larger momentum playgrounds organized into thematic **sections (chapters)**:

1. **Bite-Sized Puzzle Rooms (Early / Mid Section):** Compact, readable screens that introduce a concept or ask the player to discover a fresh way to exploit ordinary terrain (e.g., using a vertical wall for a wall-kick carry, or mid-air node placement for a pseudo double-jump).
2. **Larger Scrolling Stages (Mid Section):** Expanded spaces where players link multiple placements, longer runways, vertical shafts, and routing choices across connected geometry.
3. **Section Capstone / "Boss" Screens (End of Section):** Longer, multi-beat traversal gauntlets that synthesize every skill and momentum intuition developed earlier in the section into a thrilling finale.

### Future Mechanic Escalation (Design Space)

- **Multi-Node Systems (Later Sections — TBD):** Players start with **1 active node** (consumed on teleport). Later sections may explore carrying **2+ nodes** once single-node mastery is thoroughly explored; the underlying node system should be architected to support multiple slots cleanly.
- **Surface-Based Velocity Redirection (Prototype Candidate):** Pure `(vx, vy)` momentum conservation is the baseline rule. Surface-normal redirection / translation along surfaces is flagged as an exciting future experiment to prototype and evaluate in the Movement Gym before committing to it.

## Win Conditions & Session Pacing

- **Target pacing:** Individual puzzle rooms take seconds to a few minutes to solve and execute; section capstones deliver a memorable multi-minute mastery climb.
- **Completion:** Reaching the room/stage exit (or activating the section beacon) advances the player seamlessly to the next challenge.
