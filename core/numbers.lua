-- Number rules. Pure Lua: no love.* calls.
local numbers = {}

-- The tray rack. Every number up to 120 that has a box fits at least one of these.
numbers.TRAYS = require("data.tuning").trays

local floor = math.floor

-- Smallest factor of n that is 2 or more (n itself for a prime).
local function smallestFactor(n)
  local d = 2
  while d * d <= n do
    if n % d == 0 then return d end
    d = d + 1
  end
  return n
end

function numbers.isPrime(n)
  return n >= 2 and smallestFactor(n) == n
end

function numbers.primeFactors(n)
  local out = {}
  while n > 1 do
    local p = smallestFactor(n)
    out[#out + 1] = p
    n = n / p
  end
  return out
end

function numbers.omega(n)
  return #numbers.primeFactors(n)
end

function numbers.family(n)
  local o = numbers.omega(n)
  if o == 0 then return "single" end
  if o == 1 then return "stick" end
  if o == 2 then return "stick_slab" end
  return "deep_slab"
end

function numbers.boxes(n)
  local out = {}
  local r = 2
  while r * r <= n do
    if n % r == 0 then out[#out + 1] = { rows = r, cols = n / r } end
    r = r + 1
  end
  return out
end

-- A box and its quarter turn are the same box; canonical form has rows <= cols.
function numbers.canonical(rows, cols)
  if rows > cols then rows, cols = cols, rows end
  return { rows = rows, cols = cols }
end

function numbers.isBox(rows, cols)
  return rows >= 2 and cols >= 2
end

function numbers.isSquare(n)
  local s = floor(math.sqrt(n) + 0.5)
  return s >= 2 and s * s == n
end

function numbers.mould(n, r)
  if r > n then return { kind = "too_big" } end
  if r == n then return { kind = "stands_up" } end
  local cols, left = floor(n / r), n % r
  return { kind = left == 0 and "fit" or "leftover", rows = r, cols = cols, leftover = left }
end

-- The trays that settle a number. A stick must be tried on every tray it is long enough for,
-- so its gold wrapper always follows a full rack of misses. A slab needs the trays whose
-- square is at most n; one of them always fits.
function numbers.requiredTrays(n)
  local out = {}
  local stick = numbers.isPrime(n)
  for _, r in ipairs(numbers.TRAYS) do
    if r == 2 or (stick and r <= n) or (not stick and r * r <= n) then out[#out + 1] = r end
  end
  return out
end

-- Rows after dropping a chocolate on tray r, or nil when it does not fit. A box that this
-- tray made can be dropped on it again to stack once more: 16 goes 2 x 8, then 4 x 4.
function numbers.pour(n, rows, r)
  local power = r
  while power < rows do power = power * r end
  if rows > 1 and power == rows then
    local again = rows * r
    if n % again == 0 and n / again >= 2 and again ~= n / rows then return again end
  end
  if numbers.mould(n, r).kind == "fit" then return r end
  return nil
end

function numbers.pullFactor(n)
  if n < 2 or numbers.isPrime(n) then return nil end
  return smallestFactor(n)
end

function numbers.pullChain(n)
  local pulls, count = {}, 1
  local p = numbers.pullFactor(n)
  while p do
    pulls[#pulls + 1] = p
    count = count * p
    n = n / p
    p = numbers.pullFactor(n)
  end
  return { pulls = pulls, stick = n, count = count }
end

function numbers.nextFlatter(n, rows)
  for d = rows - 1, 1, -1 do
    if n % d == 0 then return d end
  end
  return nil
end

return numbers
