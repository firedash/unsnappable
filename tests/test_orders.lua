local O = require("core.orders")
local N = require("core.numbers")
local P = require("core.progress")
local C = require("core.chapters")
local editions = require("data.editions")

local function box(n, r) return { n = n, rows = r, cols = n / r } end
local function check(o, served, rang, recs) return O.check(o, served, rang, recs) end

-- A small fixed-seed generator, so tests do not depend on math.random.
local function rngFrom(seed)
  return function()
    seed = (seed * 16807) % 2147483647
    return (seed - 1) / 2147483646
  end
end

-- order, canBeDone, a correct answer (nil: the bell)
local TABLE = {
  { { kind = "rows", n = 12, r = 3 }, true, { box(12, 3) } },
  { { kind = "rows", n = 12, r = 3 }, true, { box(12, 4) } },
  { { kind = "rows", n = 10, r = 3 }, false },
  { { kind = "rows", n = 7, r = 7 }, false },
  { { kind = "any_box", n = 13 }, false },
  { { kind = "any_box", n = 91 }, true, { box(91, 7) } },
  { { kind = "square", n = 16 }, true, { box(16, 4) } },
  { { kind = "square", n = 12 }, false },
  { { kind = "share", n = 20, k = 4 }, true, { box(5, 1), box(5, 1), box(5, 1), box(5, 1) } },
  { { kind = "share", n = 20, k = 3 }, false },
  { { kind = "different_box", n = 12, given = { rows = 3, cols = 4 } }, true, { box(12, 2) } },
  { { kind = "different_box", n = 8, given = { rows = 2, cols = 4 } }, false },
  { { kind = "find_stick", candidates = { 7, 8, 9 } }, true, { box(7, 1) } },
  { { kind = "find_stick", candidates = { 8, 9, 10 } }, false },
  { { kind = "line", n = 9 }, true, { box(9, 1) } },
}

