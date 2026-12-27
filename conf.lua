function love.conf(t)
  t.identity = "chocolatier"
  t.version = "11.5"
  t.window.title = "Chocolatier"
  t.window.width, t.window.height = 1280, 720
  t.window.minwidth, t.window.minheight = 640, 360
  t.window.resizable = true
  t.window.highdpi = true
  t.window.msaa = 4
  t.modules.joystick = false
  t.modules.physics = false
  t.modules.video = false
  for _, a in ipairs(arg or {}) do
    if a == "--test" then t.window = nil end
  end
end
