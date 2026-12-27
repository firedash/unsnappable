# Unsnappable

A chocolate-shop game for ages 5 to 10, about bars that can be split into equal parts and bars that can't. Needs [LÖVE 11.5](https://love2d.org).

| Command | What it does |
| --- | --- |
| `love .` | Play |
| `love . --test` | Unit tests (also `luajit tests/run.lua`, no LÖVE needed) |
| `love . --chapter=little_4` | Start at a chapter: `little_1` to `little_7`, `master_1` to `master_7`, `little_endless`, `master_endless` |
| `love . --debug` | F1 shows a chocolate's record, F2 spawns a typed count |
| `lovec . --bot=little` | A test player plays the whole edition; also `--bot=master`, `--seed=3`, `--shots` |

`core/` holds the rules in plain Lua, `data/` everything tunable, `game/` the LÖVE side.

## What customers say

`data/lines_en.lua` holds every line. Each written line is heard once ever; the save remembers which.
After that the shop puts new sentences together from parts, about 20,000 before they could run out.
Keep the lengths of the three lists in a sentence free of common divisors (the tests check this).

## Publish on GitHub Pages

`.github/workflows/pages.yml` builds a browser version with [love.js](https://github.com/Davidobot/love.js) and publishes it.

1. Create an empty public repository on GitHub and push this one to its `main` branch.
2. In the repository, open Settings, then Pages, and set Source to "GitHub Actions".
3. Open the Actions tab and run "Publish web game" (later pushes to `main` run it by themselves).
4. The game is at `https://<user>.github.io/<repository>/`. Progress is kept in each visitor's browser.
   The page around the game is `web/index.html`.

Changes since the design doc, and choices it left open are in [DECISIONS.md](DECISIONS.md).
