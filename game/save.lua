-- Load and save through love.filesystem. One Lua table, version 1.
local serialize = require("core.serialize")
local chapters = require("core.chapters")
local editions = require("data.editions")
local lines = require("core.lines")

local save = { FILE = "save.lua", BACKUP = "save_backup.lua", VERSION = 1 }

function save.freshSlot(id)
  return { chapter = 1, ordersServed = 0, records = chapters.freshRecords(editions[id]), coins = 0, decorations = {} }
end

function save.fresh()
  return {
    version = save.VERSION, edition = nil,
    little = save.freshSlot("little"), master = save.freshSlot("master"),
    settings = { sound = true },
    said = lines.freshMemory(),
  }
end

local function valid(data)
  if type(data) ~= "table" or data.version ~= save.VERSION or type(data.settings) ~= "table" then return false end
  for id, ed in pairs(editions) do
    local s = data[id]
    if type(s) ~= "table" or type(s.records) ~= "table" or #s.records ~= ed.top
      or type(s.chapter) ~= "number" or type(s.ordersServed) ~= "number" or type(s.coins) ~= "number" then
      return false
    end
    s.decorations = s.decorations or {}
  end
  data.said = data.said or lines.freshMemory() -- saves from before customers remembered
  return true
end

function save.load()
  -- Look before reading: in the browser build, reading a missing file breaks the call.
  if not love.filesystem.getInfo(save.FILE) then return save.fresh() end
  local text = love.filesystem.read(save.FILE)
  if not text then return save.fresh() end
  local data = serialize.fromString(text)
  if valid(data) then return data end
  love.filesystem.write(save.BACKUP, text) -- unknown version or damaged: keep it, start fresh
  return save.fresh()
end

function save.write(data)
  love.filesystem.write(save.FILE, serialize.toString(data))
end

return save
