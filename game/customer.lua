-- The customer, the order bubble, the serving spot, the bell and hints.
local tuning = require("data.tuning")
local looks = require("data.customers")
local strings = require("data.strings_en")
local numbers = require("core.numbers")
local progress = require("core.progress")
local orders = require("core.orders")
local ui = require("game.ui")
local art = require("game.art")
local audio = require("game.audio")
local Chocolate = require("game.chocolate")
local lg = love.graphics
local col = ui.col
local R = tuning.region

local Customer = {}
Customer.__index = Customer

function Customer.new(shop, order)
  local data = looks[order.customer]
  return setmetatable({
    shop = shop, order = order, data = data, says = Customer.line(order),
    look = data.looks[(shop.run.served + shop.run.index) % #data.looks + 1],
    x = -220, mood = "idle", moodT = 0,
    waiting = {},   -- chocolates on the serving spot, for share
    sketches = {},  -- boxes shown so far, for all_boxes
    misses = 0, ghostT = 0, hidingT = 0, bellT = 0,
  }, Customer)
end

function Customer:thank(caught)
  local list = caught and strings.caught or strings.thanks
  self.thanks = list[love.math.random(#list)]
end

function Customer:feel(mood, time) self.mood, self.moodT = mood, time or 1 end

---------------------------------------------------------------------------
-- Serving
---------------------------------------------------------------------------

-- One right answer to show as a ghost. A wrapped order never shows the wrapper itself.
function Customer:ghost()
  if self.order.kind == "wrapped" then
    local need = progress.nextToTest(self.shop.records, self.order.n)
    local n = need or self.order.n
    return { { n = n, rows = 1, cols = n } }
  end
  return orders.answer(self.order, self.sketches)
end

function Customer:hinting() return self.misses >= tuning.missesBeforeHint end

function Customer:bellGlows()
  return self:hinting() and self.shop.run.unlocked.bell and self:ghost() == nil
end

function Customer:miss()
  self.misses = self.misses + 1
  self:feel("hm", 1.2)
  audio.play("serve_retry")
end

function Customer:serve(c)
  local shop, order = self.shop, self.order
  local records = shop.records

  if order.kind == "share" then
    shop.bench:remove(c)
    self.waiting[#self.waiting + 1] = c
    audio.play("fit")
    if #self.waiting < order.k then return end
    local served = {}
    for i, w in ipairs(self.waiting) do served[i] = w:shape() end
    if orders.check(order, served, false, records).ok then return shop:finish(false) end
    self:handBack()
    return self:miss()
  end

  if order.kind == "all_boxes" then
    local served = {}
    for i, s in ipairs(self.sketches) do served[i] = s end
    served[#served + 1] = c:shape()
    shop.bench:goHome(c)
    if orders.check(order, served, false, records).reason == "incomplete" then
      self.sketches = served
      self.hidingT = 0
      self:feel("cheer", 0.7)
      audio.play("snap")
    else
      self:miss()
    end
    return
  end

  local result = orders.check(order, { c:shape() }, false, records)
  if result.ok then
    shop.bench:remove(c)
    self.handed = c
    return shop:finish(false)
  end
  shop.bench:goHome(c)
  self:miss()
  if result.reason == "not_a_stick" and not c:isBox() then
    c:fold(numbers.boxes(c.n)[1].rows) -- the Stick Collector shows why
  end
end

-- Chocolates waiting on the spot go back to the bench.
function Customer:handBack()
  for _, w in ipairs(self.waiting) do
    w.x, w.y = ui.center(R.spot)
    self.shop.bench:put(w)
  end
  self.waiting = {}
end

function Customer:ring()
  self.bellT = 1
  audio.play("bell")
  local result = orders.check(self.order, self.sketches, true, self.shop.records)
  if result.ok then return self.shop:finish(true) end
  if result.reason == "incomplete" then
    self.hidingT = tuning.time.ghost
  else
    self.ghostT = tuning.time.ghost
  end
  self:feel("hm", 1)
end

function Customer:update(dt)
  self.moodT = self.moodT - dt
  if self.moodT <= 0 then self.mood = "idle" end
  self.ghostT = math.max(0, self.ghostT - dt)
  self.hidingT = math.max(0, self.hidingT - dt)
  self.bellT = math.max(0, self.bellT - dt)
end

---------------------------------------------------------------------------
-- Drawing
---------------------------------------------------------------------------

local function person(look, x, y, s, mood, phase)
  lg.push() lg.translate(x, y) lg.scale(s)
  local bob = math.sin(ui.time * 2 + phase) * 1.5
  if mood == "cheer" then bob = -math.abs(math.sin(ui.time * 9 + phase)) * 13
  elseif mood == "laugh" then bob = math.sin(ui.time * 26) * 2.5 end
  lg.translate(0, bob)
  -- body and arms
  col(look.top) ui.rr("fill", -42, 32, 84, 72, 26)
  if mood == "cheer" then
    lg.setLineWidth(15) lg.line(-34, 50, -54, 16) lg.line(34, 50, 54, 16)
    col(look.skin) lg.circle("fill", -55, 12, 9) lg.circle("fill", 55, 12, 9)
  end
  col("white", 0.22) ui.rr("fill", -8, 34, 16, 70, 5)
  -- hair behind, head
  col(look.hair)
  if look.hat == "bun" then lg.circle("fill", 0, -44, 15) end
  lg.circle("fill", 0, -8, 37)
  col(look.skin) lg.ellipse("fill", 0, 2, 32, 32)
  lg.circle("fill", -32, 4, 6) lg.circle("fill", 32, 4, 6)
  col(look.hair) lg.arc("fill", 0, -6, 34, math.pi * 1.06, math.pi * 1.94)
  -- eyes
  col("ink")
  if mood == "laugh" or mood == "cheer" then
    lg.setLineWidth(3.5)
    lg.arc("line", "open", -12, 5, 5, math.pi, 2 * math.pi) lg.arc("line", "open", 12, 5, 5, math.pi, 2 * math.pi)
  elseif (ui.time + phase) % 3.7 < 0.12 then
    lg.setLineWidth(3) lg.line(-16, 4, -8, 4) lg.line(8, 4, 16, 4)
  else
    lg.circle("fill", -12, 3, 4) lg.circle("fill", 12, 3, 4)
  end
  col("loose", 0.25) lg.circle("fill", -20, 13, 6) lg.circle("fill", 20, 13, 6)
  -- mouth
  col("ink") lg.setLineWidth(3)
  if mood == "cheer" or mood == "laugh" then lg.arc("fill", 0, 14, 10, 0, math.pi)
  elseif mood == "hm" then lg.line(-6, 19, 6, 17)
  else lg.arc("line", "open", 0, 11, 9, math.pi * 0.15, math.pi * 0.85) end
  -- hats
  local hat = look.hat
  if hat == "tophat" then
    col("ink") lg.rectangle("fill", -40, -32, 80, 8, 3) lg.rectangle("fill", -25, -68, 50, 38, 3)
    col("stick") lg.rectangle("fill", -25, -40, 50, 8)
  elseif hat == "tiara" then
    col("coin") lg.polygon("fill", -26, -26, -28, -46, -14, -34, 0, -52, 14, -34, 28, -46, 26, -26)
    col("loose") lg.circle("fill", 0, -36, 4)
  elseif hat == "beanie" then
    col("stick_slab") lg.arc("fill", 0, -14, 36, math.pi, 2 * math.pi) lg.circle("fill", 0, -51, 8)
    col("cream") ui.rr("fill", -37, -22, 74, 11, 5)
  elseif hat == "cap" or hat == "peaked" then
    col(hat == "cap" and "good" or look.top) lg.arc("fill", 0, -14, 35, math.pi, 2 * math.pi)
    ui.rr("fill", hat == "cap" and 0 or -40, -18, hat == "cap" and 52 or 80, 8, 4)
    if hat == "peaked" then col("coin") lg.circle("fill", 0, -32, 6) end
  elseif hat == "beret" then
    col("loose") lg.ellipse("fill", -8, -32, 36, 15) lg.circle("fill", -10, -48, 4)
  elseif hat == "party" then
    col("stick_slab") lg.polygon("fill", -18, -28, 18, -28, 0, -72)
    col("stick") lg.circle("fill", 0, -72, 7) lg.circle("fill", -4, -38, 4) lg.circle("fill", 5, -48, 3)
  elseif hat == "jester" then
    col("deep_slab") lg.polygon("fill", -34, -16, 0, -36, -52, -48)
    col("loose") lg.polygon("fill", 34, -16, 0, -36, 52, -48)
    col("good") lg.polygon("fill", -20, -24, 20, -24, 0, -66)
    col("coin") for _, p in ipairs({ { -52, -48 }, { 52, -48 }, { 0, -66 } }) do lg.circle("fill", p[1], p[2], 6) end
  elseif hat == "tuft" then
    lg.setLineWidth(6) col(look.hair) lg.line(-6, -38, -10, -54) lg.line(4, -38, 6, -57)
  end
  if look.monocle then
    col("coin") lg.setLineWidth(2.5) lg.circle("line", 12, 3, 10) lg.line(20, 10, 24, 36)
  end
  lg.pop()
end

local function pick(list) return list[love.math.random(#list)] end

-- One line for this customer and order kind, with the order's numbers filled in.
function Customer.line(order)
  local own = strings.say[order.customer]
  local list = own and own[order.kind] or strings.say.any[order.kind]
  return (pick(list):gsub("{(%w+)}", function(k) return tostring(order[k]) end))
end

local function bubbleShape()
  local x, y, w, h = R.bubble[1], R.bubble[2], R.bubble[3], R.bubble[4]
  col("shadow", 0.15) ui.rr("fill", x, y + 4, w, h, 22)
  col("white")
  lg.polygon("fill", x + 6, 92, x + 6, 126, x - 24, 118)
  ui.rr("fill", x, y, w, h, 22)
  return x, y, w, h
end

-- What the customer says while the coin drops.
function Customer:drawThanks()
  if not self.thanks or self.mood == "idle" then return end
  local x, y, w, h = bubbleShape()
  col("ink") ui.paraCenter(self.thanks, x + w / 2, y + h / 2, w - 40, 30)
end

function Customer:drawBubble()
  local order = self.order
  local x, y, w = bubbleShape()
  local cy = y + 60
  local iconX
  if order.kind == "find_stick" then
    iconX = x + (self:hinting() and 120 or w / 2)
  else
    col("ink") ui.text(order.n, x + 62, cy, order.n == 100 and 50 or 62)
    iconX = x + 196
  end
  if order.kind == "rows" then iconX = iconX + 14 end
  lg.push() lg.translate(iconX, cy) lg.scale(0.9)
  art.order(order, 0, 0)
  lg.pop()
  col("ink") ui.paraCenter(self.says, x + w / 2, y + 142, w - 26, 17)

  -- Right side: ghost of an answer, "one is still hiding", or the boxes shown so far.
  local gx, gw = x + 321, 96
  if self.hidingT > 0 then
    local peek = math.abs(math.sin(self.hidingT * 4)) * 14
    Chocolate.mini(2, 3, gx, cy - 8 - peek, 54, 36, { max = 18 })
    col("cloth") ui.rr("fill", gx - 38, cy, 76, 42, 6)
    col("clothDark") lg.setLineWidth(3) for i = -1, 1 do lg.line(gx + i * 20, cy + 6, gx + i * 20, cy + 38) end
    col("ink") ui.text("?", gx, cy + 20, 26)
  elseif self.ghostT > 0 or self:hinting() then
    local g = self:ghost()
    if g then
      local a = 0.75 + 0.25 * math.sin(ui.time * 4)
      local show = math.min(#g, 6)
      for i = 1, show do
        Chocolate.mini(g[i].rows, g[i].cols, gx, cy + (i - (show + 1) / 2) * 17, gw, show > 1 and 13 or 84, { ghost = true, alpha = a })
      end
      if g[1].n ~= order.n and show < 4 then col("ink", a) ui.text(g[1].n, gx, cy + show * 9 + 14, 20) end
    end
  elseif #self.sketches > 0 then
    local n = #self.sketches
    for i, s in ipairs(self.sketches) do
      local cell = math.min(40, 108 / n)
      Chocolate.mini(math.min(s.rows, s.cols), math.max(s.rows, s.cols), gx, cy + (i - (n + 1) / 2) * cell, gw, cell - 5, { max = 12 })
    end
  end
end

function Customer:draw()
  local mood = self.moodT > 0 and self.mood or "idle"
  if self.data.pair then
    person(self.look, self.x - 40, 98, 0.84, mood, 0)
    person(self.look, self.x + 40, 98, 0.84, mood, 1.3)
  else
    person(self.look, self.x, 92, 1, mood, 0)
  end
end

function Customer:drawSpot()
  local n = #self.waiting
  local x, y = ui.center(R.spot)
  if self.handed then
    Chocolate.mini(self.handed.rows, self.handed.cols, x, y, 150, 70,
      { family = progress.isRevealed(self.shop.records, self.handed.n) and numbers.family(self.handed.n) or nil })
  end
  for i, c in ipairs(self.waiting) do
    local cell = math.min(26, 90 / math.max(1, self.order.k))
    Chocolate.mini(c.rows, c.cols, x, y - 6 + (i - (n + 1) / 2) * cell, 150, cell - 3, { max = 20 })
  end
end

return Customer
