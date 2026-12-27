-- Picks what a customer says, and never the same line twice. Pure Lua; rng is passed in.
-- memory is part of the save and is shared by both editions:
--   heard: the written lines already used; ask, thanks, caught: how many were put together from parts.
local data = require("data.lines_en")

local lines = {}

function lines.freshMemory() return { heard = {}, ask = 0, thanks = 0, caught = 0 } end

-- A short number for a line, so the save stays small. If two lines ever shared one,
-- the second would go unused, which is still not a repeat.
local function key(text)
  local h = 5381
  for i = 1, #text do h = (h * 33 + text:byte(i)) % 2147483648 end
  return h
end

-- A random line from the list that has not been heard, or nil.
local function unheard(memory, list, rng)
  local left = {}
  for _, text in ipairs(list or {}) do
    if not memory.heard[key(text)] then left[#left + 1] = text end
  end
  if #left == 0 then return nil end
  local text = left[math.min(#left, math.floor(rng() * #left) + 1)]
  memory.heard[key(text)] = true
  return text
end

local function at(list, i) return list[i % #list + 1] end
local function capital(s) return s:sub(1, 1):upper() .. s:sub(2) end

-- All three lists step on together. As their lengths share no divisor, the same three parts
-- only meet again after a * b * c lines. Should that ever happen, the customer says nothing.
local function step(memory, counter, a, b, c)
  local i = memory[counter]
  if i >= #a * #b * #c then return nil end
  memory[counter] = i + 1
  return at(a, i), at(b, i), at(c, i), i
end

function lines.ask(memory, order, rng)
  local own, any = data.say[order.customer], data.say.any
  local text = unheard(memory, own and own[order.kind], rng) or unheard(memory, any[order.kind], rng)
  if not text then
    local m = data.maker
    local who, does, where, i = step(memory, "ask", m.who, m.does, m.where)
    if not who then return "" end
    text = ("%s %s %s %s."):format(at(m.ask[order.kind], i), capital(who), does, where)
  end
  return (text:gsub("{(%w+)}", function(k) return tostring(order[k]) end))
end

-- What is said once the order is done. caught: the bell was right, it couldn't be done.
function lines.reply(memory, caught, rng)
  local kind = caught and "caught" or "thanks"
  local text = unheard(memory, data[kind], rng)
  if text then return text end
  local m = data.maker
  local cheer, who, reacts = step(memory, kind, m[kind], m.who, m.reacts)
  if not cheer then return "" end
  return ("%s %s %s!"):format(cheer, capital(who), reacts)
end

return lines
