-- Every player-facing string, except what customers say (data/lines_en.lua). No maths words outside the grown-ups section.
return {
  title = "Unsnappable",
  little = "Little", master = "Master",
  littleAges = "5 - 7", masterAges = "8 - 10",
  remarkTitle = "Unsnappable!",
  remark = "It can't be split into equal bars.",

  tool = {
    oven = "Oven", platter = "Platter", pullapart = "Pull-Apart", knife = "Knife", pin = "Rolling Pin",
    pantry = "Pantry", pot = "Melting pot",
  },
  chapter = "Chapter %d",
  grownups = {
    button = "Grown-ups: hold",
    title = "For grown-ups",
    intro = "Children shape chocolate and find out for themselves that some numbers only ever make a line. "
      .. "Once a bar has missed on every tray it is called unsnappable and gets a gold wrapper. "
      .. "These names never appear in play, so use them whenever your child is ready.",
    head = { "In the shop", "What your child finds", "In maths" },
    rows = {
      { family = "stick", n = 7, name = "Stick", what = "Fails on every tray, so it only makes a line.", maths = "Prime number" },
      { family = "stick_slab", n = 15, name = "Stick-slab", what = "Makes a box. One pull leaves only sticks.", maths = "Product of two primes" },
      { family = "deep_slab", n = 12, name = "Deep slab", what = "Makes a box. Needs more pulls to reach sticks.", maths = "Three or more prime factors" },
    },
    tip = "Ringing the bell means \"this can't be done\". Spotting that is a right answer and earns an extra coin.",
    sound = "Sound", on = "on", off = "off",
    reset = "Hold to erase all progress", resetDone = "Progress erased",
  },
}
