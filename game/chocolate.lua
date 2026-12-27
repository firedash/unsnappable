-- Drawing and tweening one chocolate. The rules set rows and cols at once; the view catches up.
local tuning = require("data.tuning")
local numbers = require("core.numbers")
local ui = require("game.ui")
local fx = require("game.fx")
local audio = require("game.audio")
local lg = love.graphics
local T = tuning.time

local Chocolate = {}
Chocolate.__index = Chocolate

function Chocolate.pieceSize(rows, cols)
  local p = tuning.piece
  return math.min(p.max, math.floor(p.fitW / cols), math.floor(p.fitH / rows))
end

-- Pieces fill column by column, so a tray's loose pieces are always the last ones.
local function layout(n, rows)
  local cols = math.ceil(n / rows)
  return { n = n, rows = rows, cols = cols, size = Chocolate.pieceSize(rows, cols) }
end

local function place(l, i)
  local col, row = math.floor(i / l.rows), i % l.rows
  return (col - (l.cols - 1) / 2) * l.size, (row - (l.rows - 1) / 2) * l.size, col
end

---------------------------------------------------------------------------
-- Shared drawing
---------------------------------------------------------------------------

-- How much of a pixel lies inside a rounded rectangle, 0 to 1.
local function cover(px, py, x, y, w, h, r)
  local qx = math.abs(px - x - w / 2) - w / 2 + r
  local qy = math.abs(py - y - h / 2) - h / 2 + r
  local ox, oy = math.max(qx, 0), math.max(qy, 0)
  return ui.clamp(0.5 - (math.sqrt(ox * ox + oy * oy) + math.min(math.max(qx, qy), 0) - r), 0, 1)
end

-- One piece at its real pixel size. A plain image, not a canvas: LÖVE restores images when
-- the window is rebuilt, but a canvas comes back empty.
local function pieceImage(size)
  local images = ui.images
  local px = math.max(2, math.floor(size * ui.scale + 0.5))
  if images[px] then return images[px] end
  local g = math.max(0.4, px * 0.03)
  local s, r = px - 2 * g, px * 0.18
  local dark, top, main = { ui.rgb("pieceDark") }, { ui.rgb("pieceTop") }, { ui.rgb("piece") }
  local data = love.image.newImageData(px, px)
  data:mapPixel(function(ix, iy)
    local x, y = ix + 0.5, iy + 0.5
    local onTop = cover(x, y, g, g, s, s * 0.9, r)
    local onMain = cover(x, y, g, g + px * 0.09, s, s * 0.9 - px * 0.09, r)
    if px > 16 then -- a faint pressed square in the middle
      local ring = cover(x, y, px * 0.27, px * 0.29, px * 0.46, px * 0.44, r * 0.6)
        - cover(x, y, px * 0.27 + 1, px * 0.29 + 1, px * 0.46 - 2, px * 0.44 - 2, r * 0.5)
      onMain = onMain * (1 - 0.5 * ring)
    end
    local c = {}
    for i = 1, 3 do c[i] = ui.lerp(ui.lerp(dark[i], top[i], onTop), main[i], onMain) end
    return c[1], c[2], c[3], cover(x, y, g, g, s, s, r)
  end)
  images[px] = lg.newImage(data)
  return images[px]
end

local function drawPiece(x, y, size)
  local img = pieceImage(size)
  local s = size / img:getWidth()
  lg.draw(img, x - size / 2, y - size / 2, 0, s, s)
end

-- Family wrappers, centred on 0, 0. Patterns differ as well as colours.
function Chocolate.wrapper(family, w, h, t)
  t = t or 1
  local small = math.min(w, h)
  if family == "stick" then
    local b = math.max(4, h * 0.6)
    ui.col("stick") lg.rectangle("fill", -b / 2, -h / 2 - 2, b, (h + 4) * t, 2)
    ui.col("white", 0.45) lg.rectangle("fill", -b / 2 + b * 0.18, -h / 2 - 2, math.max(1, b * 0.14), (h + 4) * t)
  elseif family == "stick_slab" or family == "deep_slab" then
    local k = family == "stick_slab" and 1 or 2
    local b = ui.clamp(small * (k == 1 and 0.24 or 0.15), 1.5, 16)
    ui.col(family)
    for i = 1, k do
      local fx1, fy = (i / (k + 1) - 0.5) * w, (i / (k + 1) - 0.5) * h
      lg.rectangle("fill", fx1 - b / 2, -h / 2 - 1, b, (h + 2) * t)
      lg.rectangle("fill", -w / 2 - 1, fy - b / 2, (w + 2) * t, b)
    end
    ui.col("white", 0.35)
    for i = 1, k do
      local fx1 = (i / (k + 1) - 0.5) * w
      lg.rectangle("fill", fx1 - b * 0.3, -h / 2 - 1, b * 0.15, (h + 2) * t)
    end
  end
