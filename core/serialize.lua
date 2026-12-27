-- Table to string and back. Pure Lua. Only plain data: numbers, strings, booleans, tables.
local serialize = {}

local function write(v, out, indent)
  local t = type(v)
  if t == "number" then
    out[#out + 1] = string.format("%.14g", v)
  elseif t == "boolean" then
    out[#out + 1] = tostring(v)
  elseif t == "string" then
    out[#out + 1] = string.format("%q", v)
  elseif t == "table" then
    local keys = {}
    for k in pairs(v) do keys[#keys + 1] = k end
    table.sort(keys, function(a, b)
      if type(a) == type(b) then return a < b end
      return type(a) == "number"
    end)
    out[#out + 1] = "{\n"
    local inner = indent .. " "
    for _, k in ipairs(keys) do
      out[#out + 1] = inner .. "["
      write(k, out, inner)
      out[#out + 1] = "]="
      write(v[k], out, inner)
      out[#out + 1] = ",\n"
    end
    out[#out + 1] = indent .. "}"
  else
    error("cannot serialize a " .. t)
  end
end

function serialize.toString(v)
  local out = { "return " }
  write(v, out, "")
  out[#out + 1] = "\n"
  return table.concat(out)
end

-- Returns the table, or nil and an error. The chunk runs in an empty environment.
function serialize.fromString(s)
  if type(s) ~= "string" or s:sub(1, 1) == "\27" then return nil, "not text" end
  local chunk, err = loadstring(s, "save")
  if not chunk then return nil, err end
  setfenv(chunk, {})
  local ok, result = pcall(chunk)
  if not ok then return nil, result end
  if type(result) ~= "table" then return nil, "not a table" end
  return result
end

return serialize
