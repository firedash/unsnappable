-- Pictures drawn in code: tools, stations, icons and decorations. Each is centred on x, y.
local ui = require("game.ui")
local Chocolate = require("game.chocolate")
local lg = love.graphics
local col = ui.col
local art = {}

local function at(x, y, s, f, r)
  lg.push() lg.translate(x, y) lg.rotate(r or 0) lg.scale(s or 1)
  f()
  lg.pop()
end

function art.knife(x, y, s, r)
  at(x, y, s, function()
    col("metalLight") lg.polygon("fill", -44, -12, 12, -12, 12, 10, -26, 10)
    col("metal") lg.polygon("fill", -30, 6, 12, 6, 12, 10, -26, 10)
    col("ink") ui.rr("fill", 12, -12, 34, 14, 5)
    col("cream") lg.circle("fill", 22, -5, 2) lg.circle("fill", 36, -5, 2)
  end, r)
end

function art.pin(x, y, s, r)
  at(x, y, s, function()
    col("woodDark") ui.rr("fill", -48, -5, 96, 10, 5)
    col("woodLight") ui.rr("fill", -32, -13, 64, 26, 9)
    col("white", 0.35) ui.rr("fill", -26, -9, 52, 5, 2)
  end, r)
end

function art.oven(x, y, s, k, hot)
  at(x, y, s, function()
    col("metalDark") ui.rr("fill", -46, -40, 92, 80, 9)
    col("metal") ui.rr("fill", -42, -36, 84, 72, 7)
    col("shadow") ui.rr("fill", -32, -8, 64, 36, 5)
    col("ember", hot and 1 or 0.55 + 0.12 * math.sin(ui.time * 3)) ui.rr("fill", -28, 6, 56, 18, 5)
    col("cream") lg.circle("fill", 0, -22, 13)
    if k then col("ink") ui.text(k, 0, -22, 18) end
    col("metalLight") lg.setLineWidth(3) lg.line(-28, -12, 28, -12)
  end)
end

function art.platter(x, y, s)
  at(x, y, s, function()
    col("shadow", 0.3) lg.ellipse("fill", 0, 26, 48, 9)
    col("ink") lg.ellipse("fill", 0, 14, 48, 17)
    col("metalDark") lg.ellipse("fill", 0, 10, 42, 13)
    col("ember", 0.6 + 0.3 * math.sin(ui.time * 5))
    for i = -1, 1 do lg.polygon("fill", i * 20 - 6, 36, i * 20 + 6, 36, i * 20, 24 + math.sin(ui.time * 7 + i) * 2) end
  end)
end

function art.pullapart(x, y, s)
  at(x, y, s, function()
    col("deep_slab") ui.rr("fill", -46, -14, 92, 46, 9)
    col("white", 0.25) ui.rr("fill", -40, -8, 80, 8, 4)
    col("metalLight")
    lg.polygon("fill", -34, -32, -8, -32, -14, -14, -28, -14)
    lg.polygon("fill", 8, -32, 34, -32, 28, -14, 14, -14)
    col("cream") lg.polygon("fill", -30, 14, -14, 4, -14, 24) lg.polygon("fill", 30, 14, 14, 4, 14, 24)
    lg.rectangle("fill", -16, 11, 32, 6)
  end)
end

function art.lever(x, y, s, t, locked)
  at(x, y, s, function()
    col("metalDark") ui.rr("fill", -26, 16, 52, 18, 6)
    lg.push() lg.translate(0, 22) lg.rotate(-0.6 + 1.2 * (t or 0))
    col("metal") lg.rectangle("fill", -4, -50, 8, 50, 3)
    col(locked and "metal" or "loose") lg.circle("fill", 0, -50, 12)
    col("white", 0.4) lg.circle("fill", -4, -54, 4)
    lg.pop()
  end)
end

function art.pantry(x, y, s, open)
  at(x, y, s, function()
    col("woodDark") ui.rr("fill", -40, -44, 80, 88, 6)
    if open then
      col("shadow") ui.rr("fill", -34, -38, 68, 76, 4)
    else
      col("wood") ui.rr("fill", -34, -38, 32, 76, 3) ui.rr("fill", 2, -38, 32, 76, 3)
      col("woodLight") lg.setLineWidth(2) ui.rr("line", -29, -32, 22, 64, 3) ui.rr("line", 7, -32, 22, 64, 3)
      col("coin") lg.circle("fill", -7, 0, 3.5) lg.circle("fill", 7, 0, 3.5)
    end
  end)
end

