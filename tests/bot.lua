-- A test player. It plays an edition from chapter 1 into the endless shop using only pointer
-- input, never debug keys:   lovec . --bot=little   |   --bot=master   [--shots]
-- It uses its own save folder, so real progress is never touched.
local numbers = require("core.numbers")
local progress = require("core.progress")
local orders = require("core.orders")
local tuning = require("data.tuning")
local ui = require("game.ui")
local trays = require("game.stations.trays")
local pantry = require("game.stations.pantry")
local pull = require("game.stations.pullapart")

local bot = {}
local R = tuning.region
local app, co, shots, realUpdate
local STEP, PER_FRAME = 1 / 30, 60

local function shop()
  for _, s in ipairs(app.stack) do if s.name == "shop" then return s end end
end
local function send(kind, x, y) app.pointer(kind, x * ui.scale + app.ox, y * ui.scale + app.oy, "mouse") end
local function wait(n) for _ = 1, n or 1 do coroutine.yield() end end

local function settle()
  local guard = 0
  repeat
    wait()
    guard = guard + 1
    assert(guard < 3000, "the shop never settled")
    local s = shop()
  until not s.bench:busy() and #s.timers == 0 and #s.reveals == 0 and s.phase == "play"
    and not (s.remark and not s.remark.gold)
end

local function tap(rect)
  local x, y = ui.center(rect)
  send("press", x, y) wait() send("release", x, y) wait()
end
local function stroke(x1, y1, x2, y2)
  send("press", x1, y1) wait()
  for i = 1, 5 do send("move", ui.lerp(x1, x2, i / 5), ui.lerp(y1, y2, i / 5)) wait() end
  send("release", x2, y2) wait()
end

-- Grab where the chocolate is on top, since others may overlap it.
local function grabPoint(c)
  local w, h = c:bounds()
  for _, fx in ipairs({ 0, 0.3, -0.3, 0.45, -0.45, 0.15, -0.15 }) do
    for _, fy in ipairs({ 0, 0.4, -0.4 }) do
      local x, y = c.x + fx * w, c.y + fy * h
      if shop().bench:at(x, y) == c then return x, y end
    end
  end
  error("cannot reach a chocolate of " .. c.n)
end
local function drag(c, rect)
  local x, y = grabPoint(c)
  local tx, ty = ui.center(rect)
  stroke(x, y, tx, ty)
end

local shotCount = 0
local function shot(name)
  if not shots or love.filesystem.getInfo(name .. ".png") then return end
  bot.want = name
  while bot.want do wait() end
  shotCount = shotCount + 1
end

-- Is there chocolate brown on screen at the left edge of a chocolate's first piece?
local function pieceVisible(c)
  local pixels
  bot.grab = function(img) pixels = img end
  while not pixels do wait() end
  local w, h = c:bounds()
  local size = w / c.cols
  local x = (c.x - w / 2 + size * 0.15) * ui.scale + app.ox
  local y = (c.y - h / 2 + size * 0.3) * ui.scale + app.oy -- above where any ribbon runs
  local r, g, b = pixels:getPixel(math.floor(x), math.floor(y))
  local pr, pg, pb = ui.rgb("piece")
  return math.abs(r - pr) + math.abs(g - pg) + math.abs(b - pb) < 0.12
end

local function rec(n) return shop().records[n] end
local function toTray(c, r) drag(c, trays.rect(r)) settle() end
local function hold(id) if shop().held ~= id then tap(shop().slots[id]) end end
local function putDown() if shop().held then tap(shop().slots[shop().held]) end end
local function swipe(c, id, across)
  hold(id)
  local x, y = grabPoint(c)
  if across then stroke(x - 30, y, x + 30, y) else stroke(x, y - 30, x, y + 30) end
  settle()
  putDown()
end
local function flatten(c) while c:isBox() do swipe(c, "pin", true) end end

local make
local function clearBench(keep)
  for i = #shop().bench.list, 1, -1 do
    local c = shop().bench.list[i]
    if c and c ~= keep then drag(c, shop().slots.pot) settle() end
  end
