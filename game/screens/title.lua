-- Title: edition choice, continue, and a grown-ups button that must be held.
local strings = require("data.strings_en")
local tuning = require("data.tuning")
local editions = require("data.editions")
local progress = require("core.progress")
local ui = require("game.ui")
local art = require("game.art")
local audio = require("game.audio")
local Chocolate = require("game.chocolate")
local lg = love.graphics

local Title = {}
local app
local CARD = { little = { 250, 236, 370, 270 }, master = { 660, 236, 370, 270 } }
local CONTINUE = { 540, 532, 200, 120 }
local ADULTS = { 1010, 616, 256, 96 }

function Title:enter()
  app = require("game.app")
  self.hold = nil
end

function Title:press(x, y)
  for id, b in pairs(CARD) do
    if ui.inside(b, x, y) then audio.play("fit") return app.go("shop", id) end
  end
  if app.save.edition and ui.inside(CONTINUE, x, y) then audio.play("fit") return app.go("shop", app.save.edition) end
  if ui.inside(ADULTS, x, y) then self.hold = 0 end
end

function Title:move(x, y) if self.hold and not ui.inside(ADULTS, x, y) then self.hold = nil end end
function Title:release() self.hold = nil end

function Title:update(dt)
  if self.hold then
    self.hold = self.hold + dt
    if self.hold >= tuning.time.hold then self.hold = nil app.push("grownups") end
  end
end

function Title:draw()
  ui.col("wall") lg.rectangle("fill", 0, 0, 1280, 720)
  ui.col("wallStripe") for i = 0, 15 do lg.rectangle("fill", i * 80, 0, 40, 720) end
  for i = 0, 15 do
    ui.col(i % 2 == 0 and "loose" or "white")
    lg.rectangle("fill", i * 80, 0, 80, 34) lg.arc("fill", i * 80 + 40, 34, 40, 0, math.pi)
  end
  ui.col("shadow", 0.2) ui.text(strings.title, 640, 146, 92)
  ui.col("piece") ui.text(strings.title, 640, 141, 92)

  for id, b in pairs(CARD) do
    ui.panel(b[1], b[2], b[3], b[4], "cream", 26, app.save.edition == id and "stick" or "woodDark")
    local x = b[1] + b[3] / 2
    if id == "little" then Chocolate.mini(2, 3, x, b[2] + 88, 150, 100, { max = 38 })
    else Chocolate.mini(6, 10, x, b[2] + 88, 230, 130, { max = 20 }) end
    ui.col("ink") ui.text(strings[id], x, b[2] + 182, 36)
    ui.col("inkSoft") ui.text(strings[id .. "Ages"], x, b[2] + 216, 22)
    art.star(x - 38, b[2] + 246, 12)
    ui.col("ink") ui.text(progress.revealedCount(app.save[id].records) .. " / " .. editions[id].top, x + 14, b[2] + 246, 20)
  end

  if app.save.edition then
    local x, y = ui.center(CONTINUE)
    ui.panel(CONTINUE[1], CONTINUE[2], CONTINUE[3], CONTINUE[4], "good", 30)
    ui.col("white") lg.polygon("fill", x - 22, y - 32, x - 22, y + 32, x + 36, y)
  end

  ui.panel(ADULTS[1], ADULTS[2], ADULTS[3], ADULTS[4] - 6, "cream", 18, "woodDark")
  if self.hold then
    ui.col("stick", 0.6) ui.rr("fill", ADULTS[1] + 4, ADULTS[2] + 4, (ADULTS[3] - 8) * self.hold / tuning.time.hold, ADULTS[4] - 14, 14)
  end
  ui.col("ink") ui.text(strings.grownups.button, ADULTS[1] + 128, ADULTS[2] + 45, 21)
end

return Title
