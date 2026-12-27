-- Every player-facing string. No maths words outside the grown-ups section.
return {
  title = "Chocolatier",
  little = "Little", master = "Master",
  littleAges = "5 - 7", masterAges = "8 - 10",
  order = {
    line = "in one line", rows = "in %d rows", any_box = "in any box", square = "in a square box",
    share = "shared by %d", different_box = "in another box", find_stick = "find a stick",
    all_boxes = "every box", wrapped = "in its wrapper",
  },
  tool = {
    oven = "Oven", platter = "Platter", pullapart = "Pull-Apart", knife = "Knife", pin = "Rolling Pin",
    pantry = "Pantry", pot = "Melting pot",
  },
  chapter = "Chapter %d",
  grownups = {
    button = "Grown-ups: hold",
    title = "For grown-ups",
    intro = "Children shape chocolate and find out for themselves that some numbers only ever make a line. "
      .. "Nobody tells them the rule: a number earns its wrapper once they have tested it. "
      .. "These names never appear in play, so use them whenever your child is ready.",
    head = { "In the shop", "What your child finds", "In maths" },
    rows = {
      { family = "stick", n = 7, name = "Stick", what = "Only makes a line. No tray will box it.", maths = "Prime number" },
      { family = "stick_slab", n = 15, name = "Stick-slab", what = "Makes a box. One pull leaves only sticks.", maths = "Product of two primes" },
      { family = "deep_slab", n = 12, name = "Deep slab", what = "Makes a box. Needs more pulls to reach sticks.", maths = "Three or more prime factors" },
    },
    tip = "Ringing the bell means \"this can't be done\". Spotting that is a right answer and earns an extra coin.",
    sound = "Sound", on = "on", off = "off",
    reset = "Hold to erase all progress", resetDone = "Progress erased",
  },
}
