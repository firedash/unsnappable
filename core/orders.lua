-- Order checks and generation. Pure Lua: no love.* calls; randomness comes from rng.
local numbers = require("core.numbers")
local tuning = require("data.tuning").orders

local orders = {}

orders.KINDS = { "line", "rows", "any_box", "square", "share", "different_box",
  "find_stick", "all_boxes", "wrapped" }

---------------------------------------------------------------------------
-- Checking
---------------------------------------------------------------------------

function orders.canBeDone(order)
  local kind, n = order.kind, order.n
  if kind == "rows" then
    return n % order.r == 0 and n / order.r >= 2
  elseif kind == "any_box" then
    return #numbers.boxes(n) > 0
  elseif kind == "square" then
    return numbers.isSquare(n)
  elseif kind == "share" then
    return n % order.k == 0
  elseif kind == "different_box" then
    return #numbers.boxes(n) >= 2
  elseif kind == "find_stick" then
    for _, c in ipairs(order.candidates) do
      if numbers.isPrime(c) then return true end
    end
    return false
  end
  return true -- line, all_boxes, wrapped
end

local function yes() return { ok = true } end
local function no(reason) return { ok = false, reason = reason } end

local function sameBox(a, b)
  local x, y = numbers.canonical(a.rows, a.cols), numbers.canonical(b.rows, b.cols)
  return x.rows == y.rows and x.cols == y.cols
end

local function checkShare(order, served)
  if #served < order.k then return no("incomplete") end
  local total = 0
  for _, s in ipairs(served) do total = total + s.n end
  if #served > order.k or total ~= order.n then return no("wrong_count") end
  for _, s in ipairs(served) do
    if s.n ~= served[1].n then return no("wrong_shape") end
  end
  return yes()
end

-- all_boxes: a good box returns "incomplete", because only the bell ends the order.
local function checkAllBoxes(order, served, rang)
  local found, count = {}, 0
  for _, s in ipairs(served) do
    if s.n ~= order.n then return no("wrong_count") end
    if not numbers.isBox(s.rows, s.cols) then return no("wrong_shape") end
    local rows = math.min(s.rows, s.cols)
    if found[rows] then
      if not rang then return no("same_box") end
    else
      found[rows] = true
      count = count + 1
    end
  end
  if rang and count == #numbers.boxes(order.n) then return yes() end
  return no("incomplete")
end

function orders.check(order, served, rang, records)
  local kind = order.kind
  if kind == "all_boxes" then return checkAllBoxes(order, served, rang) end
  if rang then
    if orders.canBeDone(order) then return no("can_be_done") end
    return yes()
  end
  if kind == "share" then return checkShare(order, served) end

  local s = served[1]
  if not s then return no("incomplete") end

  if kind == "find_stick" then
    local offered = false
    for _, c in ipairs(order.candidates) do offered = offered or c == s.n end
    if not offered then return no("wrong_count") end
    if not numbers.isPrime(s.n) then return no("not_a_stick") end
    return yes()
  end

  if s.n ~= order.n then return no("wrong_count") end
  local box = numbers.isBox(s.rows, s.cols)

  if kind == "line" then
    if box then return no("wrong_shape") end
  elseif kind == "rows" then
    if not box or (s.rows ~= order.r and s.cols ~= order.r) then return no("wrong_shape") end
  elseif kind == "any_box" then
    if not box then return no("wrong_shape") end
  elseif kind == "square" then
    if not box or s.rows ~= s.cols then return no("wrong_shape") end
  elseif kind == "different_box" then
    if not box then return no("wrong_shape") end
    if sameBox(s, order.given) then return no("same_box") end
  elseif kind == "wrapped" then
    local rec = records and records[order.n]
    if not rec or rec.status ~= "revealed" then return no("not_wrapped") end
  end
  return yes()
end

