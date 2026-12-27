-- Every tunable number.
return {
  debug = false,                 -- F1 record overlay, F2 spawn a typed count
  canvas = { w = 1280, h = 720 },

  piece = { max = 40, fitW = 800, fitH = 440, groove = 2 },
  trays = { 2, 3, 5, 7 },        -- the tray rack, in both editions
  touch = 96,                    -- smallest touch target, virtual pixels

  time = {
    flow = 0.7,                  -- pieces pouring into a new shape
    leftover = 1.2,              -- loose pieces wobble
    standsUp = 0.6,
    wiggle = 0.4,
    slide = 0.3,
    wrap = 0.5,
    fold = 0.9,                  -- the Stick Collector shows a box
    ghost = 2.0,                 -- hint after the bell on a doable order
    cheer = 1.5,
    chapter = 2.6,
    hand = 2.2,
    leave = 0.4,
    hold = 3.0,                  -- grown-ups button and reset button
    cardFlip = 0.5,
    chip = 0.35,                 -- between tray marks in the remark
    gold = 0.8,                  -- from the last mark to the gold band
    remark = 2.8,                -- how long the remark stays after that
  },

  orders = {
    preferUnrevealed = 0.8,      -- how often a new number is chosen when there is one
    prankster = 0.5,             -- how often the Prankster brings a regular's impossible order
    courierGap = 3,              -- orders before the Courier may return
  },
  missesBeforeHint = 2,
  swipe = 40,                    -- pixels before a tool swipe counts
  tap = 14,                      -- pixels a tap may wander
  oven = { min = 2, max = 10 },
  pantryLimit = 30,              -- chocolates on the bench before the pantry refuses

  region = {
    counter = { 0, 0, 1280, 200 },
    trays   = { 0, 200, 200, 520 },
    bench   = { 200, 200, 840, 520 },
    wall    = { 1040, 200, 240, 520 },
    home     = { 4, 4, 96, 96 },
    customer = { 108, 20, 170, 180 },
    bubble   = { 290, 4, 380, 172 },
    spot     = { 684, 60, 200, 128 },
    bell     = { 896, 84, 108, 108 },
    jar      = { 1022, 84, 100, 108 },
    window   = { 1140, 6, 134, 120 },
    drawer   = { 206, 520, 828, 194 },
    pantry   = { 206, 262, 828, 452 },
  },
  -- Tool wall, two columns by five rows of 120 by 104.
  slots = {
    oven = { 1, 1 }, platter = { 2, 1 }, minus = { 1, 2 }, plus = { 2, 2 },
    pullapart = { 1, 3 }, lever = { 2, 3 }, knife = { 1, 4 }, pin = { 2, 4 },
    pantry = { 1, 5 }, pot = { 2, 5 },
  },

  decorations = {
    { id = "bunting", price = 5 }, { id = "plant", price = 8 }, { id = "lamps", price = 12 },
    { id = "teapot", price = 16 }, { id = "hearts", price = 20 }, { id = "cat", price = 30 },
  },
  volume = 0.5,
}
