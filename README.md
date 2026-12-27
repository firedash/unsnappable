# Chocolatier

A chocolate-shop game for ages 5 to 10, built from the design doc. Needs [LÖVE 11.5](https://love2d.org).

| Command | What it does |
| --- | --- |
| `love .` | Play |
| `love . --test` | Unit tests (also `luajit tests/run.lua`, no LÖVE needed) |
| `love . --chapter=little_4` | Start at a chapter: `little_1` to `little_7`, `master_1` to `master_7`, `little_endless`, `master_endless` |
| `love . --debug` | F1 shows a chocolate's record, F2 spawns a typed count |
| `lovec . --bot=little` | A test player plays the whole edition; also `--bot=master`, `--seed=3`, `--shots` |

`core/` holds the rules in plain Lua, `data/` everything tunable, `game/` the LÖVE side.
Choices the doc left open are in [DECISIONS.md](DECISIONS.md).