-- One right answer as a list of {n, rows, cols}, for hints. nil when only the bell is left.
function orders.answer(order, served)
  if not orders.canBeDone(order) then return nil end
  local kind, n = order.kind, order.n
  if kind == "rows" then
    return { { n = n, rows = order.r, cols = n / order.r } }
  elseif kind == "any_box" then
    local b = numbers.boxes(n)
    local best = b[1]
    for _, x in ipairs(b) do -- the squarest box that a tray makes in one go
      for _, r in ipairs(numbers.TRAYS) do if x.rows == r or x.cols == r then best = x end end
    end
    b = best
    return { { n = n, rows = b.rows, cols = b.cols } }
  elseif kind == "square" then
    local s = math.floor(math.sqrt(n) + 0.5)
    return { { n = n, rows = s, cols = s } }
  elseif kind == "share" then
    local out = {}
    for i = 1, order.k do out[i] = { n = n / order.k, rows = 1, cols = n / order.k } end
    return out
  elseif kind == "different_box" then
    for _, b in ipairs(numbers.boxes(n)) do
      if not sameBox(b, order.given) then return { { n = n, rows = b.rows, cols = b.cols } } end
    end
  elseif kind == "find_stick" then
    for _, c in ipairs(order.candidates) do
      if numbers.isPrime(c) then return { { n = c, rows = 1, cols = c } } end
    end
  elseif kind == "all_boxes" then
    for _, b in ipairs(numbers.boxes(n)) do
      local seen = false
      for _, s in ipairs(served or {}) do seen = seen or sameBox(s, b) end
      if not seen then return { { n = n, rows = b.rows, cols = b.cols } } end
    end
    return nil
  end
  return { { n = n, rows = 1, cols = n } } -- line, wrapped
end

-- Coins for a finished order: base pay, plus one for a correct bell on an impossible order.
function orders.coins(order, rang, pays)
  return (pays or 1) + ((rang and not orders.canBeDone(order)) and 1 or 0)
end

-- The chocolates that come with the order, as {n, rows, cols}. Empty when the player makes them.
function orders.arrivals(order, supply)
  local out = {}
  if order.kind == "find_stick" then
    for i, c in ipairs(order.candidates) do out[i] = { n = c, rows = 1, cols = c } end
  elseif order.given then
    out[1] = { n = order.n, rows = order.given.rows, cols = order.given.cols }
  elseif supply == "ready" or order.delivered then
    out[1] = { n = order.n, rows = 1, cols = order.n }
  end
  return out
end

---------------------------------------------------------------------------
-- Generation
---------------------------------------------------------------------------

local COURIER_COUNTS = { 25, 35, 49, 55, 65, 77, 85, 91, 95 }

orders.COURIER_COUNTS = COURIER_COUNTS