end

-- A small still picture of a shape, fitted inside maxW by maxH and centred on cx, cy.
-- opts: family, alpha, ghost (dashed outline style), max (largest piece)
function Chocolate.mini(rows, cols, cx, cy, maxW, maxH, opts)
  opts = opts or {}
  local size = math.min(opts.max or 22, maxW / cols, maxH / rows)
  local w, h = size * cols, size * rows
  lg.push()
  lg.translate(cx, cy)
  local a = opts.alpha or 1
  if opts.ghost then
    ui.col("piece", 0.28 * a) lg.rectangle("fill", -w / 2, -h / 2, w, h, 3)
    ui.col("piece", 0.75 * a) lg.setLineWidth(1.5)
    lg.rectangle("line", -w / 2, -h / 2, w, h, 3)
  elseif size >= 9 then
    lg.setColor(1, 1, 1, a)
    for i = 0, rows * cols - 1 do
      drawPiece((i % cols - (cols - 1) / 2) * size, (math.floor(i / cols) - (rows - 1) / 2) * size, size)
    end
  else
    ui.col("piece", a) lg.rectangle("fill", -w / 2, -h / 2, w, h, 1)
  end
  if (opts.ghost or size < 9) and size > 2.4 then
    ui.col(opts.ghost and "piece" or "cream", (opts.ghost and 0.45 or 0.5) * a) lg.setLineWidth(math.min(1, size * 0.14))
    for i = 1, cols - 1 do lg.line(-w / 2 + i * size, -h / 2, -w / 2 + i * size, h / 2) end
    for i = 1, rows - 1 do lg.line(-w / 2, -h / 2 + i * size, w / 2, -h / 2 + i * size) end
  end
  if opts.family then Chocolate.wrapper(opts.family, w, h) end
  lg.pop()
  return w, h
end

function Chocolate.tag(n, x, y, size)
  size = size or 20
  local w = math.max(size * 1.5, ui.textWidth(tostring(n), size) + size * 0.7)
  ui.col("shadow", 0.2) ui.rr("fill", x - w / 2, y - size * 0.65 + 2, w, size * 1.35, size * 0.5)
  ui.col("cream") ui.rr("fill", x - w / 2, y - size * 0.65, w, size * 1.35, size * 0.5)
  ui.col("ink") ui.text(n, x, y, size)
end

---------------------------------------------------------------------------
-- One chocolate on the bench
---------------------------------------------------------------------------

function Chocolate.new(n, rows, x, y)
  local c = setmetatable({ n = n, rows = rows, cols = n / rows, x = x, y = y, scale = 1, wrapT = 0 }, Chocolate)
  c.view = layout(n, rows)
  c.queue = {}
  return c
end

function Chocolate:shape() return { n = self.n, rows = self.rows, cols = self.cols } end
function Chocolate:isBox() return numbers.isBox(self.rows, self.cols) end
function Chocolate:busy() return #self.queue > 0 or fx.moving(self) end

-- Size of the logical shape, not of whatever is mid-animation.
function Chocolate:bounds()
  local s = Chocolate.pieceSize(self.rows, self.cols)
  return self.cols * s, self.rows * s
end

function Chocolate:slide(x, y, done) fx.tween(self, T.slide, { x = x, y = y, scale = 1 }, done) end

local function push(self, seg) seg.t = 0 table.insert(self.queue, seg) end

function Chocolate:reshape(rows, sound, frame)
  self.rows, self.cols = rows, self.n / rows
  push(self, { kind = "flow", dur = T.flow, to = layout(self.n, rows), frame = frame and rows, sound = sound })
end

-- Full columns form, loose pieces wobble, then the old shape returns.
function Chocolate:leftover(r, loose)
  push(self, { kind = "flow", dur = T.flow, to = layout(self.n, r), frame = r, loose = loose, sound = "leftover" })
  push(self, { kind = "wobble", dur = T.leftover, frame = r, loose = loose })
  push(self, { kind = "flow", dur = T.flow * 0.7, to = layout(self.n, self.rows) })
end

