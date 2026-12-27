local N = require("core.numbers")

local FAMILIES = {
  single = { 1 },
  stick = { 2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53, 59, 61, 67, 71, 73, 79, 83, 89, 97 },
  stick_slab = { 4, 6, 9, 10, 14, 15, 21, 22, 25, 26, 33, 34, 35, 38, 39, 46, 49, 51, 55, 57, 58, 62, 65,
    69, 74, 77, 82, 85, 86, 87, 91, 93, 94, 95 },
  deep_slab = { 8, 12, 16, 18, 20, 24, 27, 28, 30, 32, 36, 40, 42, 44, 45, 48, 50, 52, 54, 56, 60, 63, 64,
    66, 68, 70, 72, 75, 76, 78, 80, 81, 84, 88, 90, 92, 96, 98, 99, 100 },
}
local COUNTS = { single = 1, stick = 25, stick_slab = 34, deep_slab = 40 }

local BOXES = {
  [7] = {}, [8] = { { 2, 4 } }, [9] = { { 3, 3 } }, [12] = { { 2, 6 }, { 3, 4 } },
  [15] = { { 3, 5 } }, [16] = { { 2, 8 }, { 4, 4 } }, [27] = { { 3, 9 } },
  [36] = { { 2, 18 }, { 3, 12 }, { 4, 9 }, { 6, 6 } },
  [60] = { { 2, 30 }, { 3, 20 }, { 4, 15 }, { 5, 12 }, { 6, 10 } },
  [91] = { { 7, 13 } }, [97] = {}, [100] = { { 2, 50 }, { 4, 25 }, { 5, 20 }, { 10, 10 } },
}

local MOULDS = {
  { 3, 4, "too_big" }, { 7, 7, "stands_up" }, { 2, 2, "stands_up" },
  { 7, 2, "leftover", 2, 3, 1 }, { 12, 5, "leftover", 5, 2, 2 },
  { 12, 3, "fit", 3, 4, 0 }, { 12, 4, "fit", 4, 3, 0 }, { 91, 7, "fit", 7, 13, 0 },
}

local REQUIRED = {
  [2] = { 2 }, [3] = { 2, 3 }, [5] = { 2, 3, 5 }, [7] = { 2, 3, 5, 7 }, [11] = { 2, 3, 5, 7 }, [97] = { 2, 3, 5, 7 },
  [4] = { 2 }, [8] = { 2 }, [9] = { 2, 3 }, [16] = { 2, 3 }, [25] = { 2, 3, 5 }, [49] = { 2, 3, 5, 7 }, [100] = { 2, 3, 5, 7 },
}
-- n, rows before, tray, rows after (nil: does not fit)
local POURS = {
  { 16, 1, 2, 2 }, { 16, 2, 2, 4 }, { 12, 2, 2, 4 }, { 12, 4, 3, 3 }, { 12, 3, 3, 3 }, { 9, 3, 3, 3 },
  { 8, 2, 2, 2 }, { 7, 1, 2, nil }, { 7, 1, 7, nil }, { 3, 1, 5, nil }, { 27, 3, 3, 3 }, { 24, 4, 2, 8 },
}

-- n, pulls, stick, count: both pull tables in the doc
local PULLS = {
  { 7, {}, 7, 1 }, { 15, { 3 }, 5, 3 }, { 91, { 7 }, 13, 7 }, { 8, { 2, 2 }, 2, 4 },
  { 12, { 2, 2 }, 3, 4 }, { 30, { 2, 3 }, 5, 6 }, { 16, { 2, 2, 2 }, 2, 8 },
  { 1, {}, 1, 1 }, { 4, { 2 }, 2, 2 }, { 27, { 3, 3 }, 3, 9 }, { 36, { 2, 2, 3 }, 3, 12 },
  { 60, { 2, 2, 3 }, 5, 12 }, { 100, { 2, 2, 5 }, 5, 20 },
}

local ROLLS = {
  { 36, 6, { 4, 3, 2, 1 } }, { 100, 10, { 5, 4, 2, 1 } }, { 12, 4, { 3, 2, 1 } },
}

