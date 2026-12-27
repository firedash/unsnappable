# Decisions

## Changes the owner asked for after the design doc
These replace what the doc says.
- The game is called Unsnappable. The save folder is new too, so progress starts fresh.
- The tray rack is 2, 3, 5 and 7 in both editions. Smart trays are gone, as no tray is a multiple of another.
- A stick is revealed only when every tray it is long enough for has missed. Slabs need the trays up to their square root, as before.
- Dropping a box on the tray that made it pours it again (16: 2 x 8, then 4 x 4), so boxes such as 4 x 4 are still possible.
- Before the gold band goes on, the tray marks are counted off and the "Unsnappable!" remark is shown. Tapping a gold bar shows it again.
- Square numbers stay out of orders until the Duchess brings one as a square bar: Little chapter 4, and the fourth order of Master chapter 1.
- `rows` orders only ask for 2, 3, 5 or 7 rows.
- Customers speak in both editions. The numeral and icon still carry the order for children who cannot read.
- No customer line is ever heard twice, across both editions and after a restart. Erasing progress starts them again.
- A card shows the boxes made so far, and every box once the number is revealed.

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
