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
  { "a stick is gold only after the whole rack", function(t)
    local r = P.new(100)
    for _, n in ipairs({ 7, 11, 97 }) do
      tray(r, n, 2) t.eq(r[n].status, "seen")
      tray(r, n, 5) t.eq(r[n].status, "seen")
      tray(r, n, 3) t.eq(r[n].status, "seen")
      local ev = tray(r, n, 7)
      t.eq(ev[#ev], { type = "revealed", n = n, family = "stick" })
    end
    tray(r, 5, 2, 3, 7) t.eq(r[5].status, "seen")
    t.eq(r[5].trays[7], nil, "a tray longer than the chocolate is not a try")
    tray(r, 5, 5) t.eq(r[5].status, "revealed")
  end },
  { "cases 3 and 4: 14 waits for its sticks", function(t)
    local r = P.new(20)
    tray(r, 14, 2, 3) t.eq(r[14].status, "boxed")
    t.eq(P.nextToTest(r, 14), nil)
    P.recordPull(r, 14) t.eq(r[14].status, "boxed")
    t.eq(P.nextToTest(r, 14), 7)
    tray(r, 2, 2) t.eq(r[14].status, "boxed")
    local ev = tray(r, 7, 2, 3, 5, 7)
    t.eq(r[14].status, "revealed")
    t.eq(ev[#ev], { type = "revealed", n = 14, family = "stick_slab" })
  end },
  { "pouring again finds the square of 16", function(t)
    local r = P.new(20)
    P.recordTray(r, 16, 2, 1)
    P.recordTray(r, 16, 2, 2)
    t.eq(r[16].boxesFound, { { rows = 2, cols = 8 }, { rows = 4, cols = 4 } })
  end },
  { "case 6: 12 is a deep slab", function(t)
    local r = P.new(20)
    tray(r, 2, 2) tray(r, 3, 2, 3)
    tray(r, 12, 2, 3)
    local ev = P.recordPull(r, 12)
    t.eq(ev, { { type = "revealed", n = 12, family = "deep_slab" } })
  end },
  { "case 7: the rack reveals every number in little", function(t)
    local r = P.new(20)
    for n = 2, 20 do
      for _, d in ipairs(N.TRAYS) do P.recordTray(r, n, d) end
      P.recordPull(r, n)
    end
    for n = 2, 20 do t.eq(r[n].status, "revealed", "status of " .. n) end
  end },
  { "the rack reveals every number from 2 to 100", function(t)
    local r = P.new(100)
    for n = 2, 100 do
      for _, d in ipairs(N.TRAYS) do P.recordTray(r, n, d) end
      P.recordPull(r, n)
    end
    for n = 2, 100 do t.eq(r[n].status, "revealed", "status of " .. n) end
    t.eq(#P.pantry(r), 25)
  end },
  { "a pull does not count before the trays are done", function(t)
    local r = P.new(20)
    P.see(r, 14)
    P.recordPull(r, 14)
    t.eq(r[14].pulled, false)
    tray(r, 7, 2, 3, 5, 7) P.recordPull(r, 7)
    t.eq(r[7].pulled, false)
  end },
  { "one is revealed on sight; too big is not a try", function(t)
    local r = P.new(20)
    t.eq(P.see(r, 1)[2], { type = "revealed", n = 1, family = "single" })
    P.recordTray(r, 3, 5)
    t.eq(r[3].trays, {})
    t.eq(r[3].status, "seen")
  end },
  { "a box and its quarter turn are found once", function(t)
    local r = P.new(20)
    tray(r, 12, 3)
    P.recordTray(r, 12, 2, 2)
    t.eq(r[12].boxesFound, { { rows = 3, cols = 4 } })
  end },
  { "records survive serializing", function(t)
    local r = P.new(20)
    tray(r, 12, 3, 2) tray(r, 7, 2, 3, 5, 7)
    t.eq(S.fromString(S.toString(r)), r)
    t.eq(S.fromString(S.toString({ a = "q\"\n", b = false, c = 0.5 })), { a = "q\"\n", b = false, c = 0.5 })
    t.eq((S.fromString("return {")), nil)
    t.eq((S.fromString("return os.exit(3)")), nil)
  end },
}
