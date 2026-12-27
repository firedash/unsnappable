-- Tweens and particles. Decoration only: rules never read this state.
local ui = require("game.ui")
local lg = love.graphics
local fx = { tweens = {}, bits = {} }

function fx.clear() fx.tweens, fx.bits = {}, {} end

-- Move obj's fields to the values in "to". A new tween on the same object replaces the old one.
function fx.tween(obj, dur, to, done)
  for i = #fx.tweens, 1, -1 do
    if fx.tweens[i].obj == obj then table.remove(fx.tweens, i) end
  end
  local from = {}
  for k in pairs(to) do from[k] = obj[k] end
  table.insert(fx.tweens, { obj = obj, t = 0, dur = dur, from = from, to = to, done = done })
end

function fx.moving(obj)
  for _, tw in ipairs(fx.tweens) do if tw.obj == obj then return true end end
  return false
end

function fx.burst(x, y, count, colors, speed)
  for _ = 1, count do
    local a, v = math.random() * math.pi * 2, (speed or 220) * (0.4 + math.random() * 0.8)
    fx.bits[#fx.bits + 1] = {
      x = x, y = y, vx = math.cos(a) * v, vy = math.sin(a) * v - 120, g = 520,
      life = 0.7 + math.random() * 0.5, t = 0, r = 3 + math.random() * 4,
      color = colors[math.random(#colors)], spin = math.random() * 6,
    }
  end
end

function fx.steam(x, y, count)
  for _ = 1, count do
    fx.bits[#fx.bits + 1] = {
      x = x + math.random(-26, 26), y = y, vx = math.random(-12, 12), vy = -50 - math.random(50), g = -10,
      life = 0.8 + math.random() * 0.5, t = 0, r = 6 + math.random() * 7, color = "white", soft = true, spin = 0,
    }
  end
end

-- A coin that drops from the customer into the jar.
function fx.coin(x, y, tx, ty, delay, done)
  fx.bits[#fx.bits + 1] = { coin = true, x0 = x, y0 = y, tx = tx, ty = ty, t = -delay, life = 0.7, done = done }
end

function fx.update(dt)
  local finished = {}
  for i = #fx.tweens, 1, -1 do
    local tw = fx.tweens[i]
    tw.t = tw.t + dt
    local p = ui.ease(tw.t / tw.dur)
    for k, v in pairs(tw.to) do tw.obj[k] = ui.lerp(tw.from[k], v, p) end
    if tw.t >= tw.dur then
      table.remove(fx.tweens, i)
      if tw.done then finished[#finished + 1] = tw.done end
    end
  end
  for i = #fx.bits, 1, -1 do
    local b = fx.bits[i]
    b.t = b.t + dt
    if not b.coin then
      b.vy = b.vy + b.g * dt
      b.x, b.y = b.x + b.vx * dt, b.y + b.vy * dt
    end
    if b.t >= b.life then
      table.remove(fx.bits, i)
      if b.done then finished[#finished + 1] = b.done end
    end
  end
  for _, f in ipairs(finished) do f() end
end

function fx.drawCoin(x, y, r, squash)
  ui.col("coinDark") lg.ellipse("fill", x, y + r * 0.12, r * (squash or 1), r)
  ui.col("coin") lg.ellipse("fill", x, y, r * (squash or 1), r)
  ui.col("coinDark") lg.setLineWidth(2) lg.ellipse("line", x, y, r * 0.65 * (squash or 1), r * 0.65)
end

function fx.draw()
  for _, b in ipairs(fx.bits) do
    if b.coin then
      if b.t > 0 then
        local p = b.t / b.life
        fx.drawCoin(ui.lerp(b.x0, b.tx, p), ui.lerp(b.y0, b.ty, p) - math.sin(p * math.pi) * 60, 15,
          math.max(0.2, math.abs(math.cos(b.t * 9))))
      end
    else
      ui.col(b.color, (1 - b.t / b.life) * (b.soft and 0.5 or 1))
      if b.soft then lg.circle("fill", b.x, b.y, b.r * (1 + b.t))
      else
        lg.push() lg.translate(b.x, b.y) lg.rotate(b.spin + b.t * 5)
        lg.rectangle("fill", -b.r, -b.r / 2, b.r * 2, b.r, 2) lg.pop()
      end
    end
  end
end

return fx
