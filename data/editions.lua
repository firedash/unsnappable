-- The two editions differ only in this data.
return {
  little = {
    id = "little", top = 20, maxShare = 5,
    grid = { cols = 5, rows = 4 },
    labels = false,        -- numerals and icons only
    startSticks = {},
    chapters = require("data.chapters_little"),
  },
  master = {
    id = "master", top = 100, maxShare = 10,
    grid = { cols = 10, rows = 10 },
    labels = true,         -- short labels allowed
    startSticks = { 2, 3 },
    chapters = require("data.chapters_master"),
  },
}
