# Xmas Night Rush

A retro endless runner made with [PICO-8](https://www.lexaloffle.com/pico-8.php) for a Christmas game jam.

On Christmas night, Santa Claus discovers that the gift warehouse is empty. A mysterious accident has scattered the presents all over the North Pole. With time ticking away, Santa sets out to collect all the gifts before it is too late.

**Play or download:** https://andreyneto.itch.io/xmas-night-rush

## How to play

| Action | PICO-8 button | Keyboard |
| --- | --- | --- |
| Start running / move | ⬅️ ➡️ | Arrow keys |
| Jump (hold to jump higher) | ❎ | X |
| Back | 🅾️ | Z |

The run starts when you press ➡️. Collect coins and gifts, dodge the snowballs, and do not get pushed off the left edge. The game speeds up as you go.

The game is available in English and Brazilian Portuguese; switch the language in the main menu.

## Running from source

You need a copy of PICO-8.

```bash
pico8 -run game.p8
```

On macOS the binary is at `/Applications/PICO-8.app/Contents/MacOS/pico8`.

## Project layout

- `game.p8`: the cartridge. It holds the sprites, map, sound effects and music, and includes the Lua files below.
- `main.lua`: game loop, score and speed ramp.
- `core/`: class system, scenes, level chunks, background and helpers.
- `entities/`: Santa, coins, gifts, snowballs and particles.
- `scenes/`: title, game, game over, high scores and achievements.

## Author

Made by Andrey Neto.
