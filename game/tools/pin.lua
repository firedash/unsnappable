-- Rolling Pin: rolls a box to the next flatter box, and at last to a line.
local numbers = require("core.numbers")

local pin = {}

function pin.use(shop, c)
  if not c:isBox() then return shop:refuse(c) end
  c:reshape(numbers.nextFlatter(c.n, c.rows), "roll")
  shop.bench:goHome(c)
  shop.bench:stepAside(c)
  shop:did("swipe")
end

return pin
