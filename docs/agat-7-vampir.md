# Agat-7 *Vampir* (1987)

## Provenance and method

- **Primary source:** the original Agat-7 disk image “Лабиринт” from [agatcomp.su](https://agatcomp.su/agat/Software/Game/Almaz/Labirint.shtml).
- **Author:** Роман Бадер (Roman Bader), Moscow, 1987. The title page also shows `ВЕРСИЯ ?.? 1987/93Г.` and `МВД СССР`.
- The disk contains two programs: `labirint` and `vampir`.
- The `vampir` executable was extracted and disassembled as 6502 code. It loads at `$8000`, is `$1480` bytes long (5248 bytes), and ends at `$9480`.
- The reconstruction below uses the executable, its embedded help/rules screens, and the original screenshot from the same archive.

## Display and field

- The game uses a **32×32 cell screen grid**, with two bytes per cell (character and attribute).
- The playable interior is **30×29 cells**: `x = 1..30`, `y = 1..29`.
- The outer border is an indestructible wall drawn as an `O`-like glyph (character `$CF`, attribute `$21`).
- Empty cell: `$20`.
- Player: glyph rendered like `¤` (character `$A4`), called `'¤'` in the built-in rules screen.
- Beast: `X` (character `$D8`, attribute `$25`).
- Pushable block/“wall”: solid block glyph (character `$A0`, attribute `$02`).
- The status line below the field shows `УРОВЕНЬ`, `СКОРОСТЬ`, and `X` with the current number of beasts.
- The modern `@` symbol used by Vampyre is not the original player symbol.

## Rules

### Goal

The player controls the `¤` symbol and must eliminate all beasts pursuing it. A beast cannot pass through walls and blocks. Beasts are eliminated when all of them have nowhere to move at the same time. The built-in rules screen also states that if any beast catches the player, the player loses, and if all beasts are eliminated, the next level begins.

The original help text contains typo-like forms (`СММВОЛОМ`, `ЗСЕРЕЙ`); these are in the source text itself.

### Player movement

- The player moves in **8 directions**:
  `N, NE, E, SE, S, SW, W, NW`.
- The player direction table is standard clockwise ordering, confirmed by the RTS-addressed coordinate routines `$847C/$848C`.
- Movement and block pushing work along diagonals as well as along rows and columns.

Default key bindings, from the key table copied at startup:

| Direction | Key code | Function key |
|---|---:|---|
| Up (N) | `$91` | function 2 |
| Up-right (NE) | `$92` | function 3 |
| Right (E) | `$9C` | function 6 |
| Down-right (SE) | `$9F` | function 9 |
| Down (S) | `$94` | function 5 |
| Down-left (SW) | `$9D` | function 7 |
| Left (W) | `$93` | function 4 |
| Up-left (NW) | `$90` | function 1 |

The help screen says controls are on the right-hand keyboard block, keys `(1,2,3,4,5,6,7,9)`. The physical layout of that block has not been independently mapped to a modern PC numeric keypad, so the table above is given by Agat key codes/function-key numbers.

### Blocks and pushing

- Entering an empty cell simply moves the player.
- Entering a wall is impossible.
- Entering a beast's cell sets the collision flag `$866A` and is fatal.
- When the player enters a block cell, the game scans the contiguous chain of blocks in the movement direction.
- If the far end of the chain is an empty cell, the whole chain shifts one cell and the player advances one cell.
- If the end is a wall or a beast, the whole push is refused.
- Blocks cannot crush or enter a beast cell.
- Chains can be pushed diagonally as well as orthogonally.
- There is no pulling, crushing, destroying, or special block type in the executable.

### Beasts: movement and priority

Beasts move in 8 directions. They never push blocks. A cell is accepted by a beast only if it is empty or contains the player; walls and blocks are rejected. Moving into the player's cell sets the collision flag and causes the loss.

Beast updates happen in the NMI handler, sequentially for indices from `beast_count - 1` down to `0`. The behaviour is deterministic: there is no random choice in the pursuit algorithm.

The internal direction numbering for beasts is not the same as the player numbering. It is effectively:

`0=N, 1=NE, 2=E, 3=SE, 4=NW, 5=W, 6=SW, 7=S`.

For each beast the code determines the relative target direction and builds an eight-entry candidate list. Four direct/adjacent directions are written first, then three opposites are computed as `7 - index`. The eighth entry contains a quirk: the code at `$877E` loads the first candidate instead of computing the final opposite. As a result, the final entry duplicates the first, and **the direction directly opposite the target is omitted**.

Actual priority lists:

| Target direction | Candidate order |
|---|---|
| NE | NE, N, E, NW, SE, W, S, NE |
| SE | SE, E, S, NE, SW, N, W, SE |
| E | E, NE, SE, N, S, NW, SW, E |
| NW | NW, W, N, SW, NE, S, E, NW |
| SW | SW, S, W, SE, NW, E, N, SW |
| W | W, SW, NW, S, N, SE, NE, W |
| N | N, NW, NE, W, E, SW, SE, N |
| S | S, SE, SW, E, W, NE, NW, S |

Consequence: if only the cell directly opposite the player is free, the beast does not try it and can be treated as unable to move.

### Trapping and level completion

- At the start of each beast's move attempt, its alive/trapped flag (`$2860,X`) is set to 1.
- If all candidate moves fail, that beast's flag is cleared to 0 for that tick.
- The main loop checks the flags of all beasts. A level is complete only when **all flags are 0 at the same time**.
- A beast that is individually surrounded is not permanently deleted: on the next tick its flag is set to 1 again, and it can move again if the situation changes.
- Because of the omitted opposite direction, “no available move” is based on the seven tested directions, not necessarily all eight geometric neighbours.

### Loss and game over

- A collision is fatal if the player steps into a beast or a beast moves into the player.
- On loss, the game plays a death animation/sound sequence and returns to the title/rules/controls/settings flow.
- There are no lives, score, level time limit, or continue counter in the executable.
- A new game requires pressing Enter (`ВВОД`) on the settings screen.

### Settings and menu

The menu is part of the built-in startup flow:

| Setting | Range | Effect |
|---|---:|---|
| `УРОВЕНЬ` | 1..10 | Initial random block count per beast |
| `СКОРОСТЬ` | 1..32 | Delay between beast updates |
| `КОЛ-ВО ЗВЕРЕЙ` | 1..32 | Initial number of beasts |

- Defaults on first startup: level 1, speed 1, beasts 1.
- Left/right arrows change a value, up/down select a row, Enter starts the game.
- After a game over the menu is shown again; the previous settings are not reset by the menu entry path.

### Level generation and progression

- Initial block count is calculated from the **current** number of beasts:

  `blocks = current_beasts × (12 − level_setting)`

  Thus the level setting gives 11..2 blocks per beast.
- Blocks are placed pseudo-randomly on cells that currently contain the empty value `$20`.
- The generator uses zero-page state `$14-$17` and is not explicitly seeded by the game.
- Placement has no explicit exclusion for the player's start cell, beast spawn cells, or connectivity; later drawing of the player or beasts can overwrite a block placed there.
- Player start is fixed at `(15,15)`.
- Beasts use fixed coordinate tables (48 entries); the first is always `(1,1)`, followed by positions such as `(30,29)`, `(30,1)`, `(1,29)`, `(15,1)`, `(15,29)`, `(1,15)`, `(30,15)`. The table contains duplicate positions near its end.
- When a level is cleared:
  1. the game plays an animation around each beast;
  2. the current beast count is incremented by 1, capped at 48;
  3. the field is rebuilt, blocks are regenerated, the player returns to `(15,15)`, and the new number of beasts is spawned;
  4. the HUD is updated.
- The `УРОВЕНЬ` setting is **not** auto-incremented. Its only gameplay effect found in the code is the initial block-count formula (and its HUD display).
- There is no finite final level or victory screen; play can continue until the beast count reaches the cap.

### Timing

- Beast updates are driven by the Agat-7 NMI handler, installed at `$858E`.
- Agat-7 NMI is nominally about 50.1 Hz; this gives an approximate real-time rate, but the exact speed in an emulator or original machine was not measured for this research.
- The speed setting is converted to a countdown reload value:
  - for speeds 1..31: delay = `(-8 × speed) mod 256` NMI ticks;
  - for speed 32: delay = 1 NMI tick.
- The sequence for speed 1..32 is **248, 240, 232, …, 8, 1** ticks. Larger menu values mean faster beasts.

### Pause, exit, and key redefinition

- `РЕД` (`$9B`) is described in the help screen as “остановка игры”. In code it changes the beast display attributes to `$05`, waits for any key, restores the attributes, and continues. The NMI timer is not explicitly disabled on this path, so this should not be described as a guaranteed hard freeze of the game clock.
- Latin `K` / code `$CB` opens the key-redefinition screen. Enter accepts, `РЕД` moves to the previous action with wraparound, and another key is stored as the new binding. The screen is saved and restored.
- The help screen says `УПР` and `К` ends the game. The corresponding exit path handles key code `$83` and returns through the system reset/OS vector. The exact physical combination was not verified on original hardware.

### What is absent

The executable contains no evidence of:

- score or high-score table;
- lives;
- a per-level timer;
- day/night cycle;
- crushing beasts between blocks;
- pulling blocks;
- super-beasts;
- eggs or hatching;
- explosive/electric blocks;
- randomly generated levels with internal walls;
- picking levels A–Z;
- a finite campaign with a final victory screen.

The only objects present are border walls, pushable blocks, the player, and beasts.

## Uncertainties

1. **Physical keyboard layout:** key codes and function-key numbers are known, but the exact right-hand Agat keypad geometry was not independently verified.
2. **Absolute beast speed:** the tick-delay formula is known and NMI is nominally ~50 Hz, but no hardware/emulator stopwatch measurement was made.
3. **PRNG seeding:** the game does not seed its generator explicitly; the initial state of `$14-$17` may depend on whatever the OS left in zero page.
4. **Pause timing:** the NMI path remains enabled during the `РЕД` wait; whether the original machine effectively freezes or continues in a subtle way was not hardware-tested.
5. **Exit combination:** help text and the `$83` code path indicate an exit command, but the physical key combination was not tested on an Agat-7.
6. **Beast lineage and “Heads”:** no primary source in the disk or available manuals establishes direct borrowing from MS-DOS *Beast*, and no occurrence of the name “Heads” was found.

## Relation to current Vampyre implementation

The current implementation keeps the broad idea of pushing blocks to trap pursuing enemies, but its rules are not a faithful port of Agat-7 *Vampir*.

| Mechanic | Original Agat-7 *Vampir* | Current Vampyre |
|---|---|---|
| Playfield | 30×29 cells inside border (32×32 screen grid) | 78×20 cells including border (76×18 playable interior) |
| Player movement | 8 directions, including diagonals | 4 cardinal directions only |
| Input | Right-hand keys, redefinable; `РЕД` pause; exit command | Arrow keys; `R` restart; `Q` quit; no pause/redefinition |
| Block pushing | Chains in all 8 directions, including diagonal; cannot push into beasts or walls | Chains in 4 directions; cannot push through vampires |
| Timing | Real-time NMI (~50 Hz nominal); speed setting 1..32; play continues while player is idle | Advances only on successful player steps: once every 6 steps by day, every 2 by night, 12-step phase; idle freezes the game |
| Beast AI | Deterministic target-relative priority list; directly opposite direction omitted; sequential updates from last beast to first | Deterministic minimum Chebyshev distance with fixed direction order; two-pass target calculation then sequential application; a directly opposite free cell is a valid escape |
| Trap/win condition | All beasts fail their tested moves in the same tick; individually trapped beasts can resume; checked by timer/main loop | All 8 adjacent cells blocked for every vampire; trapped state is recalculated on vampire updates; level complete when all are trapped at that update |
| Detection timing | Main loop/beast timer checks continuously while game is running | Final block push can trap all vampires, but completion is recognised only on a vampire update: at most 5 further successful steps by day (1 by night), or immediately if that push triggers the update |
| Loss | One collision ends the attempt; death animation then title/rules/menu; no lives | 3 lives; death animation; level restarts from the exact saved initial layout preserving lives; separate game-over screen |
| Levels | Setting `УРОВЕНЬ` 1..10 controls blocks per beast; beast count +1 per cleared level (max 48); setting itself does not increase; indefinite play | 10 selectable campaign levels; level N has N+1 vampires and 60−2×(N−1) blocks; R must be pressed to continue; victory after level 10 |
| Starting layout | Random blocks on empty cells with no connectivity check or spawn exclusion; fixed player center `(15,15)`; first beast `(1,1)`; fixed 48-entry spawn table | Fixed player center; vampires spawn in concentric rings from corners; 3×3 area around player kept clear; up to 20 random attempts with a deterministic reachability-preserving fallback keep all vampires 4-connected to the player |
| Extra HUD/state | Only `УРОВЕНЬ`, `СКОРОСТЬ`, `X <beasts>` | Day/night indicator, level, steps, optional timer, lives, trapped count |
| Extra mechanics | None of the listed remake additions | Day/night cycle, lives, optional timer, finite campaign, level selection, steps/trapped counters, victory/game-over screens |

### The most consequential differences

1. **Tempo:** Agat-7 is a real-time game. Vampyre is step-driven and gives the player unlimited thinking time while no valid move is made. The day/night cycle and speed values 6/2 are inventions of the remake.
2. **Trap rule at the edge:** because the original beast never tests the direction directly opposite the player, an Agat beast can be unable to move even with that cell empty. Vampyre requires all 8 neighbours to be blocked and allows a vampire to retreat directly away. This changes which positions are winning traps.
3. **Level semantics:** the original `УРОВЕНЬ` setting is only a block-density parameter; current Vampyre treats level number as a stage index, changes both vampire and block counts, and ends after 10 levels. The original has no finite victory endpoint.
4. **Loss and retry:** the original has no lives and returns to the menu after a single collision; Vampyre adds lives and resurrects the exact same level layout. `R`, death reset, and Game Over are remake features.
5. **Input and pushing:** the original is an 8-direction game with diagonal movement and diagonal block chains; Vampyre is 4-directional. Key redefinition, pause, and the original settings menu are absent.
6. **Beast AI details:** Vampyre's Chebyshev-distance choice and two-pass update order are not equivalent to Agat-7's fixed target-relative candidate order and descending sequential updates. Shared determinism does not make the behaviours identical.

The current implementation is therefore best described as a **terminal adaptation using the Agat-7 trap-and-push theme**, not as a faithful reconstruction of its rules.
