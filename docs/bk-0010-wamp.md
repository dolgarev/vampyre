# BK-0010 *WAMP* / *Vampir* (1986)

## Provenance and method

- The game is a FOCAL program for the Soviet BK-0010 computer, distributed in the BK FOCAL package.
- The decoded FOCAL listing credits **А.Ю. Кузьмин** (A. Yu. Kuzmin), **Рига 1986**.
- The reconstruction is based on the decoded source (`File 07 - WAMP_foc.bin`) and the BK FOCAL package manual, which mentions WAMP.
- WAMP is a turn-based companion/parallel to the later Agat-7 game: the same basic survival-by-surrounding idea, but with different timing, field, AI, and progression.

## Field and starting setup

- The field is **30×20 cells**.
- The edges are the boundary; there are no internal fixed obstacles apart from scattered pushable stones.
- At startup the game asks:

  `ВВЕДИТЕ КОЛИЧЕСТВО ВАМПИРОВ(1-5)`

  so the number of vampires is chosen by the player from **1 to 5**.
- The player position, vampire positions, and stone layout are randomized. The FOCAL source generates them with `FRAN()` and places stones in random cells.
- There are no levels, speed settings, or selectable difficulty levels.

## Rules

### Turn structure

- WAMP is **turn-based**.
- After the player's action, every vampire takes one step in sequence.
- The player can move in four cardinal directions; the help screen also lists an `N` “stay in place” action.
- A failed/blocked movement attempt or a stay action still advances the turn: the vampires act after it.
- Vampires therefore cannot move while the player is thinking, but the player cannot move repeatedly without giving the vampires a turn.

### Blocks and pushing

- The player can push stones by moving into them.
- A contiguous row/chain of stones is shifted if there is an empty cell beyond it.
- A chain cannot be pushed through or into a vampire, and stones do not crush vampires.
- Stones are a tool for blocking the vampires, not a weapon for squashing them.

### Vampires

- Each vampire attempts to chase the player once per player turn.
- The pursuit is greedy toward the player, with random variation/escape attempts when a direct route is blocked.
- Vampires move on the cell grid and can use diagonal steps when checking available movement/paths.
- They cannot enter walls/stones; moving onto the player's cell catches the player.

### Winning and losing

- **Lose:** a vampire reaches the player, or the player steps into a vampire cell. There are no lives or continues; the attempt ends.
- **Win:** after the round in which every vampire has attempted its move, if all vampires are unable to move, the game declares victory (`--ВЫ ПОБЕДИЛИ---` / “УРА !! ВЫ ПОЙМАЛИ ВСЕХ ВАМПИРОВ!”).
- An individually blocked vampire is not permanently removed: if another vampire moves away and opens an exit, it can move again later. Victory requires simultaneous inability to move.
- There is no level progression after victory; it is a single survival game. A new game can be started with the restart command (`G`).

## Uncertainties

- The exact distribution and repeatability of the FOCAL pseudo-random generator were not reproduced or measured.
- No original BK-0010 timing measurement is meaningful here because the game is strictly turn-based; the relevant cycle is player action → vampire responses.
- The physical key assignments were taken from the FOCAL key code comparisons and the built-in help text; they were not tested on original hardware for this report.

## Relation to current Vampyre implementation

WAMP and Vampyre share the core survival-by-trapping idea and chain pushing, but almost every rule around that core differs.

| Mechanic | BK-0010 WAMP (1986) | Current Vampyre |
|---|---|---|
| Playfield | 30×20 cells | 78×20 cells including border (76×18 playable interior) |
| Player movement | 4 cardinal directions + `N` stay/pass turn | 4 cardinal directions via arrow keys; no explicit pass action |
| Time model | Turn-based: one player action → every vampire takes one step | Step-driven arcade: vampires move only after 6 successful day steps or 2 successful night steps; no real-time clock |
| Effect of failed/idle action | Blocked attempt and pass turn advance the round and let vampires move | Failed move does not increment `Steps` or vampire ticker; leaving the keyboard idle freezes vampires entirely |
| Block pushing | Chains of stones, cardinal directions; cannot push into/crush vampires | Chains of blocks, cardinal directions; cannot push through vampires |
| Vampire AI | Greedy chase with random variation/escape when blocked | Deterministic minimum Chebyshev distance, fixed 8-direction order, no randomness; two-pass target selection then sequential application |
| Trap/victory | All vampires unable to move in the same round; individually trapped vampires can resume later | All vampires have all 8 adjacent cells blocked at the same update; individually trapped vampires are recalculated on later updates |
| Loss | One collision ends the game; no lives | 3 lives; death animation; same initial layout restarted preserving lives; game over at 0 lives |
| Starting setup | Player chooses 1–5 vampires; player/vampires/stones randomly placed | Level selected from 1–10; level N has N+1 vampires (2–11); fixed center player and corner-ring vampire spawn; blocks restricted near player and connectivity-checked |
| Levels/progression | No levels; one random survival game | 10-level finite campaign; blocks decrease from 60 to 42, vampires increase from 2 to 11; victory after level 10 |
| Pause/day-night/timer | None; waiting is simply not a turn | Day/night cycle changes vampire speed and color every 12 successful steps; optional level timer; steps/trapped/lives HUD |
| Controls/shell | FOCAL keys for four directions/stay; restart `G` | Arrow keys; `R` restart current level keeping lives; `Q` quit; splash and level-selection screens |

### Key mechanical differences

1. **WAMP is genuinely turn-based; Vampyre is not.** WAMP gives every vampire one move per player turn. Vampyre advances vampires only on every 6th successful player step by day (every 2nd at night); blocked attempts and idle time do not advance them, so the player can take up to 5 free steps between updates during the day (1 at night). In WAMP a pass/failed attempt still lets the vampires move.
2. **Random AI versus deterministic AI.** WAMP's vampire can vary its escape when blocked. Vampyre has no random component in enemy movement and uses a fixed Chebyshev-distance rule; with the same board and positions its consequences differ from WAMP, especially around blocked routes.
3. **Failure has different weight.** WAMP ends the attempt on the first capture; Vampyre grants 3 lives and restores the exact same generated layout after each death. Manual `R` restart and `Q` quitting are remake additions.
4. **No progression versus a finite campaign.** WAMP has no levels or difficulty settings, only a chosen number of vampires and a random field. Vampyre has 10 selectable stages with coupled vampire and block counts, a level-complete/game-over flow, and a final victory screen.
5. **Setup and layout are different.** WAMP randomizes the starting positions and stones without a connectivity guarantee. Vampyre uses deterministic corner-ring spawns, clears a 3×3 area around the player, and retries block generation with a deterministic reachability-preserving fallback to keep vampires 4-connected to the player.
6. **Invented systems.** Day/night, lives, optional timer, step/trapped counters, splash/level-selection screens, and the finite campaign are not present in WAMP. The only substantial shared mechanical rules are grid movement, chain-pushing without crushing, and a simultaneous “all enemies blocked” victory condition.

WAMP is therefore closer to Agat-7 in its *win condition* than in its *tempo*: it is a discrete puzzle-like survival game, whereas current Vampyre is a step-driven arcade adaptation with a different pacing and progression system.
