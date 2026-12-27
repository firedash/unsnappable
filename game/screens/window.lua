-- The Shop Window: one card per number, and a large view of a tapped card.
local tuning = require("data.tuning")
local strings = require("data.strings_en")
local numbers = require("core.numbers")
local progress = require("core.progress")
local ui = require("game.ui")
local art = require("game.art")
local audio = require("game.audio")
local Chocolate = require("game.chocolate")
local lg = love.graphics

local Window = {}
local app
local BACK = { 8, 4, 100, 96 }
local BIG = { 190, 40, 900, 640 }

function Window:enter(shop)
  app = require("game.app")
  self.shop, self.records, self.edition = shop, shop.records, shop.edition
  self.flips = shop.fresh
  shop.fresh = {}
  self.t = 0
end

-- A revealed card shows every box; before that, only the ones the player has made.
local function boxesOf(rec) return rec.status == "revealed" and numbers.boxes(rec.n) or rec.boxesFound end

function Window:rect(n)
  local g = self.edition.grid
  local x0, y0, w, h = 120, 104, 1040, 606
  local cw, ch = w / g.cols, h / g.rows
  return { x0 + ((n - 1) % g.cols) * cw + 3, y0 + math.floor((n - 1) / g.cols) * ch + 3, cw - 6, ch - 6 }
end

function Window:press(x, y)
  if self.open then self.open = nil return end
  if ui.inside(BACK, x, y) then return app.pop() end
  for n = 1, self.edition.top do
    if ui.inside(self:rect(n), x, y) then self.open = n audio.play("fit") return end
  end
end

function Window:update(dt) self.t = self.t + dt end

local function cloth(x, y, w, h)
  ui.col("cloth") ui.rr("fill", x, y, w, h, 7)
  ui.col("clothDark")
  local folds = math.floor(w / 26)
  for i = 1, folds do lg.rectangle("fill", x + i * w / (folds + 1) - 2, y + h * 0.12, 3, h * 0.76, 1) end
end

-- Small card.
function Window:card(n, b)
  local x, y, w, h = b[1], b[2], b[3], b[4]
  local rec = self.records[n]
  local big = w > 150
  if rec.status == "unseen" then
    cloth(x, y, w, h)
    ui.col("cream") ui.text(n, x + w / 2, y + h / 2, big and 46 or 24)
    return
  end
  local shown = rec.status == "revealed"
  local family = shown and numbers.family(n) or nil
  ui.col("white") ui.rr("fill", x, y, w, h, 7)
  if shown and family ~= "single" then
    ui.col(family, 0.3) ui.rr("fill", x, y, w, h, 7)
    ui.col(family) lg.setLineWidth(big and 5 or 3) ui.rr("line", x + 1.5, y + 1.5, w - 3, h - 3, 6)
  end
  ui.col("ink") ui.text(n, x + (big and 34 or 20), y + (big and 28 or 16), big and 34 or 20)

  -- The line on top, then the boxes found so far.
  if big then
    Chocolate.mini(1, n, x + w / 2 + 28, y + 28, w - 90, 15, { max = 15, family = family == "stick" and family or nil })
    local k = #boxesOf(rec)
    for i, s in ipairs(boxesOf(rec)) do
      Chocolate.mini(s.rows, s.cols, x + w * (i - 0.5) / k, y + 82, w / k - 16, 54, { max = 16, family = family })
    end
  else
    local list = { { rows = 1, cols = n } }
    if #boxesOf(rec) > 0 then list = boxesOf(rec) end
    local k = #list
    for i, s in ipairs(list) do
      Chocolate.mini(s.rows, s.cols, x + 8 + (w - 16) * (i - 0.5) / k, y + 40, (w - 16) / k - 3, 24, { max = 7, family = family })
    end
  end
  -- A mark for each tray tried.
  if rec.status == "seen" then
    local i = 0
    for _, r in ipairs(numbers.TRAYS) do
      if rec.trays[r] then
        local r0 = big and 8 or 4
        local mx, my = x + w - (big and 14 or 8) - i * r0 * 2.3, y + h - (big and 14 or 7)
        if rec.trays[r] == "fit" then art.tick(mx, my, r0) else art.cross(mx, my, r0) end
        i = i + 1
      end
    end
  end
  local ghost = progress.nextToTest(self.records, n)
  if ghost then
    Chocolate.mini(1, ghost, x + w * 0.62, y + h - (big and 13 or 6), w * 0.45, big and 12 or 6, { ghost = true })
    if big then ui.col("inkSoft") ui.text(ghost, x + w * 0.26, y + h - 14, 18) end
  end
end