return {
  { "orders table", function(t)
    for i, row in ipairs(TABLE) do
      local o, can, answer = row[1], row[2], row[3]
      t.eq(O.canBeDone(o), can, "canBeDone row " .. i)
      if answer then
        t.eq(check(o, answer, false), { ok = true }, "answer row " .. i)
        t.eq(check(o, {}, true), { ok = false, reason = "can_be_done" }, "bell row " .. i)
        t.eq(check(o, O.answer(o), false), { ok = true }, "hint row " .. i)
      else
        t.eq(check(o, {}, true), { ok = true }, "bell row " .. i)
        t.eq(O.answer(o), nil, "hint row " .. i)
      end
    end
  end },
  { "all_boxes", function(t)
    local o = { kind = "all_boxes", n = 36 }
    t.ok(O.canBeDone(o))
    local all = { box(36, 2), box(36, 3), box(36, 4), box(36, 6) }
    t.eq(check(o, all, true), { ok = true })
    t.eq(check(o, all, false), { ok = false, reason = "incomplete" })
    t.eq(check(o, { all[1], all[2] }, true), { ok = false, reason = "incomplete" })
    t.eq(check(o, { box(36, 4), box(36, 9) }, false), { ok = false, reason = "same_box" })
    t.eq(check(o, { box(36, 1) }, false), { ok = false, reason = "wrong_shape" })
    t.eq(O.answer(o, { all[1] }), { box(36, 3) })
    t.eq(O.answer(o, all), nil)
    local s = { kind = "all_boxes", n = 13 }
    t.ok(O.canBeDone(s))
    t.eq(check(s, {}, true), { ok = true })
  end },
  { "wrapped needs a revealed record", function(t)
    local recs = P.new(20)
    local o = { kind = "wrapped", n = 13 }
    t.ok(O.canBeDone(o))
    t.eq(check(o, { box(13, 1) }, false, recs), { ok = false, reason = "not_wrapped" })
    for _, r in ipairs(N.TRAYS) do P.recordTray(recs, 13, r) end
    t.eq(check(o, { box(13, 1) }, false, recs), { ok = true })
  end },
  { "failure reasons", function(t)
    t.eq(check({ kind = "line", n = 9 }, { box(8, 1) }).reason, "wrong_count")
    t.eq(check({ kind = "line", n = 9 }, { box(9, 3) }).reason, "wrong_shape")
    t.eq(check({ kind = "square", n = 16 }, { box(16, 2) }).reason, "wrong_shape")
    t.eq(check({ kind = "different_box", n = 12, given = { rows = 3, cols = 4 } }, { box(12, 4) }).reason, "same_box")
    t.eq(check({ kind = "find_stick", candidates = { 7, 8 } }, { box(8, 1) }).reason, "not_a_stick")
    t.eq(check({ kind = "find_stick", candidates = { 7, 8 } }, { box(5, 1) }).reason, "wrong_count")
    t.eq(check({ kind = "share", n = 20, k = 4 }, { box(5, 1) }).reason, "incomplete")
    t.eq(check({ kind = "share", n = 12, k = 2 }, { box(4, 1), box(8, 1) }).reason, "wrong_shape")
    t.eq(check({ kind = "share", n = 12, k = 2 }, { box(4, 1), box(4, 1) }).reason, "wrong_count")
  end },
  { "coins", function(t)
    t.eq(O.coins({ kind = "any_box", n = 6 }, false, 1), 1)
    t.eq(O.coins({ kind = "any_box", n = 7 }, true, 1), 2)
    t.eq(O.coins({ kind = "find_stick", candidates = { 7, 8, 9 } }, false, 2), 2)
    t.eq(O.coins({ kind = "all_boxes", n = 13 }, true, 1), 1)
  end },
  { "generated orders obey their chapter", function(t)
    local rack = {}
    for _, r in ipairs(N.TRAYS) do rack[r] = true end
    for _, ed in pairs(editions) do
      for index = 1, #ed.chapters + 1 do
        local rng = rngFrom(100 + index)
        local recs = C.freshRecords(ed)
        for _, p in ipairs({ 2, 3, 5, 7, 11, 13, 17, 19 }) do
          for _, r in ipairs(N.requiredTrays(p)) do P.recordTray(recs, p, r) end
        end
        local run = C.start(ed, index)
        local pool = {}
        for _, e in ipairs(run.pool) do pool[e.customer .. e.kind] = e end
        local last
        for _ = 1, 400 do
          local scripted = run.script[run.served + 1]
          local o = O.generate(run, recs, rng)
          t.ok(o.n ~= last or scripted, run.id .. " repeats " .. tostring(o.n))
          last = o.n
          t.ok(o.n >= 2 and o.n <= ed.top, run.id .. " number in range")
          if o.r then t.ok(rack[o.r], run.id .. " rows need a real tray") end
          local hidden = run.noSquares == true or (run.noSquares and run.served < run.noSquares)
          if hidden then
            for _, x in ipairs(o.candidates or { o.n }) do t.ok(not N.isSquare(x), run.id .. " shows no square yet") end
          end
          if o.kind == "share" then t.ok(o.n >= 2 * o.k, "share is at least 2 x k") end
          if o.customer == "prankster" then t.ok(not O.canBeDone(o), "prankster orders cannot be done") end
          if o.kind == "find_stick" then
            local sticks = 0
            for _, c in ipairs(o.candidates) do if N.isPrime(c) then sticks = sticks + 1 end end
            t.eq(sticks, O.canBeDone(o) and 1 or 0, "sticks among candidates")
          end
          if not scripted and o.customer ~= "courier" and o.customer ~= "prankster" then
            local e = pool[o.customer .. o.kind]
            t.ok(e, run.id .. " kind belongs to the pool")
            if e.range then t.ok(o.n >= e.range[1] and o.n <= e.range[2], run.id .. " range") end
          end
          C.finishOrder(run, o)
        end
      end
    end
  end },
  { "cannot-be-done rate follows the chapter", function(t)
    local run = C.start(editions.little, 2)
    local recs, rng, bad = P.new(20), rngFrom(7), 0
    run.served = 2
    for _ = 1, 3000 do
      if not O.canBeDone(O.generate(run, recs, rng)) then bad = bad + 1 end
    end
    t.ok(math.abs(bad / 3000 - 0.33) < 0.04, "rate was " .. bad / 3000)
  end },
  { "only 8 is impossible in little chapter 6", function(t)
    local run, recs, rng = C.start(editions.little, 6), P.new(20), rngFrom(9)
    run.served = 2
    for _ = 1, 500 do
      local o = O.generate(run, recs, rng)
      if o.kind == "different_box" then t.eq(O.canBeDone(o), o.n ~= 8) end
    end
  end },
  { "courier pairs", function(t)
    local ed = editions.master
    for _, extra in ipairs({ {}, { 11, 13, 17, 19 } }) do
      local recs, rng = C.freshRecords(ed), rngFrom(3)
      for _, p in ipairs({ 5, 7 }) do for _, r in ipairs(N.requiredTrays(p)) do P.recordTray(recs, p, r) end end
      for _, p in ipairs(extra) do for _, r in ipairs(N.requiredTrays(p)) do P.recordTray(recs, p, r) end end
      local run, first = C.start(ed, 6), {}
      local valid = {}
      for _, n in ipairs(O.COURIER_COUNTS) do valid[n] = true end
      for i = 1, 60 do
        local o = O.generate(run, recs, rng)
        t.eq(o.customer, "courier")
        t.ok(valid[o.n], "valid courier count")
        if o.visit == 1 then
          t.eq(o.kind, "rows")
          t.ok(P.isRevealed(recs, o.r) and P.isRevealed(recs, o.stick), "uses revealed sticks")
          first[o.n] = i
        else
          t.eq(o.kind, "any_box")
          t.ok(i - first[o.n] >= 3, "return visit is three or more orders later")
          t.eq(O.arrivals(o, "pantry"), { box(o.n, 1) }, "arrives as a plain line")
        end
        C.finishOrder(run, o)
      end
      t.ok(run.pairsDone >= 20)
      t.ok(C.isComplete(run, recs))
    end
  end },
}
