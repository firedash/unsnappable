-- The shop: all play happens here.
local tuning = require("data.tuning")
local strings = require("data.strings_en")
local editions = require("data.editions")
local customers = require("data.customers")
local numbers = require("core.numbers")
local progress = require("core.progress")
local orders = require("core.orders")
local chapters = require("core.chapters")
local ui = require("game.ui")
local fx = require("game.fx")
local art = require("game.art")
local audio = require("game.audio")
local Bench = require("game.bench")
local Chocolate = require("game.chocolate")
local Customer = require("game.customer")
local trays = require("game.stations.trays")
local platter = require("game.stations.platter")
local oven = require("game.stations.oven")
local pull = require("game.stations.pullapart")
local pantry = require("game.stations.pantry")
local tools = { knife = require("game.tools.knife"), pin = require("game.tools.pin") }
local lg = love.graphics
local R, T = tuning.region, tuning.time

local Shop = {}
local app

local slots = {}
for id, s in pairs(tuning.slots) do
  local w = R.wall
  slots[id] = { w[1] + (s[1] - 1) * 120, w[2] + (s[2] - 1) * 104, 120, 104 }
end
-- What must be unlocked before a slot appears.
local NEEDS = { oven = "oven", minus = "oven", plus = "oven", platter = "platter", pullapart = "pullapart",
  lever = "pullapart", knife = "knife", pin = "pin", pantry = "pantry" }

---------------------------------------------------------------------------
-- Life cycle
---------------------------------------------------------------------------

function Shop:enter(editionId)
  app = require("game.app")
  self.slots = slots
  self.edition = editions[editionId]
  self.slot = app.save[editionId]
  app.save.edition = editionId
  self.records = self.slot.records
  self.timers, self.reveals, self.flipT = {}, {}, 0
  self.fresh = {}              -- cards that flip next time the Window opens
  self.dial, self.ovenHot, self.leverT = 2, 0, 0
  self:startChapter()
end

function Shop:startChapter()
  local s = self.slot
  self.run = chapters.start(self.edition, s.chapter,
    { served = s.ordersServed, lastN = s.lastN, courier = s.courier, pairsDone = s.pairsDone })
  self:nextOrder()
end

function Shop:store()
  local s, run = self.slot, self.run
  s.ordersServed, s.lastN, s.courier, s.pairsDone = run.served, run.lastN, run.courier, run.pairsDone
  app.saveNow()
end

-- What customers have said so far, in both editions.
function Shop:memory() return app.save.said end

