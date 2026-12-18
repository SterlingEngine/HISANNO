-- HISANNO loader v3
-- Единственная сборка: HISANNO.lua (readable, v2.14.41) из репозитория SterlingEngine/HISANNO.
-- Особенности: пин по SHA + зеркала, таймаут на каждый источник, видимые тосты (консоль у многих пустая).

local COMMIT = "b0e080e1716754c9f2f12bae5dd9f304a3fcdf47"
local BRANCH = "arena/d3cb358e-hisanno"

local sources = {
  "https://cdn.jsdelivr.net/gh/SterlingEngine/HISANNO@" .. COMMIT .. "/HISANNO.lua",
  "https://raw.githubusercontent.com/SterlingEngine/HISANNO/" .. COMMIT .. "/HISANNO.lua?v=21441",
  "https://raw.githubusercontent.com/SterlingEngine/HISANNO/" .. BRANCH .. "/HISANNO.lua?v=21441",
  "https://cdn.jsdelivr.net/gh/SterlingEngine/HISANNO@" .. BRANCH .. "/HISANNO.lua",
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
end

-- Loading card: our own ScreenGui instead of StarterGui:SetCore notifications,
-- which block the client while CoreGui is starting up (that was the freeze).
local function card(text)
  pcall(function()
    local old = getgenv and getgenv().HISANNO_LOADER
    if old then
      pcall(function() old:Destroy() end)
    end
  end)
  local made = nil
  pcall(function()
    local parent = game:GetService("CoreGui")
    if typeof and typeof(gethui) == "function" then
      local ok, alt = pcall(gethui)
      if ok and alt then
        parent = alt
      end
    end
    local sg = Instance.new("ScreenGui")
    sg.Name = "HISANNO_LOADER"
    sg.IgnoreGuiInset = true
    sg.ResetOnSpawn = false
    sg.DisplayOrder = 900
    local box = Instance.new("Frame")
    box.Name = "Card"
    box.AnchorPoint = Vector2.new(0.5, 0)
    box.Position = UDim2.new(0.5, 0, 0, 92)
    box.Size = UDim2.fromOffset(206, 44)
    box.BackgroundColor3 = Color3.fromRGB(18, 18, 23)
    box.BackgroundTransparency = 0.04
    box.BorderSizePixel = 0
    box.Parent = sg
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 13)
    corner.Parent = box
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(138, 92, 246)
    stroke.Transparency = 0.45
    stroke.Thickness = 1
    stroke.Parent = box
    local dot = Instance.new("Frame")
    dot.AnchorPoint = Vector2.new(0, 0.5)
    dot.Position = UDim2.new(0, 16, 0.5, 0)
    dot.Size = UDim2.fromOffset(8, 8)
    dot.BackgroundColor3 = Color3.fromRGB(138, 92, 246)
    dot.BorderSizePixel = 0
    dot.Parent = box
    local dotCorner = Instance.new("UICorner")
    dotCorner.CornerRadius = UDim.new(1, 0)
    dotCorner.Parent = dot
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Position = UDim2.fromOffset(34, 0)
    label.Size = UDim2.new(1, -46, 1, 0)
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 13
    label.TextColor3 = Color3.fromRGB(246, 246, 248)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextTruncate = Enum.TextTruncate.AtEnd
    label.Text = text
    label.Parent = box
    sg.Parent = parent
    made = sg
    if getgenv then
      getgenv().HISANNO_LOADER_TEXT = function(stage)
        pcall(function()
          label.Text = "HISANNO - " .. tostring(stage)
        end)
      end
    end
  end)
  pcall(function()
    if getgenv and made then
      getgenv().HISANNO_LOADER = made
    end
  end)
end

card("HISANNO loading...")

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
