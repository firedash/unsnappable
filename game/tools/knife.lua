-- Chef's Knife: a swipe across gives one line per row, a swipe down one line per column.
local audio = require("game.audio")
local Chocolate = require("game.chocolate")

local knife = {}

function knife.use(shop, c, across)
  if not c:isBox() then return shop:refuse(c) end
  local count, size = c.rows, c.cols
  if not across then count, size = c.cols, c.rows end
  local s = Chocolate.pieceSize(c.rows, c.cols)
  shop.bench:remove(c)
  for i = 1, count do
    local off = (i - (count + 1) / 2) * s
    shop:spawn(size, 1, c.x + (across and 0 or off), c.y + (across and off or 0))
  end
  audio.play("snap")
  shop:did("swipe")
end

return knife