function art.pot(x, y, s)
  at(x, y, s, function()
    col("metalDark") ui.rr("fill", -52, -14, 104, 12, 6)
    col("metal") lg.arc("fill", 0, -10, 42, 0, math.pi)
    col("metalLight") lg.ellipse("fill", 0, -10, 42, 13)
    col("piece") lg.ellipse("fill", 0, -9, 36, 10)
    col("pieceTop") lg.ellipse("fill", math.sin(ui.time * 1.5) * 12, -10, 9, 3)
  end)
end

function art.bell(x, y, s, shake)
  at(x, y, s, function()
    col("shadow", 0.2) lg.ellipse("fill", 0, 32, 46, 9)
    col("woodDark") ui.rr("fill", -42, 20, 84, 12, 5)
    lg.rotate(math.sin((shake or 0) * 30) * 0.12 * math.min(1, shake or 0))
    col("coin") lg.arc("fill", 0, 20, 36, math.pi, 2 * math.pi)
    col("coinDark") ui.rr("fill", -38, 15, 76, 7, 3) lg.circle("fill", 0, -19, 6)
    col("white", 0.5) lg.arc("fill", -10, 10, 14, math.pi * 1.1, math.pi * 1.5)
  end)
end

function art.star(x, y, r, name)
  local p = {}
  for i = 0, 9 do
    local a, q = -math.pi / 2 + i * math.pi / 5, i % 2 == 0 and r or r * 0.45
    p[#p + 1] = x + math.cos(a) * q p[#p + 1] = y + math.sin(a) * q
  end
  col(name or "stick")
  for _, t in ipairs(love.math.triangulate(p)) do lg.polygon("fill", t) end
end

function art.home(x, y, s)
  at(x, y, s, function()
    col("loose") lg.polygon("fill", -30, -2, 0, -28, 30, -2)
    col("wood") lg.rectangle("fill", -21, -3, 42, 29, 2)
    col("ink") ui.rr("fill", -7, 8, 14, 18, 2)
  end)
end

function art.back(x, y, s)
  at(x, y, s, function()
    col("ink") lg.setLineWidth(9)
    lg.setLineJoin("bevel") lg.line(10, -20, -12, 0, 10, 20)
  end)
end

function art.shopWindow(x, y, s)
  at(x, y, s, function()
    col("woodDark") ui.rr("fill", -40, -24, 80, 54, 5)
    for i = 0, 5 do
      col((i % 2 == 0) and "cream" or "wallStripe")
      ui.rr("fill", -34 + (i % 3) * 23.5, -16 + math.floor(i / 3) * 22, 20, 18, 2)
    end
    for i = 0, 5 do
      col(i % 2 == 0 and "loose" or "white")
      lg.rectangle("fill", -44 + i * 14.7, -36, 14.7, 12) lg.arc("fill", -36.7 + i * 14.7, -24, 7.35, 0, math.pi)
    end
    col("stick") lg.rectangle("fill", -26, -14, 5, 14)
  end)
end

function art.hand(x, y, s)
  at(x, y, s, function()
    for pass = 1, 2 do
      local g = pass == 1 and 3 or 0
      col(pass == 1 and "ink" or "white")
      ui.rr("fill", -8 - g, -4 - g, 16 + 2 * g, 50 + 2 * g, 8 + g)
      ui.rr("fill", -20 - g, 26 - g, 46 + 2 * g, 36 + 2 * g, 13 + g)
      ui.rr("fill", 6 - g, 20 - g, 20 + 2 * g, 30 + 2 * g, 9 + g)
    end
  end, -0.25)
end

function art.tick(x, y, r)
  col("good") lg.circle("fill", x, y, r)
  col("white") lg.setLineWidth(r * 0.32) lg.line(x - r * 0.45, y, x - r * 0.1, y + r * 0.38, x + r * 0.5, y - r * 0.35)
end

function art.cross(x, y, r)
  col("inkSoft") lg.circle("fill", x, y, r)
  col("white") lg.setLineWidth(r * 0.32)
  lg.line(x - r * 0.4, y - r * 0.4, x + r * 0.4, y + r * 0.4) lg.line(x - r * 0.4, y + r * 0.4, x + r * 0.4, y - r * 0.4)
end

-- A tray seen from above: one groove per row, and one dot per row on its edge.
function art.tray(r, x, y, w, h)
  col("shadow", 0.2) ui.rr("fill", x - w / 2, y - h / 2 + 4, w, h, 9)
  col("metalDark") ui.rr("fill", x - w / 2, y - h / 2, w, h, 9)
  col("metalLight") ui.rr("fill", x - w / 2 + 3, y - h / 2 + 3, w - 6, h - 6, 7)
  local step = (h - 14) / r
  local dot = math.min(5, step * 0.36)
  for i = 1, r do
    local cy = y - h / 2 + 7 + step * (i - 0.5)
    col("metal") ui.rr("fill", x - w / 2 + 22, cy - step * 0.36, w - 30, step * 0.72, math.min(5, step * 0.3))
    col("ink") lg.circle("fill", x - w / 2 + 13, cy, dot)
  end
end

local function dashedBox(x, y, w, h, name)
  col(name or "inkSoft") lg.setLineWidth(3)
  for _, l in ipairs({ { x, y, x + w, y }, { x + w, y, x + w, y + h }, { x + w, y + h, x, y + h }, { x, y + h, x, y } }) do
    local len = math.abs(l[3] - l[1]) + math.abs(l[4] - l[2])
    local n = math.max(2, math.floor(len / 14))
    for i = 0, n - 1 do
      local a, b = (i + 0.15) / n, (i + 0.75) / n
      lg.line(ui.lerp(l[1], l[3], a), ui.lerp(l[2], l[4], a), ui.lerp(l[1], l[3], b), ui.lerp(l[2], l[4], b))
    end
  end
end

-- One icon per order kind, inside about 150 by 110.
function art.order(order, x, y)
  local kind = order.kind
  if kind == "line" then
    for i = 0, 5 do col("piece") ui.rr("fill", x - 69 + i * 23, y - 11, 21, 21, 5) end
    col("inkSoft") lg.setLineWidth(3) lg.line(x - 69, y + 24, x + 69, y + 24)
    lg.line(x - 60, y + 17, x - 69, y + 24, x - 60, y + 31) lg.line(x + 60, y + 17, x + 69, y + 24, x + 60, y + 31)
  elseif kind == "rows" then
    local step = math.min(26, 96 / order.r)
    local top = y - step * order.r / 2
    for i = 1, order.r do
      col("ink") lg.circle("fill", x - 58, top + step * (i - 0.5), math.min(6, step * 0.38))
      if order.stick then
        col("piece") ui.rr("fill", x - 42, top + step * (i - 1) + 1, 84, step - 2, 3)
        col("stick") lg.rectangle("fill", x - 6, top + step * (i - 1) + 1, 12, step - 2)
      else
        col("piece") ui.rr("fill", x - 42, top + step * (i - 1) + 1.5, 84, step - 3, math.min(6, step * 0.3))
      end
    end
    col("ink") ui.text(order.r, x - 82, y, 28)
    if order.stick then ui.text(order.stick, x + 64, y, 28) end
  elseif kind == "any_box" then
    dashedBox(x - 54, y - 34, 108, 68)
    col("piece", 0.35) ui.rr("fill", x - 44, y - 24, 88, 48, 5)
  elseif kind == "square" then
    if order.given then
      Chocolate.mini(order.given.rows, order.given.cols, x, y, 76, 76, { max = 38 })
    else
      col("piece") ui.rr("fill", x - 38, y - 38, 76, 76, 6)
    end
    col("coin") lg.setLineWidth(4) ui.rr("line", x - 38, y - 38, 76, 76, 6)
    lg.line(x - 8, y - 46, x + 8, y - 46) lg.line(x - 46, y - 8, x - 46, y + 8)
    lg.line(x - 8, y + 46, x + 8, y + 46) lg.line(x + 46, y - 8, x + 46, y + 8)
  elseif kind == "share" then
    local perRow = math.min(5, order.k)
    if order.k > 5 then perRow = math.ceil(order.k / 2) end
    local rows = math.ceil(order.k / perRow)
    for i = 0, order.k - 1 do
      local r = math.floor(i / perRow)
      local px, py = x + (i % perRow - (perRow - 1) / 2) * 33, y + (r - (rows - 1) / 2) * 40
      col("inkSoft") lg.circle("fill", px, py, 15.5) col("white") lg.circle("fill", px, py, 13.5)
      col("piece") ui.rr("fill", px - 8, py - 4, 16, 8, 2)
    end
  elseif kind == "different_box" then
    local w = Chocolate.mini(order.given.rows, order.given.cols, x - 42, y, 66, 66, { max = 16 })
    art.cross(x - 42 + w / 2 - 2, y - 30, 11)
    col("inkSoft") lg.polygon("fill", x + 2, y - 8, x + 14, y, x + 2, y + 8)
    dashedBox(x + 22, y - 28, 56, 56)
  elseif kind == "find_stick" then
    for i = -1, 1 do
      col("piece") ui.rr("fill", x - 70, y + i * 27 - 8, 100 + i * 24, 16, 4)
    end
    col("stick") lg.rectangle("fill", x - 24, y - 11, 13, 22, 2)
    col("ink") lg.setLineWidth(6) lg.line(x + 48, y + 26, x + 66, y + 46)
    lg.circle("line", x + 30, y + 6, 25) col("white", 0.35) lg.circle("fill", x + 30, y + 6, 22)
  elseif kind == "all_boxes" then
    dashedBox(x - 66, y - 34, 84, 28) dashedBox(x - 66, y + 4, 56, 38) dashedBox(x + 28, y - 34, 40, 76)
  elseif kind == "wrapped" then
    col("piece") ui.rr("fill", x - 46, y - 22, 92, 56, 6)
    col("cream") lg.rectangle("fill", x - 7, y - 22, 14, 56) lg.rectangle("fill", x - 46, y - 1, 92, 12)
    lg.setLineWidth(6) lg.ellipse("line", x - 14, y - 32, 13, 8) lg.ellipse("line", x + 14, y - 32, 13, 8)
    col("inkSoft") lg.setLineWidth(1.5) lg.rectangle("line", x - 7, y - 22, 14, 56) lg.rectangle("line", x - 46, y - 1, 92, 12)
    lg.ellipse("line", x - 14, y - 32, 16.5, 11.5) lg.ellipse("line", x + 14, y - 32, 16.5, 11.5)
  end
end

---------------------------------------------------------------------------
-- Decorations. draw(x, y) with no place given draws the shop version in position.
---------------------------------------------------------------------------
art.deco = {
  bunting = function(x, y, s)
    local names = { "loose", "stick", "stick_slab", "deep_slab", "white" }
    local n = x and 5 or 40
    at(x or 0, y or 0, s, function()
      for i = 0, n - 1 do
        local px = x and (i - 2.5) * 16 or i * 32
        local sag = x and math.abs(i - 2) * -3 or math.sin(i / 4 * math.pi) * 4 + 4
        col(names[i % 5 + 1])
        local w = x and 14 or 26
        lg.polygon("fill", px, sag, px + w, sag, px + w / 2, sag + w * 0.95)
      end
    end)
  end,
  plant = function(x, y, s)
    at(x or 1160, y or 166, s or 0.8, function()
      col("good") for i = -2, 2 do lg.push() lg.rotate(i * 0.42) lg.ellipse("fill", 0, -30, 7, 24) lg.pop() end
      col("loose") lg.polygon("fill", -17, -8, 17, -8, 12, 18, -12, 18)
    end)
  end,
  lamps = function(x, y, s)
    local list = x and { { x, y - 20 } } or { { 280, 0 }, { 675, 0 }, { 890, 0 } }
    for _, p in ipairs(list) do
      at(p[1], p[2], s, function()
        col("ink") lg.setLineWidth(2) lg.line(0, 0, 0, 20)
        col("glow", 0.25) lg.circle("fill", 0, 38, 22)
        col("stick_slab") lg.arc("fill", 0, 36, 17, math.pi, 2 * math.pi)
        col("glow") lg.circle("fill", 0, 38, 6)
      end)
    end
  end,
  teapot = function(x, y, s)
    at(x or 1010, y or 176, s or 0.6, function()
      col("stick_slab") lg.setLineWidth(6) lg.circle("line", 30, -4, 12)
      lg.polygon("fill", -22, 2, -44, -16, -38, -20, -18, -10)
      lg.ellipse("fill", 0, 0, 28, 20) col("cream") lg.ellipse("fill", 0, -17, 14, 4) lg.circle("fill", 0, -24, 4)
    end)
  end,
  hearts = function(x, y, s)
    local function heart(hx, hy, k)
      col("loose", x and 1 or 0.22)
      lg.circle("fill", hx - 5 * k, hy, 5.6 * k) lg.circle("fill", hx + 5 * k, hy, 5.6 * k)
      lg.polygon("fill", hx - 10 * k, hy + 2 * k, hx + 10 * k, hy + 2 * k, hx, hy + 14 * k)
    end
    if x then heart(x, y - 6, 2 * (s or 1)) return end
    for i = 0, 15 do heart(40 + i * 82, i % 2 == 0 and 56 or 112, 1) end
  end,
  cat = function(x, y, s)
    at(x or 1228, y or 164, s or 0.72, function()
      local blink = ui.time % 4 < 0.15
      col("ink") lg.ellipse("fill", 0, 8, 22, 18) lg.circle("fill", 0, -14, 15)
      lg.polygon("fill", -14, -20, -11, -36, -2, -27) lg.polygon("fill", 14, -20, 11, -36, 2, -27)
      lg.setLineWidth(6) lg.line(18, 18, 32, 12, 34 + math.sin(ui.time * 2) * 4, -4)
      col("stick") if not blink then lg.circle("fill", -6, -15, 3) lg.circle("fill", 6, -15, 3) end
      col("loose") lg.circle("fill", 0, -9, 2)
    end)
  end,
}

return art
