-- Chocolates on the bench: where they sit, which one a finger means, drag and drop.
local tuning = require("data.tuning")
local progress = require("core.progress")
local ui = require("game.ui")
local fx = require("game.fx")
local Chocolate = require("game.chocolate")

local Bench = {}
Bench.__index = Bench

local R = tuning.region.bench
local PAD = 14

function Bench.new(records) return setmetatable({ list = {}, records = records, bottom = R[2] + R[4] }, Bench) end

function Bench:contains(x, y) return ui.inside(R, x, y) end

-- Keep a w by h rectangle inside the bench.
function Bench:clamp(x, y, w, h)
  local function fit(v, lo, hi, half)
    if hi - lo < 2 * half then return (lo + hi) / 2 end
    return ui.clamp(v, lo + half, hi - half)
  end
  return fit(x, R[1] + PAD, R[1] + R[3] - PAD, w / 2), fit(y, R[2] + PAD, self.bottom - PAD - 14, h / 2)
end

-- The least crowded place for a new chocolate, near the middle when there is a choice.
function Bench:freeSpot(w, h, ignore)
  local best, bx, by
  local midX, midY = R[1] + R[3] / 2, (R[2] + self.bottom) / 2
  local hh = math.max(h, 44)
  for gy = 0, 12 do
    for gx = 0, 8 do
      local x, y = self:clamp(R[1] + R[3] * gx / 8, R[2] + (self.bottom - R[2]) * gy / 12, w, hh)
      local cost = (math.abs(x - midX) + math.abs(y - midY)) * 0.02
      for _, c in ipairs(self.list) do
        if c ~= ignore then
          local cw, ch = c:bounds()
          ch = math.max(ch, 44)
          local ox = math.min(x + w / 2, c.homeX + cw / 2) - math.max(x - w / 2, c.homeX - cw / 2) + 12
          local oy = math.min(y + hh / 2, c.homeY + ch / 2) - math.max(y - hh / 2, c.homeY - ch / 2) + 6
          if ox > 0 and oy > 0 then cost = cost + 40 + ox * oy * 0.05 end
        end
      end
      if not best or cost < best then best, bx, by = cost, x, y end
    end
  end
  return bx, by
end

-- Put a new chocolate on the bench, flying in from x, y.
function Bench:spawn(n, rows, x, y)
  local c = Chocolate.new(n, rows, x, y)
  if progress.isRevealed(self.records, n) then c.wrapT = 1 end
  self:put(c)
  return c
end

function Bench:put(c)
  local w, h = c:bounds()
  c.homeX, c.homeY = self:freeSpot(w, h)
  self.list[#self.list + 1] = c
  c:slide(c.homeX, c.homeY)
end

function Bench:remove(c)
  for i, o in ipairs(self.list) do
    if o == c then table.remove(self.list, i) return end
  end
end

function Bench:has(c)
  for _, o in ipairs(self.list) do if o == c then return true end end
  return false
end

function Bench:goHome(c)
  local w, h = c:bounds()
  c.homeX, c.homeY = self:clamp(c.homeX, c.homeY, w, h)
  c:slide(c.homeX, c.homeY)
end

-- Room for a taller or wider shape before pouring into it.
function Bench:makeRoom(c, rows)
  local cols = math.ceil(c.n / rows)
  local s = Chocolate.pieceSize(rows, cols)
  local w, h = c:bounds()
  c.homeX, c.homeY = self:clamp(c.homeX, c.homeY, math.max(w, cols * s), math.max(h, rows * s))
  c:slide(c.homeX, c.homeY)
end

-- After c takes a bigger shape, chocolates it would cover step aside.
function Bench:stepAside(c)
  local w, h = c:bounds()
  for _, o in ipairs(self.list) do
    if o ~= c and not o:busy() then
      local ow, oh = o:bounds()
      if math.abs(o.homeX - c.homeX) < (w + ow) / 2 and math.abs(o.homeY - c.homeY) < (h + oh) / 2 then
        o.homeX, o.homeY = self:freeSpot(ow, oh, o)
        o:slide(o.homeX, o.homeY)
      end
    end
  end
end

function Bench:setBottom(y)
  self.bottom = y or R[2] + R[4]
  for _, c in ipairs(self.list) do self:goHome(c) end
end

-- The chocolate under a finger. Thin lines get a full-size touch area; the nearest one wins.
function Bench:at(x, y)
  local best, found
  for i = #self.list, 1, -1 do
    local c = self.list[i]
    local w, h = c:bounds()
    local dx = math.max(0, math.abs(x - c.x) - w / 2)
    local dy = math.max(0, math.abs(y - c.y) - h / 2)
    local slackX, slackY = math.max(8, (tuning.touch - w) / 2), math.max(8, (tuning.touch - h) / 2)
    if dx <= slackX and dy <= slackY then
      local d = dx + dy
      if not best or d < best then best, found = d, c end
    end
  end
  return found
end

function Bench:toFront(c)
  self:remove(c)
  self.list[#self.list + 1] = c
end

function Bench:busy()
  for _, c in ipairs(self.list) do if c:busy() then return true end end
  return false
end

function Bench:update(dt)
  for _, c in ipairs(self.list) do c:update(dt, progress.isRevealed(self.records, c.n)) end
end

function Bench:draw(held)
  for _, c in ipairs(self.list) do
    if c ~= held then c:draw(progress.isRevealed(self.records, c.n)) end
  end
end

-- Everything slides into the melting pot.
function Bench:sweep(x, y)
  self.swept = self.list
  self.list = {}
  for _, c in ipairs(self.swept) do
    c.queue = {}
    fx.tween(c, 0.4, { x = x, y = y, scale = 0.1 })
  end
end

function Bench:drawSwept()
  for _, c in ipairs(self.swept or {}) do
    if c.scale > 0.15 then c:draw(progress.isRevealed(self.records, c.n)) end
  end
end

return Bench
