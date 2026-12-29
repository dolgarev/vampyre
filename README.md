# Vampyre

**Vampyre** is a free terminal adaptation inspired by the classic *Vampir* game for the **Agat-7** Soviet home computer (1987). Written in **Ada 2022** using the **ncurses** library.

> [!NOTE]
> The current game is a remake adaptation, not a faithful recreation of the original Agat-7 rules. It adds features such as lives, a day/night cycle, a finite campaign, and level selection. See [Documentation](#documentation) for the reconstructed original rules and a detailed comparison.

<img width="991" height="768" alt="ksnip_20260425-211023_result" src="https://github.com/user-attachments/assets/3a7218cc-683d-4a9b-a0a8-ceb53ab22cbe" />

## Gameplay (current implementation)

The game takes place on a walled field with **78×20 cells inside the border** and scattered pushable blocks.  
Your goal is to **trap all vampires at once** by blocking every adjacent cell around them.

| Symbol | Meaning |
|--------|---------|
| `0`    | Wall (indestructible border) |
| `W`    | Block (pushable) |
| `@`    | Player (you) |
| `V`    | Vampire |
| `X`    | Dead player (blinking during death animation) |

### Rules

- The **player** moves in 4 directions (arrow keys).
- Blocks can be **pushed in chains**: if a row of blocks has a free cell at the end, the whole row slides.
- Blocks **cannot be pushed through vampires** - if a vampire is in the path, the block chain cannot move.
- A vampire is **trapped** when all 8 adjacent cells are occupied by walls, blocks, or other vampires. The level is complete when all vampires are trapped during the same vampire update. An individually trapped vampire can move again if an adjacent cell becomes free later.
- **Vampires** chase the player in 8 directions. Their movement is driven by successful player steps, not real time:
  - **Day**: vampires move once every **6 player steps**
  - **Night**: vampires move once every **2 player steps**
  - The day/night cycle changes every **12 player steps**.
- A collision with a vampire causes a **loss of life**.
- You start with **3 lives**. After the death animation the level restarts from its exact initial layout, preserving remaining lives. At 0 lives the game is over.
- Each level has an optional **time limit** (disabled by default; this is not an original Agat-7 mechanic).
- There are **10 levels**. Level 1 starts with 2 vampires and 60 blocks; each next level adds one vampire and removes 2 blocks. Level 10 has 11 vampires and 42 blocks.
- At the start of the game, you can **select any level from 01 to 10** using the arrow keys and Enter/Space.

## Controls

| Key | Action |
|-----|--------|
| ↑ ↓ ← → | Move player |
| `R` | Restart current level (lives are kept) |
| `Q` | Quit |
| **Level selection screen** |
| ↑ ↓ | Change selected level |
| Enter/Space | Confirm level selection |
| `Q` | Quit game |

## Documentation

The `docs/` directory contains primary-source research on the three games:

- [Research overview](docs/README.md)
- [Agat-7 *Vampir*](docs/agat-7-vampir.md) — reconstructed original rules and detailed comparison with Vampyre
- [BK-0010 *WAMP*](docs/bk-0010-wamp.md) — reconstructed original rules and detailed comparison with Vampyre
- [MS-DOS *Beast*](docs/msdos-beast.md) — historical context only; no detailed Vampyre comparison is made there

## Requirements

- GNAT compiler (Ada 2022 standard)
- GPRbuild
- `ncursesada` library
  - Debian/Ubuntu: `sudo apt-get install libncursesada-dev`

## Build & Run

```bash
gprbuild -P vampyre.gpr
./bin/vampyre
```

## Project Structure

```
vampyre/
├── vampyre.gpr          GPRbuild project file
├── docs/
│   ├── README.md
│   ├── agat-7-vampir.md
│   ├── bk-0010-wamp.md
│   └── msdos-beast.md
└── src/
    ├── settings.ads     All game constants (no magic numbers)
    ├── random.ads/adb   Seeded RNG with unbiased ranged draws
    ├── engine.ads/adb   Game logic: movement, AI, physics
    ├── input.ads/adb    Pure key-to-action mapping
    ├── formatting.ads/adb Pure status bar and timer formatting
    ├── game_flow.ads/adb Pure level lifecycle and result state machine
    ├── renderer.ads/adb ncurses rendering
    ├── application.ads/adb ncurses game loop wiring input, flow and renderer
    └── main.adb         Entry point
```

## Configuration

All tunable parameters live in [`src/settings.ads`](src/settings.ads):

| Constant | Default | Description |
|----------|---------|-------------|
| `Char_Wall`| `'0'` | Wall symbol |
| `Char_Block`| `'W'`| Pushable block symbol |
| `Char_Player`| `'@'` | Player symbol |
| `Char_Vampire`| `'V'`| Vampire symbol |
| `Timer_Enabled`| `False` | Enable per-level time limit (not an original Agat-7 mechanic) |
| `Game_Tick_Ms` | 100 | Main loop tick in ms |
| `Level_Time_Sec` | 120 | Time limit per level (when enabled) |
| `Start_Lives` | 3 | Starting lives |
| `Cycle_Length` | 12 | Player steps per day/night phase |
| `Vampire_Speed_Day` | 6 | Vampire moves every 6 successful steps during day |
| `Vampire_Speed_Night` | 2 | Vampire moves every 2 successful steps during night |
| `Max_Levels` | 10 | Number of levels |
| `Vampires_Start` | 2 | Vampires on level 1 |
| `Blocks_Start` | 60 | Blocks on level 1 |
| `Blocks_Step` | 2 | Blocks removed per level |

---

*Developed with Gemini as a demonstration of Ada 2022 for terminal game development.*
