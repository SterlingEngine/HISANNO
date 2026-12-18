-- HISANNO loader (same behaviour as HISANNO_UI.lua): pinned commit first, then mirrors.
-- HISANNO forwarder
-- Keeps the old entry point .../HISANNO_UI.lua working and always launches the
-- current build from HISANNO.lua (pinned commit first, then mirrors).

local COMMIT = "5ffaf4eba345f84ffe53adfab23db10cbeb272ec"
local BRANCH = "arena/d3cb358e-hisanno"
local TAG = "?v=21445"

-- raw.githubusercontent.com stays first: it is the host that has always worked
-- for the user. Every extra mirror is only a fallback.
local SOURCES = {
    "https://raw.githubusercontent.com/SterlingEngine/HISANNO/" .. COMMIT .. "/HISANNO.lua" .. TAG,
    "https://raw.githubusercontent.com/SterlingEngine/HISANNO/" .. BRANCH .. "/HISANNO.lua" .. TAG,
    "https://cdn.jsdelivr.net/gh/SterlingEngine/HISANNO@" .. COMMIT .. "/HISANNO.lua",
}

local WAIT = (task and task.wait) or wait

local function wall()
    local ok, t = pcall(function()
        return tick()
    end)
    if ok and type(t) == "number" then
        return t
    end
    return os.time()
end

local function log(text)
    pcall(function()
        print("[HISANNO] " .. tostring(text))
    end)
end

-- File log: survives any freeze, readable in the executor file manager.
local LOADLOG = "HISANNO/loader_log.txt"
local function fileLog(text, reset)
    pcall(function()
        if typeof(writefile) ~= "function" then
            return
        end
        if typeof(isfolder) == "function" and typeof(makefolder) == "function" and not isfolder("HISANNO") then
            makefolder("HISANNO")
        end
        local prefix = ""
        if not reset and typeof(readfile) == "function" and typeof(isfile) == "function" then
            local ok, data = pcall(readfile, LOADLOG)
            if ok and type(data) == "string" and #data < 4000 then
                prefix = data
            end
        end
        writefile(LOADLOG, prefix .. tostring(text) .. "\n")
    end)
end
fileLog("loader start", true)

-- Loading card. It must be painted BEFORE any blocking network call, otherwise
-- the phone freezes with an unreadable card (that was the whole problem).
local cardLabel = nil

local function paint(text)
    local msg = tostring(text or "")
    if #msg > 46 then
        msg = string.sub(msg, 1, 46) .. "..."
    end
    if cardLabel then
        pcall(function()
            cardLabel.Text = msg
        end)
    end
end

local function makeCard()
    pcall(function()
        -- PlayerGui only. No gethui(), no CoreGui: both can block the client while
        -- it is still starting, and this card must never be the reason for a freeze.
        local plr = game:GetService("Players").LocalPlayer
        local parent = plr and plr:FindFirstChild("PlayerGui")
        if not parent then
            return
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
        box.Size = UDim2.fromOffset(230, 44)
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
        label.Text = "HISANNO loading..."
        label.Parent = box
        sg.Parent = parent
        cardLabel = label
        if getgenv then
            getgenv().HISANNO_LOADER = sg
            getgenv().HISANNO_LOADER_TEXT = function(text)
                paint(text)
            end
        end
    end)
end

makeCard()
fileLog("card created")
-- let the client actually draw the card before we block the thread
WAIT(0.3)

paint("HISANNO loading...")
WAIT(0.2)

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

-- Chunked download. A single HttpGet of ~280 KB blocks the phone long enough for
-- Android/Roblox to declare "not responding", so we pull it in pieces with normal
-- frames in between and show progress on the card.
local CHUNK = 80000

local function apiRequest(url, headers)
    local req = nil
    pcall(function()
        req = (syn and syn.request) or (http and http.request) or http_request or request
    end)
    if type(req) ~= "function" then
        return nil
    end
    local ok, res = pcall(req, { Url = url, Method = "GET", Headers = headers })
    if ok and type(res) == "table" and type(res.Body) == "string" then
        return res
    end
    return nil
end

local function fetch(url)
    local first = apiRequest(url, { Range = "bytes=0-" .. tostring(CHUNK - 1) })
    if first and #first.Body > 60000 then
        if first.StatusCode ~= 206 then
            return first.Body
        end
        local body = first.Body
        paint(string.format("download %d KB", math.floor(#body / 1024)))
        WAIT(0.05)
        local guard = 0
        while guard < 24 do
            guard = guard + 1
            local from = #body
            local res = apiRequest(url, { Range = "bytes=" .. from .. "-" .. (from + CHUNK - 1) })
            if not res or res.StatusCode ~= 206 or res.Body == "" then
                break
            end
            body = body .. res.Body
            paint(string.format("download %d KB", math.floor(#body / 1024)))
            WAIT(0.05)
            if #res.Body < CHUNK then
                break
            end
        end
        return body
    end
    if first and first.StatusCode == 200 and #first.Body > 60000 then
        return first.Body
    end
    local ok, body = pcall(function()
        return game:HttpGet(url)
    end)
    if ok and type(body) == "string" then
        return body
    end
    return nil
end

local lastErr = "no source reached"
for index = 1, #SOURCES do
    paint(string.format("loading %d/%d", index, #SOURCES))
    fileLog(string.format("download %d/%d", index, #SOURCES))
    WAIT(0.2)
    local began = wall()
    local body = fetch(SOURCES[index])
    local spent = wall() - began
    if type(body) == "string" and #body > 60000 and string.find(body, "HISANNO", 1, true) then
        fileLog(string.format("got %d bytes in %.1fs", #body, spent))
        paint(string.format("%d KB / %.1fs", math.floor(#body / 1024), spent))
        WAIT(0.2)
        paint("compiling...")
        fileLog("compiling")
        WAIT(0.2)
        local chunk, cerr = compile(body)
        if chunk then
            paint("running script...")
            fileLog("running chunk")
            WAIT(0.2)
            local ran = pcall(chunk)
            fileLog("chunk returned " .. tostring(ran))
            if not ran then
                paint("script error")
                pcall(function()
                    local old = getgenv and getgenv().HISANNO_LOADER
                    if old then
                        old:Destroy()
                    end
                end)
                WAIT(3)
            end
            return
        end
        lastErr = "mirror " .. index .. ": compile failed (" .. tostring(cerr) .. ")"
    elseif type(body) == "string" then
        lastErr = "mirror " .. index .. ": short response (" .. #body .. ")"
    else
        lastErr = "mirror " .. index .. ": no answer"
    end
    log(lastErr)
end

paint("failed - check internet")
log(lastErr)
