local P = require("core.progress")
local N = require("core.numbers")
local S = require("core.serialize")

local function tray(recs, n, ...)
  local all = {}
  for _, r in ipairs({ ... }) do
    for _, e in ipairs(P.recordTray(recs, n, r)) do all[#all + 1] = e end
  end
  return all
end

return {
  { "case 1: tray 2 on 7", function(t)
    local r = P.new(20)
    local ev = tray(r, 7, 2)
    t.eq(r[7].status, "revealed")
    t.eq(ev[#ev], { type = "revealed", n = 7, family = "stick" })
  end },
  { "case 2: 11", function(t)
    local r = P.new(20)
    tray(r, 11, 2) t.eq(r[11].status, "seen")
    tray(r, 11, 3) t.eq(r[11].status, "revealed")
    t.eq(N.family(11), "stick")
  end },
  { "cases 3 and 4: 14 waits for its sticks", function(t)
    local r = P.new(20)
    tray(r, 14, 2, 3) t.eq(r[14].status, "boxed")
    t.eq(P.nextToTest(r, 14), nil)
    P.recordPull(r, 14) t.eq(r[14].status, "boxed")
    t.eq(P.nextToTest(r, 14), 7)
    tray(r, 2, 2) t.eq(r[14].status, "boxed")
    local ev = tray(r, 7, 2)
    t.eq(r[14].status, "revealed")
    t.eq(ev[#ev], { type = "revealed", n = 14, family = "stick_slab" })
  end },
  { "case 5: smart trays on 97", function(t)
    local r = P.new(100)
    for _, d in ipairs({ 2, 3, 5 }) do
      P.recordTray(r, 97, d, true)
      t.eq(r[97].status, "seen")
    end
    P.recordTray(r, 97, 7, true)
    t.eq(r[97].status, "revealed")
    for _, d in ipairs({ 4, 6, 8, 9 }) do t.eq(r[97].trays[d], "crossed") end
    for _, d in ipairs({ 2, 3, 5, 7 }) do P.recordTray(r, 91, d, true) end
    t.eq(r[91].trays[7], "fit")
    t.eq(r[91].status, "boxed")
  end },
  { "case 6: 12 is a deep slab", function(t)
    local r = P.new(20)
    tray(r, 2, 2) tray(r, 3, 2)
    tray(r, 12, 2, 3)
    local ev = P.recordPull(r, 12)
    t.eq(ev, { { type = "revealed", n = 12, family = "deep_slab" } })
  end },
  { "case 7: little needs only trays 2 to 5", function(t)
    local r = P.new(20)
    for n = 2, 20 do
      for d = 2, 5 do P.recordTray(r, n, d) end
      P.recordPull(r, n)
    end
    for n = 2, 20 do t.eq(r[n].status, "revealed", "status of " .. n) end
  end },
  { "all of 2 to 100 with trays 2 to 10, smart or not", function(t)
    for _, smart in ipairs({ false, true }) do
      local r = P.new(100)
      for n = 2, 100 do
        for d = 2, 10 do P.recordTray(r, n, d, smart) end
        P.recordPull(r, n)
        t.eq(#r[n].boxesFound, #N.boxes(n), "boxes found for " .. n)
      end
      for n = 2, 100 do t.eq(r[n].status, "revealed", "status of " .. n) end
      t.eq(#P.pantry(r), 25)
    end
  end },
  { "a pull does not count before the trays are done", function(t)
    local r = P.new(20)
    P.see(r, 14)
    P.recordPull(r, 14)
    t.eq(r[14].pulled, false)
    tray(r, 7, 2) P.recordPull(r, 7)
    t.eq(r[7].pulled, false)
  end },
  { "one is revealed on sight; too big is not a try", function(t)
    local r = P.new(20)
    t.eq(P.see(r, 1)[2], { type = "revealed", n = 1, family = "single" })
    P.recordTray(r, 3, 4)
    t.eq(r[3].trays, {})
    t.eq(r[3].status, "seen")
  end },
  { "a box and its quarter turn are found once", function(t)
    local r = P.new(20)
    tray(r, 12, 4, 3)
    t.eq(r[12].boxesFound, { { rows = 3, cols = 4 } })
  end },
  { "records survive serializing", function(t)
    local r = P.new(20)
    tray(r, 12, 3, 2) tray(r, 7, 2)
    t.eq(S.fromString(S.toString(r)), r)
    t.eq(S.fromString(S.toString({ a = "q\"\n", b = false, c = 0.5 })), { a = "q\"\n", b = false, c = 0.5 })
    t.eq((S.fromString("return {")), nil)
    t.eq((S.fromString("return os.exit(3)")), nil)
  end },
}
