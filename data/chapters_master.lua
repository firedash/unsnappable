-- Master Chocolatier.
local BAKEABLE = { 4, 6, 8, 9, 10, 12, 14, 15, 16, 18, 20, 21, 24, 27, 28, 30, 32, 36, 40 }

return {
  {
    id = "master_1", name = "Back in the shop", noSquares = 3, -- until the Duchess has been
    unlocks = { "trays", "bell", "knife", "pin", "pullapart" }, supply = "ready",
    hand = { { "tray", 3 }, { "serve" } },
    handOrder = 2, handLater = { { "tray", 2 }, { "tray", 3 }, { "tray", 5 }, { "tray", 7 }, { "bell" } },
    script = {
      { customer = "regular", kind = "rows", n = 12, r = 3 },
      { customer = "prankster", kind = "any_box", n = 13 },
      { customer = "dresser", kind = "wrapped", n = 6 },
      { customer = "duchess", kind = "square", n = 9, given = { rows = 3, cols = 3 } }, -- shows a square bar
      { customer = "duchess", kind = "square", n = 16 },
    },
    pool = {
      { customer = "regular", kind = "any_box", range = { 4, 30 }, cannotRate = 0.25 },
      { customer = "regular", kind = "rows", range = { 4, 30 }, cannotRate = 0.25 },
      { customer = "duchess", kind = "square", range = { 4, 30 }, cannotRate = 0.4 },
      { customer = "dresser", kind = "different_box", range = { 8, 30 }, cannotRate = 0.25 },
      { customer = "dresser", kind = "wrapped", range = { 2, 30 } },
    },
    done = { orders = 10 },
  },
  {
    id = "master_2", name = "The Magic Oven",
    unlocks = { "pantry", "oven" }, supply = "pantry",
    hand = { { "pantry", 3 }, { "oven", 2 }, { "serve" } },
    script = {
      { customer = "regular", kind = "rows", n = 6, r = 2 },
    },
    pool = {
      { customer = "regular", kind = "rows", numbers = BAKEABLE },
      { customer = "regular", kind = "any_box", numbers = BAKEABLE },
    },
    done = { orders = 8 },
  },
  {
    id = "master_3", name = "The Sizzling Platter",
    unlocks = { "platter" }, supply = "pantry",
    hand = { { "pantry", 2 }, { "platter" }, { "pantry", 3 }, { "platter" } },
    script = {
      { customer = "dresser", kind = "wrapped", n = 5 },
      { customer = "dresser", kind = "wrapped", n = 7 },
    },
    pool = {
      { customer = "dresser", kind = "wrapped", numbers = { 5, 7, 11, 13, 17, 19, 23, 29, 31 }, weight = 3 },
      { customer = "regular", kind = "line", numbers = { 5, 7, 11, 13, 17, 19, 23, 29, 31 } },
      { customer = "collector", kind = "find_stick", range = { 5, 31 }, cannotRate = 0.2 },
    },
    done = { pantrySticks = 8 },
  },
  {
    id = "master_4", name = "The Window Dresser",
    unlocks = {}, supply = "pantry",
    hand = {},
    script = {
      { customer = "dresser", kind = "all_boxes", n = 12 },
    },
    pool = {
      { customer = "dresser", kind = "all_boxes", range = { 12, 60 } },
      { customer = "dresser", kind = "different_box", range = { 12, 60 }, cannotRate = 0.25 },
    },
    done = { orders = 8 },
  },
  {
    id = "master_5", name = "The Party Planner",
    unlocks = {}, supply = "pantry",
    hand = {},
    script = {
      { customer = "planner", kind = "share", n = 12, k = 3 },
    },
    pool = {
      { customer = "planner", kind = "share", range = { 12, 72 }, cannotRate = 0.25 },
    },
    done = { orders = 8 },
  },
  {
    id = "master_6", name = "The Courier",
    unlocks = {}, supply = "pantry",
    hand = {},
    script = {},
    pool = {
      { customer = "courier", kind = "courier" }, -- visit pairs; see orders.generate
    },
    done = { pairs = 5 },
  },
  {
    id = "master_7", name = "Big sticks",
    unlocks = {}, supply = "pantry",
    hand = {},
    script = {
      { customer = "collector", kind = "find_stick", n = 53, candidates = { 51, 53, 55 } },
    },
    pool = {
      { customer = "collector", kind = "find_stick", range = { 50, 100 }, cannotRate = 0.2, weight = 2 },
      { customer = "dresser", kind = "wrapped", range = { 50, 100 } },
      { customer = "regular", kind = "any_box", range = { 50, 100 }, cannotRate = 0.3 },
    },
    done = { sticksAbove50 = 6 },
  },
  endless = {
    id = "master_endless", name = "The shop goes on", unlocks = {}, supply = "pantry", hand = {},
    script = {},
    pool = {
      { customer = "regular", kind = "line", range = { 5, 60 }, weight = 0.5 },
      { customer = "regular", kind = "rows", range = { 4, 100 }, cannotRate = 0.25 },
      { customer = "regular", kind = "any_box", range = { 4, 100 }, cannotRate = 0.25 },
      { customer = "duchess", kind = "square", range = { 4, 100 }, cannotRate = 0.5 },
      { customer = "twins", kind = "share", k = 2, range = { 4, 100 }, cannotRate = 0.3, weight = 0.5 },
      { customer = "planner", kind = "share", range = { 12, 100 }, cannotRate = 0.25 },
      { customer = "dresser", kind = "different_box", range = { 12, 100 }, cannotRate = 0.25 },
      { customer = "collector", kind = "find_stick", range = { 5, 100 }, cannotRate = 0.2 },
      { customer = "dresser", kind = "all_boxes", range = { 12, 100 } },
      { customer = "dresser", kind = "wrapped", range = { 5, 100 }, weight = 1.5 },
      { customer = "courier", kind = "courier" },
    },
  },
}
