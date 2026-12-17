-- Minimal Roblox mock: enough to build the whole UI and click things.
local M = {}

local function makeSignal(name)
    local sig = { Name = name, _conns = {} }
    function sig:Connect(fn)
        self._conns[#self._conns + 1] = fn
        local conn = {}
        function conn:Disconnect()
            for i, f in ipairs(sig._conns) do
                if f == fn then table.remove(sig._conns, i) break end
            end
        end
        return conn
    end
    function sig:Once(fn) return self:Connect(fn) end
    function sig:Wait() return nil end
    function sig:Fire(...)
        for _, f in ipairs(self._conns) do
            local ok, err = pcall(f, ...)
            if not ok then
                M.errors = M.errors or {}
                M.errors[#M.errors + 1] = tostring(err)
            end
        end
    end
    return sig
end
M.makeSignal = makeSignal

local INHERIT = {
    TextLabel = { "GuiObject", "GuiBase2d", "Instance" },
    TextButton = { "GuiObject", "GuiBase2d", "Instance" },
    Frame = { "GuiObject", "GuiBase2d", "Instance" },
    ScrollingFrame = { "GuiObject", "GuiBase2d", "Instance" },
    ImageLabel = { "GuiObject", "GuiBase2d", "Instance" },
    ImageButton = { "GuiObject", "GuiBase2d", "Instance" },
    TextBox = { "GuiObject", "GuiBase2d", "Instance" },
    ScreenGui = { "LayerCollector", "Instance" },
    BillboardGui = { "LayerCollector", "Instance" },
    Part = { "BasePart", "Instance" },
    MeshPart = { "BasePart", "Instance" },
    Folder = { "Instance" },
    Model = { "Instance" },
}

local signals = {
    MouseButton1Click = true, MouseButton1Down = true, MouseButton1Up = true,
    MouseEnter = true, MouseLeave = true, InputBegan = true, InputEnded = true,
    InputChanged = true, FocusLost = true, Changed = true, ChildAdded = true,
    DescendantAdded = true, AncestorChanged = true, Activated = true,
    RenderStepped = true, Heartbeat = true, Stepped = true, CharacterAdded = true,
    PlayerAdded = true, Touched = true, Died = true, TextChanged = true,
}

local function isA(obj, className)
    if obj.ClassName == className then return true end
    local parents = INHERIT[obj.ClassName] or {}
    for _, p in ipairs(parents) do
        if p == className then return true end
    end
    if className == "BasePart" then
        return obj.ClassName == "Part" or obj.ClassName == "MeshPart"
    end
    return className == "Instance"
end

function M.newInstance(className, name)
    local obj = { ClassName = className, Name = name or className, _children = {}, __typ = "Instance", _props = {}, AbsoluteSize = { X = 1280, Y = 720, __typ = "Vector2" }, AbsolutePosition = { X = 0, Y = 0, __typ = "Vector2" }, Position = { X = { Scale = 0, Offset = 0 }, Y = { Scale = 0, Offset = 0 }, __typ = "UDim2" }, Size = { X = { Scale = 1, Offset = 0 }, Y = { Scale = 1, Offset = 0 }, __typ = "UDim2" } }
    setmetatable(obj, {
        __index = function(t, key)
            if signals[key] then
                local sig = makeSignal(key)
                rawset(t, key, sig)
                return sig
            end
            local methods = {
                FindFirstChild = function(self, childName, recursive)
                    for _, c in ipairs(rawget(self, "_children")) do
                        if c.Name == childName then return c end
                    end
                    if recursive then return self:FindFirstChildWhichIsA(childName, true) end
                    return nil
                end,
                FindFirstChildOfClass = function(self, cls)
                    for _, c in ipairs(rawget(self, "_children")) do
                        if c.ClassName == cls then return c end
                    end
                    return nil
                end,
                FindFirstChildWhichIsA = function(self, cls, recursive)
                    for _, c in ipairs(rawget(self, "_children")) do
                        if isA(c, cls) then return c end
                    end
                    if recursive then
                        for _, c in ipairs(rawget(self, "_children")) do
                            local found = c:FindFirstChildWhichIsA(cls, true)
                            if found then return found end
                        end
                    end
                    return nil
                end,
                WaitForChild = function(self, childName)
                    local found = self:FindFirstChild(childName)
                    if found then return found end
                    local created = M.newInstance("Folder", childName)
                    created.Parent = self
                    return created
                end,
                GetChildren = function(self)
                    local out = {}
                    for i, c in ipairs(rawget(self, "_children")) do out[i] = c end
                    return out
                end,
                GetDescendants = function(self)
                    local out = {}
                    local function walk(node)
                        for _, c in ipairs(rawget(node, "_children")) do
                            out[#out + 1] = c
                            walk(c)
                        end
                    end
                    walk(self)
                    return out
                end,
                IsA = function(self, cls) return isA(self, cls) end,
                Destroy = function(self)
                    rawset(self, "_destroyed", true)
                    local parent = rawget(self, "Parent")
                    if parent then
                        local list = rawget(parent, "_children")
                        for i, c in ipairs(list) do
                            if c == self then table.remove(list, i) break end
                        end
                    end
                end,
                Clone = function(self) return M.newInstance(self.ClassName, self.Name) end,
                GetPropertyChangedSignal = function(self) return makeSignal("prop") end,
                IsDescendantOf = function(self, other)
                    local p = rawget(self, "Parent")
                    while p do
                        if p == other then return true end
                        p = rawget(p, "Parent")
                    end
                    return false
                end,
                FindFirstAncestor = function(self, nm)
                    local p = rawget(self, "Parent")
                    while p do
                        if p.Name == nm then return p end
                        p = rawget(p, "Parent")
                    end
                    return nil
                end,
                FindFirstAncestorOfClass = function(self, cls)
                    local p = rawget(self, "Parent")
                    while p do
                        if isA(p, cls) then return p end
                        p = rawget(p, "Parent")
                    end
                    return nil
                end,
                Activate = function() end,
                InputHoldBegin = function() end,
                InputHoldEnd = function() end,
                TweenSize = function() end,
                MoveTo = function() end,
                GetPivot = function() return CFrame_new() end,
                SetPrimaryPartCFrame = function() end,
                ClearAllChildren = function(self) rawset(self, "_children", {}) end,
                GetPlayer = function() return nil end,
                PlayerAdded = function() end,
                LoadCharacter = function() end,
                GetRankInGroup = function() return 0 end,
            }
            local fn = methods[key]
            if fn then return fn end
            return rawget(t, key)
        end,
        __newindex = function(t, key, value)
            if key == "Parent" and value ~= nil and value ~= false then
                local list = rawget(value, "_children")
                if list then list[#list + 1] = t end
            end
            rawset(t, key, value)
        end,
    })
    return obj
end

function M.install(env)
    local G = env
    G.Instance = { new = function(cls, parent) local o = M.newInstance(cls); if parent then o.Parent = parent end return o end }
    G.typeof = function(v)
        if type(v) == "table" and rawget(v, "__typ") then return rawget(v, "__typ") end
        return type(v)
    end
    local function enumItem(name)
        return setmetatable({ Name = name, Value = 0, __typ = "EnumItem" }, { __tostring = function() return name end })
    end
    G.Enum = setmetatable({}, {
        __index = function(_, key)
            local group = {}
            setmetatable(group, { __index = function(_, item) return enumItem(item) end })
            rawset(G.Enum, key, group)
            return group
        end,
    })
    G.UDim = { new = function(a, b) return { Scale = a or 0, Offset = b or 0, __typ = "UDim" } end }
    G.UDim2 = {
        new = function(xa, xb, ya, yb) return { X = { Scale = xa or 0, Offset = xb or 0 }, Y = { Scale = ya or 0, Offset = yb or 0 }, __typ = "UDim2" } end,
        fromScale = function(x, y) return G.UDim2.new(x, 0, y, 0) end,
        fromOffset = function(x, y) return G.UDim2.new(0, x, 0, y) end,
    }
    G.Vector2 = { new = function(x, y) return { X = x or 0, Y = y or 0, __typ = "Vector2" } end }
    G.Vector3 = { new = function(x, y, z) return { X = x or 0, Y = y or 0, Z = z or 0, __typ = "Vector3", Magnitude = 0 } end }
    G.Color3 = {
        new = function(r, g, b) return { R = r or 0, G = g or 0, B = b or 0, __typ = "Color3" } end,
        fromRGB = function(r, g, b) return G.Color3.new((r or 0) / 255, (g or 0) / 255, (b or 0) / 255) end,
        fromHSV = function() return G.Color3.new(0, 0, 0) end,
    }
    G.ColorSequence = { new = function(c) return { Keypoints = c or {}, __typ = "ColorSequence" } end }
    G.NumberSequence = { new = function(n) return { Keypoints = n or {}, __typ = "NumberSequence" } end }
    G.NumberSequenceKeypoint = { new = function(t, v) return { Time = t, Value = v } end }
    G.ColorSequenceKeypoint = { new = function(t, v) return { Time = t, Value = v } end }
    G.TweenInfo = { new = function(t) return { Time = t or 0.2 } end }
    G.Font = setmetatable({}, { __index = function(t, k) local v = enumItem(k); rawset(t, k, v); return v end })
    G.CFrame = {
        new = function(a, b, c) return { X = 0, Y = 0, Z = 0, _args = { a, b, c }, __typ = "CFrame" } end,
        fromEulerAnglesXYZ = function() return G.CFrame.new() end,
    }
    G.Rect = { new = function() return {} end }
    G.TweenService = { Create = function(_, inst, info, props) return { Play = function() end, Cancel = function() end, Completed = makeSignal("Completed") } end }
    G.RunService = { RenderStepped = makeSignal("RenderStepped"), Heartbeat = makeSignal("Heartbeat"), Stepped = makeSignal("Stepped") }
    G.UserInputService = {
        InputBegan = makeSignal("InputBegan"), InputEnded = makeSignal("InputEnded"), InputChanged = makeSignal("InputChanged"),
        GetMouseLocation = function() return G.Vector2.new(0, 0) end, MouseEnabled = true,
    }
    G.MarketplaceService = { GetProductInfo = function() return { Name = "Mock", PriceInRobux = 0 } end, PromptGamePassPurchase = function() end }
    G.StarterGui = { SetCore = function() end, SetCoreGuiEnabled = function() end, GetCoreGuiEnabled = function() return true end }
    G.HttpService = { GetAsync = function() error("no net") end, JSONDecode = function(_, s) return { data = {} } end, JSONEncode = function(_, t) return "{}" end, GenerateGUID = function() return "guid" end }
    G.TeleportService = { Teleport = function() end, TeleportToPlaceInstance = function() end }
    G.LogService = { MessageOut = makeSignal("MessageOut") }
    G.ReplicatedStorage = M.newInstance("Folder", "ReplicatedStorage")
    G.ReplicatedFirst = M.newInstance("Folder", "ReplicatedFirst")
    G.CoreGui = M.newInstance("Folder", "CoreGui")
    local player = M.newInstance("Player", "MOCKPLAYER")
    player.DisplayName = "MOCKPLAYER"
    player.UserId = 1
    local playerGui = M.newInstance("Folder", "PlayerGui")
    playerGui.Parent = player
    player.Character = nil
    G.Players = {
        LocalPlayer = player,
        PlayerAdded = makeSignal("PlayerAdded"),
        GetPlayers = function() return { player } end,
        CreateHumanoidModelFromUserId = function() return M.newInstance("Model", "MockModel") end,
        GetPlayerFromCharacter = function() return player end,
    }
    local camera = M.newInstance("Camera", "Camera")
    camera.ViewportSize = G.Vector2.new(1280, 720)
    camera.CameraType = enumItem("Custom")
    G.Workspace = M.newInstance("Workspace", "Workspace")
    G.Workspace.CurrentCamera = camera
    G.Workspace.DescendantAdded = makeSignal("DescendantAdded")
    G.game = {
        PlaceId = 17598742388, JobId = "mock-job", GameId = 1,
        GetService = function(_, name)
            local map = {
                Players = G.Players, TweenService = G.TweenService, UserInputService = G.UserInputService,
                MarketplaceService = G.MarketplaceService, Workspace = G.Workspace, RunService = G.RunService,
                ReplicatedStorage = G.ReplicatedStorage, ReplicatedFirst = G.ReplicatedFirst,
                StarterGui = G.StarterGui, CoreGui = G.CoreGui, HttpService = G.HttpService,
                TeleportService = G.TeleportService, Lighting = M.newInstance("Lighting", "Lighting"),
                SoundService = M.newInstance("Folder", "SoundService"), TextChatService = M.newInstance("Folder", "TextChatService"),
                LogService = G.LogService,
            }
            local svc = map[name]
            if not svc then
                svc = M.newInstance("Folder", name)
                map[name] = svc
            end
            rawset(G.game, "svc_" .. name, svc)
            return svc
        end,
        IsLoaded = function() return true end,
        HttpGet = function() error("net blocked") end,
    }
    G.workspace = G.Workspace
    G.players = G.Players
    G.print = function() end
    G.warn = function() end
    G.getgenv = function() return G end
    G.setfpscap = function() end
    G.getfpscap = function() return 60 end
    G.syn = nil
    G.request = nil
    G.hookfunction = function() return function() end end
    G.hookmetamethod = function() return function() end end
    G.getrawmetatable = function() return {} end
    G.setreadonly = function() end
    G.isfile = function() return false end
    G.readfile = function() return "" end
    G.writefile = function() end
    G.makefolder = function() end
    G.isfolder = function() return true end
    G.getcustomasset = function(p) return "rbxasset://" .. tostring(p) end
    G.identifyexecutor = function() return "Mock", "1.0" end
    G.setclipboard = function() end
    G.toast = nil
    G.fireproximityprompt = function() end
    G.hg = nil
    G.wait = function(t) return t end
    G.spawn = function(fn) return fn end
    G.delay = function(_, fn) end
    G.tick = function() return os.clock() end
    G.time = function() return os.time() end
    G.typeof = G.typeof
    G.newproxy = function() return {} end
    G.getconnections = function() return {} end
    G.checkcaller = function() return true end
    G.debug = debug
    G.os = os
    G.string = string
    G.math = setmetatable({
        clamp = function(v, lo, hi)
            if v < lo then return lo end
            if v > hi then return hi end
            return v
        end,
        round = function(v)
            return math.floor(v + 0.5)
        end,
        sign = function(v)
            if v > 0 then return 1 elseif v < 0 then return -1 end
            return 0
        end,
        noise = function() return 0 end,
    }, { __index = math })
    G.table = table
    G.coroutine = coroutine
    return G
end

return M
