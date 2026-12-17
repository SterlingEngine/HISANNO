-- HISANNO loader v3
-- Единственная сборка: HISANNO.lua (readable, v2.13.1) из репозитория SterlingEngine/HISANNO.
-- Особенности: пин по SHA + зеркала, таймаут на каждый источник, видимые тосты (консоль у многих пустая).

local COMMIT = "381da1c1e80195a8fa91d3264b5770ca8be853b6"
local BRANCH = "arena/d3cb358e-hisanno"

local sources = {
  "https://cdn.jsdelivr.net/gh/SterlingEngine/HISANNO@" .. COMMIT .. "/HISANNO.lua",
  "https://raw.githubusercontent.com/SterlingEngine/HISANNO/" .. COMMIT .. "/HISANNO.lua",
  "https://cdn.jsdelivr.net/gh/SterlingEngine/HISANNO@" .. BRANCH .. "/HISANNO.lua",
  "https://raw.githubusercontent.com/SterlingEngine/HISANNO/" .. BRANCH .. "/HISANNO.lua?v=2140",
  "https://raw.githack.com/SterlingEngine/HISANNO/" .. BRANCH .. "/HISANNO.lua",
}

local WAIT_ = (task and task.wait) or wait
local SPAWN_ = (task and task.spawn) or spawn

local function toast(message)
  local text = tostring(message or "")
  if #text > 150 then
    text = string.sub(text, 1, 150) .. "..."
  end
  pcall(function()
    print("[HISANNO] " .. text)
  end)
  SPAWN_(function()
    local okGui, gui = pcall(function()
      return game:GetService("StarterGui")
    end)
    if not okGui or not gui then
      return
    end
    for _ = 1, 40 do
      local ok = pcall(function()
        gui:SetCore("SendNotification", { Title = "HISANNO", Text = text, Duration = 6 })
      end)
      if ok then
        return
      end
      WAIT_(0.5)
    end
  end)
end

local function fetch(url)
  local body, done, err = nil, false, nil
  SPAWN_(function()
    local ok, res = pcall(function()
      return game:HttpGet(url)
    end)
    if ok and type(res) == "string" and #res > 100000 then
      body = res
    else
      err = ok and ("короткий ответ: " .. tostring(ok and #tostring(res) or 0)) or tostring(res)
    end
    done = true
  end)
  local waited = 0
  while not done and waited < 12 do
    WAIT_(0.25)
    waited = waited + 0.25
  end
  if not done then
    return nil, "таймаут (сеть блокирует домен)"
  end
  if body then
    return body
  end
  return nil, err or "ошибка загрузки"
end

toast("HISANNO loader - starting...")

local code, used, lastWhy = nil, nil, nil
for i, url in ipairs(sources) do
  local body, why = fetch(url)
  if body then
    code, used = body, i
    break
  end
  lastWhy = why
end

if not code then
  toast("Error: the script could not be downloaded (" .. tostring(lastWhy) .. ")")
  return false
end

toast("Downloaded from mirror " .. tostring(used) .. "/" .. tostring(#sources) .. ", launching...")

local chunk, compileErr = loadstring(code, "@HISANNO.lua")
if not chunk then
  toast("Error: syntax error (" .. tostring(compileErr) .. ")")
  return false
end

local ok, runErr = pcall(chunk)
if not ok then
  toast("Error: " .. tostring(runErr))
  return false
end

return true
