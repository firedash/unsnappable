-- Screen stack, scaling and pointer input.
local tuning = require("data.tuning")
local editions = require("data.editions")
local chapters = require("core.chapters")
local progress = require("core.progress")
local numbers = require("core.numbers")
local ui = require("game.ui")
local fx = require("game.fx")
local audio = require("game.audio")
local save = require("game.save")
local lg = love.graphics

local app = { stack = {}, x = 0, y = 0, down = false, ox = 0, oy = 0 }
local W, H = tuning.canvas.w, tuning.canvas.h

function app.resize()
  local w, h = lg.getDimensions()
  ui.scale = math.min(w / W, h / H)
  app.ox, app.oy = (w - W * ui.scale) / 2, (h - H * ui.scale) / 2
  ui.resize()
end

function app.top() return app.stack[#app.stack] end

function app.push(name, ...)
  local screen = setmetatable({}, { __index = require("game.screens." .. name) })
  screen.name = name
  app.stack[#app.stack + 1] = screen
  screen:enter(...)
end

function app.pop()
  app.stack[#app.stack] = nil
  local s = app.top()
  if s.resume then s:resume() end
end

function app.go(name, ...)
  app.stack = {}
  fx.clear()
  app.push(name, ...)
end

function app.saveNow() save.write(app.save) end

function app.resetProgress()
  local settings = app.save.settings
  app.save = save.fresh()
  app.save.settings = settings
  app.saveNow()
end

-- --chapter=little_4 starts there, with the sticks a player would have by then.
local function jump(id)
  for edId, ed in pairs(editions) do
    local index = chapters.indexOf(ed, id)
    if index then
      local slot = save.freshSlot(edId)
      slot.chapter = index
      if edId == "master" and index > 3 then
        for _, p in ipairs({ 5, 7, 11, 13, 17, 19 }) do
          for _, r in ipairs(numbers.requiredTrays(p)) do progress.recordTray(slot.records, p, r) end
        end
      end
      app.save[edId] = slot
      app.readOnly = true -- never overwrite real progress from a debug jump
      app.go("shop", edId)
      return
    end
  end
  print("unknown chapter " .. tostring(id))
  app.go("title")
end

function app.load(flags)
  -- Each test run has its own folder, so several can run at once.
  if flags.bot then love.filesystem.setIdentity("unsnappable_bot_" .. tostring(flags.bot) .. "_" .. tostring(flags.seed or 0)) end
  if flags.debug then tuning.debug = true end
  love.keyboard.setKeyRepeat(false)
  app.save = flags.bot and save.fresh() or save.load()
  audio.load(app.save.settings.sound and not flags.bot)
  app.resize()
  local write = app.saveNow
  app.saveNow = function() if not app.readOnly then write() end end
  if type(flags.chapter) == "string" then jump(flags.chapter) else app.go("title") end
end

function app.update(dt)
  ui.time = ui.time + dt
  fx.update(dt)
  app.top():update(dt)
end

function app.draw()
  lg.clear(ui.rgb("shadow"))
  lg.push()
  lg.translate(app.ox, app.oy)
  lg.scale(ui.scale)
  lg.setScissor(app.ox, app.oy, W * ui.scale, H * ui.scale)
  app.top():draw()
  fx.draw()
  if app.top().overlay then app.top():overlay() end
  lg.setScissor()
  lg.pop()
end

function app.pointer(kind, sx, sy, id)
  if kind == "press" then
    if app.down then return end -- one pointer at a time
    app.down, app.id = true, id
  elseif app.down and id ~= app.id then
    return
  end
  app.x, app.y = (sx - app.ox) / ui.scale, (sy - app.oy) / ui.scale
  if kind == "release" then
    if not app.down then return end
    app.down = false
  end
  local s = app.top()
  if s[kind] then s[kind](s, app.x, app.y) end
end

function app.key(key)
  local s = app.top()
  if tuning.debug and s.debugKey then s:debugKey(key) end
end

function app.text(str)
  local s = app.top()
  if tuning.debug and s.debugText then s:debugText(str) end
end

return app
