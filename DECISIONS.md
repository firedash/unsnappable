# Decisions

Choices the design doc leaves open, one line each.

## Orders
- `orders.generate` takes a running chapter: the chapter data plus `served`, `lastN` and Courier visits (built by `chapters.start`).
- `orders.check` for `all_boxes` returns `incomplete` for a good box served without the bell; the view sketches it and carries on.
- A number not yet revealed is chosen 80% of the time when there is one (`tuning.orders.preferUnrevealed`).
- `wrapped` orders favour numbers whose sticks are already known, so one order rarely needs two discoveries.
- Half of the regulars' impossible orders are brought by the Prankster, so a face alone does not give the answer away.
- `find_stick` always offers three lines with at most one stick, and its bubble shows no numeral.
- `line` orders in Little chapter 6 arrive as a box (`given`), because only the Rolling Pin can turn a box into a line.
- Rates the doc does not give are in the chapter files; Master chapter 2 has no impossible orders, as its numbers must be bakeable.
- The bonus coin is only for the bell on an order that cannot be done, so `all_boxes` pays 1.
- Stick goals count every stick revealed in the edition, not only those from that chapter.

## Bench and tools
- The Oven's box goes to the bench as a box; every other new chocolate is a line.
- Smart trays cross off multiples up to tray 10.
- The Pull-Apart opens a drawer under the bench to show its parts. Parts can leave before the first pull or after the last.
- A finished Pull-Apart accepts a new chocolate and melts the parts left in it.
- Tapping the serving spot hands back chocolates waiting for a `share` order. Tapping a loaded Platter hands its chocolate back.
- Trays show a tick or cross for what the player already tried with the chocolate they last touched.
- The melting pot is in both editions, because leftovers are swept into it in both.

## Hints
- A `wrapped` hint never shows the wrapper: it shows the line to test, and the trays still to try glow.
- After every box in `all_boxes` is found, two misses make the bell glow.
- The pulsing hand shows each step once, and again if the order bubble is tapped.

## Screens
- Master's 100 cards are about 98 by 55 pixels, below the 96-pixel touch rule, because the whole 10 by 10 pattern must be visible at once.
- Decorations are bought from a shelf opened by tapping the coin jar.
- Erasing progress needs a 3-second hold, like the grown-ups button.
- The title screen uses the words "Little" and "Master"; the shop itself needs no reading in Little.
- `love.physics` is not used; particles are simple tweens.

## Code
- Extra files beyond the doc's layout: `game/ui.lua` (text, colour), `game/art.lua` (pictures), `tests/test_chapters.lua`, `tests/bot.lua` (test player).
- The save also stores `lastN`, `courier`, `pairsDone` and `decorations` for each edition.
- `--chapter=` never writes to the save file, and gives Master chapters 4 and up the sticks to 19.
