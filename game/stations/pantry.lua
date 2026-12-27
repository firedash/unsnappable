-- Pantry: an endless supply of every revealed stick.
local tuning = require("data.tuning")
local progress = require("core.progress")
local ui = require("game.ui")
local art = require("game.art")
local audio = require("game.audio")
local Chocolate = require("game.chocolate")
local lg = love.graphics

local pantry = {}
local P = tuning.region.pantry
local COLS = 7

function pantry.tap(shop)
  shop.pantryOpen = not shop.pantryOpen
  audio.play("fit")
end

function pantry.cell(shop, i)
  local w, h = (P[3] - 16) / COLS, (P[4] - 16) / 4
  return { P[1] + 8 + ((i - 1) % COLS) * w, P[2] + 8 + math.floor((i - 1) / COLS) * h, w, h }
end

function pantry.cellOf(shop, n)
  for i, p in ipairs(progress.pantry(shop.records)) do
    if p == n then return pantry.cell(shop, i) end
  end
end

-- A press while the pantry is open. Taking a stick closes the door again.
function pantry.press(shop, x, y)
  for i, p in ipairs(progress.pantry(shop.records)) do
    local b = pantry.cell(shop, i)
    if ui.inside(b, x, y) then
      shop.pantryOpen = false
      if #shop.bench.list >= tuning.pantryLimit then audio.play("refuse") return end
      local cx, cy = ui.center(b)
      shop:spawn(p, 1, cx, cy)
      audio.play("snap")
      shop:did("pantry", p)
      return
    end
  end
  if not ui.inside(P, x, y) then pantry.tap(shop) end
end

function pantry.draw(shop, x, y) art.pantry(x, y, 1, shop.pantryOpen) end

function pantry.drawPanel(shop)
  if not shop.pantryOpen then return end
  ui.panel(P[1], P[2], P[3], P[4], "cream", 16, "woodDark")
  for i, p in ipairs(progress.pantry(shop.records)) do
    local b = pantry.cell(shop, i)
    local x, y = ui.center(b)
    ui.col("wallStripe") ui.rr("fill", b[1] + 4, b[2] + 4, b[3] - 8, b[4] - 8, 10)
    Chocolate.mini(1, p, x, y + 24, b[3] - 20, 18, { family = "stick", max = 18 })
    ui.col("ink") ui.text(p, x, y - 16, 34)
  end
  lg.setColor(1, 1, 1)
end

return pantry
