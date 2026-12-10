# 03 — Art, Audio & Juice

> **Status:** Draft (Placeholder Theme Set)  
> **Owner:** Human-led (consult before changing)

## Visual Direction

- **Placeholder Setting & Theme:** Sci-fi exploration — a **futuristic astronaut** navigating an **alien planet**. *(Placeholder direction; free to evolve as the game matures.)*
- **Art style & resolution:** _TBD — Start with clean, high-contrast geometric/pixel or vector placeholder visuals in the Movement Gym so silhouette, momentum, and terrain readability are crystal clear from Day 1._
- **Color palette & readability rules:**
  - **Every piece of the level must stay crisp and legible:** Walls, ledges, gaps, kickable surfaces, and interactive elements (like boosters) need clean silhouettes so players can read how to use them at a glance.
  - **Clear figure-ground separation:** Distinct contrast between solid terrain, hazards, the astronaut silhouette, and the active teleportation node.
  - **Teleport beacon visibility:** The placed node should read unmistakably against any background (e.g., glowing sci-fi anchor with subtle pulse and optional ghost outline showing exact arrival footprint).
- **Lighting / atmosphere:** _TBD (alien sky/horizon layers, subtle beacon glow)_

## Camera Rules

- **Bite-sized rooms:** Locked or gently framed camera showing the full puzzle geometry whenever possible so players can read the entire space before acting.
- **Scrolling stages & capstone screens:** Smooth follow with subtle velocity lookahead so high-speed teleports and wall-kicks never fly blind off-screen.
- **Teleport camera transition:** Fast, readable pan or crisp snap (tunable in the Movement Gym) so the player never loses spatial orientation when warping across a screen with high momentum.

## Game Feel ("Juice")

_Tactile feedback that communicates physics honestly without ever distorting them:_

- **Momentum readability:** Subtle speed trails, thruster/suit particles, or visor/scarf motion that scale with velocity so the player *feels* how much momentum they are about to carry through a teleport.
- **Teleport impact:** Brief visual flash / warp line connecting departure and arrival positions + arrival burst aligned with the carried velocity vector. *(Any hitstop/freeze frame must preserve exact velocity `(vx, vy)` seamlessly upon resume.)*
- **Movement polish:** Landing dust, wall-slide friction sparks, wall-kick burst, subtle squash & stretch.
- **Screen shake:** Light, toggleable/capped micro-shake on high-speed landings or warps — never obscuring platform edges.

## Audio Direction

- **SFX philosophy:** Tactile sci-fi audio cues that reinforce physics — distinct chime on node placement, rising pitch/hum with speed or warp anticipation, crisp spatial snap on teleport, clean footsteps and wall-kick thuds.
- **Music & dynamic layering:** _TBD (atmospheric alien synth / ambient exploration)_

## UI & HUD

- **In-game HUD:** Minimal — clear diegetic indicator directly on the astronaut's suit:
  - **Charged & Ready:** Bright cyan visor, vivid orange suit stripe, and amber backpack beacon LED.
  - **Node Placed:** Glowing cyan backpack LED matching the active beacon out in the world.
  - **Depleted (Needs Ground Touch):** Dimmed slate visor/stripe, dark backpack LED, and a subtle hollow depleted ring above the helmet (flashing crimson on rejected placement attempts), followed by a crisp golden recharge ring burst the instant the player's boots touch ground.
- **Menus, pause, settings & accessibility:** Quick room-reset bind, screen-shake toggle, input remapping, and clean pause menu.
