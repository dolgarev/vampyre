# Game Mechanics Research

This directory records the primary-source investigation behind Vampyre. It separates what could be proved from the original binaries, FOCAL source, manuals, and help screens from what is still uncertain.

## Documents

- [Agat-7 *Vampir* (1987)](agat-7-vampir.md) — reconstructed rules and a detailed comparison with the current Vampyre implementation.
- [BK-0010 *WAMP* / *Vampir* (1986)](bk-0010-wamp.md) — reconstructed rules and a detailed comparison with the current Vampyre implementation.
- [MS-DOS *Beast* (1984)](msdos-beast.md) — historical context only. Unlike the other two pages, it does **not** contain a detailed mechanical comparison with Vampyre.

## Scope

Only the BK-0010 and Agat-7 games are compared in detail with Vampyre. Beast is included because it is part of the historical lineage of push-blocks-and-pursuers games, but no direct borrowing from Beast by the Agat-7 game is proved, and the current Vampyre implementation is not based on Beast's rules.

The primary sources are:

- the original Agat-7 disk image containing `labirint` and `vampir`, recovered from [agatcomp.su](https://agatcomp.su/agat/Software/Game/Almaz/Labirint.shtml), together with the disassembled `vampir` executable and its built-in help screens;
- the decoded BK-0010 FOCAL source of WAMP and the BK FOCAL package manual;
- the MS-DOS *Beast* manual (`BEAST.DOC`) from the original distribution.

## Conventions

- **Proved from binary/source** means observed directly in the executable, disassembly, FOCAL listing, or manual text.
- **Help-screen evidence** means text built into the game itself.
- **Uncertain** means the behaviour is either not measured on original hardware or not supported by a primary source.
- Current implementation facts refer to the Ada sources under `src/` at the time of this research.
- The name “Heads” mentioned in older project descriptions is not supported by any primary source found for these games.