function Shop:later(time, f) self.timers[#self.timers + 1] = { t = time, f = f } end

function Shop:nextOrder()
  self.phase = "arriving"
  self.bench = Bench.new(self.records)
  self.platter, self.pull, self.pantryOpen, self.held, self.drag, self.focus = nil, nil, false, nil, nil, nil
  self.timers, self.remark = {}, nil
  local run = self.run
  local order = orders.generate(run, self.records, love.math.random)
  self.customer = Customer.new(self, order)
  app.saveNow() -- so that a line heard just before the game is closed does not come back
  fx.tween(self.customer, 0.6, { x = R.customer[1] + R.customer[3] / 2 }, function()
    self:deliver()
    self.phase = "play"
  end)
  local steps
  if run.served == 0 then steps = run.hand end
  if run.handOrder and run.served + 1 == run.handOrder then steps = run.handLater end
  self.hand = steps and #steps > 0 and { steps = steps, i = 1, t = 0 } or nil
end

-- Bring the chocolate that comes with the order. Returns false when the player makes it.
function Shop:deliver()
  local list = orders.arrivals(self.customer.order, self.run.supply)
  for i, a in ipairs(list) do
    self:spawn(a.n, a.rows, R.customer[1] + 90, 120 + i * 20)
  end
  return #list > 0
end

function Shop:redeliver()
  if self.hand then self.hand.t = 0 end
  if #orders.arrivals(self.customer.order, self.run.supply) == 0 then return end
  self.customer.waiting = {}
  self.platter, self.focus, self.timers = nil, nil, {}
  if self.pull then pull.close(self) end
  self.bench:sweep(ui.center(slots.pot))
  self:deliver()
  audio.play("snap")
end

-- The order is done.
function Shop:finish(rang)
  local cust, run = self.customer, self.run
  local order = cust.order
  local impossible = not orders.canBeDone(order)
  local coins = orders.coins(order, rang, customers[order.customer].pays)
  self.phase = "leaving"
  self.held, self.drag, self.hand, self.pantryOpen = nil, nil, nil, false
  cust.misses = 0
  cust:feel(impossible and "laugh" or "cheer", T.cheer)
  cust:thank(impossible)
  audio.play("serve_ok")
  self.shownCoins = self.slot.coins
  self.slot.coins = self.slot.coins + coins
  local jx, jy = ui.center(R.jar)
  for i = 1, coins do
    fx.coin(R.customer[1] + 90, 70, jx, jy, 0.25 + i * 0.25, function()
      self.shownCoins = math.min(self.slot.coins, (self.shownCoins or 0) + 1)
      audio.play("coin")
    end)
  end
  chapters.finishOrder(run, order)
  local complete = chapters.isComplete(run, self.records)
  if complete then
    self.slot.chapter = run.index + 1
    run.served, run.lastN, run.courier, run.pairsDone = 0, order.n, {}, 0
  end
  self:store()
  self.timers = {}
  self:later(T.cheer, function()
    if self.pull then pull.close(self) end
    self.platter = nil
    self.bench:sweep(ui.center(slots.pot))
    fx.tween(cust, T.leave, { x = -220 }, function()
      if complete then self:celebrate() else self:nextOrder() end
    end)
  end)
end

function Shop:celebrate()
  self.phase = "chapter"
  self.party = 0
  audio.play("reveal")
  fx.burst(640, 330, 60, { "stick", "stick_slab", "deep_slab", "loose", "good" }, 420)
  self:later(T.chapter, function() self:endParty() end)
end

function Shop:endParty()
  self.timers = {}
  self:startChapter()
end

---------------------------------------------------------------------------
-- What stations and tools call
---------------------------------------------------------------------------

function Shop:spawn(n, rows, x, y)
  self:apply(progress.see(self.records, n))
  local c = self.bench:spawn(n, rows, x, y)
  self.focus = c
  return c
end

function Shop:refuse(c)
  self.bench:goHome(c)
  c:wiggle()
  audio.play("refuse")
end

function Shop:apply(events)
  local any = false
  for _, e in ipairs(events) do
    if e.type == "revealed" then
      self.reveals[#self.reveals + 1] = e
      self.fresh[e.n] = true
      if e.family == "stick" then
        for _, c in ipairs(self.bench.list) do if c.n == e.n then c:holdWrap(true) end end
      end
      any = true
    end
  end
  if any then self:store() end
end

-- Say again why a gold bar is gold: when it is tapped, or refuses to be pulled apart.
function Shop:remind(c)
  if not self.remark and numbers.isPrime(c.n) and progress.isRevealed(self.records, c.n) then
    self.remark = { n = c.n, t = trays.goldAt(c), gold = true, again = true }
  end
end

-- The player did something the pulsing hand was showing.
function Shop:did(action, arg)
  local h = self.hand
  if not h then return end
  local step = h.steps[h.i]
  if step[1] == action and (step[2] == nil or step[2] == arg) then
    h.i, h.t = h.i + 1, 0
    if not h.steps[h.i] then self.hand = nil end
  end
end

-- After two misses on a wrapped order, the trays still to try glow.
function Shop:nudgeTray(r)
  local cust = self.customer
  if not cust or self.phase ~= "play" or cust.order.kind ~= "wrapped" or not cust:hinting() then return false end
  local n = progress.nextToTest(self.records, cust.order.n) or cust.order.n
  local rec = self.records[n]
  if rec.status == "boxed" or rec.status == "revealed" or rec.trays[r] then return false end
  for _, q in ipairs(numbers.requiredTrays(n)) do if q == r then return true end end
  return false
end

function Shop:nudgePull()
  local cust = self.customer
  if not cust or self.phase ~= "play" or cust.order.kind ~= "wrapped" or not cust:hinting() then return false end
  local rec = self.records[cust.order.n]
  return rec.status == "boxed" and not rec.pulled
end

---------------------------------------------------------------------------
-- Pointer
---------------------------------------------------------------------------

function Shop:hasSlot(id) return NEEDS[id] == nil or self.run.unlocked[NEEDS[id]] == true end

function Shop:slotAt(x, y)
  for id, b in pairs(slots) do
    if self:hasSlot(id) and ui.inside(b, x, y) then return id end
  end
end

-- What a dragged chocolate would land on.
function Shop:targetAt(x, y)
  local r = trays.at(x, y)
  if r then return "tray", r end
  if ui.inside(R.spot, x, y) then return "spot" end
  local id = self:slotAt(x, y)
  if id == "minus" or id == "plus" then id = "oven" end
  if id == "lever" then id = "pullapart" end
  if id == "oven" or id == "platter" or id == "pullapart" or id == "pot" then return id end
  if self.bench:contains(x, y) then return "bench" end
end

function Shop:targeted(kind, r)
  local d = self.drag
  if not d then return false end
  local k, q = self:targetAt(d.px, d.py)
  return k == kind and q == r
end

function Shop:press(x, y)
  if self.shelf then return self:pressShelf(x, y) end
  if ui.inside(R.home, x, y) then return app.go("title") end
  if ui.inside(R.window, x, y) then return app.push("window", self) end
  if self.phase == "chapter" then if self.party > 0.6 then self:endParty() end return end
  if ui.inside(R.jar, x, y) then self.shelf = true return end
  if self.phase ~= "play" then return end
  if self.pantryOpen then return pantry.press(self, x, y) end

  if self.run.unlocked.bell and ui.inside(R.bell, x, y) then self:did("bell") return self.customer:ring() end
  if ui.inside(R.bubble, x, y) then return self:redeliver() end
  if ui.inside(R.spot, x, y) then return self.customer:handBack() end

  local id = self:slotAt(x, y)
  if id == "knife" or id == "pin" then
    self.held = self.held ~= id and id or nil
    audio.play("fit")
    if self.held then self:did("tool", id) end
  elseif id == "minus" then oven.turn(self, -1)
  elseif id == "plus" then oven.turn(self, 1)
  elseif id == "lever" then pull.lever(self)
  elseif id == "platter" then platter.tap(self)
  elseif id == "pantry" then pantry.tap(self)
  elseif self.bench:contains(x, y) then
    if self.held then
      self.swipe = { x0 = x, y0 = y, x = x, y = y, trail = {} }
      return
    end
    local c
    if self.pull and ui.inside(R.drawer, x, y) then
      c = pull.take(self, x, y)
      if c then
        fx.tween(c, 0.01, { x = c.x, y = c.y })
        c.homeX, c.homeY = self.bench:freeSpot(select(1, c:bounds()), 44, c)
        self:startDrag(c, x, y)
      end
      return
    end
    c = self.bench:at(x, y)
    if c and not c:busy() then self:startDrag(c, x, y) end
  end
end

function Shop:startDrag(c, x, y)
  self.bench:toFront(c)
  self.drag = { c = c, dx = c.x - x, dy = c.y - y, px = x, py = y, x0 = x, y0 = y }
  self.focus = c
end

function Shop:move(x, y)
  if self.drag then
    self.drag.px, self.drag.py = x, y
  elseif self.swipe then
    self.swipe.x, self.swipe.y = x, y
    table.insert(self.swipe.trail, x) table.insert(self.swipe.trail, y)
  end
end

function Shop:release(x, y)
  local s = self.swipe
  if s then
    self.swipe = nil
    self:useTool(s, x, y)
    return
  end
  local d = self.drag
  if not d then return end
  self.drag = nil
  local c = d.c
  if not self.bench:has(c) then return end
  local kind, r = self:targetAt(x, y)
  if self.phase ~= "play" then kind = nil end
  if kind == "tray" then trays.drop(self, c, r)
  elseif kind == "spot" then self:did("serve") self.customer:serve(c)
  elseif kind == "oven" then oven.drop(self, c)
  elseif kind == "platter" then platter.drop(self, c)
  elseif kind == "pullapart" then pull.drop(self, c)
  elseif kind == "pot" then
    self.bench:remove(c)
    if self.focus == c then self.focus = nil end
    audio.play("sizzle")
    local px, py = ui.center(slots.pot)
    fx.steam(px, py - 10, 6)
  else
    if kind == "bench" then
      local w, h = c:bounds()
      c.homeX, c.homeY = self.bench:clamp(x + d.dx, y + d.dy, w, h)
      if math.abs(x - d.x0) + math.abs(y - d.y0) < tuning.tap then self:remind(c) end
    end
    self.bench:goHome(c)
  end
end

function Shop:useTool(s, x, y)
  local dx, dy = x - s.x0, y - s.y0
  if math.abs(dx) + math.abs(dy) < tuning.swipe then return end
  -- The chocolate the swipe crossed: look from the middle of the stroke outward.
  local c
  for _, p in ipairs({ 0.5, 0.35, 0.65, 0.2, 0.8, 0, 1 }) do
    c = self.bench:at(s.x0 + dx * p, s.y0 + dy * p)
    if c then break end
  end
  if not c or c:busy() then return end
  self.focus = c
  tools[self.held].use(self, c, math.abs(dx) >= math.abs(dy))
end

---------------------------------------------------------------------------
-- Update
---------------------------------------------------------------------------

-- The wrapper goes on, the chime plays and the Window button flips.
function Shop:wrapUp(e)
  for _, c in ipairs(self.bench.list) do
    if c.n == e.n then
      c:holdWrap(false)
      fx.burst(c.x, c.y, 18, { e.family, "glow", "white" })
    end
  end
  self.flipN, self.flipT = e.n, 1.4
  audio.play("reveal")
  local x, y = ui.center(R.window)
  fx.burst(x, y, 12, { "stick", "glow" }, 150)
end

-- Reveals wait until the pieces have settled. A stick first gets its remark: every tray it
-- missed on is counted off, and only then does the gold band go on.
function Shop:updateReveals(dt)
  local m = self.remark
  if m then
    local before = trays.counting(m)
    m.t = m.t + dt
    local now = trays.counting(m)
    if now and now ~= before then audio.play("fit") end
    if not m.gold and m.t >= trays.goldAt(m) then
      m.gold = true
      self:wrapUp(m.event)
    end
    if trays.remarkOver(m) then self.remark = nil end
    if self.remark and not m.gold then return end
  end
  if #self.reveals == 0 or self.bench:busy() then return end
  local e = table.remove(self.reveals, 1)
  if e.family == "stick" then
    self.remark = { n = e.n, t = 0, event = e }
    audio.play("fit")
  else
    self:wrapUp(e)
  end
end

function Shop:update(dt)
  for i = #self.timers, 1, -1 do self.timers[i].t = self.timers[i].t - dt end
  local due = {}
  for i = #self.timers, 1, -1 do
    if self.timers[i].t <= 0 then due[#due + 1] = table.remove(self.timers, i).f end
  end
  for _, f in ipairs(due) do f() end

  self.bench:update(dt)
  self.customer:update(dt)
  pull.update(self, dt)
  self.ovenHot = math.max(0, self.ovenHot - dt)
  self.flipT = math.max(0, self.flipT - dt)
  if self.phase == "chapter" then self.party = self.party + dt end
  if self.focus and not self.bench:has(self.focus) then self.focus = nil end
  if not self.focus and #self.bench.list == 1 then self.focus = self.bench.list[1] end

  local d = self.drag
  if d then
    local c = d.c
    local w, h = c:bounds()
    local want = self.bench:contains(d.px, d.py) and 1 or math.min(1, 150 / math.max(w, h))
    c.scale = c.scale + (want - c.scale) * math.min(1, dt * 14)
    c.x, c.y = d.px + d.dx * c.scale, d.py + d.dy * c.scale
  end

  self:updateReveals(dt)

  if self.hand and self.phase == "play" and not self.drag then self.hand.t = self.hand.t + dt end
end

---------------------------------------------------------------------------
-- Drawing
---------------------------------------------------------------------------

function Shop:drawCounter()
  ui.col("wall") lg.rectangle("fill", 0, 0, 1280, 200)
  ui.col("wallStripe") for i = 0, 15 do lg.rectangle("fill", i * 80, 0, 40, 200) end
  local own = self.slot.decorations
  if own.hearts then art.deco.hearts() end
  if own.lamps then art.deco.lamps() end
  if own.bunting then art.deco.bunting() end
  self.customer:draw()
  ui.col("woodDark") lg.rectangle("fill", 0, 176, 1280, 26)
  ui.col("woodLight") lg.rectangle("fill", 0, 176, 1280, 9)
  if own.cat then art.deco.cat() end
  if own.teapot then art.deco.teapot() end
  if own.plant then art.deco.plant() end

  -- serving spot
  local x, y = ui.center(R.spot)
  ui.col("shadow", 0.2) lg.ellipse("fill", x, y + 56, 86, 10)
  ui.col("metal") lg.rectangle("fill", x - 9, y + 36, 18, 18)
  ui.col("white") lg.ellipse("fill", x, y + 10, 98, 42)
  ui.col("metalLight") lg.setLineWidth(3) lg.ellipse("line", x, y + 10, 98, 42) lg.ellipse("line", x, y + 8, 74, 29)
  if self:targeted("spot") then ui.glow(R.spot) end
  self.customer:drawSpot()

  if self.run.unlocked.bell then
    local bx, by = ui.center(R.bell)
    if self.customer:bellGlows() then ui.col("glow", 0.5 + 0.3 * math.sin(ui.time * 6)) lg.circle("fill", bx, by, 56) end
    art.bell(bx, by, 1.05, self.customer.bellT)
  end

  -- coin jar
  local jx, jy = ui.center(R.jar)
  ui.col("white", 0.55) ui.rr("fill", jx - 30, jy - 32, 60, 74, 12)
  for i = 0, math.min(8, self.slot.coins) - 1 do
    fx.drawCoin(jx - 16 + (i % 3) * 16, jy + 32 - math.floor(i / 3) * 12, 9)
  end
  ui.col("metalDark") lg.setLineWidth(3) ui.rr("line", jx - 30, jy - 32, 60, 74, 12)
  ui.rr("fill", jx - 26, jy - 42, 52, 11, 4)
  ui.col("cream") ui.rr("fill", jx - 22, jy - 18, 44, 24, 8)
  ui.col("ink") ui.text(self.phase == "leaving" and self.shownCoins or self.slot.coins, jx, jy - 6, 20)

  -- Shop Window button; flips when a card is earned
  local wx, wy = ui.center(R.window)
  ui.panel(R.window[1], R.window[2], R.window[3], R.window[4] - 6, "cream", 16, "woodDark")
  if self.flipT > 0 then
    local p = self.flipT / 1.4
    local sx = math.abs(math.cos(p * math.pi * 3))
    lg.push() lg.translate(wx, wy - 3) lg.scale(sx, 1)
    ui.col(numbers.family(self.flipN)) ui.rr("fill", -40, -42, 80, 84, 10)
    ui.col("white") ui.text(self.flipN, 0, 0, 44)
    lg.pop()
  else
    art.shopWindow(wx, wy - 14, 0.95)
    art.star(wx - 20, wy + 34, 12)
    ui.col("ink") ui.text(progress.revealedCount(self.records), wx + 8, wy + 35, 24)
  end

  ui.panel(R.home[1] + 6, R.home[2] + 6, 84, 80, "cream", 16, "woodDark")
  art.home(R.home[1] + 48, R.home[2] + 46, 1)
end

function Shop:drawWall()
  local w = R.wall
  ui.col("woodDark") lg.rectangle("fill", w[1], w[2], w[3], w[4])
  for id, b in pairs(slots) do
    ui.col(self:hasSlot(id) and "wood" or "woodDark") ui.rr("fill", b[1] + 3, b[2] + 3, b[3] - 6, b[4] - 6, 10)
  end
  local named = self.edition.labels
  for id, b in pairs(slots) do
    if self:hasSlot(id) then
      local x, y = ui.center(b)
      local label = named and strings.tool[id]
      if label then y = y - 8 end
      if id == "oven" then oven.draw(self, x, y)
      elseif id == "minus" then oven.drawButton(x, y, false)
      elseif id == "plus" then oven.drawButton(x, y, true)
      elseif id == "platter" then platter.draw(self, x, y)
      elseif id == "pullapart" then pull.draw(self, x, y)
      elseif id == "lever" then pull.drawLever(self, x, y)
      elseif id == "pantry" then pantry.draw(self, x, y)
      elseif id == "pot" then art.pot(x, y, 1)
      elseif self.held ~= id then
        if id == "knife" then art.knife(x, y, 1, -0.5) else art.pin(x, y, 1, -0.5) end
      end
      if label then
        ui.col("ink") ui.rr("fill", b[1] + 10, b[2] + b[4] - 24, b[3] - 20, 18, 7)
        ui.col("cream") ui.text(label, x, b[2] + b[4] - 15, 13)
      end
      if self:targeted(id) or self.held == id or (id == "pullapart" and self:nudgePull())
        or (id == "lever" and self.pull and #self.pull.pulls == 0) then ui.glow(b) end
    end
  end
end

function Shop:handPath(step)
  local kind = step[1]
  local c = self.focus or self.bench.list[1]
  local function to(rect)
    if not c or c:busy() then return nil end
    local x, y = ui.center(rect)
    return c.x, c.y, x, y
  end
  local function tap(rect) local x, y = ui.center(rect) return x, y, x, y end
  if kind == "tray" then return to(trays.rect(step[2]))
  elseif kind == "serve" then return to(R.spot)
  elseif kind == "oven" then return to(slots.oven)
  elseif kind == "platter" then return to(slots.platter)
  elseif kind == "pullapart" then return to(slots.pullapart)
  elseif kind == "bell" then return tap(R.bell)
  elseif kind == "tool" then return tap(slots[step[2]])
  elseif kind == "lever" then return tap(slots.lever)
  elseif kind == "pantry" then return tap(self.pantryOpen and pantry.cellOf(self, step[2]) or slots.pantry)
  elseif kind == "swipe" then
    for _, o in ipairs(self.bench.list) do
      if o:isBox() and not o:busy() then
        local w = o:bounds()
        return o.x - w / 2 - 20, o.y, o.x + w / 2 + 20, o.y
      end
    end
  end
end

function Shop:drawHand()
  local h = self.hand
  if not h or self.phase ~= "play" or self.drag or h.t > T.hand then return end
  local x1, y1, x2, y2 = self:handPath(h.steps[h.i])
  if not x1 then h.t = 0 return end
  local p = ui.ease((h.t / T.hand - 0.2) / 0.55)
  local x, y = ui.lerp(x1, x2, p), ui.lerp(y1, y2, p)
  local pulse = 1 + 0.12 * math.sin(h.t * 9)
  ui.col("glow", 0.5) lg.circle("fill", x, y, 26 * pulse)
  art.hand(x + 4, y + 4, 1.15 * pulse)
end

function Shop:draw()
  ui.col("cream") lg.rectangle("fill", 0, 0, 1280, 720)
  local b = R.bench
  ui.col("woodLight") lg.rectangle("fill", b[1], b[2], b[3], b[4])
  ui.col("wood", 0.45) for i = 1, 5 do lg.rectangle("fill", b[1], b[2] + i * 87, b[3], 3) end
  trays.draw(self)
  self:drawWall()
  self:drawCounter()
  if self.phase == "play" then self.customer:drawBubble()
  elseif self.phase == "leaving" then self.customer:drawThanks() end
  pull.drawDrawer(self)
  self.bench:draw(self.drag and self.drag.c)
  self.bench:drawSwept()
  if self.phase == "play" then trays.drawTally(self) end
  if self.phase ~= "chapter" then trays.drawRemark(self) end
  pantry.drawPanel(self)
  if self.drag then
    local c = self.drag.c
    c:draw(progress.isRevealed(self.records, c.n), true)
  end
  local s = self.swipe
  if s and #s.trail >= 4 then ui.col("white", 0.7) lg.setLineWidth(6) lg.line(s.trail) end
  if self.held then
    local x, y = app.x, app.y
    if self.held == "knife" then art.knife(x + 30, y + 14, 1.1, 0.5) else art.pin(x, y, 1.2, 0) end
  end
  self:drawHand()
  if self.phase == "chapter" then self:drawParty() end
  if self.shelf then self:drawShelf() end
  if tuning.debug then self:drawDebug() end
end

-- What the next chapter brings, in pictures.
function Shop:drawParty()
  local run = self.run
  local nextIndex = self.slot.chapter
  local a = math.min(1, self.party * 4)
  ui.col("shadow", 0.45 * a) lg.rectangle("fill", 0, 0, 1280, 720)
  lg.push() lg.translate(640, 380) lg.scale(ui.ease(self.party * 3))
  ui.panel(-300, -190, 600, 380, "cream", 28, "stick")
  local count = #self.edition.chapters
  for i = 1, count do
    art.star((i - (count + 1) / 2) * 66, -118, i == run.index and 30 or 24, i <= run.index and "stick" or "clothDark")
  end
  local list = {}
  local data = self.edition.chapters[nextIndex]
  if data then
    for _, u in ipairs(data.unlocks) do list[#list + 1] = u end
  end
  if data and data.showSquares then
    for i, n in ipairs(data.showSquares) do
      local side = math.sqrt(n)
      local x = (i - (#data.showSquares + 1) / 2) * 180
      Chocolate.mini(side, side, x, 16, 128, 128, { max = 32 })
      ui.col("ink") ui.text(n, x, 112, 40)
    end
  elseif #list == 0 then
    local o = data and data.script[1]
    if o then art.order(o, 0, 26) else art.shopWindow(0, 26, 2.2) end
  end
  for i, u in ipairs(list) do
    local x = (i - (#list + 1) / 2) * 180
    if u == "bell" then art.bell(x, 20, 1.7)
    elseif u == "knife" then art.knife(x, 26, 1.8, -0.4)
    elseif u == "pin" then art.pin(x, 26, 1.7, -0.4)
    elseif u == "pullapart" then art.pullapart(x, 26, 1.7)
    elseif u == "pantry" then art.pantry(x, 26, 1.5)
    elseif u == "oven" then art.oven(x, 26, 1.6, 2)
    elseif u == "platter" then art.platter(x, 10, 1.7) end
  end
  if self.edition.labels then
    local d = data or self.edition.chapters.endless
    ui.col("ink") ui.text(d.name, 0, 142, 32)
  end
  lg.pop()
end

---------------------------------------------------------------------------
-- Decorations shelf, opened from the coin jar
---------------------------------------------------------------------------

local SHELF = { 250, 230, 780, 420 }
local function shelfRect(i)
  return { SHELF[1] + 24 + ((i - 1) % 3) * 246, SHELF[2] + 22 + math.floor((i - 1) / 3) * 192, 236, 180 }
end

function Shop:pressShelf(x, y)
  for i, d in ipairs(tuning.decorations) do
    if ui.inside(shelfRect(i), x, y) then
      if self.slot.decorations[d.id] or self.slot.coins < d.price then audio.play("refuse") return end
      self.slot.coins = self.slot.coins - d.price
      self.slot.decorations[d.id] = true
      audio.play("coin")
      fx.burst(x, y, 24, { "stick", "loose", "stick_slab" })
      app.saveNow()
      return
    end
  end
  if not ui.inside(SHELF, x, y) then self.shelf = false end
end

function Shop:drawShelf()
  ui.col("shadow", 0.4) lg.rectangle("fill", 0, 200, 1280, 520)
  ui.panel(SHELF[1], SHELF[2], SHELF[3], SHELF[4], "wood", 22, "woodDark")
  for i, d in ipairs(tuning.decorations) do
    local b = shelfRect(i)
    local x = ui.center(b)
    local own, can = self.slot.decorations[d.id], self.slot.coins >= d.price
    ui.col("cream", (own or can) and 1 or 0.6) ui.rr("fill", b[1], b[2], b[3], b[4], 14)
    art.deco[d.id](x, b[2] + 72, 1.35)
    if own then art.tick(x, b[2] + 150, 17)
    else
      fx.drawCoin(x - 22, b[2] + 150, 14)
      ui.col(can and "ink" or "inkSoft") ui.text(d.price, x + 14, b[2] + 150, 28)
    end
  end
end

---------------------------------------------------------------------------
-- Debug aids, only when tuning.debug is true
---------------------------------------------------------------------------

function Shop:debugKey(key)
  if key == "f1" then self.showRecord = not self.showRecord
  elseif key == "f2" then self.typing = ""
  elseif self.typing and key == "return" then
    local n = tonumber(self.typing)
    self.typing = nil
    if n and n >= 1 and n <= self.edition.top then self:spawn(n, 1, 620, 230) end
  elseif self.typing and key == "escape" then self.typing = nil end
end

function Shop:debugText(s)
  if self.typing and s:match("^%d$") then self.typing = self.typing .. s end
end

function Shop:drawDebug()
  if self.typing then ui.panel(520, 340, 200, 60, "white", 10) ui.col("ink") ui.text("n = " .. self.typing, 620, 370, 28) end
  if not self.showRecord then return end
  local c = self.bench:at(app.x, app.y)
  if not c then return end
  local rec, lines = self.records[c.n], {}
  for _, r in ipairs(numbers.TRAYS) do if rec.trays[r] then lines[#lines + 1] = r .. ":" .. rec.trays[r] end end
  local text = ("%d %s pulled=%s boxes=%d %s"):format(rec.n, rec.status, tostring(rec.pulled), #rec.boxesFound, table.concat(lines, " "))
  ui.col("shadow", 0.85) lg.rectangle("fill", 200, 690, 840, 30)
  ui.col("white") ui.text(text, 210, 705, 15, "left")
end

return Shop
