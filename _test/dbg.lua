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
local HSN = env.HSN
local ui = env.Players.LocalPlayer:FindFirstChild("PlayerGui"):FindFirstChild("HISANNO_UI")
local n, ph = 0, 0
for _, o in ipairs(ui:GetDescendants()) do
  n = n + 1
  local ok2, img = pcall(function() return o.Image end)
  if ok2 and type(img) == "string" and string.sub(img,1,6) == "hsn://" then ph = ph + 1 end
end
print("STARTUP INSTANCES", n, "IMAGE PLACEHOLDERS", ph)
for _, name in ipairs({"Admin Abuse","Misc","Windows","Server","Console","Settings"}) do
  local ok = pcall(HSN.buildPage, name)
  local page = HSN.home[name]
  local kids = 0
  if page then kids = #page:GetChildren() end
  print(string.format("PAGE %-12s ok=%s kids=%d", name, tostring(ok), kids))
end
local after = 0
for _, o in ipairs(ui:GetDescendants()) do after = after + 1 end
print("TOTAL AFTER PAGES", after)
print("NAV", env.HSN.navItems and "ok" or "nil")
print("QUEUE", (function() local c = 0 for _ in pairs(HSN.imgWait or {}) do c = c + 1 end return c end)())
print("BOOT", table.concat(HSN.bootTimes or {}, " | "))