local function pick(list, rng)
  return list[math.min(#list, math.floor(rng() * #list) + 1)]
end

local function below(records, n)
  local rec = records and records[n]
  return not rec or rec.status ~= "revealed"
end

local function revealed(records, n) return not below(records, n) end

-- Every way to fill in one entry's order for the number n, with canBeDone == can.
local function variants(entry, n, can, chapter)
  local out = {}
  local function add(o)
    o.customer, o.kind, o.n = entry.customer, entry.kind, n
    if orders.canBeDone(o) == can then out[#out + 1] = o end
  end
  if entry.kind == "rows" then
    for _, r in ipairs(entry.r and { entry.r } or numbers.TRAYS) do
      if r < n then add({ r = r }) end
    end
  elseif entry.kind == "share" then
    for k = entry.k or 2, entry.k or chapter.maxShare or 10 do
      if n >= 2 * k then add({ k = k }) end
    end
  elseif entry.kind == "different_box" then
    for _, b in ipairs(numbers.boxes(n)) do add({ given = b }) end
  elseif entry.boxed then
    -- arrives as a box, so that it has to be rolled out
    for _, b in ipairs(numbers.boxes(n)) do add({ given = b }) end
  else
    add({})
  end
  return out
end

-- Square numbers stay out of a chapter's orders until the Duchess has shown square bars.
-- noSquares is true for the whole chapter, or the number of orders to wait.
local function squaresHidden(chapter)
  local wait = chapter.noSquares
  return wait == true or (wait and (chapter.served or 0) < wait) or false
end

local function entryNumbers(entry, chapter)
  local list, out = entry.numbers, {}
  if not list then
    list = {}
    for n = entry.range[1], entry.range[2] do list[#list + 1] = n end
  end
  local hidden = squaresHidden(chapter)
  for _, n in ipairs(list) do
    if not (hidden and numbers.isSquare(n)) then out[#out + 1] = n end
  end
  return out
end

-- Numbers not yet revealed come first. For wrapped orders, numbers whose sticks are
-- already known come before slabs that would need a second discovery.
local function chooseNumber(byNumber, list, entry, records, rng)
  local all, fresh, easy = {}, {}, {}
  for _, n in ipairs(list) do
    if byNumber[n] then
      all[#all + 1] = n
      if below(records, n) then
        fresh[#fresh + 1] = n
        local ok = true
        if not numbers.isPrime(n) then
          for _, p in ipairs(numbers.primeFactors(n)) do ok = ok and revealed(records, p) end
        end
        if ok then easy[#easy + 1] = n end
      end
    end
  end
  if #all == 0 then return nil end
  if #fresh > 0 and rng() < tuning.preferUnrevealed then
    if entry.kind == "wrapped" and #easy > 0 then return pick(easy, rng) end
    return pick(fresh, rng)
  end
  return pick(all, rng)
end

local function shuffle(list, rng)
  for i = #list, 2, -1 do
    local j = math.min(i, math.floor(rng() * i) + 1)
    list[i], list[j] = list[j], list[i]
  end
  return list
end

local function buildFindStick(entry, can, chapter, records, rng)
  local sticks, others = {}, {}
  for _, n in ipairs(entryNumbers(entry, chapter)) do
    if n ~= chapter.lastN then
      local t = numbers.isPrime(n) and sticks or others
      t[#t + 1] = n
    end
  end
  if #others < 3 or (can and #sticks == 0) then return nil end
  shuffle(others, rng)
  local set = { others[1], others[2] }
  if can then
    local fresh = {}
    for _, p in ipairs(sticks) do if below(records, p) then fresh[#fresh + 1] = p end end
    if #fresh > 0 and rng() < tuning.preferUnrevealed then sticks = fresh end
    set[3] = pick(sticks, rng)
  else
    set[3] = others[3]
  end
  return { customer = entry.customer, kind = "find_stick", n = set[3], candidates = shuffle(set, rng) }
end

local function buildCourier(chapter, records, rng)
  local visits = chapter.courier or {}
  local served = chapter.served or 0
  for _, v in ipairs(visits) do
    if served - v.at >= tuning.courierGap and v.n ~= chapter.lastN then
      return { customer = "courier", kind = "any_box", n = v.n, delivered = true, visit = 2 }
    end
  end
  local open = {}
  for _, n in ipairs(COURIER_COUNTS) do
    local f = numbers.primeFactors(n)
    local ok = n ~= chapter.lastN and revealed(records, f[1]) and revealed(records, f[2])
    for _, v in ipairs(visits) do ok = ok and v.n ~= n end
    if ok then open[#open + 1] = n end
  end
  if #open == 0 then return nil end
  local n = pick(open, rng)
  local f = numbers.primeFactors(n)
  return { customer = "courier", kind = "rows", n = n, r = f[1], stick = f[2], visit = 1 }
end

local function build(entry, chapter, records, rng)
  if entry.kind == "courier" then return buildCourier(chapter, records, rng) end
  local can = rng() >= (entry.cannotRate or 0)
  for _ = 1, 2 do
    if entry.kind == "find_stick" then
      local o = buildFindStick(entry, can, chapter, records, rng)
      if o then return o end
    else
      local byNumber, list = {}, entryNumbers(entry, chapter)
      for _, n in ipairs(list) do
        if n ~= chapter.lastN then
          local v = variants(entry, n, can, chapter)
          if #v > 0 then byNumber[n] = v end
        end
      end
      local n = chooseNumber(byNumber, list, entry, records, rng)
      if n then return pick(byNumber[n], rng) end
    end
    can = not can -- this kind has no such order here; use the other sort
  end
  return nil
end

local function pickEntry(pool, rng)
  local total = 0
  for _, e in ipairs(pool) do total = total + (e.weight or 1) end
  local x = rng() * total
  for _, e in ipairs(pool) do
    x = x - (e.weight or 1)
    if x < 0 then return e end
  end
  return pool[#pool]
end

local function copy(t)
  local o = {}
  for k, v in pairs(t) do o[k] = v end
  return o
end

-- chapter is chapter data plus running state: served, lastN and courier visits.
-- The scripted opening orders come first, then the pool.
function orders.generate(chapter, records, rng)
  local script = chapter.script or {}
  local scripted = script[(chapter.served or 0) + 1]
  local order
  if scripted then
    order = copy(scripted)
  else
    for _ = 1, 8 do
      order = build(pickEntry(chapter.pool, rng), chapter, records, rng)
      if order then break end
    end
    order = order or build({ customer = "regular", kind = "any_box", range = { 4, 20 } }, chapter, records, rng)
    if order.customer == "regular" and not orders.canBeDone(order) and rng() < tuning.prankster then
      order.customer = "prankster"
    end
  end
  chapter.lastN = order.n
  return order
end

return orders