return {
  { "families from 1 to 100", function(t)
    local total = 0
    for family, list in pairs(FAMILIES) do
      t.eq(#list, COUNTS[family], family .. " count")
      total = total + #list
      for _, n in ipairs(list) do t.eq(N.family(n), family, "family(" .. n .. ")") end
    end
    t.eq(total, 100)
  end },
  { "boxes table", function(t)
    for n, want in pairs(BOXES) do
      local got = {}
      for i, b in ipairs(N.boxes(n)) do got[i] = { b.rows, b.cols } end
      t.eq(got, want, "boxes(" .. n .. ")")
    end
  end },
  { "mould table", function(t)
    for _, m in ipairs(MOULDS) do
      t.eq(N.mould(m[1], m[2]), { kind = m[3], rows = m[4], cols = m[5], leftover = m[6] },
        "mould(" .. m[1] .. "," .. m[2] .. ")")
    end
  end },
  { "requiredTrays table", function(t)
    t.eq(N.TRAYS, { 2, 3, 5, 7 })
    for n, want in pairs(REQUIRED) do
      t.eq(N.requiredTrays(n), want, "requiredTrays(" .. n .. ")")
    end
  end },
  { "pull tables", function(t)
    for _, p in ipairs(PULLS) do
      t.eq(N.pullChain(p[1]), { pulls = p[2], stick = p[3], count = p[4] }, "pullChain(" .. p[1] .. ")")
    end
  end },
  { "pouring, and pouring again", function(t)
    for _, p in ipairs(POURS) do t.eq(N.pour(p[1], p[2], p[3]), p[4], ("pour(%d, %d, %d)"):format(p[1], p[2], p[3])) end
  end },
  { "trays alone make every box up to 30", function(t)
    for n = 4, 30 do
      local seen, queue = { [1] = true }, { 1 }
      while #queue > 0 do
        local rows = table.remove(queue)
        for _, r in ipairs(N.TRAYS) do
          local to = N.pour(n, rows, r)
          if to and not seen[to] then seen[to] = true queue[#queue + 1] = to end
        end
      end
      for _, b in ipairs(N.boxes(n)) do t.ok(seen[b.rows] or seen[b.cols], n .. " as " .. b.rows .. " rows") end
    end
  end },
  { "rolling pin table", function(t)
    for _, r in ipairs(ROLLS) do
      local rows, got = r[2], {}
      while true do
        rows = N.nextFlatter(r[1], rows)
        if not rows then break end
        got[#got + 1] = rows
      end
      t.eq(got, r[3], "rolls from " .. r[1])
    end
  end },
  { "omega, primeFactors, pullFactor", function(t)
    t.eq(N.omega(12), 3)
    t.eq(N.primeFactors(1), {})
    t.eq(N.primeFactors(60), { 2, 2, 3, 5 })
    t.eq(N.pullFactor(1), nil)
    t.eq(N.pullFactor(13), nil)
    t.eq(N.pullFactor(91), 7)
    t.ok(not N.isPrime(1))
  end },
  { "properties for 2 to 100", function(t)
    for n = 2, 100 do
      t.eq(#N.boxes(n) == 0, N.family(n) == "stick", "property 1 at " .. n)
      local c = N.pullChain(n)
      t.eq(#c.pulls, N.omega(n) - 1, "property 2 at " .. n)
      t.eq(c.stick * c.count, n, "property 2 at " .. n)
      local fits = false
      for _, r in ipairs(N.requiredTrays(n)) do fits = fits or N.mould(n, r).kind == "fit" end
      t.eq(fits, #N.boxes(n) > 0, "the rack finds a box exactly when there is one, at " .. n)
      for d = 2, 10 do
        if N.mould(n, d).kind == "leftover" then
          for r = d, 100, d do t.ok(N.mould(n, r).kind ~= "fit", "property 4 at " .. n) end
        end
      end
    end
    for a = 2, 50 do
      for k = 2, 10 do
        if a * k <= 100 then t.ok(N.family(a * k) ~= "stick", "property 5") end
      end
    end
  end },
}
