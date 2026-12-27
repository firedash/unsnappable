-- For grown-ups: the only place where maths words appear.
local strings = require("data.strings_en").grownups
local tuning = require("data.tuning")
local numbers = require("core.numbers")
local ui = require("game.ui")
local art = require("game.art")
local audio = require("game.audio")
local Chocolate = require("game.chocolate")
local lg = love.graphics

local Grownups = {}
local app
local BACK = { 8, 4, 100, 96 }
local SOUND = { 120, 604, 300, 98 }
local RESET = { 760, 604, 400, 98 }

function Grownups:enter() app = require("game.app") end

function Grownups:press(x, y)
  if ui.inside(BACK, x, y) then return app.pop() end
  if ui.inside(SOUND, x, y) then
    local s = app.save.settings
    s.sound = not s.sound
    audio.enabled = s.sound
    audio.play("fit")
    app.saveNow()
  elseif ui.inside(RESET, x, y) then
    self.hold = 0
  end
end

function Grownups:move(x, y) if self.hold and not ui.inside(RESET, x, y) then self.hold = nil end end
function Grownups:release() self.hold = nil end

function Grownups:update(dt)
  if self.hold then
    self.hold = self.hold + dt
    if self.hold >= tuning.time.hold then
      self.hold, self.erased = nil, true
      app.resetProgress()
      audio.play("snap")
    end
  end
end

function Grownups:draw()
  ui.col("cream") lg.rectangle("fill", 0, 0, 1280, 720)
  ui.panel(BACK[1] + 6, BACK[2] + 6, 84, 80, "white", 16, "woodDark")
  art.back(BACK[1] + 47, BACK[2] + 46, 1)
  ui.col("ink") ui.text(strings.title, 120, 52, 44, "left")
  ui.col("ink") ui.para(strings.intro, 120, 104, 1040, 21)

  local cols = { 330, 480, 860 }
  ui.col("inkSoft")
  for i, h in ipairs(strings.head) do ui.text(h, cols[i], 216, 19, "left") end
  for i, row in ipairs(strings.rows) do
    local y = 238 + (i - 1) * 100
    ui.col("white") ui.rr("fill", 120, y, 1040, 90, 12)
    local b = numbers.boxes(row.n)
    b = b[#b] or { rows = 1, cols = row.n }
    Chocolate.mini(b.rows, b.cols, 220, y + 45, 170, 74, { max = 22, family = row.family })
    ui.col("ink")
    ui.text(row.name, cols[1], y + 45, 23, "left")
    ui.para(row.what, cols[2], y + 18, 350, 20)
    ui.para(row.maths, cols[3], y + (ui.textWidth(row.maths, 21) > 280 and 18 or 32), 280, 21)
  end
  ui.col("ink") ui.para(strings.tip, 120, 546, 1040, 19)

  ui.panel(SOUND[1], SOUND[2], SOUND[3], SOUND[4] - 8, app.save.settings.sound and "good" or "metal", 18)
  ui.col("white") ui.text(strings.sound .. ": " .. (app.save.settings.sound and strings.on or strings.off), SOUND[1] + 150, SOUND[2] + 45, 26)
  ui.panel(RESET[1], RESET[2], RESET[3], RESET[4] - 8, "white", 18, "loose")
  if self.hold then
    ui.col("loose", 0.5) ui.rr("fill", RESET[1] + 3, RESET[2] + 3, (RESET[3] - 6) * self.hold / tuning.time.hold, RESET[4] - 14, 15)
  end
  ui.col("ink") ui.text(self.erased and strings.resetDone or strings.reset, RESET[1] + 200, RESET[2] + 45, 23)
end

return Grownups