function Chocolate:standsUp()
  push(self, { kind = "flow", dur = T.flow, to = layout(self.n, self.n), frame = self.n, sound = "leftover" })
  push(self, { kind = "hold", dur = T.standsUp, frame = self.n })
  push(self, { kind = "flow", dur = T.flow * 0.7, to = layout(self.n, self.rows) })
end

-- Folds into a box for a moment to show that it is not a stick.
function Chocolate:fold(rows)
  push(self, { kind = "flow", dur = T.flow, to = layout(self.n, rows), sound = "fit" })
  push(self, { kind = "hold", dur = T.fold })
  push(self, { kind = "flow", dur = T.flow * 0.7, to = layout(self.n, self.rows) })
end

-- Hold the wrapper back until the remark has been made.
function Chocolate:holdWrap(on) self.waitWrap = on if on then self.wrapT = 0 end end

function Chocolate:wiggle() push(self, { kind = "wiggle", dur = T.wiggle }) end

function Chocolate:update(dt, revealed)
  local seg = self.queue[1]
  if seg then
    seg.t = seg.t + dt
    if seg.t >= seg.dur then
      table.remove(self.queue, 1)
      if seg.to then self.view = seg.to end
      if seg.sound then audio.play(seg.sound) end
    end
  elseif revealed and self.wrapT < 1 and not self.waitWrap then
    self.wrapT = math.min(1, self.wrapT + dt / T.wrap)
  end
end

local function drawFrame(l, alpha)
  local w, h = l.cols * l.size + 12, l.rows * l.size + 12
  ui.col("metalDark", alpha) ui.rr("fill", -w / 2 - 3, -h / 2 - 1, w + 6, h + 6, 8)
  ui.col("metalLight", alpha) ui.rr("fill", -w / 2, -h / 2, w, h, 6)
end

function Chocolate:draw(revealed, lifted)
  local seg, v = self.queue[1], self.view
  lg.push()
  lg.translate(self.x, self.y)
  lg.scale(self.scale)
  if seg and seg.kind == "wiggle" then
    lg.translate(math.sin(seg.t * 45) * 9 * (1 - seg.t / seg.dur), 0)
  end
  local w, h = v.cols * v.size, v.rows * v.size
  if not seg or seg.kind == "wiggle" then
    ui.col("shadow", lifted and 0.25 or 0.18)
    local d = lifted and 12 or 4
    lg.rectangle("fill", -w / 2 + d * 0.5, -h / 2 + d, w, h, 5)
  end
  local target = seg and (seg.to or v)
  if seg and seg.frame then drawFrame(target, seg.kind == "flow" and ui.ease(seg.t / seg.dur * 3) or 1) end

  local looseFrom = seg and seg.loose and self.n - seg.loose or self.n
  for i = 0, self.n - 1 do
    local x, y, _ = place(v, i)
    local size = v.size
    if seg and seg.kind == "flow" then
      local x2, y2, col = place(seg.to, i)
      local delay = col / math.max(1, seg.to.cols) * 0.5
      local p = ui.ease((seg.t / seg.dur - delay) / 0.5)
      x, y, size = ui.lerp(x, x2, p), ui.lerp(y, y2, p) - math.sin(p * math.pi) * 14, ui.lerp(size, seg.to.size, p)
    elseif i >= looseFrom and seg.kind == "wobble" then
      x, y = x + math.sin(seg.t * 22 + i) * size * 0.12, y + math.cos(seg.t * 17 + i * 2) * size * 0.08
    end
    lg.setColor(1, 1, 1)
    -- Mid-flow sizes reuse the final image, so few images are ever made.
    local img = pieceImage(seg and seg.kind == "flow" and seg.to.size or v.size)
    lg.draw(img, x - size / 2, y - size / 2, 0, size / img:getWidth())
    if i >= looseFrom and seg.kind == "wobble" then
      ui.col("loose") lg.setLineWidth(3)
      ui.rr("line", x - size / 2 + 1, y - size / 2 + 1, size - 2, size - 2, size * 0.2)
    end
  end

  if revealed and (not seg or seg.kind == "wiggle") and self.wrapT > 0 then
    Chocolate.wrapper(numbers.family(self.n), w, h, ui.ease(self.wrapT))
  end
  if not (seg and seg.kind == "flow") then
    local tv = target or v
    lg.push()
    lg.translate(tv.cols * tv.size / 2, tv.rows * tv.size / 2)
    lg.scale(1 / math.max(0.6, self.scale))
    Chocolate.tag(self.n, 0, 12, 18)
    lg.pop()
  end
  lg.pop()
end

return Chocolate
