-- Colours, text and small drawing helpers in virtual coordinates.
local palette = require("data.palette")
local lg = love.graphics

local ui = { scale = 1, time = 0 }

local parsed = {}
function ui.rgb(name)
  local c = parsed[name]
  if not c then
    local hex = palette[name] or name
    c = {}
    for i = 1, 3 do c[i] = tonumber(hex:sub(2 * i, 2 * i + 1), 16) / 255 end
    parsed[name] = c
  end
  return c[1], c[2], c[3]
end

function ui.col(name, a)
  local r, g, b = ui.rgb(name)
  lg.setColor(r, g, b, a or 1)
end

-- Fonts are made at the real pixel size, so text stays sharp when the window grows.
local fonts = {}
local function font(size)
  local px = math.max(6, math.floor(size * ui.scale + 0.5))
  if not fonts[px] then fonts[px] = lg.newFont(px) end
  return fonts[px]
end

ui.images = {} -- piece pictures, also made at the real pixel size

function ui.resize() fonts, ui.images = {}, {} end

function ui.textWidth(s, size) return font(size):getWidth(s) / ui.scale end

-- Text centred on x, y; align "left" starts at x.
function ui.text(s, x, y, size, align)
  local f = font(size)
  s = tostring(s)
  local w, h = f:getWidth(s) / ui.scale, f:getHeight() / ui.scale
  lg.setFont(f)
  lg.print(s, align == "left" and x or align == "right" and x - w or x - w / 2, y - h / 2, 0, 1 / ui.scale)
end

-- Wrapped text from the top left. Returns its height.
function ui.para(s, x, y, width, size)
  local f = font(size)
  local _, lines = f:getWrap(s, width * ui.scale)
  lg.setFont(f)
  for i, line in ipairs(lines) do
    lg.print(line, x, y + (i - 1) * f:getHeight() * 1.2 / ui.scale, 0, 1 / ui.scale)
  end
  return #lines * f:getHeight() * 1.2 / ui.scale
end

-- The largest size, from size down, at which the text wraps to at most this many lines.
-- Letters are rounded to whole pixels, so on small screens they come out a little wider.
function ui.fitSize(s, width, size, most)
  while size > 8 do
    local _, lines = font(size):getWrap(s, width * ui.scale)
    if #lines <= most then break end
    size = size - 0.5
  end
  return size
end

-- Wrapped text centred on x, y.
function ui.paraCenter(s, x, y, width, size)
  local f = font(size)
  local _, lines = f:getWrap(s, width * ui.scale)
  local step = f:getHeight() * 1.08 / ui.scale
  for i, line in ipairs(lines) do ui.text(line, x, y + (i - (#lines + 1) / 2) * step, size) end
end

function ui.rr(mode, x, y, w, h, r) lg.rectangle(mode, x, y, w, h, r or 8, r or 8) end

-- A soft panel: shadow, fill and outline.
function ui.panel(x, y, w, h, fill, r, line)
  ui.col("shadow", 0.18) ui.rr("fill", x, y + 4, w, h, r or 14)
  ui.col(fill) ui.rr("fill", x, y, w, h, r or 14)
  if line then ui.col(line) lg.setLineWidth(3) ui.rr("line", x, y, w, h, r or 14) end
end

function ui.inside(rect, x, y)
  return x >= rect[1] and y >= rect[2] and x < rect[1] + rect[3] and y < rect[2] + rect[4]
end

function ui.center(rect) return rect[1] + rect[3] / 2, rect[2] + rect[4] / 2 end

function ui.glow(rect, a)
  ui.col("glow", (a or 1) * (0.55 + 0.35 * math.sin(ui.time * 6)))
  lg.setLineWidth(6)
  ui.rr("line", rect[1] + 3, rect[2] + 3, rect[3] - 6, rect[4] - 6, 16)
end

function ui.clamp(v, lo, hi) return math.max(lo, math.min(hi, v)) end
function ui.lerp(a, b, t) return a + (b - a) * t end
function ui.ease(t) t = ui.clamp(t, 0, 1) return t * t * (3 - 2 * t) end

return ui
