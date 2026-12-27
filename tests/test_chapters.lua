local C = require("core.chapters")
local P = require("core.progress")
local O = require("core.orders")
local editions = require("data.editions")
local strings = require("data.strings_en")

local TOOLS = { trays = 1, bell = 1, knife = 1, pin = 1, pullapart = 1, pantry = 1, oven = 1, platter = 1 }

return {
  { "chapter data is well formed", function(t)
    local kinds = { courier = true }
    for _, k in ipairs(O.KINDS) do kinds[k] = true end
    local customers = require("data.customers")
    for _, ed in pairs(editions) do
      t.eq(#ed.chapters, 7)
      for i = 1, 8 do
        local c = ed.chapters[i] or ed.chapters.endless
        for _, u in ipairs(c.unlocks) do t.ok(TOOLS[u], "unlock " .. u) end
        for _, list in ipairs({ c.script, c.pool }) do
          for _, o in ipairs(list) do
            t.ok(kinds[o.kind], "kind") t.ok(customers[o.customer], "customer")
          end
        end
        t.ok(i == 8 or c.done, "done rule")
      end
    end
  end },
  { "unlocks add up", function(t)
    t.eq(C.unlocks(editions.little, 1), { trays = true })
    t.eq(C.unlocks(editions.little, 2), { trays = true, bell = true })
    t.ok(C.unlocks(editions.master, 8).platter)
    t.ok(not C.unlocks(editions.little, 8).oven)
  end },
  { "completion rules", function(t)
    local recs = P.new(20)
    local run = C.start(editions.little, 2, { served = 8 })
    t.ok(not C.isComplete(run, recs), "needs two sticks")
    for _, r in ipairs({ 2, 3, 5, 7 }) do P.recordTray(recs, 5, r) P.recordTray(recs, 7, r) end
    t.ok(C.isComplete(run, recs))
    t.ok(not C.isComplete(C.start(editions.little, 8), recs), "endless never completes")
  end },
  { "master begins with 2 and 3", function(t)
    t.eq(P.pantry(C.freshRecords(editions.master)), { 2, 3 })
    t.eq(P.pantry(C.freshRecords(editions.little)), {})
  end },
  { "squares are first seen as a square bar", function(t)
    local N = require("core.numbers")
    for _, ed in pairs(editions) do
      local shown = false
      for _, c in ipairs(ed.chapters) do
        for _, o in ipairs(c.script) do
          for _, n in ipairs(o.candidates or { o.n }) do
            if N.isSquare(n) and not shown then
              t.eq(o.given.rows, o.given.cols, c.id .. " first square arrives as a square bar")
              shown = true
            end
          end
        end
        t.ok(shown or c.noSquares, c.id)
      end
    end
  end },
  { "every customer has something to say, and it fits the bubble", function(t)
    local say = strings.say
    local function check(customer, o)
      if o.kind == "courier" then
        check("courier", { kind = "rows", n = 91, r = 7, stick = 13 })
        return check("courier", { kind = "any_box", n = 91 })
      end
      local lines = say[customer] and say[customer][o.kind] or say.any[o.kind]
      t.ok(lines and #lines > 0, customer .. " " .. o.kind)
      for _, line in ipairs(lines) do
        local text = line:gsub("{(%w+)}", function(k)
          t.ok(({ n = 1, r = o.kind == "rows", k = o.kind == "share", stick = customer == "courier" })[k], line)
          return "20"
        end)
        t.ok(#text <= 72, "too long: " .. text)
      end
    end
    for _, ed in pairs(editions) do
      for i = 1, 8 do
        local c = ed.chapters[i] or ed.chapters.endless
        for _, list in ipairs({ c.script, c.pool }) do for _, o in ipairs(list) do check(o.customer, o) end end
      end
    end
    check("prankster", { kind = "rows" }) check("prankster", { kind = "any_box" })
  end },
  { "no maths words in play", function(t)
    local function scan(v)
      if type(v) == "table" then for _, x in pairs(v) do scan(x) end
      elseif type(v) == "string" then
        for _, w in ipairs({ "prime", "factor", "multipl", "divi", "divid" }) do
          t.ok(not v:lower():find(w), v)
        end
      end
    end
    for k, v in pairs(strings) do if k ~= "grownups" then scan(v) end end
    for _, ed in pairs(editions) do for _, c in ipairs(ed.chapters) do scan(c.name) end end
  end },
}
