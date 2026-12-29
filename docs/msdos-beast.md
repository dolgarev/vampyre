# MS-DOS *Beast* (1984)

## Provenance and method

- The description is based on the original MS-DOS *Beast* manual, `BEAST.DOC`, recovered from the 1984 distribution.
- Internet Archive metadata for the game lists the year **1984** and names **Dan Baker, Alan Brown, Mark Hamilton, Derrick Shadel**.
- The original executable `BEAST.COM` was also available, but the rules below are taken from the manual text; this page does not claim a binary-level reconstruction on the level of the Agat-7 or WAMP pages.

## Overview

*Beast* is a real-time MS-DOS arcade game. The goal is to survive and eliminate invading “Beasts” by **squashing them between two blocks**. The player can push the lighter blocks by moving into them. If the player moves against a whole row of blocks, the entire wall/row is pushed.

If a block is pushed against a Beast and there is another block behind the Beast, the Beast is squashed and destroyed. If there is no block behind the Beast, the Beast is not squashed and stops the push. This is the central mechanical difference from the later Agat-7 *Vampir* / BK-0010 *WAMP* family, where enemies are trapped rather than crushed.

## Levels and options

Levels are selected by a letter from **A to Z** when starting the game. The default is `E` (Novice). The manual groups them as:

- `A,B,C` — Easy;
- `D,E,F,G` — Novice;
- `H,I,J,K` — Hard, introducing new beasts and a longer game;
- `L,M,N,O` — Unknown, defined by the player;
- `P,Q,R,S` — Advanced, with more beast varieties;
- `T,U,V,W` — Expert, more and faster beasts;
- `X,Y,Z` — Pro.

Higher levels can introduce options and obstacles described in the manual:

- **Pull Blocks** — while Space is held, the block behind the player is pulled along.
- **Speed Game Up / Auto Speed-Up** — the game and beasts speed up over time.
- **Electric Blocks** — solid blocks become electrified; a normal block pushed into one is destroyed, and touching one kills the player. Outer walls do not kill the player.
- **Eggs** — dormant eggs hatch into a “crazy” Beast that can push blocks like the player, and can squash the player or other Beasts.
- **Explosive Blocks** — solid blocks turn anything touching them to dust.
- **Super Beasts** — introduced from higher levels; they are harder to kill and must be crushed against a static block.
- **Initial Beasts, Super Beast Ratio, Eggs, Winning Level, Hatching Rate** — configurable for the Unknown levels L–O. The winning level can be set from 1 to 99, so a game can end after a defined number of levels.

## Controls and interface

The manual lists:

- before the game: a level letter, `1` for single-player, `2` for two-player, `F1` for high scores (`F1`+`Del` resets them), `F2` for speed, `F7` exit, `F8` IBM 3270 keyboard toggle, `F9` sound;
- during play:
  - arrow keys or numeric keypad for movement, including diagonal movement by holding two keys or using `End`/numeric `1`;
  - `Space` to pull a block while held;
  - `Esc` to escape to a random cell on the board, subtracting 10 points if available;
  - `NumLock` to pause the game;
  - `F7` to abort and choose a new level;
  - `F9` to toggle sound;
  - `Ctrl-F1` to go to a shell, `Ctrl-Break` to abort to DOS/shell.

The manual also refers to high scores and score penalties, confirming an arcade score system rather than the scoreless survival format of WAMP/Agat-7 Vampir.

## Scope of comparison with Vampyre

This page intentionally does **not** provide a detailed comparison with the current Vampyre implementation. Only BK-0010 WAMP and Agat-7 Vampir are compared in detail with Vampyre in this documentation set.

Beast is included as historical context. Any resemblance to Agat-7 *Vampir* or Vampyre at the level of “push blocks and avoid pursuing enemies” is generic; direct influence of Beast on Agat-7 *Vampir* is not proved by the available primary sources. In particular, the older project label “Beast / Heads” is unsupported: no primary source found in this research uses the title “Heads.”
