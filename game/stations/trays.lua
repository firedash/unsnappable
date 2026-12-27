-- Tray rack: 2, 3, 5 and 7 rows. Also the tally under a chocolate that is being tested, and
-- the remark that leads up to a stick's gold wrapper.
local tuning = require("data.tuning")
local strings = require("data.strings_en")
local numbers = require("core.numbers")
local progress = require("core.progress")
local ui = require("game.ui")
local art = require("game.art")
local lg = love.graphics

local trays = {}
local R = tuning.region.trays
local T = tuning.time

function trays.rect(r)
  local h = R[4] / #numbers.TRAYS
  for i, t in ipairs(numbers.TRAYS) do
    if t == r then return { R[1], R[2] + (i - 1) * h, R[3], h } end
  end
end

function trays.at(x, y)
  for _, r in ipairs(numbers.TRAYS) do
    if ui.inside(trays.rect(r), x, y) then return r end
  end
end

function trays.drop(shop, c, r)
  local result = numbers.mould(c.n, r)
  if result.kind == "too_big" then return shop:refuse(c) end
  local events = progress.recordTray(shop.records, c.n, r, c.rows)
  local rows = numbers.pour(c.n, c.rows, r)
  if rows then
    c.rows, c.cols = rows, c.n / rows
    shop.bench:goHome(c)
    shop.bench:stepAside(c)
    c:reshape(rows, "fit", true)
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
  for _, r in ipairs(numbers.TRAYS) do
    local b = trays.rect(r)
    local x, y = b[1] + 76, b[2] + b[4] / 2
    art.tray(r, x, y, 122, 100)
    ui.col("ink") ui.text(r, b[1] + 167, y + 20, 38)
    local mark = rec and rec.trays[r]
    if mark == "fit" then art.tick(b[1] + 167, y - 26, 19)
    elseif mark then art.cross(b[1] + 167, y - 26, 19)
    elseif rec and r > rec.n then -- longer than the chocolate, so there is nothing to try
      ui.col("wood", 0.72) lg.rectangle("fill", b[1] + 6, b[2] + 6, b[3] - 12, b[4] - 12)
    end
    if shop:targeted("tray", r) or shop:nudgeTray(r) or trays.counting(shop.remark) == r then ui.glow(b) end
  end
end

---------------------------------------------------------------------------
-- Tally and remark
---------------------------------------------------------------------------

local function chip(r, mark, x, y, s)
  ui.col("shadow", 0.2) ui.rr("fill", x - s / 2, y - s / 2 + 2, s, s, 8)
  ui.col(mark and "white" or "cream") ui.rr("fill", x - s / 2, y - s / 2, s, s, 8)
  ui.col(mark == "fit" and "good" or "inkSoft", mark and 1 or 0.45) lg.setLineWidth(2)
  ui.rr("line", x - s / 2, y - s / 2, s, s, 8)
  ui.col("ink", mark and 1 or 0.4) ui.text(r, x, y, s * 0.6)
  if mark == "fit" then art.tick(x + s * 0.42, y - s * 0.42, s * 0.27)
  elseif mark then art.cross(x + s * 0.42, y - s * 0.42, s * 0.27) end
end

-- The trays this number can be tried on, in order.
local function usable(n)
  local out = {}
  for _, r in ipairs(numbers.TRAYS) do if r <= n then out[#out + 1] = r end end
  return out
end

-- While a number is still being tested, its marks sit right under the chocolate.
function trays.drawTally(shop)
  local c = shop.focus
  if not c or c:busy() or shop.remark or (shop.drag and shop.drag.c == c) then return end
  local rec = shop.records[c.n]
  if rec.status ~= "seen" or next(rec.trays) == nil then return end
  local list, _, h = usable(c.n), c:bounds()
  for i, r in ipairs(list) do
    chip(r, rec.trays[r], c.x + (i - (#list + 1) / 2) * 44, c.y + h / 2 + 34, 34)
  end
end

-- remark = { n, t, gold }: marks pop in one by one, then the words, then the gold band.
function trays.goldAt(remark) return #usable(remark.n) * T.chip + T.gold end
function trays.remarkOver(remark) return remark.t > trays.goldAt(remark) + T.remark end

-- The tray whose mark is popping in now.
function trays.counting(remark)
  if not remark or remark.again then return nil end
  return usable(remark.n)[math.floor(remark.t / T.chip) + 1]
end

function trays.drawRemark(shop)
  local m = shop.remark
  if not m then return end
  local x, y, h = 620, 440, 40
  for _, c in ipairs(shop.bench.list) do
    if c.n == m.n then
      x, y = c.x, c.y
      h = select(2, c:bounds())
      break
    end
  end
  local w, ph = 470, 138
  local px = ui.clamp(x, 210 + w / 2, 1030 - w / 2)
  local py = y - h / 2 - 24 - ph
  if py < 210 then py = y + h / 2 + 36 end
  ui.panel(px - w / 2, py, w, ph, "cream", 18, m.gold and "stick" or "woodDark")
  local list = usable(m.n)
  for i, r in ipairs(list) do
    local age = m.again and 1 or (m.t - (i - 1) * T.chip) / 0.2
    if age > 0 then
      lg.push()
      lg.translate(px + (i - (#list + 1) / 2) * 54, py + 30)
      lg.scale(ui.ease(age) * (1 + 0.25 * math.max(0, 1 - math.abs(age - 1))))
      chip(r, "leftover", 0, 0, 38)
      lg.pop()
    end
  end
  if m.again or m.t > #list * T.chip then
    ui.col("ink") ui.text(strings.remarkTitle, px, py + 77, 34)
    ui.col("inkSoft") ui.text(strings.remark, px, py + 113, 19)
  end
  if m.gold then art.star(px - w / 2 + 40, py + 76, 20) art.star(px + w / 2 - 40, py + 76, 20) end
end

return trays