-- Large card: the same information with room to breathe.
function Window:large(n)
  local x, y, w, h = BIG[1], BIG[2], BIG[3], BIG[4]
  local rec = self.records[n]
  ui.col("shadow", 0.55) lg.rectangle("fill", 0, 0, 1280, 720)
  if rec.status == "unseen" then
    cloth(x, y, w, h)
    ui.col("cream") ui.text(n, x + w / 2, y + h / 2, 160)
    return
  end
  local shown = rec.status == "revealed"
  local family = shown and numbers.family(n) or nil
  ui.panel(x, y, w, h, "cream", 26, family and family ~= "single" and family or "woodDark")
  ui.col("ink") ui.text(n, x + 92, y + 70, 86)
  Chocolate.mini(1, n, x + 530, y + 70, 640, 40, { max = 40, family = family })

  local k = #boxesOf(rec)
  for i, s in ipairs(boxesOf(rec)) do
    local cx = x + 40 + (w - 80) * (i - 0.5) / k
    Chocolate.mini(s.rows, s.cols, cx, y + 260, (w - 80) / k - 26, 200, { max = 40, family = family })
    ui.col("ink") ui.text(s.rows .. " × " .. s.cols, cx, y + 384, 26)
  end

  local cy = y + 510
  if shown and #numbers.pullChain(n).pulls > 0 then
    -- The pull chain as a strip: whole, then after each pull.
    local chain = numbers.pullChain(n)
    local count, size, steps = 1, n, #chain.pulls + 1
    for i = 0, #chain.pulls do
      if i > 0 then count, size = count * chain.pulls[i], size / chain.pulls[i] end
      local cw = (w - 60) / steps
      local cx = x + 30 + cw * (i + 0.5)
      local cols = math.ceil(count / 8)
      local rows = math.ceil(count / cols)
      local rh = math.min(26, 150 / rows)
      for j = 0, count - 1 do
        Chocolate.mini(1, size, cx + (j % cols - (cols - 1) / 2) * (cw - 30) / cols, cy + (math.floor(j / cols) - (rows - 1) / 2) * rh,
          (cw - 30) / cols - 5, rh * 0.72, { max = 20, family = i == #chain.pulls and "stick" or nil })
      end
      if i > 0 then ui.col("deep_slab") lg.polygon("fill", cx - cw / 2 - 7, cy - 10, cx - cw / 2 + 8, cy, cx - cw / 2 - 7, cy + 10) end
      ui.col("ink") ui.text(size, cx, cy + 98, 24)
    end
  elseif rec.status == "seen" then
    local marks = {}
    for _, r in ipairs(numbers.TRAYS) do if rec.trays[r] then marks[#marks + 1] = r end end
    for i, r in ipairs(marks) do
      local cx = x + w / 2 + (i - (#marks + 1) / 2) * 94
      art.tray(r, cx, cy + 20, 74, 84)
      ui.col("ink") ui.text(r, cx, cy + 82, 24)
      if rec.trays[r] == "fit" then art.tick(cx + 30, cy - 20, 15) else art.cross(cx + 30, cy - 20, 15) end
    end
  end
  if family == "stick" then
    local marks = numbers.requiredTrays(n)
    for i, r in ipairs(marks) do
      local cx = x + w / 2 + (i - (#marks + 1) / 2) * 130
      art.tray(r, cx, y + 270, 100, 104)
      ui.col("ink") ui.text(r, cx, y + 344, 28)
      art.cross(cx + 44, y + 220, 18)
    end
    ui.col("ink") ui.text(strings.remarkTitle, x + w / 2, y + 440, 52)
    ui.col("inkSoft") ui.text(strings.remark, x + w / 2, y + 500, 28)
  end
  local ghost = progress.nextToTest(self.records, n)
  if ghost then
    Chocolate.mini(1, ghost, x + w / 2, cy, 560, 40, { max = 40, ghost = true, alpha = 0.8 + 0.2 * math.sin(ui.time * 4) })
    ui.col("ink") ui.text(ghost, x + w / 2, cy + 60, 40)
  end
end

function Window:draw()
  ui.col("wall") lg.rectangle("fill", 0, 0, 1280, 720)
  ui.col("woodDark") lg.rectangle("fill", 106, 96, 1068, 620, 10)
  ui.panel(BACK[1] + 6, BACK[2] + 6, 84, 80, "cream", 16, "woodDark")
  art.back(BACK[1] + 47, BACK[2] + 46, 1)
  art.star(596, 50, 30)
  ui.col("ink") ui.text(progress.revealedCount(self.records), 672, 52, 52)
  for n = 1, self.edition.top do
    local b = self:rect(n)
    local flip = self.flips[n] and (self.t - 0.3) / tuning.time.cardFlip or 1
    if flip < 1 then
      local p = ui.clamp(flip, 0, 1)
      lg.push() lg.translate(b[1] + b[3] / 2, b[2] + b[4] / 2) lg.scale(math.abs(math.cos(p * math.pi)), 1)
      local r = { -b[3] / 2, -b[4] / 2, b[3], b[4] }
      if p < 0.5 then cloth(r[1], r[2], r[3], r[4]) else self:card(n, r) end
      lg.pop()
    else
      self:card(n, b)
    end
  end
  if self.open then self:large(self.open) end
end

return Window
