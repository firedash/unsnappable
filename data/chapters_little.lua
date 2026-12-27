-- Little Chocolatier. hand = gestures the pulsing hand shows once, in order.
return {
  {
    id = "little_1", name = "Opening day", noSquares = true,
    unlocks = { "trays" }, supply = "ready",
    hand = { { "tray", 2 }, { "serve" } },
    script = {
      { customer = "regular", kind = "rows", n = 6, r = 2 },
      { customer = "regular", kind = "line", n = 3 },
      { customer = "regular", kind = "rows", n = 6, r = 3 },
    },
    pool = {
      { customer = "regular", kind = "rows", range = { 2, 10 }, weight = 3 },
      { customer = "regular", kind = "line", range = { 2, 10 } },
    },
    done = { orders = 6 },
  },
  {
    id = "little_2", name = "Any box will do", noSquares = true,
    unlocks = { "bell" }, supply = "ready",
    hand = {},
    handOrder = 2, handLater = { { "tray", 2 }, { "tray", 3 }, { "tray", 5 }, { "tray", 7 }, { "bell" } },
    script = {
      { customer = "regular", kind = "any_box", n = 6 },
      { customer = "prankster", kind = "any_box", n = 7 },
    },
    pool = {
      { customer = "regular", kind = "any_box", range = { 4, 12 }, cannotRate = 0.33 },
    },
    done = { orders = 8, sticksRevealed = 2 },
  },
  {
    id = "little_3", name = "The Stick Collector", noSquares = true,
    unlocks = {}, supply = "ready",
    hand = {},
    script = {
      { customer = "collector", kind = "find_stick", n = 5, candidates = { 6, 5, 8 } },
    },
    pool = {
      { customer = "collector", kind = "find_stick", range = { 2, 20 }, cannotRate = 0.2, weight = 2 },
      { customer = "regular", kind = "any_box", range = { 4, 20 }, cannotRate = 0.25 },
    },
    done = { orders = 8 },
  },
  {
    id = "little_4", name = "The Duchess",
    unlocks = {}, supply = "ready",
    showSquares = { 4, 9, 16 },    -- drawn as square bars on the card that opens the chapter
    hand = { { "serve" } },
    handOrder = 3, handLater = { { "tray", 2 }, { "tray", 2 }, { "serve" } },
    script = {
      -- The first one arrives as a square bar, so that is seen before one is asked for.
      { customer = "duchess", kind = "square", n = 4, given = { rows = 2, cols = 2 } },
      { customer = "duchess", kind = "square", n = 9 },
      { customer = "duchess", kind = "square", n = 16 },
      { customer = "duchess", kind = "square", n = 12 },
    },
    pool = {
      { customer = "duchess", kind = "square", range = { 4, 20 }, cannotRate = 0.5, weight = 2 },
      { customer = "regular", kind = "rows", range = { 4, 20 }, cannotRate = 0.2 },
    },
    done = { orders = 8 },
  },
  {
    id = "little_5", name = "The Twins",
    unlocks = { "knife" }, supply = "ready",
    hand = { { "tray", 2 }, { "tool", "knife" }, { "swipe" }, { "serve" } },
    script = {
      { customer = "twins", kind = "share", n = 8, k = 2 },
      { customer = "twins", kind = "share", n = 9, k = 2 },
    },
    pool = {
      { customer = "twins", kind = "rows", r = 2, range = { 4, 20 }, cannotRate = 0.35 },
      { customer = "twins", kind = "share", k = 2, range = { 4, 20 }, cannotRate = 0.35 },
    },
    done = { orders = 8 },
  },
  {
    id = "little_6", name = "Roll it out",
    unlocks = { "pin" }, supply = "ready",
    hand = { { "tool", "pin" }, { "swipe" } },
    script = {
      -- Arrives as a box; only the Rolling Pin makes a line of it.
      { customer = "regular", kind = "line", n = 8, given = { rows = 2, cols = 4 } },
      { customer = "dresser", kind = "different_box", n = 12, given = { rows = 3, cols = 4 } },
    },
    pool = {
      { customer = "dresser", kind = "different_box", numbers = { 8, 12, 16, 18, 20 }, cannotRate = 0.2, weight = 3 },
      { customer = "regular", kind = "line", boxed = true, numbers = { 8, 12, 16, 18, 20 } },
    },
    done = { orders = 6 },
  },
  {
    id = "little_7", name = "What's inside",
    unlocks = { "pullapart" }, supply = "ready",
    hand = { { "tray", 2 }, { "pullapart" }, { "lever" } },
    script = {
      { customer = "dresser", kind = "wrapped", n = 4 },
      { customer = "dresser", kind = "wrapped", n = 6 },
      { customer = "dresser", kind = "wrapped", n = 8 },
    },
    pool = {
      { customer = "dresser", kind = "wrapped", range = { 2, 20 }, weight = 6 },
      { customer = "regular", kind = "any_box", range = { 4, 20 }, cannotRate = 0.25 },
      { customer = "regular", kind = "rows", range = { 4, 20 }, cannotRate = 0.2 },
      { customer = "collector", kind = "find_stick", range = { 2, 20 }, cannotRate = 0.2 },
      { customer = "duchess", kind = "square", range = { 4, 20 }, cannotRate = 0.5, weight = 0.5 },
      { customer = "twins", kind = "share", k = 2, range = { 4, 20 }, cannotRate = 0.3, weight = 0.5 },
      { customer = "dresser", kind = "different_box", numbers = { 8, 12, 16, 18, 20 }, cannotRate = 0.2, weight = 0.5 },
      { customer = "dresser", kind = "all_boxes", range = { 4, 20 }, weight = 0.5 },
    },
    done = { allRevealed = { 2, 20 } },
  },
  endless = {
    id = "little_endless", name = "The shop goes on", unlocks = {}, supply = "ready", hand = {},
    script = {},
    pool = {
      { customer = "regular", kind = "line", boxed = true, numbers = { 8, 12, 16, 18, 20 } },
      { customer = "regular", kind = "rows", range = { 4, 20 }, cannotRate = 0.25 },
      { customer = "regular", kind = "any_box", range = { 4, 20 }, cannotRate = 0.25 },
      { customer = "duchess", kind = "square", range = { 4, 20 }, cannotRate = 0.5 },
      { customer = "twins", kind = "share", k = 2, range = { 4, 20 }, cannotRate = 0.3 },
      { customer = "planner", kind = "share", range = { 6, 20 }, cannotRate = 0.25 },
      { customer = "dresser", kind = "different_box", range = { 6, 20 }, cannotRate = 0.25 },
      { customer = "collector", kind = "find_stick", range = { 2, 20 }, cannotRate = 0.2 },
      { customer = "dresser", kind = "all_boxes", range = { 4, 20 } },
      { customer = "dresser", kind = "wrapped", range = { 2, 20 } },
    },
  },
}
