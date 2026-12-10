# Mechanic: Teleport Node

> **Status:** Implemented (v1 — Movement Gym)  
> **Owner:** Human-led design / Agent-implemented  
> **Tuning Resource:** [`game/resources/teleport_node_default.tres`](../../game/resources/teleport_node_default.tres)

## Player Feel Target

Placing a node should feel **instant, crisp, and deliberate** — like dropping a glowing spatial anchor anywhere in mid-air or on solid ground with zero interruption to your movement flow. Triggering the teleport should feel **snappy, kinetic, and utterly trustworthy**: your body snaps to the node and bursts out carrying the **exact velocity** you had a split-second before warping.

### Signature Emergent Techniques (Must Feel Great)

- **Pseudo Double-Jump:** Jump to peak height → place node at apex → land → jump again → immediately teleport to the apex node, carrying fresh upward jump velocity from the higher elevation.
- **Wall-Kick Carry:** Place a node near a high/far target → kick off an innocuous wall elsewhere to generate diagonal velocity → teleport mid-kick to launch out of the node along that exact arc.
- **Runway Carry:** Place a node on a cramped perch with no room to accelerate → sprint on flat ground elsewhere → teleport to the perch at top horizontal speed and leap across a wide gap.

## State Diagram / Flow

```mermaid
stateDiagram-v2
    [*] --> Ready : 0 active nodes
    Ready --> NodePlaced : Place Node pressed (ground or air)
    NodePlaced --> Ready : Teleport pressed (warp, conserve velocity, consume node)
    NodePlaced --> NodePlaced : Place Node pressed again (relocate/replace node)
    NodePlaced --> Ready : Recall / Cancel pressed or Room Reset
```

## Rules & Edge Cases

### Core Rules (Baseline — Pure Physics)
- **Anywhere placement:** The player can place a node at their current center position **on the ground or in mid-air**. Placing a node does **not** halt or alter the player's current velocity.
- **Single active node (initially):** At game start, the player holds **1 node slot**.
  - *Extensibility requirement:* Architect the node manager around an ordered slot/list (`max_nodes: int = 1`) so later chapters can introduce 2+ nodes (with clear selection/FIFO/LIFO rules designed when needed) without rewriting core teleport plumbing.
- **Consumed on teleport:** Triggering teleport moves the player to the node's position and **consumes** (removes) the node immediately.
- **Grounded recharge after teleport (default ON, live-toggleable):** After teleporting, the player **cannot place a new node until touching the ground** (`is_on_floor()`). Touching a wall or wall-kicking does *not* recharge it.
  - *Visual signifier:* While depleted, the astronaut's visor, chest stripe, and backpack LED dim and a hollow depleted-ring pip appears above the helmet (flashing red if the player tries to place early). Touching ground restores full suit glow with a golden recharge ring burst.
- **Strict momentum conservation:** On teleport, the player's velocity vector `(vx, vy)` is preserved **unchanged**.
  - No silent speed caps, vertical zeroing, or hidden damping on arrival.
  - Because the player is now airborne if the node is in mid-air (or grounded if touching a floor), normal physics resume immediately from that exact velocity.
- **Relocating an unused node:** Pressing **Place Node** while a node is already active moves/replaces the active node to the player's current position (no penalty, supports fast puzzle iteration). *(Can be revisited if multi-node slots are introduced.)*
- **Controls:** Supports both keyboard (`E`/`X`/`J` place, `Q`/`C`/`K`/`Shift` teleport), gamepad, and **mouse (`Left Click` place node, `Right Click` teleport — routed via unhandled input so UI clicks never misfire)**.

### Edge Cases & Safeguards
- **Collision safety on placement & arrival:** Because a node is placed where the player's collision hull currently fits, arrival should be collision-free in static geometry. Still perform a clean overlap check/micro-nudge on arrival in case dynamic geometry (e.g., a moving platform or door) now occupies the node — or reject/shatter the node predictably according to a single consistent rule.
- **Teleport while wall-sliding:** Preserves actual current velocity `(vx, vy)` (which is downward wall-slide speed unless the player kicks first). Kicking off the wall *before* warping carries the full wall-kick impulse!
- **Post-teleport state transitions & Teleport Coyote Time:**
  - If the player **teleported from the ground** (`is_on_floor()` and did not already jump on that frame), they receive a brief **Teleport Coyote Time** (`teleport_coyote_time`) window allowing them to jump right after arriving even if the node is in mid-air.
  - If the player **teleported from mid-air** (or already jumped on the same frame), `coyote_timer` is cleared to `0.0` so no free air jump or triple-jump is granted.
  - If teleporting while holding jump/direction inputs, normal air control applies immediately on the next physics frame without eating held inputs.
- **Room reset / death:** Clears any active node and restores full node charge so every attempt starts clean.

## Prototype Exploration (Movement Gym — Future Evaluation)

- **Surface-Normal Velocity Redirection:** An optional experimental toggle/mode to prototype in the Movement Gym later — when a node is anchored to a surface (wall/floor/ceiling/slope), redirect velocity magnitude along the surface normal (or rotate relative to surface) instead of raw `(vx, vy)`. Kept strictly **off/experimental** until playtested against the pure-physics baseline to verify whether it strengthens or muddies the "consistent physics" pillar.

## Tunable Parameters (Live UI Exposure)

| Parameter | What it controls | Live Tuner Slider? |
| :--- | :--- | :--- |
| Max Active Nodes | Number of simultaneous nodes allowed (default `1`) | Yes (Dev/Experiment) |
| Place Cooldown | Minimum time between node placements (default near `0`s) | Yes |
| Teleport Cooldown | Minimum time between placing and warping (prevents accidental double-tap) | Yes |
| Teleport Hitstop | Optional micro freeze-frame on warp (velocity preserved identically on resume) | Yes |
| Teleport Coyote Time | Brief jump grace window after warping **only if departing from ground** | Yes |
| Warp Camera Snap vs. Smooth | Camera catch-up speed when teleporting across distance | Yes |
| Require Ground Touch to Recharge | Locks node placement after warping until boots touch ground (default `true`) | Yes (Toggle) |

## Acceptance Criteria

- [x] Player can place a node on the ground or in mid-air without altering their movement velocity (via keyboard, gamepad, or `LMB`)
- [x] Teleporting (via keyboard, gamepad, or `RMB`) moves the player to the node, consumes the node, and preserves exact `(vx, vy)` velocity
- [x] Teleporting from the ground grants a brief Teleport Coyote Time jump window; teleporting from mid-air does not
- [x] After teleporting, placing a new node is locked until the player touches the ground (with clear diegetic suit visuals & recharge burst), toggleable in the Movement Gym
- [x] Pseudo double-jump (apex placement -> land -> jump -> immediate warp) works cleanly and consistently
- [x] Wall-kick into immediate teleport carries full diagonal wall-kick velocity out of the node
- [x] Node system is backed by a typed `.tres` Resource (`TeleportNodeConfig`) with `max_nodes` ready for future multi-node expansion
- [x] Automated headless tests verify velocity conservation, teleport coyote time (ground vs. air), node consumption, mid-air placement, ground recharge lock/unlock, mouse inputs, and node relocation
