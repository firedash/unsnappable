-- Pull-Apart: each lever press splits every part by its smallest number of equal lines.
-- While it is loaded, its parts lie in a drawer along the bottom of the bench.
local tuning = require("data.tuning")
local numbers = require("core.numbers")
local progress = require("core.progress")
local ui = require("game.ui")
local fx = require("game.fx")
local art = require("game.art")
local audio = require("game.audio")
local Chocolate = require("game.chocolate")
local lg = love.graphics

local pull = {}
local D = tuning.region.drawer

local function finished(p) return numbers.pullFactor(p.size) == nil end

function pull.drop(shop, c)
  local status = shop.records[c.n].status
  local old = shop.pull
  if (status ~= "boxed" and status ~= "revealed") or numbers.pullFactor(c.n) == nil
    or (old and not finished(old)) then
    shop:remind(c)
    return shop:refuse(c)
  end
  shop.bench:remove(c)
  shop.pull = { n = c.n, size = c.n, count = 1, pulls = {}, gone = {}, t = 0 }
  shop.bench:setBottom(D[2])
  audio.play("fit")
  shop:did("pullapart")
end

function pull.lever(shop)
  local p = shop.pull
  shop.leverT = 1
  if not p or finished(p) then audio.play("refuse") return end
  local f = numbers.pullFactor(p.size)
  p.count, p.size = p.count * f, p.size / f
  p.pulls[#p.pulls + 1] = f
  p.t = 0
  audio.play("pull")
  shop:apply(progress.see(shop.records, p.size))
  if finished(p) then shop:apply(progress.recordPull(shop.records, p.n)) end
  shop:did("lever")
end

function pull.close(shop)
  shop.pull = nil
  shop.bench:setBottom(nil)
end

-- Grid of parts that makes the pieces as large as the drawer allows.
local function grid(p)
  local best
  for cols = 1, p.count do
    local rows = math.ceil(p.count / cols)
    local cw, ch = (D[3] - 120) / cols, (D[4] - 20) / rows
    local size = math.min(30, (cw - 12) / p.size, ch * 0.72)
    if not best or size > best.size then best = { cols = cols, cw = cw, ch = ch, size = size, rows = rows } end
  end
  return best
end

local function partCenter(g, i)
  return D[1] + 12 + g.cw * (i % g.cols + 0.5), D[2] + 10 + g.ch * (math.floor(i / g.cols) + 0.5)
end

-- Take the part under the finger back to the bench. Parts stay put between pulls.
function pull.take(shop, x, y)
  local p = shop.pull
  if not p or not ui.inside(D, x, y) then return nil end
  if #p.pulls > 0 and not finished(p) then audio.play("refuse") p.t = 0 return nil end
  local g, best, at = grid(p), nil, nil
  for i = 0, p.count - 1 do
    if not p.gone[i] then
      local px, py = partCenter(g, i)
      local d = math.max(0, math.abs(px - x) - p.size * g.size / 2) + math.abs(py - y)
      if not best or d < best then best, at = d, i end
    end
  end
  if not at or best > tuning.touch / 2 then return nil end
  p.gone[at] = true
  local left = false
  for i = 0, p.count - 1 do left = left or not p.gone[i] end
  local px, py = partCenter(g, at)
  local c = shop:spawn(p.size, 1, px, py)
  if not left then pull.close(shop) end
  return c
end

-- Where a part lies, for the pulsing hand and for the test player.
function pull.firstPart(shop)
  local p = shop.pull
  for i = 0, p.count - 1 do
    if not p.gone[i] then return partCenter(grid(p), i) end
  end
end

function pull.update(shop, dt)
  if shop.pull then shop.pull.t = shop.pull.t + dt end
  shop.leverT = math.max(0, shop.leverT - dt * 3)
end

function pull.draw(shop, x, y) art.pullapart(x, y, 1) end

function pull.drawLever(shop, x, y)
  local p = shop.pull
  art.lever(x, y, 1, ui.ease(shop.leverT), not p or finished(p))
end

function pull.drawDrawer(shop)
  local p = shop.pull
  if not p then return end
  ui.panel(D[1], D[2], D[3], D[4], "metalLight", 14, "deep_slab")
  local g = grid(p)
  local family = progress.isRevealed(shop.records, p.size) and numbers.family(p.size) or nil
  local k = ui.ease(p.t / 0.35)
  for i = 0, p.count - 1 do
    if not p.gone[i] then
      local x, y = partCenter(g, i)
      x = ui.lerp(D[1] + D[3] / 2 - 50, x, k)
      Chocolate.mini(1, p.size, x, ui.lerp(D[2] + D[4] / 2, y, k), p.size * g.size, g.size,
        { max = 30, family = finished(p) and family or nil })
    end
  end
  -- Tally: one stroke per pull.
  local tx = D[1] + D[3] - 54
  ui.col("cream") ui.rr("fill", tx - 40, D[2] + 14, 82, D[4] - 28, 10)
  ui.col("ink") ui.text(p.size, tx, D[2] + 42, 30)
  lg.setLineWidth(6)
  for i = 1, #p.pulls do
    ui.col("deep_slab") lg.line(tx - 32 + i * 11, D[2] + 78, tx - 32 + i * 11, D[2] + 112)
  end
  if finished(p) then art.star(tx, D[2] + 146, 17, "deep_slab") end
end

return pull
