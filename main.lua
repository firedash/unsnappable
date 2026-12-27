local app

function love.load(args)
  local flags = {}
  for _, a in ipairs(args) do
    local k, v = a:match("^%-%-(%w+)=?(.*)$")
    if k then flags[k] = v ~= "" and v or true end
  end
  if flags.test then
    love.event.quit(require("tests.run")() and 0 or 1)
    return
  end
  app = require("game.app")
  app.load(flags)
  if flags.bot then require("tests.bot").start(app, flags) end
end

function love.update(dt) if app then app.update(math.min(dt, 1 / 20)) end end
function love.draw() if app then app.draw() end end
function love.resize() if app then app.resize() end end

-- One pointer over mouse and touch. LÖVE also reports touches as mouse events; skip those.
function love.mousepressed(x, y, b, istouch) if app and b == 1 and not istouch then app.pointer("press", x, y, "mouse") end end
function love.mousemoved(x, y, _, _, istouch) if app and not istouch then app.pointer("move", x, y, "mouse") end end
function love.mousereleased(x, y, b, istouch) if app and b == 1 and not istouch then app.pointer("release", x, y, "mouse") end end
function love.touchpressed(id, x, y) if app then app.pointer("press", x, y, id) end end
function love.touchmoved(id, x, y) if app then app.pointer("move", x, y, id) end end
function love.touchreleased(id, x, y) if app then app.pointer("release", x, y, id) end end

function love.keypressed(key) if app then app.key(key) end end
function love.textinput(s) if app then app.text(s) end end
