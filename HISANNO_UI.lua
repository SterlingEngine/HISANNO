-- HISANNO forwarder
-- Keeps the old entry point .../HISANNO_UI.lua working and always launches the
-- current build from HISANNO.lua (pinned commit first, then mirrors).

local COMMIT = "4615fb1a1faf6e059065092edabc79af997cd513"
local BRANCH = "arena/d3cb358e-hisanno"
local TAG = "?v=21440"

local SOURCES = {
    "https://cdn.jsdelivr.net/gh/SterlingEngine/HISANNO@" .. COMMIT .. "/HISANNO.lua",
    "https://raw.githubusercontent.com/SterlingEngine/HISANNO/" .. COMMIT .. "/HISANNO.lua" .. TAG,
    "https://raw.githubusercontent.com/SterlingEngine/HISANNO/" .. BRANCH .. "/HISANNO.lua" .. TAG,
    "https://cdn.jsdelivr.net/gh/SterlingEngine/HISANNO@" .. COMMIT .. "/HISANNO.lua",
}

local WAIT = (task and task.wait) or wait
local SPAWN = (task and task.spawn) or spawn

local function toast(text)
    local msg = tostring(text or "")
    if #msg > 150 then
        msg = string.sub(msg, 1, 150) .. "..."
    end
    pcall(function()
        print("[HISANNO] " .. msg)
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

local function compile(code)
    local loader = loadstring or load
    local ok, chunk = pcall(loader, code)
    if ok and typeof and typeof(chunk) == "function" then
        return chunk
    end
    if ok and type(chunk) == "function" then
        return chunk
    end
    return nil, chunk
end

local lastErr = "no source reached"
for index = 1, #SOURCES do
    local url = SOURCES[index]
    local got, body = pcall(function()
        return game:HttpGet(url)
    end)
    if got and type(body) == "string" and #body > 60000 and string.find(body, "HISANNO", 1, true) then
        local chunk, cerr = compile(body)
        if chunk then
            toast("Loaded")
            local ran, rerr = pcall(chunk)
            if not ran then
                toast("Failed")
                pcall(function()
                    local old = getgenv and getgenv().HISANNO_LOADER
                    if old then
                        old:Destroy()
                    end
                end)
            end
            return
        end
        lastErr = "mirror " .. index .. ": compile failed (" .. tostring(cerr) .. ")"
    elseif got then
        lastErr = "mirror " .. index .. ": empty or short response"
    else
        lastErr = "mirror " .. index .. ": " .. tostring(body)
    end
end

toast("Failed")
