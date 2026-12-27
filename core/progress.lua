-- Number records and reveal rules. Pure Lua: no love.* calls.
local numbers = require("core.numbers")

local progress = {}

local LARGEST_TRAY = 10

function progress.new(topNumber)
  local records = {}
  for n = 1, topNumber do
    records[n] = { n = n, status = "unseen", trays = {}, boxesFound = {}, pulled = false }
  end
  return records
end

function progress.isRevealed(records, n)
  return records[n] ~= nil and records[n].status == "revealed"
end

local function reveal(rec, events)
  rec.status = "revealed"
  events[#events + 1] = { type = "revealed", n = rec.n, family = numbers.family(rec.n) }
end

local function slabReady(records, rec)
  if rec.status ~= "boxed" or not rec.pulled then return false end
  for _, p in ipairs(numbers.primeFactors(rec.n)) do
    if not progress.isRevealed(records, p) then return false end
  end
  return true
end

local function traysDone(rec)
  for _, r in ipairs(numbers.requiredTrays(rec.n)) do
    if not rec.trays[r] then return false end
  end
  return true
end

local function anyFit(rec)
  for _, r in ipairs(numbers.requiredTrays(rec.n)) do
    if rec.trays[r] == "fit" then return true end
  end
  return false
end

local function see(records, n, events)
  local rec = records[n]
  if rec and rec.status == "unseen" then
    rec.status = "seen"
    events[#events + 1] = { type = "seen", n = n }
    if n == 1 then reveal(rec, events) end
  end
end

function progress.see(records, n)
  local events = {}
  see(records, n, events)
  return events
end

local function addBox(rec, rows, cols)
  local box = numbers.canonical(rows, cols)
  local at = #rec.boxesFound + 1
  for i, b in ipairs(rec.boxesFound) do
    if b.rows == box.rows then return end
    if b.rows > box.rows then at = i break end
  end
  table.insert(rec.boxesFound, at, box)
end

function progress.recordTray(records, n, r, smart)
  local events = {}
  local rec = records[n]
  if not rec then return events end
  see(records, n, events)
  if n == 1 then return events end

  local result = numbers.mould(n, r)
  if result.kind == "too_big" then return events end
  rec.trays[r] = result.kind
  if result.kind == "fit" then addBox(rec, result.rows, result.cols) end
  if smart and result.kind == "leftover" then
    for m = 2 * r, LARGEST_TRAY, r do
      if m <= n and not rec.trays[m] then
        rec.trays[m] = "crossed"
        events[#events + 1] = { type = "crossed", n = n, r = m }
      end
    end
  end

  if rec.status == "seen" and traysDone(rec) then
    if anyFit(rec) then
      rec.status = "boxed"
      events[#events + 1] = { type = "boxed", n = n }
      if slabReady(records, rec) then reveal(rec, events) end
    else
      reveal(rec, events)
      for m = 1, #records do
        if slabReady(records, records[m]) then reveal(records[m], events) end
      end
    end
  end
  return events
end

function progress.recordPull(records, n)
  local events = {}
  local rec = records[n]
  if not rec or (rec.status ~= "boxed" and rec.status ~= "revealed") then return events end
  if numbers.isPrime(n) or n == 1 then return events end
  rec.pulled = true
  if slabReady(records, rec) then reveal(rec, events) end
  return events
end

function progress.pantry(records)
  local out = {}
  for n = 2, #records do
    if records[n].status == "revealed" and numbers.isPrime(n) then out[#out + 1] = n end
  end
  return out
end

function progress.revealedCount(records)
  local c = 0
  for n = 1, #records do
    if records[n].status == "revealed" then c = c + 1 end
  end
  return c
end

-- The stick a boxed, pulled slab is still waiting for (its last stick first), or nil.
function progress.nextToTest(records, n)
  local rec = records[n]
  if not rec or rec.status ~= "boxed" or not rec.pulled then return nil end
  local factors = numbers.primeFactors(n)
  for i = #factors, 1, -1 do
    if not progress.isRevealed(records, factors[i]) then return factors[i] end
  end
  return nil
end

return progress
