-- Plain-Lua test runner: luajit tests/run.lua   (or: love . --test)
if not love then package.path = "./?.lua;" .. package.path end

local suites = { "tests.test_numbers", "tests.test_orders", "tests.test_progress", "tests.test_chapters", "tests.test_lines" }

local function show(v)
  if type(v) ~= "table" then return tostring(v) end
  local keys, out = {}, {}
  for k in pairs(v) do keys[#keys + 1] = k end
  table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
  for _, k in ipairs(keys) do out[#out + 1] = tostring(k) .. "=" .. show(v[k]) end
  return "{" .. table.concat(out, ",") .. "}"
end

local checks = 0
local t = {}
function t.eq(got, want, what)
  checks = checks + 1
  if show(got) ~= show(want) then
    error((what or "value") .. ": got " .. show(got) .. ", want " .. show(want), 2)
  end
end
function t.ok(v, what)
  checks = checks + 1
  if not v then error(what or "expected true", 2) end
end

local function run()
  local passed, failed = 0, 0
  for _, name in ipairs(suites) do
    for _, case in ipairs(require(name)) do
      local ok, err = pcall(case[2], t)
      if ok then passed = passed + 1 else
        failed = failed + 1
        print("FAIL " .. name .. " / " .. case[1] .. "\n     " .. tostring(err))
      end
    end
  end
  print(string.format("%d passed, %d failed, %d checks", passed, failed, checks))
  return failed == 0
end

if not love then os.exit(run() and 0 or 1) end
return run
