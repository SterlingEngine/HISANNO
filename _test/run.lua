local mockSrc = io.open("_test/mock.lua", "r"):read("*a")
local env = setmetatable({}, { __index = _G })
env._G = env
local M = assert(load(mockSrc, "@mock", "t", env))()
M.install(env)

-- cooperative task scheduler
local threads = {}
local threadArgs = {}
local delayed = {}
local function schedule(co, ...)
    threads[#threads + 1] = co
    threadArgs[co] = { n = select("#", ...), ... }
end
local taskLib = {}
function taskLib.spawn(fn, ...)
    schedule(coroutine.create(fn), ...)
end
function taskLib.defer(fn, ...)
    schedule(coroutine.create(fn), ...)
end
function taskLib.delay(sec, fn, ...)
    delayed[#delayed + 1] = { when = os.clock() + (sec or 0), fn = fn, args = { ... } }
end
function taskLib.wait(sec)
    return coroutine.yield(sec)
end
function taskLib.cancel() end
env.task = taskLib
env.unpack = table.unpack
env.loadstring = function(str, name) return load(str, name or "chunk", "t", env) end
env.wait = function(t) return coroutine.yield(t) end
env.spawn = taskLib.spawn
env.delay = taskLib.delay

local function pump(limit)
    local steps = 0
    while steps < (limit or 40000) do
        steps = steps + 1
        local co = table.remove(threads, 1)
        if not co then
            -- run delayed callbacks once their time passed
            local ran = false
            for i = #delayed, 1, -1 do
                local item = delayed[i]
                if item.when <= os.clock() then
                    table.remove(delayed, i)
                    local ok, err = pcall(item.fn, table.unpack(item.args))
                    if not ok then
                        M.errors = M.errors or {}
                        M.errors[#M.errors + 1] = "delayed: " .. tostring(err)
                    end
                    ran = true
                end
            end
            if not ran then break end
        else
            local args = threadArgs[co] or {}
            threadArgs[co] = nil
            local ok, err = coroutine.resume(co, table.unpack(args, 1, args.n or 0))
            if not ok then
                M.errors = M.errors or {}
                M.errors[#M.errors + 1] = "thread: " .. tostring(err)
            elseif coroutine.status(co) ~= "dead" then
                threads[#threads + 1] = co
            end
        end
    end
    return steps
end

local src = io.open("HISANNO.lua", "r"):read("*a")
local chunk = assert(load(src, "@HISANNO.lua", "t", env))
local result = {}
local mainCo = coroutine.create(function()
    local ok, err = pcall(chunk)
    result.ok = ok
    result.err = err
end)
threads[#threads + 1] = mainCo
local started = os.clock()
local steps = 0
while os.clock() - started < 25 do
    steps = steps + pump(20000)
    local co = table.remove(threads, 1)
    if not co then
        if coroutine.status(mainCo) == "dead" then
            break
        end
    else
        local args = threadArgs[co] or {}
        threadArgs[co] = nil
        local ok, err = coroutine.resume(co, table.unpack(args, 1, args.n or 0))
        if not ok then
            M.errors = M.errors or {}
            M.errors[#M.errors + 1] = "thread: " .. tostring(err)
        elseif coroutine.status(co) ~= "dead" then
            threads[#threads + 1] = co
        end
    end
end
print("LOAD:", result.ok and "OK" or ("ERROR: " .. tostring(result.err)))
print("MAIN STATUS:", coroutine.status(mainCo), "steps:", steps)

print("BOOT STAGE:", tostring(rawget(env, "HISANNO_BOOT")))
local playerGui = env.Players.LocalPlayer:FindFirstChild("PlayerGui")
local ui = playerGui and playerGui:FindFirstChild("HISANNO_UI")
print("UI ROOT:", ui and "present" or "MISSING")
if ui then
    local nodes = ui:GetDescendants()
    print("UI NODES:", #nodes)
    local buttons, toggles = 0, 0
    for _, node in ipairs(nodes) do
        if node.ClassName == "TextButton" then buttons = buttons + 1 end
    end
    print("TEXT BUTTONS:", buttons)
end
-- click every button to exercise handlers
if ui then
    local clicked = 0
    for _, node in ipairs(ui:GetDescendants()) do
        if node.ClassName == "TextButton" then
            if node.MouseButton1Click then
                local ok = pcall(function() node.MouseButton1Click:Fire() end)
                clicked = clicked + 1
            end
        end
    end
    print("CLICKED:", clicked)
    pump(30000)
end
print("BOOT AFTER CLICKS:", tostring(rawget(env, "HISANNO_BOOT")))
if ui then
    local wanted = {
        "Auto Sniper Codes", "Auto Fuse Machine", "Auto Collect Taco", "Auto Craft Machine",
        "Performance", "Anti Cutscene", "Camera FOV", "Free Camera", "COMING SOON...",
        "discord.gg/qDYTj6ykD",
    }
    local found = {}
    for _, node in ipairs(ui:GetDescendants()) do
        if node.Text then
            for _, w in ipairs(wanted) do
                if tostring(node.Text):find(w, 1, true) then found[w] = true end
            end
        end
    end
    for _, w in ipairs(wanted) do
        print(string.format("LABEL %-22s %s", w, found[w] and "found" or "MISSING"))
    end
    local nav = 0
    for _, node in ipairs(ui:GetDescendants()) do
        if node.ClassName == "ScrollingFrame" and node.Name == "Nav" then
            for _, child in ipairs(node:GetChildren()) do
                if child.ClassName == "TextButton" then nav = nav + 1 end
            end
        end
    end
    print("NAV ITEMS:", nav)
end
local samples = {
    {"the riddle is: candy cane", "candy cane"},
    {"riddle og is: stocking", "stocking"},
    {"the final riddle is... tinsel", "tinsel"},
    {"use code: SNOW", "SNOW"},
    {"code: HAPPY", "HAPPY"},
    {"the code is: DAILY", "DAILY"},
    {"use the code = jingle", "jingle"},
    {"the final code is: frosty", "frosty"},
    {"password is: santa", "santa"},
    {"math is: 5+5", "5+5"},
    {"code is... elf", "elf"},
    {"USSE CODE: HAPPY", "HAPPY"},
    {"USEE CODE: DAILY", "DAILY"},
    {"UUSEEE CODE :: SNOW", "SNOW"},
    {"UUUSSSEEE CCOODDEE - frosty", "frosty"},
    {"U S E  C O D E = elf", "elf"},
    {"THHE RIDDLE ISS: candy cane", "candy cane"},
    {"THEE RIDDLE IS: tinsel", "tinsel"},
    {"USSE THE CODE: jingle", "jingle"},
    {"PASSSWORD IS: santa", "santa"},
    {"New code: GIFT", "GIFT"},
    {"New riddle is: holly", "holly"},
    {"answer: 42", "42"},
    {"passcode: candy", "candy"},
    {"promo code: BONUS", "BONUS"},
    {"usecode: SNOW", "SNOW"},
    {"usecode = frosty", "frosty"},
}
for _, pair in ipairs(samples) do
    local text, expect = pair[1], pair[2]
    local matchEnd = env.MatchTrigger(text)
    local answer = matchEnd and env.CleanAnswer(text, matchEnd) or "<none>"
    print(string.format("TRIGGER %-34s -> %-22s %s", text, tostring(answer), answer == expect and "OK" or ("WANT " .. expect)))
end
local noise = {"because i said so", "barcode scanner", "compass", "random chat line", "Skip fuse", "Skipped the fuse", "Fuse skipped", "decode this later", "join discord.gg/qDYTj6ykD", "Code redeemed", "someone stole your egg", "I'm making a match code", "I'm making a match code: 12345", "anyone got the new code?", "what code is this", "the code is not working", "match code is ready", "i am making a match code lol", "this riddle is hard", "my riddle is: hello", "discord code: abc", "he said the code is wrong", "i need a code for the door", "code", "codes", "password", "passwords", "password:", "Password: 1234", "usecode", "riddle", "anagram", "scramble", "unscramble", "solve", "secret", "rearrange", "codeword", "usecode"}
for _, text in ipairs(noise) do
    local matchEnd = env.MatchTrigger(text)
    print(string.format("NOISE   %-34s -> %s", text, matchEnd and "FALSE POSITIVE" or "ignored"))
end
local codes = env.IsLikelyCode and {
    {"SNOW", true}, {"candy cane", true}, {"frosty1", true},
    {"212", false}, {"zzz", false}, {"aaa", false},
    {"how are you doing today", false}, {"skip", false}, {"???", false}, {"", false},
}
for _, pair in ipairs(codes or {}) do
    local got = env.IsLikelyCode and env.IsLikelyCode(pair[1])
    print(string.format("ANSWER  %-26s -> %-5s %s", "\"" .. pair[1] .. "\"", tostring(got), got == pair[2] and "OK" or "WANT " .. tostring(pair[2])))
end
if ui then
    local checked = 0
    for _, node in ipairs(ui:GetDescendants()) do
        if node.ClassName == "TextButton" and node.Name == "TEST" then
            checked = checked + 1
        end
    end
    print("TEST BUTTONS:", checked)
end
-- engine log behaviour (API level: dedupe, noise flag, render is callable)
if env.EngineLogAdd then
    env.EngineLogClear()
    env.EngineLogAdd("MeshContentProvider failed to process https://assetdelivery.roblox.com/v1/asset?id=103764589952 because 'could not fetch'")
    env.EngineLogAdd("MeshContentProvider failed to process https://assetdelivery.roblox.com/v1/asset?id=136546119 because 'could not fetch'")
    env.EngineLogAdd("HISANNO v2.14.3 | loaded OK")
    pump(200)
    local order = env.EngineLogOrder()
    print("ENGINE LOG entries:", #order)
    local noiseCount, mineCount = 0, 0
    for _, key in ipairs(order) do
        local entry = env.EngineLogGet(key)
        if entry then
            if entry.Noise then noiseCount = noiseCount + 1 end
            if entry.Mine then mineCount = mineCount + 1 end
            print("  [" .. (entry.Noise and "ENGINE" or "GAME") .. " x" .. tostring(entry.Count) .. "] " .. tostring(entry.Text))
        end
    end
    print("ENGINE LOG noise:", noiseCount, "hisanno:", mineCount)
    local okRender, renderErr = pcall(env.ENGINE_LOG.render)
    print("ENGINE LOG render:", okRender and "OK" or ("ERROR " .. tostring(renderErr)))
    env.EngineLogClear()
end
print("ERRORS:", M.errors and #M.errors or 0)
if M.errors then
    for i, e in ipairs(M.errors) do
        if i > 12 then break end
        print("  [" .. i .. "] " .. e)
    end
end