end
local function newest() return shop().bench.list[#shop().bench.list] end

-- Is n buildable from sticks the pantry holds, using the Oven alone?
local function bakeable(n)
  if progress.isRevealed(shop().records, n) and numbers.isPrime(n) then return true end
  for k = 2, 10 do
    if n % k == 0 and n / k >= 2 and bakeable(n / k) then return k end
  end
  return false
end

-- Make a chocolate of n from the pantry.
function make(n)
  local s = shop()
  if numbers.isPrime(n) and progress.isRevealed(s.records, n) then
    tap(s.slots.pantry)
    shot("pantry")
    tap(pantry.cellOf(s, n)) settle()
    return newest()
  end
  local k = bakeable(n)
  if not k then k = numbers.pullFactor(n) end
  if k then
    local a = make(n / k)
    flatten(a)
    while s.dial < k do tap(s.slots.plus) end
    while s.dial > k do tap(s.slots.minus) end
    drag(a, s.slots.oven) settle()
    local c = newest()
    assert(c.n == n and c.rows == k, "oven baked the wrong box")
    return c
  end
  local small = n > 4 and 3 or 2
  drag(make(n - small), s.slots.platter) settle()
  shot("platter")
  drag(make(small), s.slots.platter) settle()
  assert(newest().n == n, "platter melted the wrong line")
  return newest()
end

local function testTrays(c)
  local stick = numbers.isPrime(c.n)
  for _, r in ipairs(numbers.requiredTrays(c.n)) do
    local st = rec(c.n).status
    if st == "boxed" or st == "revealed" then return end
    if not rec(c.n).trays[r] then
      if stick then assert(st == "seen", "no gold before the whole rack is tried") end
      if stick and c.n > 10 and r == 7 then
        shot("tally")
        drag(c, trays.rect(r))
        while not shop().remark do wait() end
        assert(c.wrapT == 0, "the gold band waits for the remark")
        wait(55) shot("remark") settle() wait(20)
        assert(c.wrapT == 1, "then the band goes on")
        shot("gold")
      else
        toTray(c, r)
      end
    end
  end
  if stick then assert(rec(c.n).status == "revealed") end
end

-- The tray drops that turn a chocolate of n from some rows into the wanted box, or nil.
local function route(n, from, rows)
  local seen, queue = { [from] = {} }, { from }
  while #queue > 0 do
    local at = table.remove(queue, 1)
    if at == rows or (at > 1 and n / at == rows) then return seen[at] end
    for _, r in ipairs(numbers.TRAYS) do
      local to = numbers.pour(n, at, r)
      if to and not seen[to] then
        local path = {}
        for i, p in ipairs(seen[at]) do path[i] = p end
        path[#path + 1] = r
        seen[to] = path
        queue[#queue + 1] = to
      end
    end
  end
end

-- Get a chocolate of n into a box with this many rows: on the trays, or freshly baked.
local function toBox(c, rows)
  local n = c.n
  local path = route(n, c.rows, rows)
  if path then
    for _, r in ipairs(path) do toTray(c, r) end
    return c
  end
  assert(shop().run.supply == "pantry", "no way to make " .. n .. " in " .. rows .. " rows")
  clearBench()
  local line = make(n / rows)
  flatten(line)
  local s = shop()
  while s.dial < rows do tap(s.slots.plus) end
  while s.dial > rows do tap(s.slots.minus) end
  drag(line, s.slots.oven) settle()
  return newest()
end

-- The order's own chocolate, delivered or made.
local function fetch(order)
  for _, c in ipairs(shop().bench.list) do if c.n == order.n then return c end end
  if #orders.arrivals(order, shop().run.supply) > 0 then
    tap(R.bubble) settle()
    return shop().bench.list[1]
  end
  clearBench()
  return make(order.n)
end

local function serve(c) drag(c, R.spot) wait(3) end

local function reveal(order)
  local n = order.n
  local c = fetch(order)
  testTrays(c)
  if rec(n).status == "revealed" then return end
  drag(c, shop().slots.pullapart) settle()
  assert(shop().pull, "Pull-Apart refused " .. n)
  while numbers.pullFactor(shop().pull.size) do tap(shop().slots.lever) wait(8) end
  if n == 12 or n == 36 or n == 60 then shot("pullapart") end
  assert(rec(n).pulled)
  while rec(n).status ~= "revealed" do
    local p = progress.nextToTest(shop().records, n)
    if shop().pull and shop().pull.size == p then
      local x, y = pull.firstPart(shop())
      stroke(x, y, 620, 340) settle()
      testTrays(newest())
    elseif shop().run.supply == "pantry" then
      testTrays(make(p))
    else
      tap(R.bubble) settle()
      c = shop().bench.list[1]
      toTray(c, p)
      swipe(c, "knife", false)
      testTrays(newest())
    end
  end
end

local tested = {}

local function play(order)
  local s, kind, n = shop(), order.kind, order.n
  local ready = #orders.arrivals(order, s.run.supply) > 0
  local can = orders.canBeDone(order)

  -- Once per run: try the wrong moves too, to see hints and hand-backs.
  if not tested.miss and kind == "rows" and can and ready then
    tested.miss = true
    local before = s.run.served
    local c = fetch(order)
    serve(c) settle() serve(c) settle()
    assert(s.customer.misses == 2 and s.run.served == before, "a wrong serve must hand back")
    shot("hint")
  end
  if not tested.bell and s.run.unlocked.bell and can and kind ~= "all_boxes" then
    tested.bell = true
    tap(R.bell)
    assert(s.customer.ghostT > 0 and s.phase == "play", "the bell on a doable order shows a ghost")
    settle()
  end
  if not tested.redeliver and ready then
    tested.redeliver = true
    drag(s.bench.list[1], s.slots.pot) settle()
    assert(#s.bench.list == 0, "the melting pot removes a chocolate")
    tap(R.bubble) settle()
    assert(#s.bench.list == #orders.arrivals(order, s.run.supply), "tapping the bubble delivers again")
  end

  -- Refusals wiggle and change nothing.
  if not tested.refuse and ready and s.run.unlocked.knife and not s.bench.list[1]:isBox() then
    tested.refuse = true
    local c = s.bench.list[1]
    local count = #s.bench.list
    swipe(c, "knife", true)
    assert(#s.bench.list == count and c.rows == 1, "the Knife refuses a line")
    swipe(c, "pin", true)
    assert(c.rows == 1, "the Rolling Pin refuses a line")
    if s.run.unlocked.pullapart and rec(c.n).status == "seen" then
      drag(c, s.slots.pullapart) settle()
      assert(not s.pull and s.bench:has(c), "Pull-Apart refuses a number the trays have not finished")
    end
    assert(require("game.audio").played.refuse, "a refusal has a sound")
  end

  if kind == "find_stick" then
    if not tested.fold then
      for _, c in ipairs(s.bench.list) do
        if not numbers.isPrime(c.n) then
          tested.fold = true
          serve(c) wait(25) shot("fold") settle()
          break
        end
      end
    end
    local list = {}
    for i, c in ipairs(s.bench.list) do list[i] = c end
    for _, c in ipairs(list) do
      if rec(c.n).status == "seen" then testTrays(c) end
    end
    if not can then return tap(R.bell) end
    for _, c in ipairs(list) do if numbers.isPrime(c.n) then return serve(c) end end
  end

  if ready and rec(n).status == "seen" and s.run.index ~= 1 then
    local c = fetch(order)
    if not tested.leftover then
      tested.leftover = true
      local r = n % 2 == 1 and 2 or 5
      if r < n and n % r ~= 0 then
        drag(c, trays.rect(r)) wait(35) shot("leftover") settle()
      end
    end
    testTrays(c)
  end
  if not can then return tap(R.bell) end

  if kind == "line" then
    local c = fetch(order) flatten(c) serve(c)
  elseif kind == "rows" then
    local c = fetch(order)
    if c.rows ~= order.r then toTray(c, order.r) end
    serve(c)
  elseif kind == "any_box" then
    local c = fetch(order)
    if not c:isBox() then toTray(c, numbers.boxes(n)[1].rows) end
    serve(c)
  elseif kind == "square" then
    local c = fetch(order)
    c = toBox(c, math.floor(math.sqrt(n) + 0.5)) shot("square") serve(c)
  elseif kind == "different_box" then
    local a = orders.answer(order)[1]
    local c = toBox(fetch(order), a.rows) serve(c)
  elseif kind == "share" then
    local c = fetch(order)
    if c.rows ~= order.k then c = toBox(c, order.k) end
    swipe(c, "knife", c.rows == order.k)
    for i = 1, order.k do
      for _, part in ipairs(shop().bench.list) do
        if part.n == n / order.k then serve(part) break end
      end
      if i == 2 and order.k > 2 then shot("share") end
    end
  elseif kind == "all_boxes" then
    if #numbers.boxes(n) > 0 then
      local c = fetch(order)
      for i, b in ipairs(numbers.boxes(n)) do
        c = toBox(c, b.rows) serve(c) settle()
        assert(#s.customer.sketches == i, "each new box is sketched")
        if i == 1 and #numbers.boxes(n) > 1 and not tested.hiding then
          tested.hiding = true
          tap(R.bell) wait(5) shot("hiding")
          assert(s.phase == "play", "an incomplete set goes on")
          settle()
        end
      end
      shot("sketches")
    end
    tap(R.bell)
  elseif kind == "wrapped" then
    reveal(order)
    serve(fetch(order))
  end
end

-- Nothing a customer says may come twice, and it has to fit the bubble.
local heard, fromParts = {}, 0
local function fits(text, size, width, most, least)
  local got = ui.fitSize(text, width, size, most)
  assert(got >= least, ("too long for the bubble at scale %.2f: %s"):format(ui.scale, text))
end
local function listen(text, size, width, most, least)
  assert(text and text ~= "" and not heard[text], "said twice: " .. tostring(text))
  heard[text] = true
  fits(text, size, width, most, least)
end

-- Every written line, on screens from a phone to a very large one.
local function measureLines()
  local data, scale = require("data.lines_en"), ui.scale
  for _, try in ipairs({ 0.45, 0.52, 0.64, 0.8, 0.96, 1, 1.2, 1.5, 2, 3 }) do
    ui.scale = try
    for _, kinds in pairs(data.say) do
      for _, list in pairs(kinds) do
        for _, text in ipairs(list) do fits((text:gsub("{%w+}", "20")), 17, 354, 2, 14) end
      end
    end
    for _, list in ipairs({ data.thanks, data.caught }) do
      for _, text in ipairs(list) do fits(text, 30, 340, 3, 24) end
    end
  end
  ui.scale = scale
end

local function main(edition)
  measureLines()
  shot("title")
  tap(edition == "little" and { 250, 236, 370, 270 } or { 660, 236, 370, 270 })
  local kinds, extra, pantryBefore = {}, 0, nil
  while true do
    settle()
    local s = shop()
    local order, served, index = s.customer.order, s.run.served, s.run.index
    if s.hand and not tested["hand" .. index] then tested["hand" .. index] = true wait(30) end
    shot(edition .. "_ch" .. index .. "_" .. order.kind)
    kinds[order.kind] = true
    listen(s.customer.says, 17, 354, 2, 14)
    local coins = s.slot.coins
    pantryBefore = #progress.pantry(s.records)
    play(order)
    wait(3)
    if s.phase == "leaving" then shot("thanks") end
    listen(s.customer.thanks, 30, 340, 3, 24)
    assert(s.phase ~= "play", ("order not accepted: ch%d %s n=%s"):format(index, order.kind, tostring(order.n)))
    local pays = order.customer == "collector" and 2 or 1
    assert(s.slot.coins == coins + pays + (orders.canBeDone(order) and 0 or 1), "coins for the order")
    assert(#progress.pantry(s.records) >= pantryBefore)
    bot.total = (bot.total or 0) + 1
    if s.slot.chapter ~= index then
      print(("  chapter %d done after %d orders, %d cards revealed"):format(index, served + 1, progress.revealedCount(s.records)))
      wait(75) shot(edition .. "_party" .. index)
    end
    if index > #s.edition.chapters then
      extra = extra + 1
      if extra >= 40 then break end
    end
    assert(bot.total < 2000, "too many orders in chapter " .. index)
  end
  settle()
  tap(R.window) wait(40)
  shot(edition .. "_window")
  local w = app.top()
  for _, n in ipairs({ 12, 7, 11, edition == "master" and 36 or 16 }) do
    tap(w:rect(n)) shot(edition .. "_card" .. n) tap(R.home)
  end
  tap(R.home) settle()
  tap(R.jar) tap({ 280, 260, 100, 100 }) shot(edition .. "_shelf")
  assert(shop().slot.decorations.bunting, "bought the bunting")
  for _, d in ipairs(tuning.decorations) do shop().slot.decorations[d.id] = true end
  tap({ 2, 600, 100, 100 }) shot(edition .. "_decorated")

  -- Debug keys: off by default, F2 spawns a typed count.
  local count = #shop().bench.list
  app.key("f2") app.text("7") app.key("return")
  assert(#shop().bench.list == count, "debug keys are off")
  tuning.debug = true
  app.key("f2") app.text("1") app.text("8") app.key("return") settle()
  assert(newest().n == 18, "F2 spawns 18")
  tuning.debug = false

  -- Letterboxing: a tall and a wide window both keep the pointer true.
  for _, size in ipairs({ { 900, 900 }, { 1400, 500 }, { 1280, 720 } }) do
    -- updateMode is what dragging the window edge does; setMode rebuilds the window.
    -- In a browser the page sizes the game, and neither is ever called.
    for _, mode in ipairs(love.system.getOS() == "Web" and {} or { "updateMode", "setMode" }) do
      love.window[mode](size[1], size[2], { resizable = true, msaa = 4 })
      app.resize()
      toTray(newest(), 3) toTray(newest(), 2)
      assert(newest().rows == 2, "trays work at " .. size[1])
      assert(pieceVisible(newest()), "pieces are drawn after " .. mode .. " to " .. size[1])
    end
    shot(edition .. "_size" .. size[1])
  end

  -- An unknown version is backed up, not lost.
  local saver = require("game.save")
  love.filesystem.write(saver.FILE, "return {version=99}")
  assert(saver.load().version == 1 and love.filesystem.read(saver.BACKUP) == "return {version=99}", "backup")

  -- Progress survives a restart.
  -- Tapping a gold bar says again why it is gold.
  app.key("f2")
  tuning.debug = true app.key("f2") app.text("5") app.key("return") tuning.debug = false settle()
  while shop().remark do wait() end
  do
    local x, y = grabPoint(newest())
    send("press", x, y) wait() send("release", x, y) wait()
    assert(shop().remark and shop().remark.n == 5, "a tap repeats the remark")
  end
  local before = require("core.serialize").toString(app.save)
  app.saveNow()
  local again = require("core.serialize").toString(require("game.save").load())
  assert(before == again, "save and load round trip")
  local revealed = progress.revealedCount(shop().records)
  tap(R.home)
  send("press", 1130, 660) wait(100) send("release", 1130, 660)
  assert(app.top().name == "grownups", "holding the button opens the grown-ups screen")
  shot("grownups")
  tap(R.home) shot("title_again")
  if edition == "little" then assert(revealed >= 19, "every number from 2 to 20 is revealed") end
  local list = {}
  for k in pairs(kinds) do list[#list + 1] = k end
  table.sort(list)
  print(("BOT OK %s: %d orders, %d revealed, kinds: %s"):format(edition, bot.total, revealed, table.concat(list, " ")))
  local silent = {}
  for name in pairs(require("game.audio").recipes) do
    if not require("game.audio").played[name] then silent[#silent + 1] = name end
  end
  local said = app.save.said
  local later = require("core.serialize").fromString(require("core.serialize").toString(said))
  local L = require("core.lines")
  for i = 1, 3000 do
    local kind = orders.KINDS[i % #orders.KINDS + 1]
    listen(L.ask(later, { customer = "regular", kind = kind, n = 100, r = 7, k = 10 }, love.math.random), 17, 354, 2, 14)
    local text = L.reply(later, i % 3 == 0, love.math.random)
    listen(text, 30, 340, 3, 22)
  end
  print(("  lines heard: %d, put together from parts: %d + %d + %d"):format(bot.total * 2, said.ask, said.thanks, said.caught))
  print("  sounds never used: " .. (#silent > 0 and table.concat(silent, " ") or "none"))
end

function bot.start(a, flags)
  app, shots = a, flags.shots
  -- The real mouse passing over the window must not join in.
  love.mousepressed, love.mousemoved, love.mousereleased = nil, nil, nil
  love.touchpressed, love.touchmoved, love.touchreleased = nil, nil, nil
  for _, f in ipairs(love.filesystem.getDirectoryItems("")) do
    if f:match("%.png$") then love.filesystem.remove(f) end
  end
  if flags.seed then love.math.setRandomSeed(tonumber(flags.seed)) end
  local edition = flags.bot
  co = coroutine.create(function() main(edition) end)
  realUpdate = app.update
  app.update = function()
    for _ = 1, PER_FRAME do
      if bot.want or bot.grab then break end
      realUpdate(STEP)
      local ok, err = coroutine.resume(co)
      if not ok then
        print("BOT FAILED: " .. tostring(err) .. "\n" .. debug.traceback(co))
        local s = shop()
        if s then print(("  chapter %d, order %s n=%s, customer %s"):format(s.run.index, s.customer.order.kind,
          tostring(s.customer.order.n), s.customer.order.customer)) end
        love.event.quit(1)
        app.update = function() end
        return
      end
      if coroutine.status(co) == "dead" then
        love.event.quit(0)
        app.update = function() end
        return
      end
    end
  end
  local draw = app.draw
  app.draw = function()
    draw()
    if bot.grab and not bot.grabbing then
      bot.grabbing = true
      love.graphics.captureScreenshot(function(img)
        bot.grab(img)
        bot.grab, bot.grabbing = nil, nil
      end)
    end
    if bot.want and not bot.taking then
      bot.taking = true
      love.graphics.captureScreenshot(function(img)
        img:encode("png", bot.want .. ".png")
        bot.want, bot.taking = nil, nil
      end)
    end
  end
end

return bot
