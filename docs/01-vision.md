# 01 — Vision & Pillars

> **Status:** Active (v2 — Combat & Boss Encounters Pillar Added)  
> **Owner:** Human-led (consult before changing)

## One-Sentence Pitch

A precision action-platformer centered on **momentum-conserving teleportation** and **deliberate boss encounters**, where you place a spatial anchor anywhere in the arena and warp back to it later — turning your own velocity and pre-planned positioning into both creative traversal and your primary defensive dodge.

## Core Fantasy & Player Experience

You play as a futuristic astronaut navigating an alien world *(placeholder theme)* armed with crisp acrobatic movement, a close-range energy blade, a cursor-aimed plasma blaster, and a portable teleportation beacon.

Instead of a reactive panic-button dodge roll, your **Teleport Node is a planned defensive and tactical resource**:
- **In combat & boss fights:** Read the boss's telegraph and the arena's geometry, plant an escape anchor in a safe spot (or an aggressive anchor above/behind the boss), commit to close-range melee slashes or ranged pressure, and snap back to your anchor right before the blow lands — carrying your momentum straight into a follow-up aerial or clean disengage.
- **In traversal & exploration:** Look at every piece of a room (a wall, a ledge, a drop, a high perch, or a booster) and wonder *"How can I use this to my advantage?"* — chaining jumps, wall-kicks, and conserved-momentum warps into expressive routes.

## Design Pillars

1. **Consistent, Universal Physics**
   - Physical rules (especially raw `(vx, vy)` momentum conservation through teleportation) apply uniformly across traversal and combat without hidden exceptions or invisible fudge factors.
   - Players can reason logically about both a room and a boss attack *before* acting and trust their muscle memory *while* executing.
2. **Deliberate Boss Encounters & Planned-Dodge Combat**
   - Boss fights are a centerpiece showcase of the mechanic: readable, cleanly telegraphed attacks that reward proactive anchor placement, terrain usage, and balancing close-range melee risk (which can recharge your beacon and scale with momentum) against ranged pressure.
   - Encounters should feel like a sharp tactical dance rather than twitchy bullet-hell spam.
3. **Thoughtful Spaces, Explorative & Creative Solutions**
   - Every arena, room, and stage is intentionally designed with clear sightlines and a satisfying intended flow.
   - **Exploratory level-reading tenet:** Instill a feeling of exploring each space and asking how *any* element — from walls, high perches, and ledges to interactive pieces like boosters — can be leveraged to build momentum or gain a tactical edge.
   - Because physics are consistent and nodes can be placed anywhere, creative alternative solutions and improvisations are welcomed — never artificially blocked.
4. **Tight, Low-Friction Action-Platforming**
   - Controls feel crisp, responsive, and fair (with ground-departure teleport coyote time, jump buffering, and corner assist), paired with near-instant retries so experimenting with a strategy or boss phase feels playful rather than punishing.

## Reference Touchstones (Spirit, Not Clones)

| Influence | What we admire (spirit) | How we stay distinct |
| :--- | :--- | :--- |
| Tight modern precision platformers | Responsive controls, generous input forgiveness, crisp silhouette readability, fast retries | Identity centers on **anywhere spatial node placement + conserved momentum**, not air-dash or stamina-climb clones. |
| Expressive 2D action & boss-fight games | Deliberate, cleanly telegraphed boss phases where learning attack patterns turns danger into mastery | Your dodge is **proactively placed in space** rather than a reactive i-frame roll, fusing arena geometry with combat timing. |

## Placeholder Setting & Theme

- **Current Placeholder:** Sci-fi exploration — a futuristic astronaut traversing alien planet terrain and confronting towering alien guardians with a portable teleportation beacon.
- **Note:** Visual theme and narrative tone remain flexible and will evolve alongside Boss Studio art exploration.

## Explicit Non-Goals (Out of Scope)

- **No physics-breaking special cases:** Never silently dampen, clamp, or override conserved teleport velocity just to patch around a creative shortcut or boss dodge.
- **No reactive panic-roll dodge button:** Keep defensive evasion rooted in spatial planning and the Teleport Node rather than adding a generic invulnerability dash that overshadows the core mechanic.
- **No unreadable boss spam:** Boss attacks must have honest telegraphs, clear hitboxes, and fair punish windows.
- **No punishing retry friction:** No lives systems, slow respawn delays, or tedious run-backs before boss attempts.
