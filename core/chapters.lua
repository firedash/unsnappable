-- Chapter flow and unlocks. Pure Lua: no love.* calls.
local numbers = require("core.numbers")
local progress = require("core.progress")

local chapters = {}

-- A running chapter: its data plus served, lastN, courier visits and finished pairs.
-- index past the last chapter gives the endless shop.
function chapters.start(edition, index, saved)
  saved = saved or {}
  local list = edition.chapters
  local data = list[index] or list.endless
  local run = {}
  for k, v in pairs(data) do run[k] = v end
  run.index = math.min(index, #list + 1)
  run.maxShare = edition.maxShare
  run.served = saved.served or 0
  run.lastN = saved.lastN
  run.courier = saved.courier or {}
  run.pairsDone = saved.pairsDone or 0
  run.unlocked = chapters.unlocks(edition, run.index)
  return run
end

function chapters.unlocks(edition, index)
  local set = {}
  for i = 1, math.min(index, #edition.chapters) do
    for _, u in ipairs(edition.chapters[i].unlocks) do set[u] = true end
  end
  return set
end

function chapters.indexOf(edition, id)
  for i, c in ipairs(edition.chapters) do
    if c.id == id then return i end
  end
  if edition.chapters.endless.id == id then return #edition.chapters + 1 end
  return nil
end

-- Call once when an order ends.
function chapters.finishOrder(run, order)
  if order.visit == 1 then
    table.insert(run.courier, { n = order.n, at = run.served })
  elseif order.visit == 2 then
    for i, v in ipairs(run.courier) do
      if v.n == order.n then
        table.remove(run.courier, i)
        run.pairsDone = run.pairsDone + 1
        break
      end
    end
  end
  run.served = run.served + 1
end

function chapters.isComplete(run, records)
  local done = run.done
  if not done then return false end
  if done.orders and run.served < done.orders then return false end
  if done.pairs and run.pairsDone < done.pairs then return false end
  local sticks, big = 0, 0
  for _, p in ipairs(progress.pantry(records)) do
    sticks = sticks + 1
    if p > 50 then big = big + 1 end
  end
  if done.sticksRevealed and sticks < done.sticksRevealed then return false end
  if done.pantrySticks and sticks < done.pantrySticks then return false end
  if done.sticksAbove50 and big < done.sticksAbove50 then return false end
  if done.allRevealed then
    for n = done.allRevealed[1], done.allRevealed[2] do
      if not progress.isRevealed(records, n) then return false end
    end
  end
  return true
end

-- Records at the start of an edition: some sticks may begin already revealed.
function chapters.freshRecords(edition)
  local records = progress.new(edition.top)
  for _, p in ipairs(edition.startSticks) do
    for _, r in ipairs(numbers.requiredTrays(p)) do progress.recordTray(records, p, r) end
  end
  return records
end

return chapters
