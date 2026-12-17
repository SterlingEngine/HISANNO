-- HISANNO forwarder
-- Keeps the old entry point .../HISANNO_UI.lua working and always launches the
-- current build from HISANNO.lua (pinned commit first, then mirrors).

local COMMIT = "ae9022c0d231e68a9ea6febeef845f886baee3bb"
local BRANCH = "arena/d3cb358e-hisanno"
local TAG = "?v=21412"

local SOURCES = {
    "https://raw.githubusercontent.com/SterlingEngine/HISANNO/" .. COMMIT .. "/HISANNO.lua" .. TAG,
    "https://cdn.jsdelivr.net/gh/SterlingEngine/HISANNO@" .. COMMIT .. "/HISANNO.lua",
    "https://raw.githubusercontent.com/SterlingEngine/HISANNO/" .. BRANCH .. "/HISANNO.lua" .. TAG,
    "https://cdn.jsdelivr.net/gh/SterlingEngine/HISANNO@" .. BRANCH .. "/HISANNO.lua",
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
    SPAWN(function()
        local ok, gui = pcall(function()
            return game:GetService("StarterGui")
        end)
        if not ok or not gui then
            return
        end
        for _ = 1, 40 do
            local sent = pcall(function()
                gui:SetCore("SendNotification", { Title = "HISANNO", Text = msg, Duration = 6 })
            end)
            if sent then
                return
            end
            WAIT(0.25)
        end
    end)
end

toast("HISANNO loader - starting...")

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
        return game:HttpGet(url, true)
    end)
    if got and type(body) == "string" and #body > 60000 and string.find(body, "HISANNO", 1, true) then
        local chunk, cerr = compile(body)
        if chunk then
            toast("Downloaded from mirror " .. index .. "/" .. #SOURCES .. ", launching...")
            local ran, rerr = pcall(chunk)
            if not ran then
                toast("Error: " .. tostring(rerr))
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

toast("Download failed - " .. tostring(lastErr))
