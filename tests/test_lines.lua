local L = require("core.lines")
local data = require("data.lines_en")
local editions = require("data.editions")
local orders = require("core.orders")

local function rngFrom(seed)
  local s = seed
  return function() s = (s * 16807) % 2147483647 return (s - 1) / 2147483646 end
end

-- What a line may mention, by kind. find_stick must not say {n}: that would be the answer.
local HOLDERS = {
  line = { n = 1 }, rows = { n = 1, r = 1 }, any_box = { n = 1 }, square = { n = 1 }, share = { n = 1, k = 1 },
  different_box = { n = 1 }, find_stick = {}, all_boxes = { n = 1 }, wrapped = { n = 1 },
}

local function flat(s) return (s:lower():gsub("[^%w{}]", "")) end

return {
  { "written lines are all different, fit the bubble and only use known numbers", function(t)
    local seen, count = {}, 0
    local function once(text)
      t.ok(not seen[flat(text)], "twice: " .. text)
      seen[flat(text)] = true
      count = count + 1
    end
    for customer, kinds in pairs(data.say) do
      for kind, list in pairs(kinds) do
        for _, text in ipairs(list) do
          once(text)
          for k in text:gmatch("{(%w+)}") do
            t.ok(HOLDERS[kind][k] or (customer == "courier" and kind == "rows" and k == "stick"), text)
          end
          t.ok(#text:gsub("{%w+}", "20") <= 72, "too long: " .. text)
        end
      end
    end
    for _, kind in ipairs({ "thanks", "caught" }) do
      for _, text in ipairs(data[kind]) do once(text) t.ok(#text <= 44, "too long: " .. text) end
    end
    t.ok(count > 450, "only " .. count .. " lines")
  end },
  { "every customer and kind has lines, and put-together ones fit", function(t)
    local m = data.maker
    for _, kind in ipairs(orders.KINDS) do
      t.ok(#data.say.any[kind] > 0 and #m.ask[kind] > 0, kind)
      for _, text in ipairs(m.ask[kind]) do
        for k in text:gmatch("{(%w+)}") do t.ok(HOLDERS[kind][k], text) end
      end
    end
    for _, ed in pairs(editions) do
      for i = 1, #ed.chapters + 1 do
        local c = ed.chapters[i] or ed.chapters.endless
        for _, list in ipairs({ c.script, c.pool }) do
          for _, o in ipairs(list) do
            for _, kind in ipairs(o.kind == "courier" and { "rows", "any_box" } or { o.kind }) do
              t.ok((data.say[o.customer] or data.say.any)[kind], o.customer .. " " .. kind)
            end
          end
        end
      end
    end
    local function gcd(a, b) while b > 0 do a, b = b, a % b end return a end
    for _, set in ipairs({ { m.who, m.does, m.where }, { m.thanks, m.who, m.reacts }, { m.caught, m.who, m.reacts } }) do
      t.eq(gcd(#set[1], #set[2]), 1) t.eq(gcd(#set[1], #set[3]), 1) t.eq(gcd(#set[2], #set[3]), 1)
    end
    for _, list in ipairs({ m.who, m.does, m.where, m.thanks, m.caught, m.reacts }) do
      local seen = {}
      for _, part in ipairs(list) do t.ok(not seen[part], "part twice: " .. part) seen[part] = true end
    end
  end },
  { "no line comes twice in 20,000 orders", function(t)
    local rng, memory = rngFrom(7), L.freshMemory()
    local customers = { "regular", "twins", "duchess", "collector", "prankster", "dresser", "planner", "courier" }
    local asked, said = {}, {}
    local longAsk, longSaid, askTwice, saidTwice = 0, 0, 0, 0
    for i = 1, 20000 do
      -- The numbers stay the same, so a repeat cannot hide behind a different one.
      local o = { customer = customers[i % 8 + 1], kind = orders.KINDS[i % 9 + 1], n = 100, r = 7, k = 10, stick = 13 }
      if o.customer ~= "courier" or o.kind ~= "rows" then o.stick = nil end
      local a = L.ask(memory, o, rng)
      assert(a ~= "" and not a:find("nil") and not a:find("[{}]"), a)
      if asked[a] then askTwice = askTwice + 1 end
      asked[a], longAsk = true, math.max(longAsk, #a)
      local b = L.reply(memory, i % 4 == 0, rng)
      assert(b ~= "", "a reply")
      if said[b] then saidTwice = saidTwice + 1 end
      said[b], longSaid = true, math.max(longSaid, #b)
    end
    t.eq(askTwice, 0) t.eq(saidTwice, 0)
    t.ok(longAsk <= 78, "longest order " .. longAsk) t.ok(longSaid <= 56, "longest reply " .. longSaid)
  end },
  { "what was heard survives a save", function(t)
    local S = require("core.serialize")
    local rng, memory, heard = rngFrom(3), L.freshMemory(), {}
    for _ = 1, 400 do
      local text = L.reply(memory, false, rng)
      t.ok(not heard[text], text)
      heard[text] = true
      memory = S.fromString(S.toString(memory)) -- as if the game were closed after every order
    end
  end },
}
