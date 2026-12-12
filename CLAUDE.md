# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Xmas Night Rush is a PICO-8 endless runner (Santa collects coins and gifts while the level scrolls faster and faster). `game.p8` holds the assets (sprites, map, sfx, music) and `#include`s every Lua file; the code lives in `main.lua`, `core/`, `entities/` and `scenes/`.

## Commands

There is no build step, linter or test suite. PICO-8 is the only tool.

```bash
PICO8=/Applications/PICO-8.app/Contents/MacOS/pico8

$PICO8 -run game.p8     # play the game
$PICO8 -x game.p8       # headless boot: prints syntax/runtime errors
```

`-x` never exits on its own because the game loop runs forever, and macOS has no `timeout` command. Run it in the background and kill it after ~15 seconds. It only proves the cart boots to the title screen: headless mode gets no input, so gameplay is never exercised. Say so when reporting verification.

Edit the `.lua` files with any editor, but edit sprites, map, sfx and music inside the PICO-8 editor, which rewrites `game.p8`.

A new Lua file does nothing until it has an `#include` line in `game.p8`. Include order matters: `main.lua` first (globals), then `core/`, `entities/`, `scenes/`.

## Architecture

### Class system and the `_ENV` trick

`core/class.lua` implements `class:extend{}` / `Class()` on metatables. Methods are declared `function(_ENV)`, so inside them a bare name reads the instance field, then the class chain, then real globals. The consequence that bites: **a bare assignment inside a method writes to the instance, not to the global**. To change a global from a method use `global.speed = ...` (`global` is the real `_ENV`, set in `core/utils.lua`).

Tables declared at class level (for example `pool={}`) are shared by all instances. `entity` (`core/entity.lua`) registers every instance in `entity.pool` and also in its own subclass `pool`, so `entity:each("update")` visits everything while `coin:each(...)` visits only coins.

### Scenes

`scene:load(SceneClass)` (`core/scene.lua`) destroys all entities and chunks, then instantiates the class. `scene.current` is therefore an instance, never the class itself. The main loop in `main.lua` runs `background`, `scene.current`, `foreground`, then the achievement badge, in that order for both update and draw.

### Scrolling world

Nothing moves the camera horizontally. The global `speed` is the scroll rate, and every world object does `x -= speed` in its own `update`. Santa lives in screen coordinates and is also pushed left by `speed`. `speed == 0` means "not running" (before the first right-arrow press, and after death).

The level is built from 16x16-tile chunks stored side by side in the map (`celx` 0, 16, ... 112). `core/chunk.lua` keeps two live chunks, spawns the next one when one scrolls off, and holds `chunk.def`: one entry per map chunk with its coin blocks and gift slots. A chunk's map and its `def` entry must always be used together, otherwise coins land inside walls. Collision reads sprite flags (`flags` in `core/utils.lua`: floor, ceiling/solid, snow, slip) through the live chunks, since Santa's screen position has to be translated into map cells.

### Score and difficulty

The `score` table in `main.lua` owns points, coins and distance, and calls `increase_speed()` on milestones. `increase_speed` also speeds up the music by poking the speed byte of sfx 0-4 (`setmusicspeed`), so any new music sfx must be added there.

### Persistence and text

Save data uses `cartdata` slots through the getters in `core/utils.lua` (0 language, 1-3 high scores, 4-5 total coins as two numbers, 6 unlocked achievements as a bitfield, 7 runs played). Do not fix the typo in the cartdata id `"xmas_nigth_rush_f"`: renaming it wipes players' saves.

All UI text goes through the `strings` table in `core/utils.lua` as `{english, portuguese}` pairs, indexed with `language()`.

## PICO-8 constraints that shape the code

- 8192 token limit: prefer small changes and reuse over new abstractions.
- Numbers are 16.16 fixed point. The maximum is 32767, overflow wraps negative, and `0.1` is not exact, so `x % 100 == 0` on a fractional value and comparisons like `speed >= 1.2` are fragile.
- The game runs at 30fps (`_update`), and physics constants are per frame.

## Intended behaviours (not bugs)

These look wrong in a code review but are by design:

- Santa can jump mid-fall, after walking off a ledge or at spawn.
- At maximum speed (2.5) Santa cannot advance right, only hold position.
- Snowballs can spawn back to back while a score counter sits on a multiple.
- Collecting gifts speeds the game up.
