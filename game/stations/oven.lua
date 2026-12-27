-- Magic Oven: a line of a pieces and a dial k bake into a box of k rows by a columns.
local tuning = require("data.tuning")
local ui = require("game.ui")
local fx = require("game.fx")
local art = require("game.art")
local audio = require("game.audio")

local oven = {}

function oven.drop(shop, c)
  local k, a = shop.dial, c.n
  if c.rows ~= 1 or a < 2 or a * k > shop.edition.top then return shop:refuse(c) end
  local x, y = ui.center(shop.slots.oven)
  shop.bench:remove(c)
  audio.play("bake")
  shop.ovenHot = 0.7
  fx.steam(x, y - 30, 10)
  shop:did("oven", k)
  shop:later(0.6, function() shop:spawn(a * k, k, x, y) end)
end

function oven.turn(shop, by)
  local k = ui.clamp(shop.dial + by, tuning.oven.min, tuning.oven.max)
  audio.play(k == shop.dial and "refuse" or "fit")
  shop.dial = k
end

function oven.draw(shop, x, y) art.oven(x, y, 1, shop.dial, shop.ovenHot > 0) end

function oven.drawButton(x, y, plus)
  ui.col("shadow", 0.2) love.graphics.circle("fill", x, y + 4, 34)
  ui.col("cream") love.graphics.circle("fill", x, y, 34)
  ui.col("ember")
  ui.rr("fill", x - 18, y - 5, 36, 10, 4)
  if plus then ui.rr("fill", x - 5, y - 18, 10, 36, 4) end
end

return oven
