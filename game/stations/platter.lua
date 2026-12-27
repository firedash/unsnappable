-- Sizzling Platter: two chocolates melt into one line.
local ui = require("game.ui")
local fx = require("game.fx")
local art = require("game.art")
local audio = require("game.audio")
local Chocolate = require("game.chocolate")

local platter = {}

function platter.drop(shop, c)
  local x, y = ui.center(shop.slots.platter)
  local first = shop.platter
  if not first then
    shop.bench:remove(c)
    shop.platter = c
    audio.play("sizzle")
    shop:did("platter")
    return
  end
  if first.n + c.n > shop.edition.top then return shop:refuse(c) end
  shop.bench:remove(c)
  shop.platter = nil
  audio.play("sizzle")
  fx.steam(x, y - 10, 14)
  shop:did("platter")
  shop:later(0.5, function() shop:spawn(first.n + c.n, 1, x, y) end)
end

-- Tapping a waiting chocolate takes it back.
function platter.tap(shop)
  local c = shop.platter
  if not c then return end
  shop.platter = nil
  c.x, c.y = ui.center(shop.slots.platter)
  shop.bench:put(c)
end

function platter.draw(shop, x, y)
  art.platter(x, y, 1)
  local c = shop.platter
  if c then
    Chocolate.mini(c.rows, c.cols, x, y + 4, 70, 40)
    Chocolate.tag(c.n, x + 34, y - 18, 15)
  end
end

return platter
