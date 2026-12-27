-- Tray rack: drop a chocolate on a tray with r rows.
local tuning = require("data.tuning")
local numbers = require("core.numbers")
local progress = require("core.progress")
local ui = require("game.ui")
local art = require("game.art")
local lg = love.graphics

local trays = {}
local R = tuning.region.trays

function trays.rect(shop, r)
  local count = shop.edition.maxTray - 1
  local h = math.min(150, R[4] / math.ceil(count / 2))
  local i = r - 2
  return { R[1] + (i % 2) * 100, R[2] + math.floor(i / 2) * h, 100, h }
end

function trays.at(shop, x, y)
  for r = 2, shop.edition.maxTray do
    if ui.inside(trays.rect(shop, r), x, y) then return r end
  end
end

function trays.drop(shop, c, r)
  local result = numbers.mould(c.n, r)
  if result.kind == "too_big" then return shop:refuse(c) end
  local events = progress.recordTray(shop.records, c.n, r, shop.run.unlocked.smart_trays)
  if result.kind == "fit" then
    c.rows, c.cols = result.rows, result.cols
    shop.bench:goHome(c)
    c:reshape(r, "fit", true)
  else
    shop.bench:makeRoom(c, r)
    if result.kind == "leftover" then c:leftover(r, result.leftover) else c:standsUp() end
  end
  shop:apply(events)
  shop:did("tray", r)
end

function trays.draw(shop)
  ui.col("woodDark") lg.rectangle("fill", R[1], R[2], R[3], R[4])
  ui.col("wood") lg.rectangle("fill", R[1] + 4, R[2] + 4, R[3] - 8, R[4] - 8, 6)
  local rec = shop.focus and shop.records[shop.focus.n]
  for r = 2, shop.edition.maxTray do
    local b = trays.rect(shop, r)
    local x, y = ui.center(b)
    local h = math.min(b[4] - 22, 96)
    art.tray(r, x, y, 82, h)
    ui.col("cream") lg.circle("fill", x + 32, y + h / 2 - 5, 13)
    ui.col("ink") ui.text(r, x + 32, y + h / 2 - 5, 17)
    local mark = rec and rec.trays[r]
    if mark == "fit" then art.tick(x + 32, y - h / 2 + 6, 13)
    elseif mark then art.cross(x + 32, y - h / 2 + 6, 13) end
    if shop:targeted("tray", r) or shop:nudgeTray(r) then ui.glow(b) end
  end
end

return trays
