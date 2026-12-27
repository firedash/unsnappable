-- Every sound is generated here. There are no audio files.
local tuning = require("data.tuning")
local audio = { enabled = true, played = {} }

local RATE = 22050
local sources = {}

-- notes: { {at, freq, dur, volume, slideTo} }; noise: { at, dur, volume, smooth }
local function synth(length, notes, noise)
  local count = math.floor(length * RATE)
  local data = love.sound.newSoundData(count, RATE, 16, 1)
  local mix = {}
  for i = 0, count - 1 do mix[i] = 0 end
  for _, n in ipairs(notes or {}) do
    local at, freq, dur, vol, slide = n[1], n[2], n[3], n[4], n[5] or n[2]
    local phase, first = 0, math.floor(at * RATE)
    for i = 0, math.min(count - first, math.floor(dur * RATE)) - 1 do
      local p = i / (dur * RATE)
      phase = phase + (freq + (slide - freq) * p) / RATE * 2 * math.pi
      local env = math.min(1, i / 80) * (1 - p) * (1 - p)
      mix[first + i] = mix[first + i] + (math.sin(phase) + 0.25 * math.sin(2 * phase)) * env * vol
    end
  end
  for _, n in ipairs(noise or {}) do
    local first, len, last = math.floor(n[1] * RATE), n[2] * RATE, 0
    for i = 0, math.min(count - first, math.floor(len)) - 1 do
      last = last + (math.random() * 2 - 1 - last) * n[4]
      mix[first + i] = mix[first + i] + last * n[3] * (1 - i / len)
    end
  end
  for i = 0, count - 1 do data:setSample(i, math.max(-1, math.min(1, mix[i]))) end
  return love.audio.newSource(data)
end

local recipes = {
  fit         = function() return synth(0.16, { { 0, 520, 0.05, 0.4, 380 }, { 0.05, 780, 0.1, 0.35 } }, { { 0, 0.03, 0.5, 0.6 } }) end,
  leftover    = function() return synth(0.5, { { 0, 330, 0.22, 0.35, 300 }, { 0.2, 262, 0.28, 0.35, 230 } }) end,
  refuse      = function() return synth(0.16, { { 0, 150, 0.15, 0.7, 90 } }, { { 0, 0.04, 0.4, 0.15 } }) end,
  snap        = function() return synth(0.14, { { 0, 900, 0.04, 0.3, 300 } }, { { 0, 0.09, 0.9, 0.7 } }) end,
  roll        = function() return synth(0.36, { { 0, 120, 0.34, 0.35, 190 } }, { { 0, 0.34, 0.9, 0.08 } }) end,
  sizzle      = function() return synth(0.8, nil, { { 0, 0.8, 0.4, 0.9 } }) end,
  bake        = function() return synth(0.7, { { 0.45, 1320, 0.25, 0.35 } }, { { 0, 0.45, 0.9, 0.05 } }) end,
  pull        = function() return synth(0.3, { { 0, 220, 0.26, 0.45, 520 } }, { { 0.2, 0.06, 0.5, 0.5 } }) end,
  reveal      = function() return synth(1.1, { { 0, 659, 0.5, 0.28 }, { 0.12, 831, 0.5, 0.28 }, { 0.24, 988, 0.6, 0.28 }, { 0.36, 1319, 0.7, 0.28 } }) end,
  coin        = function() return synth(0.35, { { 0, 988, 0.08, 0.3 }, { 0.07, 1319, 0.28, 0.3 } }) end,
  bell        = function() return synth(1.0, { { 0, 1568, 1.0, 0.35 }, { 0, 3136, 0.5, 0.14 }, { 0, 4200, 0.25, 0.08 } }) end,
  serve_ok    = function() return synth(0.6, { { 0, 523, 0.2, 0.3 }, { 0.1, 659, 0.2, 0.3 }, { 0.2, 784, 0.4, 0.3 } }) end,
  serve_retry = function() return synth(0.4, { { 0, 196, 0.36, 0.5, 220 } }) end,
}
audio.recipes = recipes

function audio.load(enabled)
  audio.enabled = enabled
  if not love.audio then return end
  for name, make in pairs(recipes) do
    local ok, src = pcall(make)
    if ok then
      src:setVolume(tuning.volume)
      sources[name] = src
    end
  end
end

function audio.play(name)
  assert(recipes[name], "unknown sound " .. tostring(name))
  audio.played[name] = (audio.played[name] or 0) + 1
  local src = sources[name]
  if audio.enabled and src then
    src:stop()
    src:play()
  end
end

return audio
