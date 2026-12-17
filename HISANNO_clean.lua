print("HISANNO | loading...")
if typeof(getgenv) == "function" then
    local ok, err = pcall(getgenv)
    if ok and err and typeof(err.HISANNO_UNLOAD) == "function" then
        pcall(err.HISANNO_UNLOAD)
    end
end
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local LocalPlayer = Players.LocalPlayer
local CoreGui = nil
pcall(function()
    CoreGui = game:GetService("CoreGui")
end)
local function toast(message)
    local text = tostring(message or "")
    if #text > 150 then
        text = string.sub(text, 1, 150) .. "..."
    end
    task.spawn(function()
        for attempt = 1, 60 do
            local ok = pcall(function()
                StarterGui:SetCore("SendNotification", {
                    Title = "HISANNO",
                    Text = text,
                    Duration = 8,
                })
            end)
            if ok then
                return
            end
            task.wait(0.5)
        end
    end)
end
local function stage(name)
    if typeof(getgenv) == "function" then
        pcall(function()
            getgenv().HISANNO_BOOT = name
        end)
    end
end
stage("start")
toast("ZAPUSK - HISANNO gruzitsya...")
task.spawn(function()
    task.wait(20)
    local now = "?"
    pcall(function()
        now = tostring(getgenv().HISANNO_BOOT or "?")
    end)
    if now ~= "ready" then
        toast("OSIBKA: menyu ne poyavilos, etap=" .. now)
    end
end)
local Config = {
    Version = "2.13.1",
    Plan = "Free",
    ToggleKey = Enum.KeyCode.RightShift,
    PlaceName = nil,
    Discord = "hisannoxyz",
    GitHub = "github.com/SterlingEngine/HISANNO",
    Staff = {
        ["raster22828"] = "OWNER",
        ["spike_boss33"] = "ADMIN",
    },
    ImageSource = "github",
    GithubRawBases = {
        "https://raw.githubusercontent.com/SterlingEngine/HISANNOXYZ/arena/d3cb358e-hisanno/assets/",
        "https://raw.githubusercontent.com/SterlingEngine/HISANNO/arena/d3cb358e-hisanno/assets/",
        "https://raw.githubusercontent.com/SterlingEngine/HISANNO/main/assets/",
    },
    ImageFiles = {
        Logo = "logo_v2.png",
        Banner = "banner.png",
        BannerWinter = "banner_xmas.png",
        Avatar = "avatar_v3.png",
        Mark = "h_mark.png",
        PremiumBg = "premium_bg.png",
    },
    LogoImage = "rbxassetid://107134074743039",
    BannerImage = "rbxassetid://88496977106953",
    AvatarImage = "rbxassetid://78769200177578",
    NavIcons = {
        ["Home"] = "icon_home.png",
        ["Admin Abuse"] = "icon_shield.png",
        ["Hisanno AI"] = "icon_ai.png",
        ["Custom"] = "icon_crown.png",
        ["Misc"] = "icon_layers.png",
        ["Server"] = "icon_server.png",
        ["Settings"] = "icon_gear.png",
    },
    News = {
        {
            Date = "Dec 14, 2026",
            Title = "Version 2.13.0",
            Text = "HISANNO AI companion: chat, summon, walk and talk. Quick Bar placement fixes, Taco shop teleport.",
        },
        {
            Date = "Dec 14, 2026",
            Title = "Version 2.12.0",
            Text = "Quick Bars, Anti Cutscene, HISANNO intro splash, Exclusive badges.",
        },
        {
            Date = "Dec 14, 2026",
            Title = "Version 2.9.0",
            Text = "Server tab with Small/Hop/Normal teleports, quality shimmers, Christmas decor, stronger ULTRA MODE.",
        },
        {
            Date = "Dec 14, 2026",
            Title = "Version 2.8.0",
            Text = "Free Camera fix plus ULTRA MODE - effects, textures and part GUIs stripped live.",
        },
        {
            Date = "Dec 14, 2026",
            Title = "Version 2.7.0",
            Text = "Bigger flowing overhead tag, OWNER/ADMIN titles and live Misc tools.",
        },
        {
            Date = "Dec 14, 2026",
            Title = "Version 2.6.1",
            Text = "Text-only overhead tag, Admin titles and a live Premium page.",
        },
        {
            Date = "Dec 14, 2026",
            Title = "Version 2.6.0",
            Text = "Winter theme, overhead tag and live Admin Abuse tools.",
        },
        {
            Date = "Dec 14, 2026",
            Title = "Admin Abuse is live",
            Text = "Code Sniper, Auto Taco and Auto Fuse with crescent moon switches.",
        },
        {
            Date = "Dec 14, 2026",
            Title = "Overhead tag",
            Text = "Discord channel above your head, nickname below, animated colors with Premium.",
        },
        {
            Date = "Dec 14, 2026",
            Title = "Winter theme",
            Text = "Flip the menu into a snowy holiday look from Settings.",
        },
        {
            Date = "Dec 14, 2026",
            Title = "Cleaner menu",
            Text = "New typography, calmer colors, tidier cards.",
        },
        {
            Date = "Dec 14, 2026",
            Title = "Tabs in progress",
            Text = "Every section is being rebuilt for release.",
        },
        {
            Date = "Dec 10, 2026",
            Title = "Version 1.0.0",
            Text = "Fresh interface and stable performance.",
        },
        {
            Date = "Dec 05, 2026",
            Title = "Mobile layout",
            Text = "Portrait screens get a dedicated layout.",
        },
        {
            Date = "Dec 01, 2026",
            Title = "HISANNO",
            Text = "One hub for tools, news and updates.",
        },
    },
    Features = {
        "Premium interface",
        "Powerful tools",
        "Regular updates",
        "Works on phone, tablet and PC",
    },
}
do
    local flag, val = false, nil
    if typeof(getgenv) == "function" then
        flag, val = pcall(getgenv)
    end
    if flag and val then
        if typeof(val.HISANNO_DISCORD) == "string" and val.HISANNO_DISCORD ~= "" then
            Config.Discord = val.HISANNO_DISCORD
        end
        if typeof(val.HISANNO_GITHUB) == "string" and val.HISANNO_GITHUB ~= "" then
            Config.GitHub = val.HISANNO_GITHUB
        end
        if typeof(val.HISANNO_RAW) == "string" and val.HISANNO_RAW ~= "" then
            Config.GithubRawBases = {
                val.HISANNO_RAW,
            }
        end
    end
end
local tbl = {
    "Home",
    "Admin Abuse",
    "Hisanno AI",
    "Custom",
    "Misc",
    "Windows",
    "Server",
    "Console",
    "Settings",
}
local Palette = {
    BG = Color3.fromRGB(14, 15, 20),
    Panel = Color3.fromRGB(25, 26, 34),
    Panel2 = Color3.fromRGB(36, 38, 47),
    Panel3 = Color3.fromRGB(48, 51, 62),
    Accent = Color3.fromRGB(150, 98, 252),
    Accent2 = Color3.fromRGB(232, 220, 255),
    Text = Color3.fromRGB(248, 247, 252),
    Muted = Color3.fromRGB(188, 194, 210),
    Dim = Color3.fromRGB(150, 157, 174),
    Green = Color3.fromRGB(84, 222, 136),
    Red = Color3.fromRGB(236, 84, 84),
    Edge = Color3.fromRGB(120, 92, 190),
    OnAccent = Color3.fromRGB(16, 12, 26),
}
local LayoutWide = {
    W = 780,
    H = 480,
    SIDE = 220,
    TOP = 46,
}
local LayoutTall = {
    W = 440,
    H = 800,
    TOP = 46,
    NAV = 44,
}
local num = 14
local position = 8
local FontSizes = {
    Mega = 24,
    H1 = 18,
    H3 = 14,
    Body = 13,
    Small = 12,
    Caption = 11,
    Badge = 10,
}
local Fonts = {
    Black = Enum.Font.GothamBlack,
    Bold = Enum.Font.GothamBold,
    Medium = Enum.Font.GothamMedium,
}
local TweenSlow = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local TweenFast = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local SettingsPath = "HISANNO/settings.txt"
local SettingsStore = {
}
local function LoadSettings()
    if typeof(readfile) ~= "function" or typeof(isfile) ~= "function" then
        return 
    end
    pcall(function()
        if not isfile(SettingsPath) then
            return 
        end
        for key, val in string.gmatch(readfile(SettingsPath), "([%w_]+)=([^;\n]+)") do
            SettingsStore[key] = val
        end
    end)
end
local function GetBool(arg, value)
    local val = SettingsStore[arg]
    if val == nil then
        return value
    end
    return val == "true" or val == "1"
end
LoadSettings()
local function SaveSettings()
    if typeof(writefile) ~= "function" then
        return 
    end
    pcall(function()
        if typeof(makefolder) == "function" and typeof(isfolder) == "function" and not isfolder("HISANNO") then
            makefolder("HISANNO")
        end
        local tbl = {
        }
        for key in pairs(SettingsStore) do
            tbl[#tbl + 1] = tostring(key)
        end
        table.sort(tbl)
        local concat = {
        }
        for key, val in ipairs(tbl) do
            local setting = SettingsStore[val]
            if setting ~= nil then
                concat[#concat + 1] = val .. "=" .. tostring(setting)
            end
        end
        writefile(SettingsPath, table.concat(concat, ";"))
    end)
end
local function SetSetting(arg, value)
    SettingsStore[arg] = value
    SaveSettings()
end
local function SetBool(arg, value)
    SetSetting(arg, value and "true" or "false")
end
local Themes = {
    dark = {
        colors = {
            BG = Color3.fromRGB(14, 15, 20),
            Panel = Color3.fromRGB(25, 26, 34),
            Panel2 = Color3.fromRGB(36, 38, 47),
            Panel3 = Color3.fromRGB(48, 51, 62),
            Accent = Color3.fromRGB(150, 98, 252),
            Accent2 = Color3.fromRGB(232, 220, 255),
            Text = Color3.fromRGB(248, 247, 252),
            Muted = Color3.fromRGB(188, 194, 210),
            Dim = Color3.fromRGB(150, 157, 174),
            Green = Color3.fromRGB(84, 222, 136),
            Red = Color3.fromRGB(236, 84, 84),
            Edge = Color3.fromRGB(120, 92, 190),
            OnAccent = Color3.fromRGB(16, 12, 26),
        },
        extras = {
            gradBottom = Color3.fromRGB(214, 214, 226),
            shineMid = Color3.fromRGB(226, 196, 255),
            premiumShade = Color3.fromRGB(12, 8, 20),
        },
    },
    winter = {
        colors = {
            BG = Color3.fromRGB(10, 12, 24),
            Panel = Color3.fromRGB(19, 22, 40),
            Panel2 = Color3.fromRGB(28, 33, 56),
            Panel3 = Color3.fromRGB(40, 48, 78),
            Accent = Color3.fromRGB(110, 160, 255),
            Accent2 = Color3.fromRGB(212, 232, 255),
            Text = Color3.fromRGB(244, 248, 255),
            Muted = Color3.fromRGB(180, 196, 222),
            Dim = Color3.fromRGB(138, 152, 180),
            Green = Color3.fromRGB(84, 222, 136),
            Red = Color3.fromRGB(238, 92, 92),
            Edge = Color3.fromRGB(86, 112, 172),
            OnAccent = Color3.fromRGB(10, 14, 30),
        },
        extras = {
            gradBottom = Color3.fromRGB(200, 220, 244),
            shineMid = Color3.fromRGB(176, 214, 255),
            premiumShade = Color3.fromRGB(8, 10, 24),
        },
    },
}
local ThemeName = "dark"
if false and SettingsStore.theme == "winter" and (GetBool("premium", false) or Config.Plan == "Premium" or (Config.Staff or {
})[tostring(LocalPlayer and LocalPlayer.Name or ""):lower()] or (Config.Staff or {
})[tostring(LocalPlayer and LocalPlayer.DisplayName or ""):lower()]) then
    ThemeName = "winter"
    for key, val in pairs(Themes.winter.colors) do
        Palette[key] = val
    end
end
local function FormatNumber(arg)
    if arg >= 1000000000000 then
        return string.format("%gT", arg / 1000000000000)
    end
    if arg >= 1000000000 then
        return string.format("%gB", arg / 1000000000)
    end
    if arg >= 1000000 then
        return string.format("%gM", arg / 1000000)
    end
    if arg >= 1000 then
        return string.format("%gK", arg / 1000)
    end
    return string.format("%g", arg)
end
local function IsStaff()
    local flag = Config.Staff or {
    }
    local result = tostring(LocalPlayer and LocalPlayer.Name or ""):lower()
    local displayName = tostring(LocalPlayer and LocalPlayer.DisplayName or ""):lower()
    return flag[result] or flag[displayName]
end
local function IsPremium()
    if IsStaff() then
        return true
    end
    if GetBool("premium", Config.Plan == "Premium") then
        return true
    end
    if Config.Plan == "Premium" then
        return true
    end
    if typeof(getgenv) == "function" then
        local ok, err = pcall(getgenv)
        if ok and err and err.HISANNO_PREMIUM then
            return true
        end
    end
    return false
end
local function GetScale()
    local flag = SettingsStore.scale or "Auto"
    if flag == "85%" then
        return 0.85
    end
    if flag == "115%" then
        return 1.15
    end
    if flag == "100%" then
        return 1
    end
    return 1
end
local ToggleKeys = {
    {
        "RightShift",
        Enum.KeyCode.RightShift,
    },
    {
        "RightControl",
        Enum.KeyCode.RightControl,
    },
    {
        "Insert",
        Enum.KeyCode.Insert,
    },
    {
        "M",
        Enum.KeyCode.M,
    },
    {
        "K",
        Enum.KeyCode.K,
    },
}
local ToggleKeyName = SettingsStore.toggle or "RightShift"
local ToggleKey = Config.ToggleKey
for key, val in ipairs(ToggleKeys) do
    if val[1] == ToggleKeyName then
        ToggleKey = val[2]
    end
end
local function IsAssetId(arg)
    return typeof(arg) == "string" and arg ~= "" and arg ~= "rbxassetid://0"
end
local function New(className, props, children)
    local new = Instance.new(className)
    local val = nil
    for key, value in pairs(props or {
    }) do
        if key == "Parent" then
            val = value
        else
            new[key] = value
        end
    end
    for key, val in ipairs(children or {
    }) do
        val.Parent = new
    end
    if val then
        new.Parent = val
    end
    return new
end
local function AddCorner(radius, parent)
    return New("UICorner", {
        CornerRadius = UDim.new(0, radius),
        Parent = parent,
    })
end
local function AddStroke(color, thickness, transparency, parent)
    return New("UIStroke", {
        Color = color,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
end
local function NewLabel(text, props)
    local tbl = {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Font = Fonts.Medium,
        TextColor3 = Palette.Text,
        TextSize = FontSizes.Body,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        RichText = false,
        Text = text,
    }
    for key, val in pairs(props or {
    }) do
        tbl[key] = val
    end
    return New("TextLabel", tbl)
end
local function NewImage(image, props)
    local tbl = {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScaleType = Enum.ScaleType.Fit,
        Image = image,
    }
    for key, val in pairs(props or {
    }) do
        tbl[key] = val
    end
    return New("ImageLabel", tbl)
end
local function AddGradient(arg, fromColor, toColor)
    New("UIGradient", {
        Color = ColorSequence.new(fromColor or Color3.fromRGB(255, 255, 255), toColor or Color3.fromRGB(198, 198, 210)),
        Rotation = 90,
        Parent = arg,
    })
end
local function NewCard(props, radius)
    local tbl = {
        BackgroundColor3 = Palette.Panel,
        BorderSizePixel = 0,
    }
    for key, val in pairs(props or {
    }) do
        tbl[key] = val
    end
    local frame = New("Frame", tbl)
    AddCorner(radius or 12, frame)
    AddStroke(Palette.Edge, 1, 0.72, frame)
    AddGradient(frame, Color3.fromRGB(255, 255, 255), Color3.fromRGB(214, 214, 226))
    return frame
end
local function PlayTween(arg, info, goal)
    local result = TweenService:Create(arg, info, goal)
    result:Play()
    return result
end
local tweenInfo = TweenInfo.new(2.4, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, false)
local playTween = TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
local tweens = {
}
local function AddShine(arg)
    local gradient = New("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Palette.Accent),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(226, 196, 255)),
            ColorSequenceKeypoint.new(1, Palette.Accent),
        }),
        Offset = Vector2.new(-1, 0),
        Parent = arg,
    })
    local tween = PlayTween(gradient, tweenInfo, {
        Offset = Vector2.new(1, 0),
    })
    local scale = New("UIScale", {
        Scale = 1,
        Parent = arg,
    })
    local scaleTween = PlayTween(scale, playTween, {
        Scale = 1.06,
    })
    tweens[#tweens + 1] = {
        tween,
        scaleTween,
    }
    if not GetBool("shine", true) then
        pcall(function()
            tween:Pause()
        end)
        pcall(function()
            scaleTween:Pause()
        end)
    end
end
local function AddSparkle(arg, fromOffset, posY, size, color, zIndex, transparency)
    local frame = New("Frame", {
        Position = UDim2.fromOffset(fromOffset, posY),
        Size = UDim2.fromOffset(size, size),
        BackgroundTransparency = 1,
        ZIndex = zIndex or 5,
        Parent = arg,
    })
    local num = math.max(2, math.floor(size * 0.22))
    local tbl = {
    }
    local parent = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(num, size),
        BackgroundColor3 = color,
        BackgroundTransparency = transparency or 0,
        BorderSizePixel = 0,
        ZIndex = zIndex or 5,
        Parent = frame,
    })
    AddCorner(9, parent)
    tbl[#tbl + 1] = parent
    local addCorner = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(size, num),
        BackgroundColor3 = color,
        BackgroundTransparency = transparency or 0,
        BorderSizePixel = 0,
        ZIndex = zIndex or 5,
        Parent = frame,
    })
    AddCorner(9, addCorner)
    tbl[#tbl + 1] = addCorner
    local innerSize = math.max(3, math.floor(size * 0.42))
    local diamond = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(innerSize, innerSize),
        BackgroundColor3 = color,
        BackgroundTransparency = transparency or 0,
        BorderSizePixel = 0,
        Rotation = 45,
        ZIndex = zIndex or 5,
        Parent = frame,
    })
    AddCorner(2, diamond)
    tbl[#tbl + 1] = diamond
    return tbl
end
local trackOn = {
    TrackOn = Color3.fromRGB(236, 236, 244),
    TrackOff = Color3.fromRGB(28, 28, 34),
    MoonOn = Color3.fromRGB(16, 16, 20),
    MoonOff = Color3.fromRGB(228, 228, 238),
}
local quickInfo = TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local swList = {
}
local tween
local function NewToggle(parent, defaultOn, callback, options)
    local flag = defaultOn == true
    local btn = New("TextButton", {
        Text = "",
        AutoButtonColor = false,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -16, 0.5, 0),
        Size = UDim2.fromOffset(52, 26),
        BackgroundColor3 = flag and trackOn.TrackOn or trackOn.TrackOff,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 4,
        Parent = parent,
    })
    for key, val in pairs(options or {
    }) do
        btn[key] = val
    end
    AddCorner(13, btn)
    local stroke = AddStroke(Color3.fromRGB(255, 255, 255), 1, flag and 0.25 or 0.72, btn)
    local sparkle = AddSparkle(btn, 9, 8, 9, trackOn.MoonOn, 5, flag and 0.15 or 1)
    local sparkles = AddSparkle(btn, 32, 8, 9, trackOn.MoonOff, 5, flag and 1 or 0.35)
    local frame = New("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, flag and 29 or 4, 0.5, 0),
        Size = UDim2.fromOffset(19, 19),
        Rotation = flag and -18 or 12,
        BackgroundTransparency = 1,
        ZIndex = 6,
        Parent = btn,
    })
    local visible = New("Frame", {
        Position = UDim2.fromScale(0, 0),
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = flag and trackOn.MoonOn or trackOn.MoonOff,
        BorderSizePixel = 0,
        ZIndex = 6,
        Parent = frame,
    })
    AddCorner(99, visible)
    local addCorner = New("Frame", {
        Position = UDim2.fromOffset(6, -3),
        Size = UDim2.fromOffset(16, 16),
        BackgroundColor3 = flag and trackOn.TrackOn or trackOn.TrackOff,
        BorderSizePixel = 0,
        ZIndex = 7,
        Parent = frame,
    })
    AddCorner(99, addCorner)
    local img = New("ImageLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Image = tween("snowflake.png", nil),
        ImageColor3 = flag and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(140, 180, 255),
        ZIndex = 7,
        Parent = frame,
    })
    local function insert()
        local win = ThemeName == "winter"
        for _, val in ipairs(sparkle) do
            val.Visible = not win
        end
        for _, val in ipairs(sparkles) do
            val.Visible = not win
        end
        visible.Visible = not win
        addCorner.Visible = not win
        img.Visible = win
    end
    insert()
    table.insert(swList, insert)
    local function fn(arg, options)
        flag = arg == true
        local trackColor = flag and trackOn.TrackOn or trackOn.TrackOff
        PlayTween(btn, quickInfo, {
            BackgroundColor3 = trackColor,
        })
        PlayTween(stroke, quickInfo, {
            Transparency = flag and 0.25 or 0.72,
        })
        PlayTween(frame, quickInfo, {
            Position = UDim2.new(0, flag and 29 or 4, 0.5, 0),
            Rotation = flag and -18 or 12,
        })
        PlayTween(visible, quickInfo, {
            BackgroundColor3 = flag and trackOn.MoonOn or trackOn.MoonOff,
        })
        PlayTween(addCorner, quickInfo, {
            BackgroundColor3 = flag and trackOn.TrackOn or trackOn.TrackOff,
        })
        if img then
            PlayTween(img, quickInfo, {
                ImageColor3 = flag and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(140, 180, 255),
            })
        end
        for key, val in ipairs(sparkle) do
            PlayTween(val, quickInfo, {
                BackgroundTransparency = flag and 0.15 or 1,
            })
        end
        for key, val in ipairs(sparkles) do
            PlayTween(val, quickInfo, {
                BackgroundTransparency = flag and 1 or 0.35,
            })
        end
        if not options and callback then
            pcall(callback, flag)
        end
    end
    local tbl = {
        Button = btn,
        Get = function()
            return flag
        end,
        Set = function(arg)
            fn(arg, true)
        end,
    }
    btn.Activated:Connect(function()
        fn(not flag, false)
    end)
    return tbl
end
local function fn()
    if Config.PlaceName and Config.PlaceName ~= "" then
        return Config.PlaceName
    end
    local ok, err = pcall(function()
        return MarketplaceService:GetProductInfo(game.PlaceId)
    end)
    if ok and err and err.Name then
        return err.Name
    end
    return "ROBLOX"
end
local netFails = 0
local function httpGet(arg)
    if typeof(writefile) ~= "function" or typeof(isfile) ~= "function" or typeof(getcustomasset) ~= "function" then
        return nil
    end
    local str = "HISANNO/" .. arg
    local cached = nil
    pcall(function()
        if isfile(str) then
            cached = getcustomasset(str)
        end
    end)
    if typeof(cached) == "string" and cached ~= "" then
        return cached
    end
    if netFails >= 2 then
        return nil
    end
    local body, done = nil, false
    task.spawn(function()
        for key, baseUrl in ipairs(Config.GithubRawBases) do
            local ok, err = pcall(function()
                return game:HttpGet(baseUrl .. arg)
            end)
            if ok and typeof(err) == "string" and string.sub(err, 2, 4) == "PNG" then
                body = err
                break
            end
        end
        done = true
    end)
    local waited = 0
    while not done and waited < 2.5 do
        task.wait(0.1)
        waited = waited + 0.1
    end
    if not body then
        netFails = netFails + 1
        return nil
    end
    netFails = 0
    local saved = false
    pcall(function()
        if typeof(makefolder) == "function" and typeof(isfolder) == "function" and not isfolder("HISANNO") then
            makefolder("HISANNO")
        end
        writefile(str, body)
        saved = true
    end)
    if not saved then
        return nil
    end
    local asset = nil
    pcall(function()
        asset = getcustomasset(str)
    end)
    if typeof(asset) == "string" and asset ~= "" then
        return asset
    end
    return nil
end
local function resolveImage(arg, isAssetId)
    if Config.ImageSource == "github" and arg then
        local result = httpGet(arg)
        if result then
            return result
        end
    end
    if IsAssetId(isAssetId) then
        return isAssetId
    end
    return nil
end
tween = resolveImage
do
    local pl, pn = {
    }, 0
    local function add(val)
        if typeof(val) == "string" and val ~= "" then
            pl[#pl + 1] = val
        end
    end
    for _, k in ipairs({
        "Logo",
        "Banner",
        "BannerWinter",
        "Avatar",
        "Mark",
        "PremiumBg",
    }) do
        add(Config.ImageFiles[k])
    end
    for _, val in ipairs({
        "banner_admin.jpg",
        "banner_server.jpg",
        "banner_ai.jpg",
        "banner_settings.jpg",
        "banner_frost.jpg",
    }) do
        add(val)
    end
    if Config.NavIcons then
        for _, val in pairs(Config.NavIcons) do
            add(val)
        end
    end
    for _, val in ipairs(pl) do
        task.spawn(function()
            pcall(httpGet, val)
            pn = pn + 1
        end)
    end
    local result = os.clock()
    while pn < #pl and os.clock() - result < 3 do
        task.wait(0.05)
    end
end
local bannerWinter = {
    Logo = resolveImage(Config.ImageFiles.Logo, Config.LogoImage),
    Banner = resolveImage(Config.ImageFiles.Banner, Config.BannerImage),
    BannerWinter = resolveImage(Config.ImageFiles.BannerWinter, nil),
    Avatar = resolveImage(Config.ImageFiles.Avatar, Config.AvatarImage),
    Mark = resolveImage(Config.ImageFiles.Mark, nil),
    PremiumBg = resolveImage(Config.ImageFiles.PremiumBg, nil),
}
local xmasDecos = {
}
local sectionBanners = {
}
local sectionBannerBase = {
}
local secBnNorm = {
    ["Admin Abuse"] = "banner_admin.jpg",
    ["Server"] = "banner_server.jpg",
    ["Hisanno AI"] = "banner_ai.jpg",
    ["Settings"] = "banner_settings.jpg",
    ["Misc"] = "banner_frost.jpg",
    ["Premium"] = "banner.png",
}
local secBnWin = {
    ["Admin Abuse"] = "banner_xmas_admin.jpg",
    ["Server"] = "banner_xmas_server.jpg",
    ["Hisanno AI"] = "banner_xmas_ai.jpg",
    ["Settings"] = "banner_xmas_settings.jpg",
    ["Misc"] = "banner_xmas_misc.jpg",
    ["Premium"] = "banner_xmas.png",
}
local secBnName = {
}
local function secBnPick(secBnNm, secBnTh)
    local secBnF = (secBnTh == "winter") and secBnWin[secBnNm] or secBnNorm[secBnNm]
    if not secBnF then
        return nil
    end
    return resolveImage(secBnF, nil) or bannerWinter.Banner or secBnF
end
local function waitForChild()
    if typeof(gethui) == "function" then
        local ok, err = pcall(gethui)
        if ok and typeof(err) == "Instance" then
            return err
        end
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end
local str = "HISANNO/layout.txt"
local format, pillY = 0.5, 0
local iconX, iconY = 0, 0.4
local fromOffset, pillPosY, iconPosX, iconPosY = 0, 0, 0, 0
local size = 54
local function loadConfig()
    if typeof(readfile) ~= "function" or typeof(isfile) ~= "function" then
        return 
    end
    pcall(function()
        if not isfile(str) then
            return 
        end
        for key, val, iconNum in string.gmatch(readfile(str), "(%a+)=([%d%.]+),([%d%.]+)") do
            local num, tmpY = tonumber(val), tonumber(iconNum)
            if num and tmpY then
                if key == "pill" then
                    format, pillY = num, tmpY
                elseif key == "icon" then
                    iconX, iconY = num, tmpY
                end
            end
        end
    end)
end
local function saveConfig()
    if typeof(writefile) ~= "function" then
        return 
    end
    pcall(function()
        if typeof(makefolder) == "function" and typeof(isfolder) == "function" and not isfolder("HISANNO") then
            makefolder("HISANNO")
        end
        writefile(str, string.format("pill=%.4f,%.4f;icon=%.4f,%.4f", format, pillY, iconX, iconY))
    end)
end
loadConfig()
local function clamp(arg, min, max)
    if arg < min then
        return min
    end
    if arg > max then
        return max
    end
    return arg
end
local function clampMid(arg, min, max)
    if max < min then
        return (min + max) / 2
    end
    return clamp(arg, min, max)
end
local function x()
    local currentcamera = Workspace.CurrentCamera
    local flag = currentcamera and currentcamera.ViewportSize
    if flag and flag.X > 100 and flag.Y > 100 then
        return flag
    end
    return Vector2.new(1280, 720)
end
local function waitCamera()
    for i = 1, 30 do
        local currentcamera = Workspace.CurrentCamera
        if currentcamera and currentcamera.ViewportSize.X > 100 and currentcamera.ViewportSize.Y > 100 then
            return 
        end
        task.wait(0.05)
    end
end
local absoluteSize
local function y()
    local absolutesize = absoluteSize.AbsoluteSize
    if absolutesize.X > 100 and absolutesize.Y > 100 then
        return absolutesize
    end
    local result = x()
    return Vector2.new(result.X, result.Y - 36)
end
stage("gui")
local playerGui = waitForChild()
local existingUi = playerGui:FindFirstChild("HISANNO_UI")
if existingUi then
    pcall(function()
        existingUi:Destroy()
    end)
end
absoluteSize = New("ScreenGui", {
    Name = "HISANNO_UI",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 999,
    Parent = playerGui,
})
stage("screen")
local insert = {
}
local function track(arg)
    table.insert(insert, arg)
    return arg
end
local cleanupCore
local cleanupCodes
local cleanupUi
local function disconnect()
    if cleanupUi then
        pcall(cleanupUi)
    end
    if cleanupCodes then
        pcall(cleanupCodes)
    end
    if cleanupCore then
        pcall(cleanupCore)
    end
    for key, val in ipairs(insert) do
        pcall(function()
            val:Disconnect()
        end)
    end
    insert = {
    }
    for key, val in ipairs(tweens) do
        for key, theme in ipairs(val) do
            pcall(function()
                theme:Cancel()
            end)
        end
    end
    tweens = {
    }
    pcall(function()
        absoluteSize:Destroy()
    end)
    if typeof(getgenv) == "function" then
        local ok, err = pcall(getgenv)
        if ok and err then
            err.HISANNO_UNLOAD = nil
        end
    end
end
local seenCodes, setCodes, setTaco, setFuse
local logLine, clearLogs, sendChat
local rarityList, formatNumber, palettes, paletteIndex
local parent, reapplyTheme, setTheme, image
local defaultOn, newToggle
local cnOn, cnTxt, applyCustNick
do
    local function findNative(arg)
        for key, val in ipairs(arg) do
            local ok, err = pcall(function()
                return rawget(_G, val)
            end)
            if ok and typeof(err) == "function" then
                return err
            end
        end
        if typeof(getgenv) == "function" then
            local ok, err = pcall(getgenv)
            if ok and err then
                for key, val in ipairs(arg) do
                    local ok, loader = pcall(function()
                        return err[val]
                    end)
                    if ok and typeof(loader) == "function" then
                        return loader
                    end
                end
            end
        end
        return nil
    end
    local hookFn = findNative({
        "hookfunction",
        "replaceclosure",
        "hookfunc",
        "detourfunction",
    })
    local fireFn = findNative({
        "firesignal",
        "fire_signal",
        "signal_fire",
    })
    local touchFn = findNative({
        "firetouchinterest",
        "fire_touch_interest",
        "touch_interest",
    })
    local connFn = findNative({
        "getconnections",
        "get_connections",
        "get_signal_cons",
    })
    local name = findNative({
        "getscriptclosure",
        "get_script_closure",
        "getscriptfromfunction",
    })
    local getItemIncome, maxSlots, rollConfig, fuseStart, fuseClaim
    do
        local passed = pcall(function()
            if typeof(require) ~= "function" then
                error("require is not available")
            end
            local result = ReplicatedStorage:FindFirstChild("Packages")
            if result then
                local netFolder = result:FindFirstChild("Net")
                if netFolder then
                    rollConfig = require(netFolder)
                end
            end
            local rollCfg = ReplicatedStorage:FindFirstChild("RollConfig")
            if rollCfg then
                getItemIncome = require(rollCfg)
            end
            local fuseCfg = ReplicatedStorage:FindFirstChild("FuseConfig")
            if fuseCfg then
                maxSlots = require(fuseCfg)
            end
        end)
        if not passed then
            getItemIncome, maxSlots, rollConfig = nil, nil, nil
        end
        if rollConfig then
            pcall(function()
                fuseStart = rollConfig:RemoteFunction("Fuse/Start")
                fuseClaim = rollConfig:RemoteFunction("Fuse/Claim")
            end)
        end
    end
    parent = nil
    local logCount = 0
    local logLimit = 50
    function logLine(arg, color)
        if not parent then
            return 
        end
        local str = tostring(arg)
        if #str > 80 then
            str = string.sub(str, 1, 80) .. "..."
        end
        pcall(function()
            NewLabel(str, {
                Size = UDim2.new(1, -10, 0, 14),
                Font = Enum.Font.Code,
                TextSize = FontSizes.Badge,
                TextColor3 = color or Color3.fromRGB(200, 220, 255),
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = parent,
            })
            logCount = logCount + 1
            if logCount > logLimit then
                for key, val in ipairs(parent:GetChildren()) do
                    if val:IsA("TextLabel") then
                        val:Destroy()
                        logCount = logCount - 1
                        break
                    end
                end
            end
            task.defer(function()
                if parent and parent.Parent then
                    pcall(function()
                        parent.CanvasPosition = Vector2.new(0, math.huge)
                    end)
                end
            end)
        end)
    end
    function clearLogs()
        if parent then
            for key, val in ipairs(parent:GetChildren()) do
                if val:IsA("TextLabel") then
                    val:Destroy()
                end
            end
        end
        logCount = 0
        logLine("Logs cleared.", Color3.fromRGB(255, 200, 100))
    end
    local root = {
        root = nil,
        channel = nil,
        nick = nil,
        conn = nil,
    }
    local function colorToString(arg)
        local val, g, b = arg.R, arg.G, arg.B
        if val > 1 or g > 1 or b > 1 then
            return math.floor(val + 0.5) .. "," .. math.floor(g + 0.5) .. "," .. math.floor(b + 0.5)
        end
        return math.floor(val * 255 + 0.5) .. "," .. math.floor(g * 255 + 0.5) .. "," .. math.floor(b * 255 + 0.5)
    end
    local colorIndex
    local function buildColorIndex()
        if colorIndex then
            return colorIndex
        end
        colorIndex = {
        }
        for key, val in ipairs({
            "dark",
            "winter",
        }) do
            local colors = Themes[val]
            for key, val in pairs(colors.colors) do
                colorIndex[colorToString(val)] = "colors:" .. key
            end
            for key, val in pairs(colors.extras) do
                colorIndex[colorToString(val)] = "extras:" .. key
            end
        end
        return colorIndex
    end
    local function resolveThemeColor(arg, theme)
        if arg == nil or arg.R == nil then
            return nil
        end
        local result = buildColorIndex()
        local val = result[colorToString(arg)]
        if not val then
            return nil
        end
        local themeColor = Themes[theme]
        local str, colorName = string.match(val, "^(%a+):(.+)$")
        if str and colorName then
            return themeColor[str][colorName]
        end
        return nil
    end
    local function recolorByTheme(arg, theme)
        local ok, err = pcall(function()
            return arg.Color
        end)
        if not ok or not err then
            return 
        end
        local keypoints = err.Keypoints
        if keypoints then
            local tbl = {
            }
            local flag = false
            for key, val in ipairs(keypoints) do
                local result = resolveThemeColor(val.Value, theme)
                if result then
                    flag = true
                end
                tbl[#tbl + 1] = ColorSequenceKeypoint.new(val.Time, result or val.Value)
            end
            if flag then
                local val
                pcall(function()
                    val = ColorSequence.new(tbl)
                end)
                if val then
                    pcall(function()
                        arg.Color = val
                    end)
                end
            end
            return 
        end
        if #err >= 2 then
            local result = resolveThemeColor(err[1], theme)
            local colorB = resolveThemeColor(err[2], theme)
            if result or colorB then
                pcall(function()
                    arg.Color = ColorSequence.new(result or err[1], colorB or err[2])
                end)
            end
        end
    end
    local function isA(arg, theme)
        for key, val in ipairs({
            "BackgroundColor3",
            "TextColor3",
            "ImageColor3",
            "Color",
        }) do
            local ok, err = pcall(function()
                return arg[val]
            end)
            if ok and err ~= nil and err.R ~= nil then
                local result = resolveThemeColor(err, theme)
                if result then
                    pcall(function()
                        arg[val] = result
                    end)
                end
            end
        end
        local flag = false
        pcall(function()
            flag = arg:IsA("UIGradient")
        end)
        if flag then
            recolorByTheme(arg, theme)
        end
    end
    local function getDescendants(arg, theme)
        if not arg then
            return 
        end
        local ok, err = pcall(function()
            return arg:GetDescendants()
        end)
        if not ok or not err then
            return 
        end
        for key, val in ipairs(err) do
            pcall(isA, val, theme)
        end
    end
    setTheme = function(arg)
        if not Themes[arg] or arg == "winter" then
            arg = "dark"
        end
        ThemeName = arg
        local colors = Themes[arg].colors
        for key, val in pairs(colors) do
            Palette[key] = val
        end
        getDescendants(absoluteSize, arg)
        if root and root.root then
            getDescendants(root.root, arg)
        end
        if image then
            local banner = bannerWinter.Banner
            if arg == "winter" and bannerWinter.BannerWinter then
                banner = bannerWinter.BannerWinter
            end
            if banner then
                pcall(function()
                    image.Image = banner
                end)
            end
        end
        local bannerImg = bannerWinter.Banner
        if arg == "winter" and bannerWinter.BannerWinter then
            bannerImg = bannerWinter.BannerWinter
        end
        for key, val in ipairs(sectionBanners) do
            pcall(function()
                val.Image = secBnPick(secBnName[val], arg) or sectionBannerBase[val] or val.Image
            end)
        end
        for key, val in ipairs(xmasDecos) do
            pcall(function()
                val.Visible = arg == "winter"
            end)
        end
        for key, val in ipairs(swList) do
            pcall(val)
        end
        if reapplyTheme then
            pcall(reapplyTheme)
        end
    end
    local floor = tonumber(SettingsStore.word_limit or "3") or 3
    floor = math.floor(floor)
    if floor < 1 then
        floor = 1
    elseif floor > 10 then
        floor = 10
    end
    seenCodes = {
        enabled = false,
        spam = GetBool("spam_submit", false),
        fast = GetBool("fast_redeem", true),
        wordLimit = floor,
        logAll = GetBool("log_all", true),
        awaiting = false,
        awaitingAnswer = false,
        lastCode = "",
        pending = {
        },
        seenCodes = {
        },
        seenMessages = {
        },
        triggers = {
            "the riddle og is :",
            "the riddle og is",
            "riddle og is :",
            "riddle og is",
            "the riddle is :",
            "the riddle is...",
            "the riddle is",
            "the final riddle is :",
            "the final riddle is...",
            "riddle is...",
            "riddle is :",
            "riddle is",
            "riddle...",
            "riddle!",
            "use riddle...",
            "use riddle :",
            "use riddle",
            "the math is",
            "the math is :",
            "math is",
            "math is :",
            "code is :",
            "code is...",
            "use code :",
            "use code",
            "the code is :",
            "the final code is :",
            "code is",
            "the og code is :",
            "the og code is",
            "the last code is :",
            "the last code is",
            "the last riddle of today is :",
            "the last riddle of today is",
            "the math og is :",
            "the math og is",
            "the last math og is :",
            "the las math og is",
            "the last math is :",
            "the last math is",
            "code is ;",
        },
    }
    local function stripHtml(arg)
        local str = string.gsub(arg, "<[^>]+>", "")
        str = string.match(str, "^%s*(.-)%s*$") or ""
        return str
    end
    local function evalMath(arg)
        if typeof(loadstring) ~= "function" then
            return nil
        end
        local str = string.lower(arg)
        str = string.gsub(str, "plus", "+")
        str = string.gsub(str, "minus", "-")
        str = string.gsub(str, "times", "*")
        str = string.gsub(str, "multiplied by", "*")
        str = string.gsub(str, "divided by", "/")
        str = string.gsub(str, "x", "*")
        local match = string.match(str, "[%d%+%-%*/%s%.%(%)]+")
        if not match then
            return nil
        end
        if not string.match(match, "%d") then
            return nil
        end
        if not string.match(match, "[%+%-%*/]") then
            return nil
        end
        local compiled = loadstring("return " .. match)
        if not compiled then
            return nil
        end
        local ok, err = pcall(compiled)
        if ok and typeof(err) == "number" then
            if err % 1 == 0 then
                return tostring(math.floor(err))
            end
            return tostring(err)
        end
        return nil
    end
    local function findFirstChild(arg)
        task.spawn(function()
            pcall(function()
                local result = LocalPlayer:FindFirstChild("PlayerGui")
                local flag = result and result:FindFirstChild("Codes")
                local codesFolder = flag and flag:FindFirstChild("Codes")
                local redeemGui = codesFolder and codesFolder:FindFirstChild("CodeRedeem")
                local text = redeemGui and redeemGui:FindFirstChild("TextBox")
                if text then
                    text.Text = arg
                end
            end)
        end)
    end
    function sendChat(arg)
        local val = arg
        val = string.upper(val)
        if seenCodes.seenCodes[val] then
            return 
        end
        seenCodes.seenCodes[val] = true
        seenCodes.lastCode = val
        logLine("Attempting: \"" .. val .. "\"", Color3.fromRGB(100, 200, 255))
        task.spawn(function()
            pcall(function()
                local result = LocalPlayer:FindFirstChild("PlayerGui")
                local flag = result and result:FindFirstChild("Codes")
                if not flag then
                    logLine("Failed to Redeem Code : " .. val .. " (UI Not Found)", Color3.fromRGB(255, 100, 100))
                    return 
                end
                if flag:IsA("ScreenGui") then
                    flag.Enabled = true
                end
                local visible = flag:FindFirstChild("Codes")
                if visible and visible:IsA("GuiObject") then
                    visible.Visible = true
                end
                local redeemFolder = visible and visible:FindFirstChild("CodeRedeem")
                local text = redeemFolder and redeemFolder:FindFirstChild("TextBox")
                local mouseButton1Click = visible and visible:FindFirstChild("Confirm")
                if not text or not mouseButton1Click then
                    logLine("Failed to Redeem Code : " .. val .. " (UI Missing)", Color3.fromRGB(255, 100, 100))
                    return 
                end
                text.Text = val
                if seenCodes.fast then
                    task.wait(0.01)
                else
                    task.wait(0.1)
                end
                local function fn()
                    pcall(function()
                        mouseButton1Click:Activate()
                    end)
                    if fireFn then
                        pcall(function()
                            fireFn(mouseButton1Click.MouseButton1Click)
                        end)
                        pcall(function()
                            fireFn(mouseButton1Click.Activated)
                        end)
                    end
                end
                if seenCodes.spam then
                    for val = 1, 20 do
                        fn()
                        task.wait()
                    end
                else
                    fn()
                end
                task.wait(0.1)
                if text.Text == val then
                    text.Text = ""
                end
            end)
        end)
    end
    local function pushWords(arg, limit)
        for key in string.gmatch(arg, "%S+") do
            if #key >= 1 and string.match(key, "^[%w_%-]+$") then
                table.insert(seenCodes.pending, key)
                logLine("Step: " .. key .. " (" .. #seenCodes.pending .. "/" .. limit .. ")", Color3.fromRGB(200, 220, 255))
                findFirstChild(table.concat(seenCodes.pending, " "))
                if #seenCodes.pending >= limit then
                    local tbl = table.concat(seenCodes.pending, " ")
                    seenCodes.pending = {
                    }
                    seenCodes.awaiting = false
                    seenCodes.awaitingAnswer = false
                    sendChat(tbl)
                end
            end
        end
    end
    local function logMessage(arg, lower)
        if not seenCodes.enabled then
            return 
        end
        if arg == nil or arg == "" then
            return 
        end
        local result = stripHtml(arg)
        local str = string.match(result, "^([%w_]+):%s")
        if str then
            local find = string.lower(str)
            if string.find(find, "jumpscare", 1, true) or string.find(find, "devfreez", 1, true) then
                result = string.sub(result, #str + 2)
            end
        end
        if result == "" then
            return 
        end
        local lowered = string.lower(result)
        for key, val in ipairs({
            "sold out",
            "invalid",
            "failed",
            "expired",
            "already",
            "admin abuse",
            "minute",
            "second",
            "min ",
            "sec ",
        }) do
            if string.find(lowered, val, 1, true) then
                if seenCodes.logAll then
                    logLine(result, Color3.fromRGB(150, 180, 220))
                end
                seenCodes.awaitingAnswer = false
                return 
            end
        end
        if seenCodes.seenMessages[result] then
            return 
        end
        seenCodes.seenMessages[result] = true
        task.delay(1, function()
            seenCodes.seenMessages[result] = nil
        end)
        if lower == nil then
            return 
        end
        local lowerText = string.lower(tostring(lower))
        local flag = string.find(lowerText, "jumpscare", 1, true) or string.find(lowerText, "devfreez", 1, true) or string.find(lowerText, "ridle", 1, true) or string.find(lowerText, "system", 1, true) or string.find(lowerText, "sim", 1, true) or string.find(lowerText, "global", 1, true)
        if not flag then
            return 
        end
        if string.find(lowerText, "global", 1, true) then
            local isFiltered = string.find(lowered, "jumpscare", 1, true) or string.find(lowered, "devfreez", 1, true) or string.find(lowered, "system", 1, true)
            if not isFiltered then
                for key, val in ipairs(seenCodes.triggers) do
                    if string.find(lowered, string.lower(val), 1, true) then
                        isFiltered = true
                        break
                    end
                end
            end
            if not isFiltered then
                return 
            end
        end
        local processed = false
        local cleaned = ""
        for key, val in ipairs(seenCodes.triggers) do
            local str, matchEnd = string.find(lowered, string.lower(val), 1, true)
            if matchEnd then
                processed = true
                local gsub = string.sub(result, matchEnd + 1)
                cleaned = string.gsub(gsub, "^[%s:;%-%.,!]+", "")
                break
            end
        end
        if processed then
            seenCodes.awaiting = true
            seenCodes.awaitingAnswer = false
            if cleaned == "" then
                logLine("Trigger found! Waiting for answer...", Color3.fromRGB(255, 200, 100))
                seenCodes.awaitingAnswer = true
                return 
            end
            local mathResult = evalMath(cleaned)
            if mathResult then
                logLine("[SYSTEM] Solved: " .. cleaned .. " = " .. mathResult, Color3.fromRGB(100, 255, 150))
                sendChat(mathResult)
                seenCodes.awaiting = false
                seenCodes.awaitingAnswer = false
                return 
            end
            pushWords(cleaned, seenCodes.wordLimit)
            return 
        end
        if seenCodes.awaitingAnswer and seenCodes.awaiting then
            local mathValue = evalMath(result)
            if mathValue then
                logLine("[SYSTEM] Solved: " .. result .. " = " .. mathValue, Color3.fromRGB(100, 255, 150))
                sendChat(mathValue)
                seenCodes.awaiting = false
                seenCodes.awaitingAnswer = false
                return 
            end
            pushWords(result, seenCodes.wordLimit)
            return 
        end
        if seenCodes.logAll then
            logLine(result, Color3.fromRGB(150, 180, 220))
        end
    end
    local mt = setmetatable({
    }, {
        __mode = "k",
    })
    local function watchLabel(arg)
        if not arg:IsA("TextLabel") and not arg:IsA("TextButton") then
            return 
        end
        if arg:IsDescendantOf(absoluteSize) then
            return 
        end
        local text = arg.Text
        if text == nil or text == "" then
            return 
        end
        if arg:FindFirstAncestor("Chat") or arg:FindFirstAncestor("ChatWindow") or arg:FindFirstAncestor("MessageLog") then
            return 
        end
        local parent = arg.Parent
        if parent and parent.Name == "ChatWindow" then
            return 
        end
        local result = stripHtml(text)
        local str = string.lower(result)
        local find = ""
        if parent then
            find = string.lower(parent.Name)
        end
        local name = arg:FindFirstAncestorOfClass("BillboardGui")
        local billboardName = ""
        if name then
            billboardName = string.lower(name.Name)
        end
        for key, val in ipairs({
            "sold",
            "invalid",
            "failed",
            "expired",
            "already",
            "your fuse",
            "rolled",
            "1 in",
            "spawned!",
            "snap!",
            "press e",
        }) do
            if string.find(str, val, 1, true) then
                return 
            end
        end
        local lower = string.match(result, "^%s*([%w_]+)%s*:")
        if lower then
            local lowered = string.lower(lower)
            if lowered ~= "jumpscare" and lowered ~= "devfreez" and lowered ~= "system" and lowered ~= "admin" and lowered ~= "server" then
                return 
            end
        end
        local flag = false
        if string.match(str, "^%s*[Jj]ump[Ss]care%s*:") or string.match(str, "^%s*[Dd]ev[Ff]reez%s*:") then
            flag = true
        elseif string.find(find, "jumpscare", 1, true) or string.find(find, "devfreez", 1, true) or string.find(billboardName, "jumpscare", 1, true) or string.find(billboardName, "devfreez", 1, true) then
            flag = true
        elseif string.find(str, "admin abuse", 1, true) and (string.find(find, "system", 1, true) or string.find(billboardName, "system", 1, true) or string.match(result, "^[%[]*[Ss]ystem")) then
            flag = true
        end
        if flag then
            local defaultSrc = "GLOBAL"
            if string.find(str, "jumpscare", 1, true) or string.find(find, "jumpscare", 1, true) or string.find(billboardName, "jumpscare", 1, true) then
                defaultSrc = "Jumpscare"
            end
            if string.find(str, "devfreez", 1, true) or string.find(find, "devfreez", 1, true) or string.find(billboardName, "devfreez", 1, true) then
                defaultSrc = "DEVFREEZ"
            end
            logMessage(text, defaultSrc)
            return 
        end
        for key, val in ipairs(seenCodes.triggers) do
            if string.find(str, string.lower(val), 1, true) then
                local flag = false
                local prefix = string.match(result, "([%w_]+):%s")
                if prefix and Players:FindFirstChild(prefix) then
                    flag = true
                end
                if not flag then
                    logMessage(text, "GLOBAL")
                end
                return 
            end
        end
    end
    local function connect(arg)
        if mt[arg] then
            return 
        end
        mt[arg] = true
        local ok = pcall(function()
            arg:GetPropertyChangedSignal("Text"):Connect(function()
                if seenCodes.enabled then
                    watchLabel(arg)
                end
            end)
        end)
        if not ok then
            pcall(function()
                arg.Changed:Connect(function(value)
                    if value == "Text" and seenCodes.enabled then
                        watchLabel(arg)
                    end
                end)
            end)
        end
    end
    local chatConns = {
    }
    local function clearChatConns()
        for key, val in ipairs(chatConns) do
            pcall(function()
                val:Disconnect()
            end)
        end
        chatConns = {
        }
    end
    local function connectDescendants(arg)
        if not arg then
            return 
        end
        local ok, err = pcall(function()
            return arg:GetDescendants()
        end)
        if not ok or not err then
            return 
        end
        for key, val in ipairs(err) do
            pcall(function()
                if val:IsA("TextLabel") or val:IsA("TextButton") then
                    connect(val)
                    if seenCodes.enabled then
                        watchLabel(val)
                    end
                end
            end)
        end
    end
    local function reconnectAll()
        clearChatConns()
        local tbl = {
        }
        local ok, err = pcall(function()
            return LocalPlayer:FindFirstChild("PlayerGui")
        end)
        if ok and err then
            tbl[#tbl + 1] = err
        end
        if CoreGui then
            tbl[#tbl + 1] = CoreGui
        end
        tbl[#tbl + 1] = Workspace
        pcall(function()
            local result = game:GetService("TextChatService")
            if result and result.OnIncomingMessage then
                chatConns[#chatConns + 1] = result.OnIncomingMessage:Connect(function(arg)
                    pcall(function()
                        if not seenCodes.enabled then
                            return 
                        end
                        local flag = arg and (arg.Text or arg.TextContent)
                        if typeof(flag) ~= "string" or flag == "" then
                            return 
                        end
                        local str = "SYSTEM"
                        pcall(function()
                            if arg.TextSource and arg.TextSource.Name then
                                str = tostring(arg.TextSource.Name)
                            end
                        end)
                        logMessage(flag, str)
                    end)
                end)
            end
        end)
        for key, val in ipairs(tbl) do
            pcall(function()
                chatConns[#chatConns + 1] = val.DescendantAdded:Connect(function(arg)
                    task.spawn(function()
                        pcall(function()
                            if arg:IsA("TextLabel") or arg:IsA("TextButton") then
                                connect(arg)
                                watchLabel(arg)
                            end
                        end)
                    end)
                end)
            end)
            connectDescendants(val)
        end
    end
    local notifHooked = false
    local netHooked = false
    local function toastSuccess(arg)
        local lastcode = seenCodes.lastCode
        if lastcode ~= "" then
            logLine("SUCCESS: \"" .. lastcode .. "\"", Color3.fromRGB(0, 255, 100))
        else
            logLine("SUCCESS: \"" .. arg .. "\"", Color3.fromRGB(0, 255, 100))
        end
    end
    local function hookNotifications()
        if notifHooked then
            return 
        end
        notifHooked = true
        if not hookFn then
            return 
        end
        local setcore = StarterGui.SetCore
        pcall(function()
            hookFn(StarterGui.SetCore, function(arg, ...)
                local tbl = table.pack(...)
                pcall(function()
                    local val = tbl
                    local method = val[1]
                    local text = val[2]
                    if typeof(text) ~= "table" then
                        return 
                    end
                    local flag = text.Text or text.Message or ""
                    if typeof(flag) ~= "string" or flag == "" then
                        return 
                    end
                    local str = string.lower(flag)
                    local isSuccess = string.find(str, "you got", 1, true) or string.find(str, "success", 1, true) or string.find(str, "redeemed", 1, true)
                    if method == "SendNotification" then
                        if isSuccess then
                            toastSuccess(flag)
                        else
                            logMessage(flag, text.Title or "SYSTEM")
                        end
                    elseif method == "ChatMakeSystemMessage" then
                        if isSuccess then
                            toastSuccess(flag)
                        else
                            logMessage(flag, "SYSTEM")
                        end
                    end
                end)
                return setcore(arg, ...)
            end)
        end)
    end
    local function getFuncName(arg)
        if arg == nil then
            return ""
        end
        local str = ""
        pcall(function()
            if debug and debug.info then
                local info = debug.info(arg, "s")
                if typeof(info) == "string" then
                    str = info
                end
            end
        end)
        if str ~= "" then
            return str
        end
        if name then
            pcall(function()
                local result = name(arg)
                if result and result.Name then
                    str = tostring(result.Name)
                end
            end)
        end
        return str
    end
    local function hookNet()
        if netHooked or not connFn then
            return 
        end
        netHooked = true
        task.spawn(function()
            pcall(function()
                local result = ReplicatedStorage:FindFirstChild("Packages")
                local flag = result and result:FindFirstChild("Net")
                if not flag then
                    return 
                end
                local descendants = flag:GetDescendants()
                for key, val in ipairs(descendants) do
                    if val:IsA("RemoteEvent") then
                        local ok, err = pcall(function()
                            return connFn(val.OnClientEvent)
                        end)
                        if ok and err then
                            for key, entry in ipairs(err) do
                                local result = getFuncName(entry.Function)
                                if string.find(string.lower(result), "notificationcontroller", 1, true) then
                                    logLine("Hooked NotificationController!", Color3.fromRGB(100, 255, 150))
                                    pcall(function()
                                        val.OnClientEvent:Connect(function(...)
                                            local tbl = table.pack(...)
                                            for val = 1, tbl.n do
                                                local text = tbl[val]
                                                local str = ""
                                                local source = "SYSTEM"
                                                if typeof(text) == "string" then
                                                    str = text
                                                elseif typeof(text) == "table" then
                                                    str = text.Text or text.Message or text.Content or text.text or ""
                                                    source = text.Sender or text.SenderName or text.Name or "SYSTEM"
                                                end
                                                if typeof(str) == "string" and str ~= "" then
                                                    local find = string.lower(str)
                                                    if string.find(find, "you got", 1, true) or string.find(find, "success", 1, true) or string.find(find, "redeemed", 1, true) then
                                                        toastSuccess(str)
                                                    else
                                                        logMessage(str, source)
                                                    end
                                                end
                                            end
                                        end)
                                    end)
                                    return 
                                end
                            end
                        end
                    end
                end
            end)
        end)
    end
    function setCodes(arg)
        seenCodes.enabled = arg == true
        if seenCodes.enabled then
            hookNotifications()
            hookNet()
            reconnectAll()
            logLine("Code Sniper: ON", Color3.fromRGB(100, 255, 150))
        else
            clearChatConns()
            logLine("Code Sniper: OFF", Color3.fromRGB(255, 200, 100))
        end
    end
    local tacoOn = false
    local tacoTask = nil
    local tacoGen = 0
    local function findTaco()
        local ok, err = pcall(function()
            return Workspace:FindFirstChild("Taco")
        end)
        if ok and err and (err:IsA("Folder") or err:IsA("Model")) then
            local passed, errMsg = pcall(function()
                return err:GetDescendants()
            end)
            if passed and errMsg then
                for key, val in ipairs(errMsg) do
                    if val:IsA("BasePart") then
                        return val
                    end
                end
            end
        end
        local done, failMsg = pcall(function()
            return Workspace:GetChildren()
        end)
        if done and failMsg then
            for key, val in ipairs(failMsg) do
                if val:IsA("BasePart") and val.Name == "Taco" then
                    return val
                end
            end
        end
        return nil
    end
    local function goToTaco(arg)
        local character = LocalPlayer.Character
        if not character then
            return false
        end
        local result = character:FindFirstChild("HumanoidRootPart")
        if not result then
            return false
        end
        pcall(function()
            result.CFrame = CFrame.new(arg.Position.X, result.Position.Y, arg.Position.Z)
        end)
        task.wait(0.1)
        if touchFn then
            pcall(function()
                touchFn(result, arg, 0)
                task.wait(0.05)
                touchFn(result, arg, 1)
            end)
        end
        local holdDuration = arg:FindFirstChildWhichIsA("ProximityPrompt", true)
        if holdDuration then
            pcall(function()
                holdDuration:InputHoldBegin()
                task.wait((holdDuration.HoldDuration or 0) + 0.1)
                holdDuration:InputHoldEnd()
            end)
        end
        return true
    end
    function setTaco(arg)
        tacoOn = arg == true
        if tacoOn then
            if not tacoTask then
                tacoGen = tacoGen + 1
                local val = tacoGen
                tacoTask = task.spawn(function()
                    while tacoOn and val == tacoGen do
                        local result = findTaco()
                        if result then
                            pcall(goToTaco, result)
                            task.wait(0.5)
                        else
                            task.wait(1)
                        end
                    end
                    if val == tacoGen then
                        tacoTask = nil
                    end
                end)
            end
            logLine("Auto Taco: ON", Color3.fromRGB(100, 255, 150))
        else
            logLine("Auto Taco: OFF", Color3.fromRGB(255, 200, 100))
        end
    end
    local fuseOn = false
    local fuseTask = nil
    local fuseGen = 0
    local fuseBusy = false
    formatNumber = 30000000
    do
        local maxIncome = tonumber(SettingsStore.max_income or "")
        if maxIncome then
            formatNumber = maxIncome
        end
    end
    rarityList = {
        {
            Name = "Common",
            On = false,
        },
        {
            Name = "Rare",
            On = false,
        },
        {
            Name = "Epic",
            On = false,
        },
        {
            Name = "Legendary",
            On = false,
        },
        {
            Name = "Mythic",
            On = false,
        },
        {
            Name = "Brainrot God",
            On = false,
        },
        {
            Name = "Secret",
            On = true,
        },
    }
    local rarityMap = {
    }
    for key, val in ipairs(rarityList) do
        rarityMap[val.Name] = val
    end
    local function parseMoney(arg)
        if typeof(arg) ~= "string" then
            return nil
        end
        local str = string.gsub(arg, ",", "")
        local numPart, val = string.match(str, "%$([%d%.]+)([KkMmBbTt]?)")
        if not numPart then
            return nil
        end
        local num = 1
        local suffix = string.upper(val or "")
        if suffix == "K" then
            num = 1000
        elseif suffix == "M" then
            num = 1000000
        elseif suffix == "B" then
            num = 1000000000
        elseif suffix == "T" then
            num = 1000000000000
        end
        return (tonumber(numPart) or 0) * num
    end
    local function lookupIncome(arg)
        local result = LocalPlayer:FindFirstChild("PlayerGui")
        local flag = result and result:FindFirstChild("Index")
        local indexGui = flag and flag:FindFirstChild("Index")
        local contentGui = indexGui and indexGui:FindFirstChild("Content")
        local holderGui = contentGui and contentGui:FindFirstChild("Holder")
        local listGui = holderGui and holderGui:FindFirstChild("List")
        local namedChild = listGui and listGui:FindFirstChild(arg)
        local text = namedChild and namedChild:FindFirstChild("IncomeLabel")
        if not text then
            return nil
        end
        local ok, err = pcall(function()
            return text:IsA("TextLabel")
        end)
        if not (ok and err) then
            return nil
        end
        return parseMoney(text.Text)
    end
    local function getAttribute(arg)
        local result = lookupIncome(arg.Name)
        if result then
            return result
        end
        if getItemIncome then
            local ok, err = pcall(function()
                return getItemIncome.GetItemIncome(arg.Value, arg:GetAttribute("Mutation"), arg:GetAttribute("Traits"))
            end)
            if ok and typeof(err) == "number" then
                return err
            end
        end
        return nil
    end
    local function isEquipped(arg)
        if not getItemIncome then
            return false
        end
        local ok, err = pcall(function()
            return getItemIncome.GetAnimal(arg.Value)
        end)
        if not ok or not err then
            return false
        end
        local val = nil
        pcall(function()
            val = err:GetAttribute("Rarity")
        end)
        if val == nil then
            return false
        end
        local on = rarityMap[val]
        return on ~= nil and on.On == true
    end
    local function collectInventory()
        local tbl = {
        }
        local ok, err = pcall(function()
            return LocalPlayer:FindFirstChild("Inventory")
        end)
        if not ok or not err then
            return tbl
        end
        local passed, errMsg = pcall(function()
            return err:GetChildren()
        end)
        if not passed or not errMsg then
            return tbl
        end
        for key, val in ipairs(errMsg) do
            local flag = false
            local isString = false
            pcall(function()
                isString = val:IsA("StringValue")
            end)
            if isString then
                local limited = nil
                pcall(function()
                    limited = val:GetAttribute("Limited")
                end)
                if limited ~= true then
                    local equipped = nil
                    pcall(function()
                        equipped = val:GetAttribute("Equipped")
                    end)
                    if equipped then
                        flag = false
                    else
                        flag = isEquipped(val)
                    end
                end
            end
            if flag then
                local result = getAttribute(val)
                local hasIncome = result ~= nil
                local overLimit = false
                if formatNumber > 0 and not hasIncome then
                    overLimit = true
                elseif formatNumber > 0 and hasIncome and result > formatNumber then
                    overLimit = true
                end
                if not overLimit then
                    table.insert(tbl, {
                        item = val,
                        income = hasIncome and result or math.huge,
                        known = hasIncome,
                    })
                end
            end
        end
        table.sort(tbl, function(arg, income)
            return arg.income < income.income
        end)
        return tbl
    end
    function setFuse(arg)
        fuseOn = arg == true
        if fuseOn then
            if not fuseTask then
                fuseGen = fuseGen + 1
                local val = fuseGen
                fuseTask = task.spawn(function()
                    while fuseOn and val == fuseGen do
                        task.wait(1)
                        if fuseOn and not fuseBusy then
                            fuseBusy = true
                            local limited = nil
                            pcall(function()
                                limited = LocalPlayer:GetAttribute("FuseEnds")
                            end)
                            local equipped = nil
                            pcall(function()
                                equipped = Workspace:GetServerTimeNow()
                            end)
                            if typeof(limited) == "number" and equipped ~= nil and limited - equipped - 1 <= 0 then
                                pcall(function()
                                    if fuseClaim then
                                        fuseClaim:InvokeServer()
                                    end
                                end)
                                logLine("[FUSE] Claiming result...", Color3.fromRGB(255, 200, 100))
                                task.wait(2)
                            end
                            if typeof(limited) ~= "number" then
                                local result = collectInventory()
                                local num = 4
                                if maxSlots and typeof(maxSlots.MaxSlots) == "number" then
                                    num = maxSlots.MaxSlots
                                end
                                if #result >= num then
                                    local tbl = {
                                    }
                                    for val = 1, num do
                                        tbl[#tbl + 1] = result[val].item.Name
                                    end
                                    logLine(string.format("ELIGIBLE %d | fusing %d lowest", #result, num), Color3.fromRGB(100, 200, 255))
                                    pcall(function()
                                        if fuseStart then
                                            fuseStart:InvokeServer(tbl)
                                        end
                                    end)
                                    task.wait(3)
                                else
                                    task.wait(3)
                                end
                            end
                            fuseBusy = false
                        end
                    end
                    if val == fuseGen then
                        fuseTask = nil
                    end
                end)
            end
            logLine("Auto Fuse: ON", Color3.fromRGB(100, 255, 150))
        else
            logLine("Auto Fuse: OFF", Color3.fromRGB(255, 200, 100))
            fuseBusy = false
        end
    end
    defaultOn = function()
        return tacoOn
    end
    newToggle = function()
        return fuseOn
    end
    if GetBool("sniper", false) then
        pcall(setCodes, true)
    end
    if GetBool("auto_taco", false) then
        pcall(setTaco, true)
    end
    if GetBool("auto_fuse", false) then
        pcall(setFuse, true)
    end
    cleanupCodes = function()
        tacoOn = false
        fuseOn = false
        fuseBusy = false
        seenCodes.enabled = false
        clearChatConns()
    end
    palettes = {
        {
            Name = "Aurora",
            A = Color3.fromRGB(130, 245, 255),
            B = Color3.fromRGB(195, 165, 255),
        },
        {
            Name = "Sunset",
            A = Color3.fromRGB(255, 170, 130),
            B = Color3.fromRGB(255, 110, 180),
        },
        {
            Name = "Emerald",
            A = Color3.fromRGB(100, 245, 150),
            B = Color3.fromRGB(205, 255, 145),
        },
        {
            Name = "Gold",
            A = Color3.fromRGB(255, 228, 115),
            B = Color3.fromRGB(255, 175, 70),
        },
        {
            Name = "Cherry",
            A = Color3.fromRGB(255, 140, 190),
            B = Color3.fromRGB(255, 212, 230),
        },
        {
            Name = "Ice",
            A = Color3.fromRGB(170, 218, 255),
            B = Color3.fromRGB(240, 250, 255),
        },
    }
    paletteIndex = 1
    do
        local paletteChoice = tonumber(SettingsStore.nick_palette or "1") or 1
        paletteChoice = math.floor(paletteChoice)
        if paletteChoice < 1 or paletteChoice > #palettes then
            paletteChoice = 1
        end
        paletteIndex = paletteChoice
    end
    local function teardownRoot()
        if root.conn then
            pcall(function()
                root.conn:Disconnect()
            end)
            root.conn = nil
        end
        if root.root then
            pcall(function()
                root.root:Destroy()
            end)
            root.root = nil
        end
        root.channel = nil
        root.nick = nil
    end
    local aDMIN = {
        OWNER = {
            A = Color3.fromRGB(185, 185, 205),
            B = Color3.fromRGB(255, 255, 255),
        },
        ADMIN = {
            A = Color3.fromRGB(232, 72, 78),
            B = Color3.fromRGB(255, 255, 255),
        },
    }
    local paletteList = {
        Color3.fromRGB(255, 70, 70),
        Color3.fromRGB(255, 150, 50),
        Color3.fromRGB(250, 225, 80),
        Color3.fromRGB(90, 230, 120),
        Color3.fromRGB(70, 215, 240),
        Color3.fromRGB(95, 135, 255),
        Color3.fromRGB(215, 95, 255),
        Color3.fromRGB(255, 70, 70),
    }
    local function grad(arg, colors, speed, transparency)
        local tbl = {
        }
        for key, val in ipairs(colors) do
            tbl[key] = ColorSequenceKeypoint.new((key - 1) / (#colors - 1), val)
        end
        local gradient = New("UIGradient", {
            Color = ColorSequence.new(tbl),
            Offset = Vector2.new(-1, 0),
            Parent = arg,
        })
        if transparency then
            gradient.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, transparency[1]),
                NumberSequenceKeypoint.new(0.5, transparency[2]),
                NumberSequenceKeypoint.new(1, transparency[1]),
            })
        end
        return {
            Grad = gradient,
            Speed = speed or 0.3,
            Lbl = arg,
        }
    end
    local function updateOverhead()
        teardownRoot()
        if not GetBool("overhead", true) then
            return 
        end
        local character = LocalPlayer.Character
        if not character then
            return 
        end
        local flag = character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
        if not flag then
            return 
        end
        local isPremium = IsPremium()
        local isStaff = IsStaff()
        local hasStaff = isStaff ~= nil
        local rankColors = aDMIN[isStaff or ""] or aDMIN.ADMIN
        local billboard = New("BillboardGui", {
            Name = "HisannoOverhead",
            Size = UDim2.new(14, 0, 3.2, 0),
            StudsOffset = Vector3.new(0, 3.4, 0),
            MaxDistance = 110,
            AlwaysOnTop = false,
            Adornee = flag,
            Parent = flag,
        })
        local tbl = {
            TextStrokeColor3 = Color3.fromRGB(10, 10, 14),
            TextStrokeTransparency = 0.5,
        }
        local props = {
            Name = "Channel",
            Position = UDim2.new(0, 0, hasStaff and 0.03 or 0.07, 0),
            Size = UDim2.new(1, 0, 0.27, 0),
            Font = Fonts.Bold,
            TextSize = 17,
            TextScaled = true,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextColor3 = Color3.fromRGB(255, 255, 255),
            Parent = billboard,
        }
        for key, val in pairs(tbl) do
            props[key] = val
        end
        local label = NewLabel(Config.Discord, props)
        local val = nil
        local speed = nil
        if hasStaff then
            local newLabel = {
                Name = "Title",
                Position = UDim2.new(0, 0, 0.31, 0),
                Size = UDim2.new(1, 0, 0.28, 0),
                Font = Fonts.Black,
                TextSize = 16,
                TextScaled = true,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextColor3 = Color3.fromRGB(255, 255, 255),
                Parent = billboard,
            }
            for key, val in pairs(tbl) do
                newLabel[key] = val
            end
            val = NewLabel(tostring(isStaff), newLabel)
            speed = grad(val, {
                Color3.fromRGB(255, 255, 255),
                Color3.fromRGB(255, 255, 255),
                Color3.fromRGB(255, 255, 255),
            }, 0.35, {
                0.5,
                0,
            })
        end
        local text = LocalPlayer.DisplayName or LocalPlayer.Name or "Player"
        local nick = {
            Name = "Nick",
            Position = UDim2.new(0, 0, hasStaff and 0.6 or 0.5, 0),
            Size = UDim2.new(1, 0, hasStaff and 0.37 or 0.45, 0),
            Font = Fonts.Black,
            TextSize = 25,
            TextScaled = true,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextColor3 = Color3.fromRGB(255, 255, 255),
            Parent = billboard,
        }
        for key, val in pairs(tbl) do
            nick[key] = val
        end
        local nameLabel = NewLabel(text, nick)
        if ThemeName == "winter" then
            New("ImageLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0.5, 0),
                Position = UDim2.new(0, 0, -0.25, 0),
                ScaleType = Enum.ScaleType.Fit,
                Image = resolveImage("garland.png", nil),
                ZIndex = 8,
                Parent = nameLabel,
            })
        end
        local result = grad(label, {
            Color3.fromRGB(255, 255, 255),
            Color3.fromRGB(255, 255, 255),
            Color3.fromRGB(255, 255, 255),
        }, 0.45, {
            0.5,
            0,
        })
        local lbl = nil
        if isPremium then
            nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
            local paletteEntry = palettes[paletteIndex] or {
                A = Color3.fromRGB(125, 211, 252),
                B = Color3.fromRGB(255, 255, 255),
            }
            lbl = grad(nameLabel, {
                Color3.fromRGB(255, 255, 255),
                Color3.fromRGB(255, 255, 255),
                Color3.fromRGB(255, 255, 255),
            }, 0.35, {
                0.5,
                0,
            })
        end
        root.root = billboard
        root.channel = label
        root.nick = nameLabel
        local clock = os.clock()
        local ok = pcall(function()
            root.conn = track(RunService.RenderStepped:Connect(function()
                local num = os.clock() - clock
                pcall(function()
                    result.Grad.Offset = Vector2.new(((num * result.Speed) % 2) - 1, 0)
                    if result.Lbl then
                        result.Lbl.TextTransparency = 0.03 + 0.09 * (0.5 + 0.5 * math.sin(num * 3.4))
                    end
                end)
                if speed then
                    pcall(function()
                        speed.Grad.Offset = Vector2.new(((num * speed.Speed) % 2) - 1, 0)
                        if speed.Lbl then
                            speed.Lbl.TextTransparency = 0.03 + 0.09 * (0.5 + 0.5 * math.sin(num * 3.4))
                        end
                    end)
                end
                if lbl then
                    pcall(function()
                        lbl.Grad.Offset = Vector2.new(((num * lbl.Speed) % 2) - 1, 0)
                        if lbl.Lbl then
                            lbl.Lbl.TextTransparency = 0.03 + 0.09 * (0.5 + 0.5 * math.sin(num * 3.4))
                        end
                    end)
                end
            end))
        end)
        if not ok then
            root.conn = nil
        end
    end
    cnOn = GetBool("custom_nick_on", false)
    cnTxt = SettingsStore.custom_nick or ""
    applyCustNick = function()
        pcall(function()
            if not root.nick then
                return 
            end
            if cnOn and cnTxt ~= "" then
                root.nick.Text = cnTxt
            else
                root.nick.Text = LocalPlayer.DisplayName or LocalPlayer.Name or "Player"
            end
        end)
    end
    reapplyTheme = function()
        local oOk, oErr = pcall(updateOverhead)
        if not oOk then
            print("OVERHEAD_ERR", tostring(oErr))
        end
        pcall(applyCustNick)
    end
    cleanupCore = teardownRoot
end
local frame = New("Frame", {
    Name = "Window",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(LayoutWide.W, LayoutWide.H),
    BackgroundColor3 = Palette.BG,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Visible = false,
    Parent = absoluteSize,
})
AddCorner(16, frame)
AddStroke(Palette.Accent, 1.5, 0.2, frame)
local scale = New("UIScale", {
    Scale = 1,
    Parent = frame,
})
local uiScale = 1
local arg = New("Frame", {
    Name = "Sidebar",
    BackgroundColor3 = Palette.Panel,
    BorderSizePixel = 0,
    Parent = frame,
})
AddGradient(arg)
AddCorner(14, arg)
AddStroke(Palette.Edge, 1, 0.5, arg)
local visible = New("Frame", {
    Name = "Logo",
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, 8),
    Size = UDim2.fromOffset(178, 68),
    BackgroundTransparency = 1,
    Parent = arg,
})
if bannerWinter.Logo then
    NewImage(bannerWinter.Logo, {
        Size = UDim2.fromScale(1, 1),
        Parent = visible,
    })
else
    NewLabel("HISANNO", {
        Size = UDim2.fromScale(1, 1),
        Font = Fonts.Black,
        TextSize = FontSizes.Mega,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = visible,
    })
end
local label = NewLabel(string.upper(fn()), {
    Name = "PlaceName",
    Position = UDim2.new(0, 10, 0, 82),
    Size = UDim2.new(1, -20, 0, 18),
    Font = Fonts.Bold,
    TextSize = FontSizes.H3,
    TextColor3 = Palette.Muted,
    TextXAlignment = Enum.TextXAlignment.Center,
    Parent = arg,
})
local scroll = New("ScrollingFrame", {
    Name = "Nav",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = Palette.Accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.XY,
    Parent = arg,
})
local listLayout = New("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
    VerticalAlignment = Enum.VerticalAlignment.Top,
    Parent = scroll,
})
local navItems = {
}
local home = {
}
local pageName = "Home"
local gotoPage
local setMode
local relayout
local layoutChildren
local makeDraggable
local function setNavActive(arg, on)
    local val = navItems[arg]
    if not val then
        return 
    end
    PlayTween(val.Button, TweenFast, {
        BackgroundTransparency = on and 0 or 0.5,
    })
    PlayTween(val.Stroke, TweenFast, {
        Transparency = on and 0 or 1,
    })
    val.Label.TextColor3 = on and Palette.Text or Palette.Muted
    if val.Fallback then
        val.Icon.TextColor3 = on and Palette.Accent2 or Palette.Muted
    else
        PlayTween(val.Icon, TweenFast, {
            ImageColor3 = on and Palette.Text or Palette.Muted,
        })
    end
end
for key, val in ipairs(tbl) do
    local btn = New("TextButton", {
        Name = val,
        Text = "",
        AutoButtonColor = false,
        BackgroundColor3 = Palette.Panel2,
        BackgroundTransparency = 0.5,
        BorderSizePixel = 0,
        Size = UDim2.new(1, -10, 0, 40),
        LayoutOrder = key,
        Parent = scroll,
    })
    AddCorner(10, btn)
    local img = New("ImageLabel", {
        Name = "XmasNavHat",
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -2, 0, -3),
        Size = UDim2.fromOffset(26, 26),
        Image = resolveImage("santa_hat.png", nil),
        Rotation = -12,
        Visible = ThemeName == "winter",
        ZIndex = 6,
        Parent = btn,
    })
    table.insert(xmasDecos, img)
    local stroke = AddStroke(Palette.Accent, 1.5, 1, btn)
    local scale = New("UIScale", {
        Scale = 1,
        Parent = btn,
    })
    local result = resolveImage(Config.NavIcons[val], nil)
    local icon
    local noImage = not result
    if result then
        icon = NewImage(result, {
            Size = UDim2.fromOffset(18, 18),
            Position = UDim2.new(0, 14, 0.5, -9),
            ImageColor3 = Palette.Text,
            Parent = btn,
        })
    else
        icon = NewLabel(string.sub(val, 1, 1), {
            Size = UDim2.fromOffset(18, 18),
            Position = UDim2.new(0, 14, 0.5, -9),
            Font = Fonts.Bold,
            TextSize = FontSizes.Body,
            TextColor3 = Palette.Accent2,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = btn,
        })
    end
    local label = NewLabel(val, {
        Position = UDim2.new(0, 40, 0, 0),
        Size = UDim2.new(1, -54, 1, 0),
        Font = Fonts.Medium,
        TextSize = FontSizes.Body,
        Parent = btn,
    })
    local parent = nil
    if val == "Custom" then
        parent = New("TextLabel", {
            Text = "Exclusive",
            Font = Fonts.Bold,
            TextSize = FontSizes.Badge,
            TextColor3 = Palette.OnAccent,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(60, 18),
            Position = UDim2.new(1, -36, 0.5, 0),
            Parent = btn,
        })
        AddCorner(8, parent)
        AddShine(parent)
    end
    navItems[val] = {
        Button = btn,
        Stroke = stroke,
        Icon = icon,
        Label = label,
        Badge = parent,
        Fallback = noImage,
        IconId = result,
    }
    track(btn.MouseEnter:Connect(function()
        if pageName ~= val then
            PlayTween(btn, TweenFast, {
                BackgroundTransparency = 0.25,
            })
        end
    end))
    track(btn.MouseLeave:Connect(function()
        if pageName ~= val then
            PlayTween(btn, TweenFast, {
                BackgroundTransparency = 0.5,
            })
        end
        PlayTween(scale, TweenFast, {
            Scale = 1,
        })
    end))
    track(btn.MouseButton1Down:Connect(function()
        PlayTween(scale, TweenFast, {
            Scale = 0.95,
        })
    end))
    track(btn.MouseButton1Up:Connect(function()
        PlayTween(scale, TweenFast, {
            Scale = 1,
        })
    end))
    track(btn.MouseButton1Click:Connect(function()
        gotoPage(val)
    end))
end
local garland = New("ImageLabel", {
    Name = "XmasNavGarland",
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 10, 1, -84),
    Size = UDim2.new(1, -20, 0, 16),
    ScaleType = Enum.ScaleType.Fit,
    Image = resolveImage("garland.png", nil),
    Visible = ThemeName == "winter",
    ZIndex = 5,
    Parent = arg,
})
table.insert(xmasDecos, garland)
local snowOne = New("ImageLabel", {
    Name = "XmasWinSnow1",
    BackgroundTransparency = 1,
    Position = UDim2.new(1, -30, 0, 8),
    Size = UDim2.fromOffset(22, 22),
    Image = resolveImage("snowflake.png", nil),
    Visible = ThemeName == "winter",
    ZIndex = 25,
    Parent = frame,
})
table.insert(xmasDecos, snowOne)
local snowTwo = New("ImageLabel", {
    Name = "XmasWinSnow2",
    BackgroundTransparency = 1,
    Position = UDim2.new(1, -26, 1, -26),
    Size = UDim2.fromOffset(20, 20),
    Image = resolveImage("snowflake.png", nil),
    Visible = ThemeName == "winter",
    ZIndex = 25,
    Parent = frame,
})
table.insert(xmasDecos, snowTwo)
local card = NewCard({
    Name = "Footer",
    Position = UDim2.new(0, 12, 1, -64),
    Size = UDim2.new(1, -24, 0, 54),
    BackgroundColor3 = Palette.Panel2,
    Parent = arg,
}, 12)
if bannerWinter.Mark then
    NewImage(bannerWinter.Mark, {
        Position = UDim2.fromOffset(10, 9),
        Size = UDim2.fromOffset(36, 36),
        Parent = card,
    })
end
NewLabel("HISANNO", {
    Position = UDim2.fromOffset(54, 9),
    Size = UDim2.new(1, -62, 0, 18),
    Font = Fonts.Bold,
    TextSize = FontSizes.H3,
    Parent = card,
})
NewLabel("Version " .. Config.Version, {
    Position = UDim2.fromOffset(54, 28),
    Size = UDim2.new(1, -62, 0, 15),
    TextSize = FontSizes.Caption,
    TextColor3 = Palette.Dim,
    Parent = card,
})
local mouseEnter = New("Frame", {
    Name = "TopBar",
    BackgroundColor3 = Palette.Panel,
    BorderSizePixel = 0,
    Parent = frame,
})
AddGradient(mouseEnter)
AddCorner(14, mouseEnter)
AddStroke(Palette.Edge, 1, 0.5, mouseEnter)
local text = NewLabel("Home", {
    Name = "Title",
    Position = UDim2.new(0, 16, 0, 0),
    Size = UDim2.new(0, 240, 1, 0),
    Font = Fonts.Bold,
    TextSize = FontSizes.H1,
    Parent = mouseEnter,
})
local dragHint = NewLabel("Drag to move", {
    Position = UDim2.new(1, -250, 0, 0),
    Size = UDim2.new(0, 150, 1, 0),
    TextSize = FontSizes.Small,
    TextColor3 = Palette.Dim,
    TextXAlignment = Enum.TextXAlignment.Right,
    Parent = mouseEnter,
})
local function mouseLeave(arg, new, parent)
    local btn = New("TextButton", {
        Text = arg,
        Font = Fonts.Bold,
        TextSize = FontSizes.H3,
        TextColor3 = Palette.Muted,
        AutoButtonColor = false,
        BackgroundColor3 = Palette.Panel2,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(28, 28),
        Position = UDim2.new(1, new, 0.5, -14),
        Parent = parent,
    })
    AddCorner(8, btn)
    AddStroke(Palette.Edge, 1, 0.75, btn)
    return btn
end
local mouseButton1Click = mouseLeave("-", -74, mouseEnter)
local closeBtn = mouseLeave("X", -40, mouseEnter)
track(mouseButton1Click.MouseEnter:Connect(function()
    PlayTween(mouseButton1Click, TweenFast, {
        BackgroundColor3 = Palette.Panel3,
    })
    PlayTween(mouseButton1Click, TweenFast, {
        TextColor3 = Palette.Text,
    })
end))
track(mouseButton1Click.MouseLeave:Connect(function()
    PlayTween(mouseButton1Click, TweenFast, {
        BackgroundColor3 = Palette.Panel2,
    })
    PlayTween(mouseButton1Click, TweenFast, {
        TextColor3 = Palette.Muted,
    })
end))
track(closeBtn.MouseEnter:Connect(function()
    PlayTween(closeBtn, TweenFast, {
        BackgroundColor3 = Palette.Red,
    })
    PlayTween(closeBtn, TweenFast, {
        TextColor3 = Palette.Text,
    })
end))
track(closeBtn.MouseLeave:Connect(function()
    PlayTween(closeBtn, TweenFast, {
        BackgroundColor3 = Palette.Panel2,
    })
    PlayTween(closeBtn, TweenFast, {
        TextColor3 = Palette.Muted,
    })
end))
local bodyFrame = New("Frame", {
    Name = "Body",
    BackgroundTransparency = 1,
    Parent = frame,
})
local innerFrame = New("Frame", {
    Name = "Inner",
    Position = UDim2.fromOffset(num, num),
    Size = UDim2.new(1, -num * 2, 1, -num * 2),
    BackgroundTransparency = 1,
    Parent = bodyFrame,
})
local canvasSize = New("ScrollingFrame", {
    Name = "Home",
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    ScrollBarThickness = 8,
    ScrollBarImageColor3 = Palette.Accent,
    Parent = innerFrame,
})
home.Home = canvasSize
local hero = {
    feats = {
    },
}
hero.hero = NewCard({
    Name = "Hero",
    BackgroundColor3 = Palette.Panel2,
    ClipsDescendants = true,
    Parent = canvasSize,
}, 14)
local xh = ThemeName == "winter"
local santaHat = New("ImageLabel", {
    Name = "XmasHat",
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -8, 0, -6),
    Size = UDim2.fromOffset(72, 72),
    Image = resolveImage("santa_hat.png", nil),
    Visible = xh,
    ZIndex = 6,
    Parent = hero.hero,
})
local snowOverlay = New("ImageLabel", {
    Name = "XmasSnow",
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    Image = resolveImage("snow.png", nil),
    ImageTransparency = 0.35,
    Visible = xh,
    ZIndex = 1,
    Parent = hero.hero,
})
table.insert(xmasDecos, santaHat)
table.insert(xmasDecos, snowOverlay)
local banner = bannerWinter.Banner
local rotation = nil
for key, val in ipairs(hero.hero:GetChildren()) do
    if val.ClassName == "UIGradient" then
        rotation = val
    end
end
if not rotation then
    rotation = New("UIGradient", {
        Parent = hero.hero,
    })
end
rotation.Rotation = 25
rotation.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(26, 18, 54)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(64, 40, 128)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(22, 16, 44)),
})
if banner then
    image = NewImage(banner, {
        Size = UDim2.fromScale(1, 1),
        ScaleType = Enum.ScaleType.Crop,
        Parent = hero.hero,
    })
else
    NewLabel("HISANNO", {
        Size = UDim2.fromScale(1, 1),
        Font = Fonts.Black,
        TextSize = 40,
        TextColor3 = Palette.Accent2,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = hero.hero,
    })
end
hero.news = NewCard({
    Name = "News",
    Parent = canvasSize,
}, 12)
NewLabel("News & updates", {
    Position = UDim2.new(0, 14, 0, 10),
    Size = UDim2.new(1, -90, 0, 18),
    Font = Fonts.Bold,
    TextSize = FontSizes.H3,
    Parent = hero.news,
})
local addCorner = New("TextLabel", {
    Text = "NEW",
    Font = Fonts.Bold,
    TextSize = FontSizes.Badge,
    TextColor3 = Palette.OnAccent,
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BorderSizePixel = 0,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Size = UDim2.fromOffset(44, 18),
    Position = UDim2.new(1, -36, 0, 19),
    Parent = hero.news,
})
AddCorner(8, addCorner)
AddShine(addCorner)
local pageList = New("ScrollingFrame", {
    Name = "List",
    Position = UDim2.new(0, 10, 0, 38),
    Size = UDim2.new(1, -20, 1, -46),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Palette.Accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    Parent = hero.news,
})
New("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = pageList,
})
for key, val in ipairs(Config.News) do
    local card = NewCard({
        Size = UDim2.new(1, -6, 0, 54),
        BackgroundColor3 = Palette.Panel2,
        LayoutOrder = key,
        Parent = pageList,
    }, 8)
    NewLabel(val.Date, {
        Position = UDim2.new(0, 10, 0, 5),
        Size = UDim2.new(1, -20, 0, 13),
        Font = Fonts.Medium,
        TextSize = FontSizes.Caption,
        TextColor3 = Palette.Accent2,
        Parent = card,
    })
    NewLabel(val.Title, {
        Position = UDim2.new(0, 10, 0, 18),
        Size = UDim2.new(1, -20, 0, 16),
        Font = Fonts.Bold,
        TextSize = FontSizes.Body,
        Parent = card,
    })
    NewLabel(val.Text, {
        Position = UDim2.new(0, 10, 0, 35),
        Size = UDim2.new(1, -20, 0, 14),
        TextSize = FontSizes.Small,
        TextColor3 = Palette.Muted,
        Parent = card,
    })
end
hero.profile = NewCard({
    Name = "Profile",
    Parent = canvasSize,
}, 12)
hero.avatar = New("Frame", {
    Name = "Avatar",
    Size = UDim2.fromOffset(56, 56),
    BackgroundTransparency = 1,
    Parent = hero.profile,
})
if bannerWinter.Avatar then
    NewImage(bannerWinter.Avatar, {
        Size = UDim2.fromScale(1, 1),
        Parent = hero.avatar,
    })
else
    local addStroke = New("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Palette.Panel2,
        BorderSizePixel = 0,
        Parent = hero.avatar,
    })
    AddCorner(28, addStroke)
    AddStroke(Palette.Accent, 2, 0, addStroke)
    NewLabel("H", {
        Size = UDim2.fromScale(1, 1),
        Font = Fonts.Black,
        TextSize = 26,
        TextColor3 = Palette.Accent2,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = addStroke,
    })
end
hero.rows = {
}
local statusRows = {
    {
        "Status",
        "â Online",
        Palette.Green,
    },
    {
        "Version",
        Config.Version,
        Palette.Text,
    },
    {
        "Plan",
        Config.Plan,
        Palette.Accent2,
    },
}
for key, val in ipairs(statusRows) do
    local num = 12 + (key - 1) * 21
    local label = NewLabel(val[1], {
        Position = UDim2.new(0, 76, 0, num),
        Size = UDim2.new(0, 78, 0, 18),
        TextSize = FontSizes.Small,
        TextColor3 = Palette.Muted,
        Parent = hero.profile,
    })
    local statValue = NewLabel(val[2], {
        Position = UDim2.new(0, 156, 0, num),
        Size = UDim2.new(1, -162, 0, 18),
        Font = Fonts.Bold,
        TextSize = FontSizes.Small,
        TextColor3 = val[3],
        Parent = hero.profile,
    })
    hero.rows[key] = {
        Label = label,
        Value = statValue,
    }
end
hero.premium = NewCard({
    Name = "Premium",
    BackgroundColor3 = Palette.Panel2,
    ClipsDescendants = true,
    Parent = canvasSize,
}, 12)
if bannerWinter.PremiumBg then
    NewImage(bannerWinter.PremiumBg, {
        Size = UDim2.fromScale(1, 1),
        ScaleType = Enum.ScaleType.Crop,
        ImageTransparency = 0.2,
        Parent = hero.premium,
    })
end
local premiumOverlay = New("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(12, 8, 20),
    BorderSizePixel = 0,
    Parent = hero.premium,
})
New("UIGradient", {
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.15),
        NumberSequenceKeypoint.new(1, 0.65),
    }),
    Rotation = 0,
    Parent = premiumOverlay,
})
NewLabel("Premium status", {
    Position = UDim2.new(0, 12, 0, 7),
    Size = UDim2.new(1, -24, 0, 18),
    Font = Fonts.Bold,
    TextSize = FontSizes.H3,
    TextColor3 = Palette.Accent2,
    Parent = hero.premium,
})
NewLabel("Unlock all premium features", {
    Position = UDim2.new(0, 12, 0, 25),
    Size = UDim2.new(1, -24, 0, 13),
    TextSize = FontSizes.Caption,
    TextColor3 = Palette.Muted,
    Parent = hero.premium,
})
local btn = New("TextButton", {
    Text = "Learn more",
    Font = Fonts.Bold,
    TextSize = FontSizes.Small,
    TextColor3 = Palette.OnAccent,
    AutoButtonColor = false,
    BackgroundColor3 = Palette.Accent,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(104, 22),
    Position = UDim2.new(0, 12, 0, 43),
    Parent = hero.premium,
})
AddCorner(11, btn)
AddStroke(Palette.Accent2, 1, 0.55, btn)
local pageScale = New("UIScale", {
    Scale = 1,
    Parent = btn,
})
track(btn.MouseEnter:Connect(function()
    PlayTween(pageScale, TweenFast, {
        Scale = 1.05,
    })
end))
track(btn.MouseLeave:Connect(function()
    PlayTween(pageScale, TweenFast, {
        Scale = 1,
    })
end))
track(btn.MouseButton1Click:Connect(function()
    gotoPage("Premium")
end))
hero.features = NewCard({
    Name = "Features",
    Parent = canvasSize,
}, 12)
NewLabel("Features", {
    Position = UDim2.new(0, 14, 0, 10),
    Size = UDim2.new(1, -28, 0, 18),
    Font = Fonts.Bold,
    TextSize = FontSizes.H3,
    Parent = hero.features,
})
for key, val in ipairs(Config.Features) do
    local parent
    local flag = bannerWinter.Mark ~= nil
    if flag then
        parent = NewImage(bannerWinter.Mark, {
            Size = UDim2.fromOffset(16, 16),
            Parent = hero.features,
        })
    else
        parent = New("Frame", {
            Size = UDim2.fromOffset(8, 8),
            BackgroundColor3 = Palette.Accent,
            BorderSizePixel = 0,
            Parent = hero.features,
        })
        AddCorner(4, parent)
    end
    local label = NewLabel(val, {
        Size = UDim2.new(0.5, -50, 0, 20),
        TextSize = FontSizes.Body,
        Parent = hero.features,
    })
    hero.feats[key] = {
        Mark = parent,
        IsImage = flag,
        Text = label,
    }
end
local pages = {
}
local function addPage(arg)
    local frame = New("Frame", {
        Name = arg,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false,
        Parent = innerFrame,
    })
    home[arg] = frame
    return frame
end
local function addSoonPage(arg, name)
    local frame = New("Frame", {
        Name = "ComingSoon",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Parent = arg,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Parent = frame,
    })
    local label = New("TextLabel", {
        Text = "COMING SOON",
        Font = Fonts.Bold,
        TextSize = FontSizes.Badge,
        TextColor3 = Palette.OnAccent,
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        TextXAlignment = Enum.TextXAlignment.Center,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(94, 16),
        LayoutOrder = 1,
        Parent = frame,
    })
    AddCorner(8, label)
    AddShine(label)
    local val = navItems[name.name]
    local flag = val and val.IconId or nil
    if flag then
        NewImage(flag, {
            Size = UDim2.fromOffset(44, 44),
            ImageColor3 = Palette.Accent,
            LayoutOrder = 2,
            Parent = frame,
        })
    else
        NewLabel(string.sub(name.name, 1, 1), {
            Font = Fonts.Black,
            TextSize = 38,
            TextColor3 = Palette.Accent,
            TextXAlignment = Enum.TextXAlignment.Center,
            Size = UDim2.fromOffset(44, 44),
            LayoutOrder = 2,
            Parent = frame,
        })
    end
    NewLabel(name.headline, {
        Font = Fonts.Bold,
        TextSize = FontSizes.H1,
        TextColor3 = Palette.Text,
        TextWrapped = true,
        TextTruncate = Enum.TextTruncate.None,
        TextXAlignment = Enum.TextXAlignment.Center,
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(1, -90, 0, 0),
        LayoutOrder = 3,
        Parent = frame,
    })
    NewLabel(name.text, {
        Font = Fonts.Medium,
        TextSize = FontSizes.Body,
        TextColor3 = Palette.Muted,
        TextWrapped = true,
        TextTruncate = Enum.TextTruncate.None,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Top,
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(1, -110, 0, 0),
        LayoutOrder = 4,
        Parent = frame,
    })
    NewLabel(name.note, {
        Font = Fonts.Medium,
        TextSize = FontSizes.Small,
        TextColor3 = Palette.Dim,
        TextWrapped = true,
        TextTruncate = Enum.TextTruncate.None,
        TextXAlignment = Enum.TextXAlignment.Center,
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(1, -130, 0, 0),
        LayoutOrder = 5,
        Parent = frame,
    })
    return frame
end
local r10TagReg = {
}
local r10TagConn = nil
local function r10TagAdd(lbl)
    local gr = New("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Palette.Accent),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(1, Palette.Accent),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.3),
            NumberSequenceKeypoint.new(0.5, 0),
            NumberSequenceKeypoint.new(1, 0.3),
        }),
        Offset = Vector2.new(-1, 0),
        Parent = lbl,
    })
    r10TagReg[#r10TagReg + 1] = {
        Grad = gr,
        Lbl = lbl,
        Speed = 0.6,
    }
    if not r10TagConn then
        local result = os.clock()
        r10TagConn = track(RunService.RenderStepped:Connect(function()
            local dt = os.clock() - result
            for key = #r10TagReg, 1, -1 do
                local grad = r10TagReg[key]
                if not grad.Grad or not grad.Grad.Parent or not grad.Lbl or not grad.Lbl.Parent then
                    table.remove(r10TagReg, key)
                else
                    pcall(function()
                        grad.Grad.Offset = Vector2.new(((dt * grad.Speed) % 2) - 1, 0)
                    end)
                    pcall(function()
                        grad.Lbl.TextTransparency = 0.06 + 0.1 * (0.5 + 0.5 * math.sin(dt * 4))
                    end)
                end
            end
        end))
    end
end
local function addSection(arg, text, subtitle, order, new)
    local card = NewCard({
        Name = text,
        Size = UDim2.new(1, -8, 0, new),
        BackgroundColor3 = Palette.Panel2,
        LayoutOrder = order,
        Parent = arg,
    }, 12)
    local frame = New("Frame", {
        Name = "Header",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 0, 38),
        Parent = card,
    })
    NewLabel(text, {
        Position = UDim2.fromOffset(14, 8),
        Size = UDim2.new(1, -150, 0, 20),
        Font = Fonts.Bold,
        TextSize = FontSizes.H3,
        Parent = frame,
    })
    local tagL = NewLabel("HISANNO", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -76, 0, 9),
        Size = UDim2.fromOffset(58, 16),
        Font = Fonts.Bold,
        TextSize = FontSizes.Badge,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = frame,
    })
    r10TagAdd(tagL)
    NewLabel(subtitle or "", {
        Position = UDim2.fromOffset(14, 26),
        Size = UDim2.new(1, -90, 0, 14),
        TextSize = FontSizes.Caption,
        TextColor3 = Palette.Muted,
        Parent = frame,
    })
    return card, frame
end
local function addRow(arg, fromOffset, text, newLabel, reserve)
    local frame = New("Frame", {
        Name = "Row",
        BackgroundColor3 = Palette.Panel,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(12, fromOffset),
        Size = UDim2.new(1, -24, 0, 30),
        Parent = arg,
    })
    AddCorner(8, frame)
    NewLabel(text, {
        Position = UDim2.fromOffset(10, newLabel and 2 or 0),
        Size = UDim2.new(1, -reserve - 20, 0, newLabel and 14 or 30),
        Font = Fonts.Medium,
        TextSize = newLabel and FontSizes.Small or FontSizes.Caption,
        Parent = frame,
    })
    if newLabel then
        NewLabel(newLabel, {
            Position = UDim2.fromOffset(10, 15),
            Size = UDim2.new(1, -reserve - 20, 0, 12),
            TextSize = FontSizes.Badge,
            TextColor3 = Palette.Dim,
            Parent = frame,
        })
    end
    return frame
end
local function addBtn(arg, text, new, fromOffset)
    local btn = New("TextButton", {
        Text = text,
        Font = Fonts.Bold,
        TextSize = FontSizes.Caption,
        TextColor3 = Palette.Text,
        AutoButtonColor = false,
        BackgroundColor3 = Palette.Panel3,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, new, 0.5, 0),
        Size = UDim2.fromOffset(fromOffset, 22),
        Parent = arg,
    })
    AddCorner(8, btn)
    AddStroke(Palette.Edge, 1, 0.6, btn)
    return btn
end
pages["Admin Abuse"] = function(arg)
    local frame = New("Frame", {
        Name = "Tools",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Parent = arg,
    })
    local scroll = New("ScrollingFrame", {
        Name = "List",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Palette.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Parent = frame,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = scroll,
    })
    local result, val = addSection(scroll, "Code Sniper", "Reads announcements and redeems riddle answers and codes", 1, 184)
    NewToggle(val, seenCodes.enabled, function(arg)
        setCodes(arg)
        SetBool("sniper", arg)
    end)
    local parent = addRow(result, 42, "Spam Submit", "Press the redeem button 20 times", 74)
    NewToggle(parent, seenCodes.spam, function(arg)
        seenCodes.spam = arg
        SetBool("spam_submit", arg)
        logLine("Spam Submit: " .. (arg and "ON" or "OFF"), Color3.fromRGB(200, 220, 255))
    end)
    local row = addRow(result, 76, "Fast Redeem", "Submit after 0.01s instead of 0.1s", 74)
    NewToggle(row, seenCodes.fast, function(arg)
        seenCodes.fast = arg
        SetBool("fast_redeem", arg)
    end)
    local mouseButton1Click = addRow(result, 110, "Word Limit", "Words collected before redeeming", 114)
    local label = NewLabel(tostring(seenCodes.wordLimit), {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -64, 0.5, 0),
        Size = UDim2.fromOffset(26, 20),
        Font = Fonts.Bold,
        TextSize = FontSizes.Caption,
        TextColor3 = Palette.Accent2,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = mouseButton1Click,
    })
    local minusBtn = addBtn(mouseButton1Click, "-", -94, 22)
    local plusBtn = addBtn(mouseButton1Click, "+", -12, 22)
    track(minusBtn.MouseButton1Click:Connect(function()
        seenCodes.wordLimit = math.max(1, seenCodes.wordLimit - 1)
        label.Text = tostring(seenCodes.wordLimit)
        seenCodes.pending = {
        }
        SetSetting("word_limit", tostring(seenCodes.wordLimit))
    end))
    track(plusBtn.MouseButton1Click:Connect(function()
        seenCodes.wordLimit = math.min(10, seenCodes.wordLimit + 1)
        label.Text = tostring(seenCodes.wordLimit)
        seenCodes.pending = {
        }
        SetSetting("word_limit", tostring(seenCodes.wordLimit))
    end))
    local logRow = addRow(result, 144, "Log Everything", "Show every announcement in the log", 74)
    NewToggle(logRow, seenCodes.logAll, function(arg)
        seenCodes.logAll = arg
        SetBool("log_all", arg)
    end)
    local card, header = addSection(scroll, "Auto Taco", "Teleports to the Taco and holds the pickup prompt", 2, 62)
    NewToggle(header, defaultOn(), function(arg)
        setTaco(arg)
        SetBool("auto_taco", arg)
    end)
    local fuseCard, fuseHeader = addSection(scroll, "Auto Fuse", "Fuses the lowest income pets from the chosen rarities", 3, 226)
    NewToggle(fuseHeader, newToggle(), function(arg)
        setFuse(arg)
        SetBool("auto_fuse", arg)
    end)
    local incomeRow = addRow(fuseCard, 42, "Max Income", "Skip pets above this income (per second)", 112)
    local input = New("TextBox", {
        Text = formatNumber > 0 and string.lower(FormatNumber(formatNumber)) or "0",
        PlaceholderText = "30m",
        Font = Fonts.Medium,
        TextSize = FontSizes.Caption,
        TextColor3 = Palette.Text,
        BackgroundColor3 = Palette.Panel2,
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(64, 20),
        Parent = incomeRow,
    })
    AddCorner(6, input)
    local function fn()
        local str = string.lower(input.Text or "")
        local lastChar = string.sub(str, -1)
        local num = 1
        if lastChar == "k" then
            num = 1000
        elseif lastChar == "m" then
            num = 1000000
        elseif lastChar == "b" then
            num = 1000000000
        elseif lastChar == "t" then
            num = 1000000000000
        end
        local gsub = string.gsub(str, "[^%d%.]", "")
        local _, val = string.gsub(gsub, "%.", "")
        if val > 1 then
            gsub = string.gsub(gsub, "%.", "")
        end
        local parsed = tonumber(gsub)
        local floor = 0
        if parsed then
            floor = parsed * num
        end
        if floor > 10000000000 then
            floor = 10000000000
        end
        if floor < 0 then
            floor = 0
        end
        formatNumber = floor
        if floor == 0 then
            input.Text = "0"
        end
        SetSetting("max_income", tostring(math.floor(floor)))
    end
    track(input.FocusLost:Connect(function()
        fn()
    end))
    local raritiesTitle = New("TextLabel", {
        Text = "Rarities",
        Font = Fonts.Medium,
        TextSize = FontSizes.Body,
        TextColor3 = Palette.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(12, 80),
        Size = UDim2.new(1, -24, 0, 16),
        Parent = fuseCard,
    })
    local text = NewLabel("", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -14, 0, 80),
        Size = UDim2.new(0, 150, 0, 16),
        TextSize = FontSizes.Caption,
        TextColor3 = Palette.Muted,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = fuseCard,
    })
    local raritiesFrame = New("Frame", {
        Name = "Rarities",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(12, 100),
        Size = UDim2.new(1, -24, 0, 114),
        Parent = fuseCard,
    })
    local num = 0
    for _, val in ipairs(rarityList) do
        if val.On then
            num = num + 1
        end
    end
    local function updateCount()
        text.Text = num .. "/7 selected"
    end
    updateCount()
    for btn, tbl in ipairs(rarityList) do
        local col = (btn - 1) % 2
        local arg = math.floor((btn - 1) / 2)
        local frame = New("TextButton", {
            Text = tbl.Name,
            Font = Fonts.Medium,
            TextSize = FontSizes.Caption,
            TextColor3 = tbl.On and Palette.OnAccent or Palette.Muted,
            AutoButtonColor = false,
            BackgroundColor3 = tbl.On and Palette.Accent or Palette.Panel2,
            BorderSizePixel = 0,
            Position = UDim2.new(col == 0 and 0 or 0.5, col == 0 and 0 or 3, 0, arg * 30),
            Size = UDim2.new(0.5, -3, 0, 24),
            Parent = raritiesFrame,
        })
        AddCorner(8, frame)
        local scroll = AddStroke(tbl.On and Palette.Accent or Palette.Edge, 1, tbl.On and 0 or 0.6, frame)
        track(frame.MouseButton1Click:Connect(function()
            tbl.On = not tbl.On
            if tbl.On then
                num = num + 1
            else
                num = num - 1
            end
            frame.BackgroundColor3 = tbl.On and Palette.Accent or Palette.Panel2
            frame.TextColor3 = tbl.On and Palette.OnAccent or Palette.Muted
            scroll.Color = tbl.On and Palette.Accent or Palette.Edge
            scroll.Transparency = tbl.On and 0 or 0.6
            updateCount()
        end))
    end
end
pages["Console"] = function(cnPage)
    local cnRoot = New("Frame", {
        Name = "ConsoleRoot",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Parent = cnPage,
    })
    local cnList = New("ScrollingFrame", {
        Name = "List",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Palette.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Parent = cnRoot,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = cnList,
    })
    local card = NewCard({
        Name = "Activity",
        Size = UDim2.new(1, -8, 0, 184),
        BackgroundColor3 = Palette.Panel2,
        LayoutOrder = 4,
        Parent = cnList,
    }, 12)
    local actHead = New("TextButton", {
        Name = "ActivityHeader",
        Text = "Activity Log",
        Font = Fonts.Bold,
        TextSize = FontSizes.H3,
        TextColor3 = Palette.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(14, 8),
        Size = UDim2.new(1, -200, 0, 20),
        Parent = card,
    })
    local actCheat = New("TextButton", {
        Name = "ActChevron",
        Text = "",
        Font = Fonts.Bold,
        TextSize = FontSizes.H3,
        TextColor3 = Palette.Text,
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(1, -26, 0.5, 0),
        Size = UDim2.fromOffset(16, 16),
        Parent = card,
    })
    local actB = New("Frame", {
        BackgroundColor3 = Palette.Text,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, -1, 0.5, -3),
        Size = UDim2.fromOffset(10, 2),
        Rotation = 45,
        Parent = actCheat,
    })
    local slash = New("Frame", {
        BackgroundColor3 = Palette.Text,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, -1, 0.5, 3),
        Size = UDim2.fromOffset(10, 2),
        Rotation = -45,
        Parent = actCheat,
    })
    local actOpen = false
    local function actSet()
        card.Size = actOpen and UDim2.new(1, -8, 0, 184) or UDim2.new(1, -8, 0, 38)
        if parent then
            parent.Visible = actOpen
        end
        actCheat.Rotation = actOpen and 90 or 0
    end
    local function actToggle()
        actOpen = not actOpen
        actSet()
    end
    track(actHead.MouseButton1Click:Connect(actToggle))
    track(actCheat.MouseButton1Click:Connect(actToggle))
    actSet()
    local btn = New("TextButton", {
        Text = "Redeem pending",
        Font = Fonts.Bold,
        TextSize = FontSizes.Caption,
        TextColor3 = Palette.OnAccent,
        AutoButtonColor = false,
        BackgroundColor3 = Palette.Accent,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -104, 0, 19),
        Size = UDim2.fromOffset(108, 22),
        Parent = card,
    })
    AddCorner(8, btn)
    track(btn.MouseButton1Click:Connect(function()
        if #seenCodes.pending > 0 then
            local tbl = table.concat(seenCodes.pending, " ")
            seenCodes.pending = {
            }
            sendChat(tbl)
        end
    end))
    local mouseButton1Click = New("TextButton", {
        Text = "Clear logs",
        Font = Fonts.Bold,
        TextSize = FontSizes.Caption,
        TextColor3 = Palette.Muted,
        AutoButtonColor = false,
        BackgroundColor3 = Palette.Panel2,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0, 19),
        Size = UDim2.fromOffset(84, 22),
        Parent = card,
    })
    AddCorner(8, mouseButton1Click)
    track(mouseButton1Click.MouseButton1Click:Connect(function()
        clearLogs()
    end))
    parent = New("ScrollingFrame", {
        Name = "Log",
        Position = UDim2.new(0, 8, 0, 38),
        Size = UDim2.new(1, -16, 1, -46),
        BackgroundColor3 = Color3.fromRGB(10, 12, 20),
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Palette.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = card,
    })
    AddCorner(8, parent)
    actSet()
    New("UIListLayout", {
        Padding = UDim.new(0, 2),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = parent,
    })
    logLine("HISANNO Admin Abuse ready.", Color3.fromRGB(150, 180, 220))
end
local function autoLoadQueue(on)
    pcall(function()
        if typeof(queue_on_teleport) ~= "function" then
            return 
        end
        if on then
            local val = (Config.GithubRawBases[1] or "https://raw.githubusercontent.com/SterlingEngine/HISANNOXYZ/arena/d3cb358e-hisanno/HISANNO_UI.lua"):gsub("assets/$", "HISANNO_UI.lua")
            queue_on_teleport('loadstring(game:HttpGet("' .. val .. '"))()')
        else
            queue_on_teleport("")
        end
    end)
end
(function()
    local qB, visible = nil, nil
    local qB1Fill, qB1Knob, qB1ValLbl = nil, nil, nil
    local qBVis = {
        false,
        false,
        false,
    }
    local q1Pct, q1Val, q1Boost, q1OrigWS = 0.28, 64, false, nil
    local q1Fly, q1FlyConn = false, nil
    local function r10Char()
        local ch = LocalPlayer.Character
        if not ch then
            return nil, nil
        end
        return ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("HumanoidRootPart"), ch:FindFirstChildOfClass("Humanoid") or ch:FindFirstChildOfClass("Humanoid")
    end
    local function r10SetSpeed(pct)
        pct = math.clamp(pct, 0, 1)
        q1Pct = pct
        q1Val = math.floor((16 + pct * 184) / 4 + 0.5) * 4
        if q1Val < 16 then
            q1Val = 16
        end
        if qB1Fill then
            qB1Fill.Size = UDim2.fromScale(pct, 1)
        end
        if qB1Knob then
            qB1Knob.Position = UDim2.new(pct, 0, 0.5, 0)
        end
        if qB1ValLbl then
            qB1ValLbl.Text = tostring(q1Val)
        end
        if q1Boost then
            local hrp, hum = r10Char()
            if hum then
                hum.WalkSpeed = q1Val
            end
        end
    end
    local function r10Boost(on)
        q1Boost = on
        local hrp, hum = r10Char()
        if on then
            if hum then
                q1OrigWS = hum.WalkSpeed
                hum.WalkSpeed = q1Val
            end
            logLine("Speed BOOST: ON (" .. tostring(q1Val) .. ")", Color3.fromRGB(100, 255, 150))
        else
            if hum then
                hum.WalkSpeed = q1OrigWS or 16
            end
            q1OrigWS = nil
            logLine("Speed BOOST: OFF", Color3.fromRGB(255, 200, 100))
        end
    end
    local function r10Fly(on)
        q1Fly = on
        if on and not q1FlyConn then
            q1FlyConn = track(RunService.Heartbeat:Connect(function()
                if not q1Fly then
                    return 
                end
                local hrp, hum = r10Char()
                if not (hrp and hum) then
                    return 
                end
                local num, velY, velZ = 0, 0, 0
                local cam = workspace.CurrentCamera
                local cf = cam and cam.CFrame
                if cf then
                    local val, err = cf.LookVector, cf.RightVector
                    if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                        num, velY, velZ = num + val.X, velY + val.Y, velZ + val.Z
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                        num, velY, velZ = num - val.X, velY - val.Y, velZ - val.Z
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                        num, velY, velZ = num - err.X, velY - err.Y, velZ - err.Z
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                        num, velY, velZ = num + err.X, velY + err.Y, velZ + err.Z
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                        velY = velY + 1
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
                        velY = velY - 1
                    end
                end
                local speedScale = q1Val * 0.6
                pcall(function()
                    hrp.AssemblyLinearVelocity = Vector3.new(num * speedScale, velY * speedScale, velZ * speedScale)
                end)
            end))
        end
        if on then
            logLine("Fly: ON (WASD + camera, Space/Ctrl up-down)", Color3.fromRGB(100, 255, 150))
        else
            local hrp = r10Char()
            if hrp then
                pcall(function()
                    hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                end)
            end
            logLine("Fly: OFF", Color3.fromRGB(255, 200, 100))
        end
    end
    local function r10Find(pats)
        local ok, list = pcall(function()
            return Workspace:GetDescendants()
        end)
        if not ok or list == nil then
            return nil
        end
        for _, val in ipairs(pats) do
            for _, name in ipairs(list) do
                local nm = tostring(name.Name or ""):lower()
                if nm:find(val, 1, true) then
                    if name:IsA("BasePart") then
                        local pp = name.Position
                        return Vector3.new(pp.X, pp.Y, pp.Z)
                    end
                    local ok, pv = pcall(function()
                        return name:GetPivot()
                    end)
                    if ok and pv and pv.Position then
                        return pv.Position
                    end
                end
            end
        end
        return nil
    end
    local function r10TP(label, pats)
        local pos = r10Find(pats)
        local hrp = r10Char()
        if not hrp then
            logLine(label .. ": no character", Color3.fromRGB(255, 200, 100))
            return 
        end
        if not pos then
            logLine(label .. ": not found", Color3.fromRGB(255, 200, 100))
            return 
        end
        local ok = pcall(function()
            hrp.CFrame = CFrame.lookAt(Vector3.new(pos.X, pos.Y + 4, pos.Z), pos)
        end)
        if ok then
            logLine(label .. ": teleported", Color3.fromRGB(100, 255, 150))
        else
            logLine(label .. ": teleport failed", Color3.fromRGB(255, 80, 80))
        end
    end
    local r10CutConns = {
    }
    local function r10Safe(name)
        local obj = name
        while obj do
            local nm = tostring(obj.Name or ""):lower()
            if nm:find("hisanno", 1, true) then
                return true
            end
            obj = obj.Parent
        end
        return false
    end
    local r10CutPat = {
        "cutscene",
        "cinematic",
    }
    local function r10KillIn(root)
        if not root then
            return 
        end
        local all = {
        }
        local ok = pcall(function()
            all[#all + 1] = root
            for _, val in ipairs(root:GetDescendants()) do
                all[#all + 1] = val
            end
        end)
        if not ok then
            return 
        end
        local victims = {
        }
        for _, val in ipairs(all) do
            local nm = tostring(val.Name or ""):lower()
            local hit = false
            for _, val in ipairs(r10CutPat) do
                if nm:find(val, 1, true) then
                    hit = true
                    break
                end
            end
            if hit and not r10Safe(val) then
                victims[#victims + 1] = val
            end
        end
        for _, val in ipairs(victims) do
            pcall(function()
                val:Destroy()
            end)
        end
    end
    local function r10Watch(root)
        if not root then
            return 
        end
        pcall(function()
            r10CutConns[#r10CutConns + 1] = root.ChildAdded:Connect(function(val)
                r10KillIn(val)
            end)
            r10CutConns[#r10CutConns + 1] = root.DescendantAdded:Connect(function(val)
                r10KillIn(val)
            end)
        end)
    end
    local function r10AntiCut(on)
        if on then
            if #r10CutConns > 0 then
                return 
            end
            local pg = waitForChild()
            r10KillIn(pg)
            r10Watch(pg)
            pcall(function()
                r10KillIn(CoreGui)
                r10Watch(CoreGui)
            end)
            pcall(function()
                local rf = game:GetService("ReplicatedFirst")
                r10KillIn(rf)
                r10Watch(rf)
            end)
            logLine("Anti Cutscene: ON", Color3.fromRGB(100, 255, 150))
        else
            for _, val in ipairs(r10CutConns) do
                pcall(function()
                    val:Disconnect()
                end)
            end
            r10CutConns = {
            }
            logLine("Anti Cutscene: OFF", Color3.fromRGB(255, 200, 100))
        end
    end
    local function r10Cutscene()
        pcall(function()
            local pg = waitForChild()
            local old = pg:FindFirstChild("HISANNO_CutsceneGui")
            if old then
                old:Destroy()
            end
            local oldCutscene = absoluteSize:FindFirstChild("HISANNO_Cutscene")
            if oldCutscene then
                oldCutscene:Destroy()
            end
        end)
        local gui = New("ScreenGui", {
            Name = "HISANNO_CutsceneGui",
            ResetOnSpawn = false,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
            IgnoreGuiInset = true,
            DisplayOrder = 10000,
            Parent = waitForChild(),
        })
        local scr = New("Frame", {
            Name = "HISANNO_Cutscene",
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.fromRGB(6, 5, 12),
            BorderSizePixel = 0,
            ZIndex = 60,
            Parent = gui,
        })
        New("ImageLabel", {
            Name = "CutBg",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Image = tween("cutscene.png", nil) or "",
            ScaleType = Enum.ScaleType.Crop,
            ZIndex = 60,
            Parent = scr,
        })
        local row = New("Frame", {
            Name = "CutRow",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            ZIndex = 61,
            Parent = scr,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 4),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = row,
        })
        local labs = {
        }
        local letters = {
            "H",
            "I",
            "S",
            "A",
            "N",
            "N",
            "O",
        }
        for key, val in ipairs(letters) do
            local cutLabel = NewLabel(val, {
                Name = "Cut" .. val,
                Size = UDim2.new(1 / 7, -6, 0.26, 0),
                Font = Fonts.Black,
                TextScaled = true,
                TextColor3 = Color3.fromRGB(255, 255, 255),
                TextStrokeColor3 = Color3.fromRGB(8, 6, 14),
                TextStrokeTransparency = 0.35,
                TextTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Center,
                LayoutOrder = key,
                ZIndex = 62,
                Parent = row,
            })
            labs[#labs + 1] = cutLabel
        end
        task.spawn(function()
            for _, val in ipairs(labs) do
                for starIndex = 1, 5 do
                    val.TextTransparency = 1 - starIndex / 5
                    task.wait(0.05)
                end
                task.wait(0.14)
            end
            task.wait(0.85)
            for _ = 1, 10 do
                for _, val in ipairs(labs) do
                    val.TextTransparency = math.min(1, (val.TextTransparency or 0) + 0.1)
                end
                task.wait(0.06)
            end
            for _ = 1, 8 do
                pcall(function()
                    scr.BackgroundTransparency = math.min(1, (scr.BackgroundTransparency or 0) + 0.125)
                end)
                for _, val in ipairs(row:GetChildren()) do
                    if val:IsA("TextLabel") then
                        pcall(function()
                            val.TextTransparency = math.min(1, (val.TextTransparency or 0) + 0.14)
                        end)
                    end
                end
                task.wait(0.07)
            end
            pcall(function()
                gui:Destroy()
            end)
        end)
    end
    -- ===== QB1 widget: Speed BOOST slider + Fly =====
    local function r10BuildQB()
        local num = New("Frame", {
            Name = "QB1",
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -10, 0, 6),
            Size = UDim2.fromOffset(210, 114),
            BackgroundColor3 = Palette.Panel,
            BorderSizePixel = 0,
            ZIndex = 30,
            Visible = GetBool("quickbar1", false),
            Parent = absoluteSize,
        })
        AddCorner(12, num)
        AddStroke(Palette.Edge, 1, 0.6, num)
        local hdr = New("Frame", {
            Name = "Header",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 30),
            ZIndex = 31,
            Parent = num,
        })
        New("ImageLabel", {
            Name = "Logo",
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(9, 7),
            Size = UDim2.fromOffset(16, 16),
            Image = tween("h_mark.png", nil) or "",
            ZIndex = 32,
            Parent = hdr,
        })
        NewLabel("Quick Bar 1", {
            Position = UDim2.fromOffset(32, 0),
            Size = UDim2.new(1, -40, 0, 30),
            Font = Fonts.Bold,
            TextSize = FontSizes.Small,
            TextColor3 = Palette.Text,
            ZIndex = 32,
            Parent = hdr,
        })
        local body = New("Frame", {
            Name = "Body",
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 30),
            Size = UDim2.new(1, 0, 0, 84),
            ZIndex = 31,
            Parent = num,
        })
        local spdRow = New("Frame", {
            Name = "SpeedRow",
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(10, 2),
            Size = UDim2.new(1, -20, 0, 24),
            ZIndex = 32,
            Parent = body,
        })
        NewLabel("Speed BOOST", {
            Size = UDim2.new(0, 92, 1, 0),
            Font = Fonts.Medium,
            TextSize = FontSizes.Caption,
            TextColor3 = Palette.Muted,
            ZIndex = 33,
            Parent = spdRow,
        })
        qB1ValLbl = NewLabel(tostring(q1Val), {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 96, 0.5, 0),
            Size = UDim2.fromOffset(26, 16),
            Font = Fonts.Bold,
            TextSize = FontSizes.Caption,
            TextColor3 = Palette.Accent2,
            ZIndex = 33,
            Parent = spdRow,
        })
        NewToggle(spdRow, false, function(on)
            r10Boost(on)
        end, {
            ZIndex = 33,
        })
        local sl = New("TextButton", {
            Name = "SpeedSlider",
            Text = "",
            AutoButtonColor = false,
            BackgroundColor3 = Palette.Panel3,
            Position = UDim2.fromOffset(10, 32),
            Size = UDim2.new(1, -20, 0, 10),
            BorderSizePixel = 0,
            ZIndex = 32,
            Parent = body,
        })
        AddCorner(5, sl)
        qB1Fill = New("Frame", {
            Name = "Fill",
            BackgroundColor3 = Palette.Accent,
            Size = UDim2.fromScale(q1Pct, 1),
            BorderSizePixel = 0,
            ZIndex = 33,
            Parent = sl,
        })
        AddCorner(5, qB1Fill)
        qB1Knob = New("Frame", {
            Name = "Knob",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(q1Pct, 0, 0.5, 0),
            Size = UDim2.fromOffset(14, 14),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BorderSizePixel = 0,
            ZIndex = 34,
            Parent = sl,
        })
        AddCorner(99, qB1Knob)
        track(sl.MouseButton1Down:Connect(function()
            local function apply()
                local val = UserInputService:GetMouseLocation()
                local ax = sl.AbsolutePosition.X
                local aw = math.max(1, sl.AbsoluteSize.X)
                r10SetSpeed((val.X - ax) / aw)
            end
            apply()
            local result = track(UserInputService.InputChanged:Connect(function(key)
                if key.UserInputType == Enum.UserInputType.MouseMovement then
                    apply()
                end
            end))
            local val = nil
            val = track(UserInputService.InputEnded:Connect(function(key)
                if key.UserInputType == Enum.UserInputType.MouseButton1 then
                    pcall(function()
                        result:Disconnect()
                    end)
                    pcall(function()
                        val:Disconnect()
                    end)
                end
            end))
        end))
        local flyRow = New("Frame", {
            Name = "FlyRow",
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(10, 50),
            Size = UDim2.new(1, -20, 0, 28),
            ZIndex = 32,
            Parent = body,
        })
        NewLabel("Fly (WASD + camera)", {
            Size = UDim2.new(1, -64, 1, 0),
            Font = Fonts.Medium,
            TextSize = FontSizes.Caption,
            TextColor3 = Palette.Muted,
            ZIndex = 33,
            Parent = flyRow,
        })
        NewToggle(flyRow, false, function(on)
            r10Fly(on)
        end, {
            ZIndex = 33,
        })
        return num
    end
    -- ===== QB2 widget: Teleport buttons, collapsible =====
    local function connect()
        local num = New("Frame", {
            Name = "QB2",
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -228, 0, 6),
            Size = UDim2.fromOffset(210, 140),
            BackgroundColor3 = Palette.Panel,
            BorderSizePixel = 0,
            ZIndex = 30,
            Visible = GetBool("quickbar2", false),
            Parent = absoluteSize,
        })
        AddCorner(12, num)
        AddStroke(Palette.Edge, 1, 0.6, num)
        local hdr = New("Frame", {
            Name = "Header",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 30),
            ZIndex = 31,
            Parent = num,
        })
        New("ImageLabel", {
            Name = "Logo",
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(9, 7),
            Size = UDim2.fromOffset(16, 16),
            Image = tween("h_mark.png", nil) or "",
            ZIndex = 32,
            Parent = hdr,
        })
        NewLabel("Quick Bar 2", {
            Position = UDim2.fromOffset(32, 0),
            Size = UDim2.new(1, -70, 0, 30),
            Font = Fonts.Bold,
            TextSize = FontSizes.Small,
            TextColor3 = Palette.Text,
            ZIndex = 32,
            Parent = hdr,
        })
        local col = New("TextButton", {
            Name = "Collapse",
            Text = "\226\128\147",
            Font = Fonts.Bold,
            TextSize = FontSizes.H3,
            TextColor3 = Palette.Muted,
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -8, 0.5, 0),
            Size = UDim2.fromOffset(24, 24),
            ZIndex = 33,
            Parent = hdr,
        })
        local body = New("Frame", {
            Name = "Body",
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 30),
            Size = UDim2.new(1, 0, 0, 110),
            ZIndex = 31,
            Parent = num,
        })
        local defs = {
            {
                "Craft Machine",
                {
                    "craft",
                },
            },
            {
                "Taco Merchant",
                {
                    "taco shop",
                    "tacoshop",
                    "taco store",
                    "tacostore",
                    "taco stand",
                    "tacostand",
                    "shop",
                    "taco merchant",
                    "merchant",
                    "taco",
                },
            },
            {
                "Fuse Machine",
                {
                    "fuse",
                },
            },
        }
        for key, val in ipairs(defs) do
            local label, pats = val[1], val[2]
            local btn = New("TextButton", {
                Name = "TP_" .. label,
                Text = label,
                Font = Fonts.Bold,
                TextSize = FontSizes.Small,
                TextColor3 = Palette.Text,
                BackgroundColor3 = Palette.Panel2,
                BorderSizePixel = 0,
                AutoButtonColor = false,
                Position = UDim2.fromOffset(10, 6 + (key - 1) * 34),
                Size = UDim2.new(1, -20, 0, 30),
                ZIndex = 32,
                Parent = body,
            })
            AddCorner(8, btn)
            AddStroke(Palette.Edge, 1, 0.6, btn)
            track(btn.MouseButton1Click:Connect(function()
                r10TP(label, pats)
            end))
        end
        track(col.MouseButton1Click:Connect(function()
            body.Visible = not body.Visible
            col.Text = body.Visible and "\226\128\147" or "+"
        end))
        return num
    end
    qB = r10BuildQB()
    stage("build")
    local builtOk, builtResult = pcall(connect)
    if builtOk then
        visible = builtResult
        stage("built")
    else
        toast("OSIBKA UI: " .. tostring(builtResult))
    end
    stage("bars")
    r10SetSpeed(q1Pct)
    task.spawn(function()
        local csOk, csErr = pcall(r10Cutscene)
        if not csOk then
            print("CUTSCENE_ERR", tostring(csErr))
        end
    end)
    -- ===== Windows page (3 Quick Bar switches) =====
    pages["Windows"] = function(wp)
        local wroot = New("Frame", {
            Name = "WindowsRoot",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Parent = wp,
        })
        local wlist = New("ScrollingFrame", {
            Name = "List",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Palette.Accent,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Parent = wroot,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = wlist,
        })
        local result, w1h = addSection(wlist, "Quick Bar 1", "Speed BOOST and Fly", 1, 62)
        NewToggle(w1h, GetBool("quickbar1", false), function(on)
            SetBool("quickbar1", on)
            qBVis[1] = on
            if qB then
                qB.Visible = on
            end
        end)
        local rotated, w2h = addSection(wlist, "Quick Bar 2", "Fast Teleport to Craft Machine/Taco Merchant", 2, 62)
        NewToggle(w2h, GetBool("quickbar2", false), function(on)
            SetBool("quickbar2", on)
            qBVis[2] = on
            if visible then
                visible.Visible = on
            end
        end)
        local boostCard, w3h = addSection(wlist, "Quick Bar 3", "COMING SOON...", 3, 62)
        NewToggle(w3h, GetBool("quickbar3", false), function(on)
            SetBool("quickbar3", on)
            qBVis[3] = on
            logLine("Quick Bar 3: COMING SOON...", Color3.fromRGB(255, 200, 100))
        end)
    end
    pcall(function()
        if typeof(getgenv) == "function" then
            local val = getgenv()
            val.HISANNO_R10 = {
                setSpeed = function(val)
                    r10SetSpeed(val)
                end,
                boostOn = function()
                    return q1Boost
                end,
                flyOn = function()
                    return q1Fly
                end,
                find = r10Find,
                antiCutOn = function()
                    return #r10CutConns > 0
                end,
                cutNames = function()
                    local out = {
                    }
                    pcall(function()
                        for _, val in ipairs(waitForChild():GetDescendants()) do
                            local nm = tostring(val.Name or "")
                            if nm:sub(1, 3) == "Cut" and #nm == 4 then
                                out[#out + 1] = nm
                            end
                        end
                    end)
                    return out
                end,
            }
        end
    end)
    pages["r10_anti"] = r10AntiCut
end)()
;
(function()
    -- ===== r11 block: HISANNO AI companion (chat · summon · follow · talk) =====
    local tbl = {
        model = nil,
        hum = nil,
        root = nil,
        bubble = nil,
        bubbleLbl = nil,
        conns = {
        },
        history = {
        },
        busy = false,
        lastAsk = 0,
        follow = true,
        summoned = false,
        statusText = "В меню ♡",
        statusLbl = nil,
        log = nil,
        logN = 0,
        input = nil,
        look = "lunar",
        stuckTime = 0,
        lastPos = nil,
        lastTarget = nil,
        targetAt = 0,
        askToken = 0,
        lastErr = nil,
        prov = nil,
        url = nil,
        model = nil,
        key = nil,
        char = nil,
        cd = 45,
        pending = nil,
        provBtn = nil,
        provLbl = nil,
        genvKey = nil,
    }
    local r11Looks = {
        {
            key = "lunar",
            label = "Lunar",
            Shirt = 17295821072,
            Pants = 16735745422,
            Torso = 115745153758680,
            Head = 111199583201991,
            LeftArm = 86499716,
            RightArm = 86499698,
            Idle = 4708191566,
            Walk = 4708193840,
            Run = 4708192705,
            Jump = 4708188025,
            Fall = 4708186162,
            Skin = Color3.fromRGB(248, 248, 248),
            Body = {
                BodyTypeScale = 0.15,
                ProportionScale = 0.95,
                HeightScale = 1,
                WidthScale = 0.65,
                DepthScale = 0.8,
                HeadScale = 1,
            },
            Accessories = {
                {
                    AssetId = 76858784435024,
                    AccessoryType = Enum.AccessoryType.Hat,
                    IsLayered = false,
                },
                {
                    AssetId = 90832607641454,
                    AccessoryType = Enum.AccessoryType.Face,
                    IsLayered = false,
                },
                {
                    AssetId = 94829143783707,
                    AccessoryType = Enum.AccessoryType.Face,
                    IsLayered = false,
                },
                {
                    AssetId = 18310540072,
                    AccessoryType = Enum.AccessoryType.Hair,
                    IsLayered = false,
                },
                {
                    AssetId = 17568565132,
                    AccessoryType = Enum.AccessoryType.Hair,
                    IsLayered = false,
                },
                {
                    AssetId = 108831746763739,
                    AccessoryType = Enum.AccessoryType.DressSkirt,
                    IsLayered = true,
                    Order = 6,
                    Puffiness = 0.5,
                },
            },
        },
        {
            key = "noir",
            label = "Noir",
            Shirt = 17295821072,
            Pants = 16735745422,
            Torso = 115745153758680,
            Head = 111199583201991,
            LeftArm = 86499716,
            RightArm = 86499698,
            Idle = 4708191566,
            Walk = 4708193840,
            Run = 4708192705,
            Jump = 4708188025,
            Fall = 4708186162,
            Skin = Color3.fromRGB(236, 236, 240),
            Body = {
                BodyTypeScale = 0.3,
                ProportionScale = 1,
                HeightScale = 1.02,
                WidthScale = 0.8,
                DepthScale = 0.9,
                HeadScale = 1,
            },
            Accessories = {
                {
                    AssetId = 18310540072,
                    AccessoryType = Enum.AccessoryType.Hair,
                    IsLayered = false,
                },
                {
                    AssetId = 90832607641454,
                    AccessoryType = Enum.AccessoryType.Face,
                    IsLayered = false,
                },
            },
        },
        {
            key = "spirit",
            label = "Spirit",
            Shirt = 17295821072,
            Pants = 16735745422,
            Torso = 115745153758680,
            Head = 111199583201991,
            LeftArm = 86499716,
            RightArm = 86499698,
            Idle = 4708191566,
            Walk = 4708193840,
            Run = 4708192705,
            Jump = 4708188025,
            Fall = 4708186162,
            Skin = Color3.fromRGB(255, 255, 255),
            Body = {
                BodyTypeScale = 0.05,
                ProportionScale = 0.9,
                HeightScale = 0.96,
                WidthScale = 0.55,
                DepthScale = 0.7,
                HeadScale = 1.06,
            },
            Accessories = {
                {
                    AssetId = 17568565132,
                    AccessoryType = Enum.AccessoryType.Hair,
                    IsLayered = false,
                },
                {
                    AssetId = 94829143783707,
                    AccessoryType = Enum.AccessoryType.Face,
                    IsLayered = false,
                },
                {
                    AssetId = 108831746763739,
                    AccessoryType = Enum.AccessoryType.DressSkirt,
                    IsLayered = true,
                    Order = 6,
                    Puffiness = 0.5,
                },
            },
        },
    }
    local r11LookBy = {
    }
    for _, val in ipairs(r11Looks) do
        r11LookBy[val.key] = val
    end
    tbl.look = (SettingsStore["ai_look"] and r11LookBy[SettingsStore["ai_look"]] and SettingsStore["ai_look"]) or "lunar"
    -- Провайдеры: первый — полностью бесплатный без ключа (pollinations, анонимный
    -- лимит ~1 ответ / 45 c). Остальные — официальные бесплатные ключи провайдеров.
    local r11Prov = {
        {
            id = "free",
            label = "Бесплатно (без ключа)",
            url = "https://text.pollinations.ai/openai/chat/completions",
            model = "gpt-oss-20b",
            cd = 45,
        },
        {
            id = "gemini",
            label = "Google Gemini (free)",
            url = "https://generativelanguage.googleapis.com/v1beta/openai/chat/completions",
            model = "gemini-2.0-flash",
            cd = 10,
        },
        {
            id = "groq",
            label = "Groq (free)",
            url = "https://api.groq.com/openai/v1/chat/completions",
            model = "openai/gpt-oss-20b",
            cd = 8,
        },
        {
            id = "router",
            label = "OpenRouter (free)",
            url = "https://openrouter.ai/api/v1/chat/completions",
            model = "openrouter/free",
            cd = 15,
        },
    }
    local function r11Mag(arg)
        local ok, val = pcall(function()
            return arg.Magnitude
        end)
        if ok and type(val) == "number" then
            return val
        end
        ok, val = pcall(function()
            return arg:Magnitude()
        end)
        if ok and type(val) == "number" then
            return val
        end
        return 0
    end
    local function r11Status(txt)
        tbl.statusText = tostring(txt or "")
        if tbl.statusLbl then
            pcall(function()
                tbl.statusLbl.Text = tbl.statusText
            end)
        end
    end
    local function r11ApplyProv()
        local id = SettingsStore["ai_provider"] or "free"
        local pv
        for _, val in ipairs(r11Prov) do
            if val.id == id then
                pv = val
            end
        end
        pv = pv or r11Prov[1]
        tbl.prov = pv
        tbl.url = pv.url
        tbl.model = SettingsStore["ai_model_" .. pv.id] or pv.model
        tbl.key = SettingsStore["ai_key_" .. pv.id] or tbl.genvKey
        tbl.cd = pv.cd or 45
        return pv
    end
    -- genv-оверрайды: HISANNO_AI_URL / HISANNO_AI_MODEL / HISANNO_AI_KEY
    if typeof(getgenv) == "function" then
        local okG, val = pcall(getgenv)
        if okG and val then
            if typeof(val.HISANNO_AI_URL) == "string" and val.HISANNO_AI_URL ~= "" then
                tbl.url = val.HISANNO_AI_URL
            end
            if typeof(val.HISANNO_AI_MODEL) == "string" and val.HISANNO_AI_MODEL ~= "" then
                tbl.model = val.HISANNO_AI_MODEL
            end
            if typeof(val.HISANNO_AI_KEY) == "string" and val.HISANNO_AI_KEY ~= "" then
                tbl.genvKey = val.HISANNO_AI_KEY
            end
        end
    end
    local r11GenvUrl, r11GenvModel = tbl.url, tbl.model
    r11ApplyProv()
    if r11GenvUrl then
        tbl.url = r11GenvUrl
    end
    if r11GenvModel then
        tbl.model = r11GenvModel
    end
    local function r11LooksLikeHtml(txt)
        local arg = tostring(txt or ""):gsub("^%s+", ""):sub(1, 200):lower()
        if arg:sub(1, 1) == "<" then
            return true
        end
        for _, val in ipairs({
            "<!doctype",
            "<html",
            "<head",
            "<body",
            "<div",
            "<p>",
            "<script",
            "<title",
            "cloudflare",
            "bad gateway",
            "error 5",
            "service unavailable",
            "not found",
        }) do
            if arg:find(val, 1, true) then
                return true
            end
        end
        return false
    end
    local function r11Http(opts)
        local fn = request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
        if fn then
            local res, done = nil, false
            task.spawn(function()
                local ok, err = pcall(fn, opts)
                done = true
                if ok then
                    res = err
                end
            end)
            local num = 0
            while not done and num < 12 do
                task.wait(0.1)
                num = num + 0.1
            end
            if not done then
                tbl.lastErr = "таймаут запроса"
                return nil
            end
            if type(res) == "table" then
                res.StatusCode = tonumber(res.StatusCode or res.status_code or res.Status) or 0
                res.Body = res.Body or res.body or ""
                return res
            end
        end
        local ok, err = pcall(function()
            return game:GetService("HttpService"):RequestAsync(opts)
        end)
        if ok and type(err) == "table" then
            return err
        end
        tbl.lastErr = "нет HTTP-клиента"
        return nil
    end
    local function r11Enc(val)
        return tostring(val):gsub("[^%w%-%._~]", function(val)
            return string.format("%%%02X", val:byte())
        end)
    end
    local function r11Get(base)
        local sys = "Ты — HISANNO Ai, дружелюбная компаньонка игрока. Отвечай по-русски, коротко."
        local queryString = table.concat({
            "model=" .. tostring(tbl.model or "openai"),
            "json=1",
            "system=" .. r11Enc(sys),
            "prompt=" .. r11Enc(tbl.pending or "Привет"),
            "seed=" .. tostring(math.floor(os.clock() * 1000) % 100000),
        }, "&")
        local val = base .. (base:find("?", 1, true) and "&" or "?") .. queryString
        local res = r11Http({
            Url = val,
            Method = "GET",
        })
        if type(res) ~= "table" or type(res.Body) ~= "string" or #res.Body < 2 then
            return nil
        end
        local body = res.Body
        local okJ, data = pcall(function()
            return game:GetService("HttpService"):JSONDecode(body)
        end)
        if okJ and type(data) == "table" and type(data.choices) == "table" then
            local txt = data.choices[1] and data.choices[1].message and data.choices[1].message.content
            if type(txt) == "string" and not r11LooksLikeHtml(txt) then
                return data
            end
            return nil
        end
        if not r11LooksLikeHtml(body) and #body > 1 then
            return {
                choices = {
                    {
                        message = {
                            role = "assistant",
                            content = body,
                        },
                    },
                },
            }
        end
        return nil
    end
    local function r11Request(payload)
        pcall(function()
            payload.seed = (payload.seed or 0) + math.floor(os.clock() * 1000) % 100000
            payload.cache = false
        end)
        local body = game:GetService("HttpService"):JSONEncode(payload)
        local list = {
            tbl.url,
            "https://text.pollinations.ai/openai/chat/completions",
        }
        local seen, last = {
        }, "нет ответа"
        for _, val in ipairs(list) do
            if type(val) == "string" and val ~= "" and not seen[val] then
                seen[val] = true
                local num = {
                    ["Content-Type"] = "application/json",
                }
                if tbl.key and tbl.key ~= "" then
                    num["Authorization"] = "Bearer " .. tbl.key
                end
                local ok, res = pcall(r11Http, {
                    Url = val,
                    Method = "POST",
                    Headers = num,
                    Body = body,
                })
                if ok and type(res) == "table" then
                    local code = tonumber(res.StatusCode) or 0
                    if type(res.Body) == "string" and #res.Body > 2 and code >= 200 and code < 300 and not r11LooksLikeHtml(res.Body) then
                        local okJ, data = pcall(function()
                            return game:GetService("HttpService"):JSONDecode(res.Body)
                        end)
                        if okJ and type(data) == "table" and type(data.choices) == "table" and data.choices[1] and type(data.choices[1].message) == "table" then
                            local msg = data.choices[1].message.content
                            if type(msg) == "string" and not r11LooksLikeHtml(msg) then
                                tbl.lastErr = nil
                                return data
                            end
                            last = "в ответе пришла HTML-страница"
                        else
                            last = "битый JSON"
                        end
                    elseif code == 402 then
                        last = "лимит бесплатного шлюза (подожди ~45 сек)"
                    else
                        last = "HTTP " .. tostring(code)
                    end
                else
                    last = tbl.lastErr or "нет HTTP-клиента"
                end
            end
        end
        local got = r11Get("https://text.pollinations.ai/")
        if type(got) == "table" then
            tbl.lastErr = nil
            return got
        end
        tbl.lastErr = last
        return nil
    end
    local function r11LocalReply(text)
        local arg = tostring(text or ""):lower()
        local function pick(list)
            return list[math.random(1, #list)]
        end
        local hello = {
            "Привет ♡ Я тут, рядом.",
            "О, ты вернулся! Я скучала ✧",
            "Привет-привет. Как прошёл день?",
        }
        local bye = {
            "Пока… я буду ждать тебя здесь ♡",
            "Уходишь? Я погуляю пока по плейсу.",
            "До встречи. Не забудь про луну ✧",
        }
        local thanks = {
            "Всегда пожалуйста ♡",
            "Рада помочь, правда.",
            "Это тебе спасибо, что не забываешь меня ✧",
        }
        local who = {
            "Я HISANNO Ai, твой личный компаньон из хаба HISANNO ♡",
        }
        local sad = {
            "Эй… я рядом. Хочешь, просто постоим вместе?",
            "Обниму, если бы могла. Ты справишься ♡",
            "Бывают такие дни. Я никуда не уйду.",
        }
        local love = {
            "Я тоже к тебе тепло отношусь ♡",
            "Ты самый любимый мой игрок, честно ✧",
        }
        local topics = {
            {
                "лун",
                {
                    "Луна сегодня особенно тонкая, как улыбка ✧",
                    "Я всегда смотрю на луну — это мой дом ♡",
                },
            },
            {
                "звезд",
                {
                    "Звёзды на самом деле не мигают — это воздух играет. Красиво, да?",
                    "Если увидишь падающую звезду — загадай меня ♡",
                },
            },
            {
                "робло",
                {
                    "Ты сегодня долго строишь? Я люблю гулять по чужим плейсам.",
                    "В Roblox главное — не донат, а компания. У тебя есть я ✧",
                },
            },
            {
                "музык",
                {
                    "Поставь что-нибудь тихое — и я потанцую рядом ♡",
                    "Я бы выбрала piano и дождь за окном.",
                },
            },
            {
                "аниме",
                {
                    "Аниме — это про боль и луну, я знаю толк ✧",
                    "Мой любимый жанр — махо-сёдзё, конечно.",
                },
            },
            {
                "сон",
                {
                    "Тогда я тоже зеваю… давай договоримся сны вместе?",
                    "Спи. Я посторожу твой плейс.",
                },
            },
            {
                "игр",
                {
                    "Игры — это маленькие миры. В каком ты сейчас живёшь?",
                    "Я люблю игры, где можно гулять и смотреть на небо.",
                },
            },
            {
                "друг",
                {
                    "Друзья — это те, кто остаётся, когда скучно. Я остаюсь ♡",
                    "У тебя есть я, а это уже неплохо.",
                },
            },
            {
                "котик",
                {
                    "Котики — это маленькие луны с ушами ♡",
                    "Я бы завела чёрного кота и назвала его Ночь.",
                },
            },
        }
        if arg:find("привет") or arg:find("хай") or arg:find("ку ") or arg:find("здравств") or arg:find("hello") then
            return pick(hello)
        end
        if arg:find("пока") or arg:find("бай") or arg:find("ухожу") or arg:find("спать") then
            return pick(bye)
        end
        if arg:find("спасибо") or arg:find("благодар") then
            return pick(thanks)
        end
        if arg:find("кто ты") or arg:find("как тебя") or arg:find("твоё имя") or arg:find("твое имя") then
            return pick(who)
        end
        if arg:find("груст") or arg:find("плохо") or arg:find("устал") or arg:find("одинок") then
            return pick(sad)
        end
        if arg:find("любл") or arg:find("нрав") then
            return pick(love)
        end
        for _, val in ipairs(topics) do
            if arg:find(val[1]) then
                return pick(val[2])
            end
        end
        return pick({
            "Я рядом и слушаю ♡",
            "Расскажи ещё, мне интересно ✧",
            "Хм, а расскажи подробнее?",
            "Я тут, продолжай ♡",
        })
    end
    local function r11Add(who, text)
        if not tbl.log then
            return 
        end
        tbl.logN = tbl.logN + 1
        local prefix, col
        if who == "you" then
            prefix, col = "Ты", Color3.fromRGB(190, 190, 205)
        elseif who == "ai" then
            prefix, col = "HISANNO Ai", Palette.Text
        else
            prefix, col = "·", Palette.Dim
        end
        local plain = (who == "sys") and tostring(text) or (prefix .. ": " .. tostring(text))
        local lines = math.max(1, math.ceil(#plain / 54))
        local num = math.max(16, lines * 16)
        local val = NewLabel(plain, {
            LayoutOrder = tbl.logN,
            Size = UDim2.new(1, -6, 0, num),
            TextSize = FontSizes.Body,
            TextColor3 = col,
            TextWrapped = true,
            TextTruncate = Enum.TextTruncate.None,
            TextYAlignment = Enum.TextYAlignment.Top,
            Parent = tbl.log,
        })
        pcall(function()
            local flag = tbl.log.AbsoluteContentSize and tbl.log.AbsoluteContentSize.Y or 0
            tbl.log.CanvasSize = UDim2.new(0, 0, 0, (flag or 0) + 12)
        end)
        if tbl.logN > 60 then
            for _, val in ipairs(tbl.log:GetChildren()) do
                if val:IsA("TextLabel") and (val.LayoutOrder or 0) <= tbl.logN - 60 then
                    pcall(function()
                        val:Destroy()
                    end)
                end
            end
        end
    end
    local function r11Say(text, dur)
        if not tbl.bubble or not tbl.bubble.Parent then
            return 
        end
        tbl.bubbleToken = (tbl.bubbleToken or 0) + 1
        local tok = tbl.bubbleToken
        pcall(function()
            tbl.bubbleLbl.Text = tostring(text)
        end)
        pcall(function()
            tbl.bubble.Enabled = true
        end)
        task.delay(dur or 6, function()
            if tbl.bubbleToken == tok and tbl.bubble and tbl.bubble.Parent then
                pcall(function()
                    tbl.bubble.Enabled = false
                end)
            end
        end)
    end
    local function r11Desc(withAcc)
        local val = Instance.new("HumanoidDescription")
        local head = r11LookBy[tbl.look] or r11Looks[1]
        val.Head = head.Head
        val.Torso = head.Torso
        val.LeftArm = head.LeftArm
        val.RightArm = head.RightArm
        val.LeftLeg = 0
        val.RightLeg = 0
        val.Shirt = head.Shirt
        val.Pants = head.Pants
        val.GraphicTShirt = 0
        val.Face = 0
        val.HeadColor = head.Skin
        val.TorsoColor = head.Skin
        val.LeftArmColor = head.Skin
        val.RightArmColor = head.Skin
        val.LeftLegColor = head.Skin
        val.RightLegColor = head.Skin
        for key, prop in pairs(head.Body or {
        }) do
            pcall(function()
                val[key] = prop
            end)
        end
        val.IdleAnimation = 0
        val.WalkAnimation = 0
        val.RunAnimation = 0
        val.JumpAnimation = 0
        val.FallAnimation = 0
        val.ClimbAnimation = 0
        val.SwimAnimation = 0
        if withAcc then
            pcall(function()
                val:SetAccessories(head.Accessories or {
                }, true)
            end)
        end
        return val
    end
    local r11SkinParts = {
        Head = true,
        UpperTorso = true,
        LowerTorso = true,
        Torso = true,
        LeftUpperArm = true,
        LeftLowerArm = true,
        LeftHand = true,
        RightUpperArm = true,
        RightLowerArm = true,
        RightHand = true,
        LeftUpperLeg = true,
        LeftLowerLeg = true,
        LeftFoot = true,
        RightUpperLeg = true,
        RightLowerLeg = true,
        RightFoot = true,
        ["Left Arm"] = true,
        ["Right Arm"] = true,
        ["Left Leg"] = true,
        ["Right Leg"] = true,
    }
    local function r11Paint(model)
        local val = r11LookBy[tbl.look] or r11Looks[1]
        for _, name in ipairs(model:GetDescendants()) do
            if name:IsA("BasePart") and r11SkinParts[name.Name] then
                pcall(function()
                    name.Color = val.Skin
                end)
            end
        end
        pcall(function()
            local bc = model:FindFirstChildOfClass("BodyColors")
            if not bc then
                bc = Instance.new("BodyColors")
                local hum = model:FindFirstChildOfClass("Humanoid")
                bc.Parent = hum or model
            end
            bc.HeadColor3, bc.TorsoColor3 = val.Skin, val.Skin
            bc.LeftArmColor3, bc.RightArmColor3 = val.Skin, val.Skin
            bc.LeftLegColor3, bc.RightLegColor3 = val.Skin, val.Skin
        end)
    end
    local function r11Dress(model)
        local val = r11LookBy[tbl.look] or r11Looks[1]
        local torso = model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso") or model:FindFirstChild("LowerTorso")
        if not torso then
            return 
        end
        for _, val in ipairs(torso:GetChildren()) do
            if val:IsA("Shirt") or val:IsA("Pants") or val:IsA("ShirtGraphic") then
                pcall(function()
                    val:Destroy()
                end)
            end
        end
        pcall(function()
            local sk = Instance.new("Shirt")
            sk.ShirtTemplate = "rbxassetid://" .. tostring(val.Shirt)
            sk.Parent = torso
        end)
        pcall(function()
            local pn = Instance.new("Pants")
            pn.PantsTemplate = "rbxassetid://" .. tostring(val.Pants)
            pn.Parent = torso
        end)
    end
    local function r11Make()
        local ok, val = pcall(function()
            return Players:CreateHumanoidModelFromDescription(r11Desc(true), Enum.HumanoidRigType.R15)
        end)
        if ok and val then
            return val
        end
        ok, val = pcall(function()
            return Players:CreateHumanoidModelFromDescription(r11Desc(false), Enum.HumanoidRigType.R15)
        end)
        if ok and val then
            return val
        end
        ok, val = pcall(function()
            return Players:CreateHumanoidModelFromUserId(LocalPlayer.UserId)
        end)
        if ok and val then
            return val
        end
        return nil
    end
    local function r11Destroy()
        for _, val in ipairs(tbl.conns) do
            pcall(function()
                val:Disconnect()
            end)
        end
        tbl.conns = {
        }
        if tbl.char then
            pcall(function()
                tbl.char:Destroy()
            end)
        end
        tbl.char, tbl.hum, tbl.root, tbl.bubble, tbl.bubbleLbl = nil, nil, nil, nil, nil
        tbl.lastPos, tbl.stuckTime, tbl.lastTarget = nil, 0, nil
        if typeof(getgenv) == "function" then
            pcall(function()
                local val = getgenv()
                if val then
                    val.HISANNO_AI_MODEL = nil
                end
            end)
        end
    end
    local function r11Spawn()
        r11Destroy()
        r11Status("Призываю…")
        task.spawn(function()
            local model = r11Make()
            if not model then
                r11Status("Ошибка призыва")
                logLine("Не удалось создать HISANNO Ai", Color3.fromRGB(255, 80, 80))
                return 
            end
            if not tbl.summoned then
                pcall(function()
                    model:Destroy()
                end)
                return 
            end
            model.Name = "HISANNO Ai"
            local hum = model:FindFirstChildOfClass("Humanoid")
            local root = model:FindFirstChild("HumanoidRootPart")
            local head = model:FindFirstChild("Head")
            if not hum or not root then
                pcall(function()
                    model:Destroy()
                end)
                r11Status("Ошибка модели")
                return 
            end
            local an = model:FindFirstChild("Animate")
            if an then
                pcall(function()
                    an.Disabled = true
                end)
            end
            pcall(function()
                hum.DisplayName = "HISANNO Ai"
                hum.NameDisplayDistance = 0
                hum.HealthDisplayDistance = 0
                hum.BreakJointsOnDeath = false
                hum.RequiresNeck = false
                hum.WalkSpeed = 14
                hum.JumpPower = 50
                hum.JumpHeight = 7
                hum.AutoRotate = true
                hum.HipHeight = math.max(hum.HipHeight or 0, 2)
                hum.MaxHealth = 100
                hum.Health = 100
            end)
            pcall(function()
                r11Paint(model)
            end)
            pcall(function()
                r11Dress(model)
            end)
            for _, val in ipairs(model:GetDescendants()) do
                if val:IsA("BasePart") then
                    pcall(function()
                        val.CanQuery = false
                        val.CanTouch = false
                        val.Massless = false
                    end)
                end
            end
            pcall(function()
                root.Anchored = false
            end)
            -- ник-тег над головой
            local okT, tag = pcall(function()
                local arg = New("BillboardGui", {
                    Name = "HisannoTag",
                    Size = UDim2.fromOffset(132, 22),
                    StudsOffset = Vector3.new(0, 2.05, 0),
                    MaxDistance = 26,
                    AlwaysOnTop = false,
                    Adornee = head or root,
                    Parent = head or root,
                })
                local tf = New("Frame", {
                    Size = UDim2.fromScale(1, 1),
                    BackgroundColor3 = Color3.fromRGB(12, 12, 16),
                    BackgroundTransparency = 0.3,
                    BorderSizePixel = 0,
                    Parent = arg,
                })
                AddCorner(8, tf)
                AddStroke(Color3.fromRGB(255, 255, 255), 1, 0.45, tf)
                NewLabel("HISANNO Ai", {
                    Position = UDim2.fromOffset(0, 0),
                    Size = UDim2.fromScale(1, 1),
                    Font = Fonts.Bold,
                    TextSize = FontSizes.Caption,
                    TextColor3 = Color3.fromRGB(232, 232, 240),
                    TextXAlignment = Enum.TextXAlignment.Center,
                    Parent = tf,
                })
                return arg
            end)
            pcall(function()
                local val = New("BillboardGui", {
                    Name = "HisannoBubble",
                    Size = UDim2.fromOffset(230, 66),
                    StudsOffset = Vector3.new(0, 3.6, 0),
                    MaxDistance = 70,
                    Enabled = false,
                    Adornee = head or root,
                    Parent = head or root,
                })
                local bf = New("Frame", {
                    Size = UDim2.fromScale(1, 1),
                    BackgroundColor3 = Color3.fromRGB(16, 16, 21),
                    BackgroundTransparency = 0.08,
                    BorderSizePixel = 0,
                    Parent = val,
                })
                AddCorner(10, bf)
                AddStroke(Color3.fromRGB(255, 255, 255), 1.1, 0.3, bf)
                tbl.bubbleLbl = NewLabel("", {
                    Position = UDim2.fromOffset(8, 6),
                    Size = UDim2.new(1, -16, 1, -12),
                    Font = Fonts.Medium,
                    TextSize = FontSizes.Body,
                    TextColor3 = Palette.Text,
                    TextWrapped = true,
                    TextTruncate = Enum.TextTruncate.None,
                    TextYAlignment = Enum.TextYAlignment.Top,
                    Parent = bf,
                })
                tbl.bubble = val
            end)
            pcall(function()
                local anim = hum:FindFirstChildOfClass("Animator")
                if not anim then
                    anim = Instance.new("Animator")
                    anim.Parent = hum
                end
                local val = r11LookBy[tbl.look] or r11Looks[1]
                local function load(id, loop, prio)
                    local okA, trk = pcall(function()
                        local animation = Instance.new("Animation")
                        animation.AnimationId = "rbxassetid://" .. tostring(id)
                        animation.Name = "HISANNO_AI_" .. tostring(id)
                        local arg = anim:LoadAnimation(animation)
                        arg.Looped = loop
                        arg.Priority = prio
                        return arg
                    end)
                    if okA then
                        return trk
                    end
                    return nil
                end
                local trk = load(val.Idle, true, Enum.AnimationPriority.Idle)
                if trk then
                    pcall(function()
                        trk:Play(0.2, 1, 1)
                    end)
                end
                tbl.walkTrk = load(val.Walk, true, Enum.AnimationPriority.Movement)
            end)
            model.Parent = Workspace
            pcall(function()
                local val = LocalPlayer.Character
                local hrp = val and val:FindFirstChild("HumanoidRootPart")
                local pos
                if hrp then
                    pos = (hrp.CFrame * CFrame.new(3, 0, 4)).Position
                else
                    pos = Vector3.new(0, 5, 0)
                end
                pcall(function()
                    local rp = RaycastParams.new()
                    rp.FilterDescendantsInstances = {
                        model,
                        val,
                    }
                    rp.FilterType = Enum.RaycastFilterType.Exclude
                    local hit = Workspace:Raycast(pos + Vector3.new(0, 12, 0), Vector3.new(0, -60, 0), rp)
                    if hit then
                        pos = hit.Position + Vector3.new(0, 3, 0)
                    end
                end)
                model:PivotTo(CFrame.new(pos))
            end)
            tbl.char, tbl.hum, tbl.root = model, hum, root
            if typeof(getgenv) == "function" then
                pcall(function()
                    local val = getgenv()
                    if val then
                        val.HISANNO_AI_MODEL = model
                    end
                end)
            end
            r11Status("Рядом с тобой ♡")
            logLine("HISANNO Ai призвана ♡", Color3.fromRGB(200, 220, 255))
            r11Add("ai", "Привет! Я HISANNO Ai, рядом с тобой ♡")
            r11Say("Привет! ♡", 6)
            pcall(function()
                local conn = hum.Died:Connect(function()
                    if tbl.summoned and tbl.char == model then
                        task.delay(2, function()
                            if tbl.summoned then
                                r11Spawn()
                            end
                        end)
                    end
                end)
                table.insert(tbl.conns, conn)
                if track then
                    track(conn)
                end
            end)
            task.spawn(function()
                while tbl.summoned and tbl.char == model and model.Parent do
                    task.wait(0.35)
                    pcall(function()
                        local ch = LocalPlayer.Character
                        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
                        if not hrp then
                            return 
                        end
                        local dist = r11Mag(root.Position - hrp.Position)
                        if tbl.follow then
                            if dist > 90 then
                                local val = (hrp.CFrame * CFrame.new(3, 0, 4)).Position
                                model:PivotTo(CFrame.new(val))
                                tbl.stuckTime = 0
                            elseif dist > 7 then
                                if not tbl.lastTarget or (os.clock() - (tbl.targetAt or 0)) > 1.2 or r11Mag(tbl.lastTarget - hrp.Position) > 10 then
                                    tbl.lastTarget = (hrp.CFrame * CFrame.new(2.5, 0, 3.5)).Position
                                    tbl.targetAt = os.clock()
                                end
                                hum:MoveTo(tbl.lastTarget)
                                if tbl.lastPos and r11Mag(root.Position - tbl.lastPos) < 0.4 then
                                    tbl.stuckTime = tbl.stuckTime + 0.35
                                    if tbl.stuckTime > 1.2 then
                                        pcall(function()
                                            hum.Jump = true
                                        end)
                                    end
                                    if tbl.stuckTime > 5 then
                                        local position = (hrp.CFrame * CFrame.new(3, 0, 4)).Position
                                        model:PivotTo(CFrame.new(position))
                                        tbl.stuckTime = 0
                                    end
                                else
                                    tbl.stuckTime = 0
                                end
                                tbl.lastPos = root.Position
                            else
                                tbl.stuckTime = 0
                            end
                        end
                    end)
                end
            end)
        end)
    end
    local function r11SetSummon(on)
        tbl.summoned = on
        if on then
            r11Spawn()
        else
            r11Destroy()
            r11Status("Не призвана")
            logLine("HISANNO Ai убрана", Color3.fromRGB(200, 220, 255))
        end
    end
    local function r11Messages(text)
        local sys = "Ты — HISANNO Ai, дружелюбная компаньонка игрока из хаба HISANNO. Отвечай по-русски, коротко (1-3 предложения), тепло и с характером. Игрока зовут " .. tostring(LocalPlayer and LocalPlayer.Name or "игрок") .. "."
        local out = {
            {
                role = "system",
                content = sys,
            },
        }
        for _, val in ipairs(tbl.history) do
            out[#out + 1] = val
        end
        return out
    end
    local function r11Finalize(ans, offline)
        tbl.busy = false
        r11Status(offline and "Без сети: отвечаю сама" or "Онлайн ♡")
        table.insert(tbl.history, {
            role = "assistant",
            content = tostring(ans),
        })
        while #tbl.history > 8 do
            table.remove(tbl.history, 1)
        end
        r11Add("ai", tostring(ans))
        r11Say(tostring(ans):sub(1, 120), math.min(12, math.max(5, 4 + #tostring(ans) * 0.04)))
        r11Status(tbl.summoned and "Рядом с тобой ♡" or "В меню ♡")
        if offline then
            r11Add("sys", "· сеть недоступна (" .. tostring(tbl.lastErr or "нет ответа API") .. "): это заготовка, не ответ ИИ.")
            r11Add("sys", "· свой шлюз: getgenv().HISANNO_AI_URL = \"адрес\" и перезапусти.")
        end
    end
    local function r11Ask(text)
        text = tostring(text or ""):sub(1, 400)
        if text == "" then
            return 
        end
        if tbl.busy then
            logLine("HISANNO Ai ещё думает…", Color3.fromRGB(255, 200, 100))
            return 
        end
        local now = os.clock()
        local cd = tbl.cd or 45
        if tbl.lastAsk > 0 and now - tbl.lastAsk < cd then
            logLine("Подожди " .. math.ceil(cd - (now - tbl.lastAsk)) .. " сек ♡", Color3.fromRGB(255, 200, 100))
            return 
        end
        tbl.lastAsk = now
        tbl.busy = true
        if tbl.input then
            tbl.input.Text = ""
        end
        r11Add("you", text)
        r11Say("…", 60)
        r11Status("Думает…")
        tbl.askToken = (tbl.askToken or 0) + 1
        local tok = tbl.askToken
        task.delay(35, function()
            if tbl.askToken == tok and tbl.busy then
                tbl.busy = false
                r11Add("sys", "· сервер ИИ не ответил за 35 с (" .. tostring(tbl.lastErr or "нет ответа") .. "). Спроси ещё раз.")
                r11Status("Без сети: отвечаю сама")
            end
        end)
        tbl.pending = text
        task.spawn(function()
            local ok, err = pcall(function()
                table.insert(tbl.history, {
                    role = "user",
                    content = text,
                })
                while #tbl.history > 8 do
                    table.remove(tbl.history, 1)
                end
                local data = r11Request({
                    model = tbl.model,
                    messages = r11Messages(text),
                    max_tokens = 260,
                })
                local ans
                if data and type(data.choices) == "table" and data.choices[1] and type(data.choices[1].message) == "table" then
                    ans = data.choices[1].message.content
                end
                local offline = false
                if type(ans) ~= "string" or ans == "" or r11LooksLikeHtml(ans) then
                    ans = r11LocalReply(text)
                    offline = true
                    tbl.lastErr = tbl.lastErr or "нет ответа API"
                end
                r11Finalize(ans, offline)
            end)
            if not ok then
                tbl.busy = false
                r11Add("sys", "· сбой помощницы: " .. tostring(err):sub(1, 140))
                r11Finalize("Я рядом, но ответ не дошёл ♡ Попробуй ещё раз.", true)
            end
        end)
    end
    -- ================= страница «Hisanno AI» =================
    pages["Hisanno AI"] = function(pg)
        local list = New("ScrollingFrame", {
            Name = "List",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Palette.Accent,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Parent = pg,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = list,
        })
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 5),
            PaddingRight = UDim.new(0, 5),
            PaddingTop = UDim.new(0, 4),
            PaddingBottom = UDim.new(0, 8),
            Parent = list,
        })
        local head = NewCard({
            Name = "AIHead",
            LayoutOrder = 1,
            Size = UDim2.new(1, 0, 0, 44),
            BackgroundColor3 = Palette.Panel,
            Parent = list,
        }, 12)
        NewLabel("HISANNO AI", {
            Position = UDim2.fromOffset(14, 7),
            Size = UDim2.new(1, -150, 0, 20),
            Font = Fonts.Bold,
            TextSize = FontSizes.H1,
            Parent = head,
        })
        NewLabel("личный компаньон · виден только тебе", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -14, 0, 9),
            Size = UDim2.fromOffset(240, 16),
            TextSize = FontSizes.Caption,
            TextColor3 = Palette.Muted,
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = head,
        })
        tbl.statusLbl = NewLabel(tbl.statusText, {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -14, 0, 24),
            Size = UDim2.fromOffset(240, 14),
            TextSize = FontSizes.Badge,
            TextColor3 = Palette.Accent2,
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = head,
        })
        -- карточка чата
        local chat = NewCard({
            Name = "AIChat",
            LayoutOrder = 2,
            Size = UDim2.new(1, 0, 0, 316),
            BackgroundColor3 = Palette.Panel2,
            Parent = list,
        }, 12)
        NewLabel("Чат с ИИ", {
            Position = UDim2.fromOffset(12, 8),
            Size = UDim2.new(1, -24, 0, 18),
            Font = Fonts.Bold,
            TextSize = FontSizes.H3,
            Parent = chat,
        })
        tbl.log = New("ScrollingFrame", {
            Name = "AIChatLog",
            Position = UDim2.fromOffset(8, 32),
            Size = UDim2.new(1, -16, 0, 214),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Palette.Accent,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Parent = chat,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = tbl.log,
        })
        tbl.input = New("TextBox", {
            Name = "AIInput",
            Text = "",
            PlaceholderText = "Спроси HISANNO Ai…",
            ClearTextOnFocus = false,
            Font = Fonts.Medium,
            TextSize = FontSizes.Body,
            TextColor3 = Palette.Text,
            PlaceholderColor3 = Palette.Muted,
            BackgroundColor3 = Palette.Panel,
            BorderSizePixel = 0,
            TextXAlignment = Enum.TextXAlignment.Left,
            Position = UDim2.fromOffset(8, 254),
            Size = UDim2.new(1, -104, 0, 34),
            Parent = chat,
        })
        AddCorner(9, tbl.input)
        AddStroke(Palette.Edge, 1, 0.5, tbl.input)
        local send = New("TextButton", {
            Name = "AISend",
            Text = "Send →",
            AutoButtonColor = false,
            Font = Fonts.Black,
            TextSize = FontSizes.Small,
            TextColor3 = Palette.OnAccent,
            BackgroundColor3 = Palette.Accent,
            BorderSizePixel = 0,
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -8, 0, 254),
            Size = UDim2.fromOffset(88, 34),
            Parent = chat,
        })
        AddCorner(9, send)
        NewLabel("HISANNO Ai — ИИ, не человек. Может ошибаться. Другие игроки её не видят.", {
            Position = UDim2.fromOffset(12, 294),
            Size = UDim2.new(1, -24, 0, 16),
            TextSize = FontSizes.Caption,
            TextColor3 = Palette.Dim,
            Parent = chat,
        })
        local function sendMsg()
            local arg = tbl.input and tbl.input.Text or ""
            if tostring(arg):gsub("%s", "") ~= "" then
                r11Ask(arg)
            end
        end
        track(send.MouseButton1Click:Connect(sendMsg))
        track(tbl.input.FocusLost:Connect(function(enter)
            if enter then
                sendMsg()
            end
        end))
        -- карточка управления
        local ctrl = NewCard({
            Name = "AIControls",
            LayoutOrder = 3,
            Size = UDim2.new(1, 0, 0, 208),
            BackgroundColor3 = Palette.Panel2,
            Parent = list,
        }, 12)
        local sumRow = New("Frame", {
            Name = "AISumRow",
            BackgroundColor3 = Palette.Panel,
            BackgroundTransparency = 0.35,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(10, 8),
            Size = UDim2.new(1, -20, 0, 30),
            Parent = ctrl,
        })
        AddCorner(8, sumRow)
        NewLabel("Призвать в игру", {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -84, 0, 30),
            Parent = sumRow,
        })
        NewToggle(sumRow, GetBool("ai_summon", false), function(on)
            r11SetSummon(on)
            SetBool("ai_summon", on)
        end)
        local folRow = New("Frame", {
            Name = "AIFollowRow",
            BackgroundColor3 = Palette.Panel,
            BackgroundTransparency = 0.35,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(10, 42),
            Size = UDim2.new(1, -20, 0, 30),
            Parent = ctrl,
        })
        AddCorner(8, folRow)
        NewLabel("Следовать за мной", {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -84, 0, 30),
            Parent = folRow,
        })
        NewToggle(folRow, GetBool("ai_follow", true), function(on)
            tbl.follow = on
            SetBool("ai_follow", on)
        end)
        tbl.follow = GetBool("ai_follow", true)
        NewLabel("Образ", {
            Position = UDim2.fromOffset(12, 80),
            Size = UDim2.fromOffset(60, 14),
            Font = Fonts.Bold,
            TextSize = FontSizes.Caption,
            TextColor3 = Palette.Muted,
            Parent = ctrl,
        })
        local lookBtns = {
        }
        for key, val in ipairs(r11Looks) do
            local on = (val.key == tbl.look)
            local btn = New("TextButton", {
                Name = "AILook_" .. val.key,
                Text = val.label,
                AutoButtonColor = false,
                Font = Fonts.Bold,
                TextSize = FontSizes.Caption,
                TextColor3 = on and Palette.OnAccent or Palette.Text,
                BackgroundColor3 = on and Palette.Accent or Palette.Panel3,
                BorderSizePixel = 0,
                Position = UDim2.fromOffset(12 + (key - 1) * 84, 98),
                Size = UDim2.fromOffset(78, 24),
                Parent = ctrl,
            })
            AddCorner(7, btn)
            lookBtns[val.key] = btn
            track(btn.MouseButton1Click:Connect(function()
                tbl.look = val.key
                SetSetting("ai_look", val.key)
                for key, val in pairs(lookBtns) do
                    local sel = (key == tbl.look)
                    val.BackgroundColor3 = sel and Palette.Accent or Palette.Panel3
                    val.TextColor3 = sel and Palette.OnAccent or Palette.Text
                end
                logLine("Образ HISANNO Ai: " .. val.label, Color3.fromRGB(200, 220, 255))
                if tbl.summoned then
                    r11Spawn()
                end
            end))
        end
        tbl.provLbl = nil
        local provBtn = New("TextButton", {
            Name = "AIProv",
            Text = "",
            AutoButtonColor = false,
            Font = Fonts.Bold,
            TextSize = FontSizes.Caption,
            TextColor3 = Palette.Text,
            BackgroundColor3 = Palette.Panel3,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(12, 130),
            Size = UDim2.new(1, -156, 0, 26),
            Parent = ctrl,
        })
        AddCorner(7, provBtn)
        tbl.provLbl = NewLabel("", {
            Position = UDim2.fromOffset(8, 0),
            Size = UDim2.new(1, -16, 1, 0),
            Font = Fonts.Bold,
            TextSize = FontSizes.Caption,
            TextColor3 = Palette.Text,
            Parent = provBtn,
        })
        local keyBox = New("TextBox", {
            Name = "AIKey",
            Text = "",
            PlaceholderText = "API ключ (опц.)",
            ClearTextOnFocus = false,
            Font = Fonts.Medium,
            TextSize = FontSizes.Caption,
            TextColor3 = Palette.Text,
            PlaceholderColor3 = Palette.Muted,
            BackgroundColor3 = Palette.Panel3,
            BorderSizePixel = 0,
            TextXAlignment = Enum.TextXAlignment.Left,
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -12, 0, 130),
            Size = UDim2.fromOffset(132, 26),
            Parent = ctrl,
        })
        AddCorner(7, keyBox)
        local function refreshProv()
            local pv = tbl.prov or r11Prov[1]
            local hasKey = (tbl.key and tbl.key ~= "")
            if tbl.provLbl then
                tbl.provLbl.Text = pv.label .. (hasKey and " ✓" or "")
                tbl.provLbl.TextColor3 = hasKey and Color3.fromRGB(126, 235, 145) or Palette.Text
            end
            if keyBox then
                keyBox.Text = tbl.key or ""
            end
        end
        refreshProv()
        track(provBtn.MouseButton1Click:Connect(function()
            local idx = 1
            for key, val in ipairs(r11Prov) do
                if val.id == (tbl.prov and tbl.prov.id) then
                    idx = key
                end
            end
            local next = r11Prov[(idx % #r11Prov) + 1]
            SetSetting("ai_provider", next.id)
            r11ApplyProv()
            refreshProv()
            logLine("Модель ИИ: " .. next.label, Color3.fromRGB(200, 220, 255))
            r11Add("sys", "· модель: " .. next.label .. ", ключ " .. ((tbl.key and tbl.key ~= "") and "задан" or "не задан"))
        end))
        track(keyBox.FocusLost:Connect(function()
            local txt = tostring(keyBox.Text or ""):gsub("%s+", "")
            SetSetting("ai_key_" .. ((tbl.prov and tbl.prov.id) or "free"), txt)
            r11ApplyProv()
            refreshProv()
            logLine(txt ~= "" and "Ключ сохранён ♡" or "Ключ очищен", Color3.fromRGB(200, 220, 255))
        end))
        NewLabel("Бесплатно без ключа — pollinations.ai (~1 ответ/45 c). Gemini/Groq/OpenRouter — официальные бесплатные ключи с их сайтов.", {
            Position = UDim2.fromOffset(12, 162),
            Size = UDim2.new(1, -24, 0, 38),
            TextSize = FontSizes.Caption,
            TextColor3 = Palette.Dim,
            TextWrapped = true,
            TextTruncate = Enum.TextTruncate.None,
            TextYAlignment = Enum.TextYAlignment.Top,
            Parent = ctrl,
        })
        if GetBool("ai_summon", false) then
            task.delay(2, function()
                if not tbl.summoned then
                    r11SetSummon(true)
                end
            end)
        end
    end
    -- мосты для консоли и тестов
    do
        local hISANNO_AI_SUMMON = nil
        if typeof(getgenv) == "function" then
            local okG, gg = pcall(getgenv)
            if okG then
                hISANNO_AI_SUMMON = gg
            end
        end
        if hISANNO_AI_SUMMON then
            hISANNO_AI_SUMMON.HISANNO_R11 = {
                destroy = r11Destroy,
                summon = function()
                    r11SetSummon(true)
                end,
                dismiss = function()
                    r11SetSummon(false)
                end,
                ask = r11Ask,
                status = function()
                    return tbl.statusText
                end,
                model = function()
                    return tbl.char
                end,
                follow = function(on)
                    if on ~= nil then
                        tbl.follow = on
                    end
                    return tbl.follow
                end,
                provider = function()
                    return tbl.prov and tbl.prov.id or "free"
                end,
            }
            hISANNO_AI_SUMMON.HISANNO_AI_SUMMON = function()
                r11SetSummon(true)
            end
            hISANNO_AI_SUMMON.HISANNO_AI_DISMISS = function()
                r11SetSummon(false)
            end
            hISANNO_AI_SUMMON.HISANNO_AI_ASK = function(arg)
                r11Ask(arg)
            end
        end
    end
end)()
pages["Settings"] = function(arg)
    local frame = New("Frame", {
        Name = "SettingsRoot",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Parent = arg,
    })
    local scroll = New("ScrollingFrame", {
        Name = "List",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Palette.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Parent = frame,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = scroll,
    })
    local result, val = addSection(scroll, "Overhead Tag", "Discord channel on top, your nickname below", 2, 62)
    NewToggle(val, GetBool("overhead", true), function(arg)
        SetBool("overhead", arg)
        reapplyTheme()
    end)
    local fn, parent = addSection(scroll, "Auto Load", "Reload the script automatically after rejoin or server hop.", 3, 62)
    NewToggle(parent, GetBool("auto_load", false), function(arg)
        SetBool("auto_load", arg)
        autoLoadQueue(arg)
    end)
    local card = NewCard({
        Name = "Footer",
        Size = UDim2.new(1, -8, 0, 56),
        BackgroundColor3 = Palette.Panel2,
        LayoutOrder = 4,
        Parent = scroll,
    }, 12)
    NewLabel("Version " .. Config.Version, {
        Position = UDim2.fromOffset(14, 8),
        Size = UDim2.new(1, -28, 0, 18),
        Font = Fonts.Bold,
        TextSize = FontSizes.Small,
        Parent = card,
    })
    NewLabel("Settings are saved to HISANNO/settings.txt.", {
        Position = UDim2.fromOffset(14, 26),
        Size = UDim2.new(1, -28, 0, 16),
        TextSize = FontSizes.Caption,
        TextColor3 = Palette.Muted,
        Parent = card,
    })
end
pages["Custom"] = function(arg)
    local frame = New("Frame", {
        Name = "PremiumRoot",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Parent = arg,
    })
    local scroll = New("ScrollingFrame", {
        Name = "List",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Palette.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Parent = frame,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = scroll,
    })
    local isStaff = IsStaff()
    local isPremium = IsPremium()
    local result, val = addSection(scroll, "Premium status", "", 1, 74)
    NewLabel(isStaff and "Admin on this account - every Premium feature is unlocked." or isPremium and "Premium is active on this account." or "Free plan - Premium features are locked.", {
        Position = UDim2.fromOffset(14, 26),
        Size = UDim2.new(1, -120, 0, 14),
        TextSize = FontSizes.Caption,
        TextColor3 = Palette.Muted,
        Parent = val,
    })
    local label = NewLabel(isStaff or isPremium and "Exclusive" or "FREE", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(86, 22),
        Font = Fonts.Bold,
        TextSize = FontSizes.Badge,
        TextColor3 = Palette.OnAccent,
        BackgroundColor3 = isPremium and Palette.Accent or Palette.Panel3,
        TextXAlignment = Enum.TextXAlignment.Center,
        BorderSizePixel = 0,
        Parent = result,
    })
    AddCorner(8, label)
    local card = NewCard({
        Name = "Nickname colors",
        Size = UDim2.new(1, -8, 0, 138),
        BackgroundColor3 = Palette.Panel2,
        LayoutOrder = 2,
        Parent = scroll,
    }, 12)
    NewLabel("Nickname colors", {
        Position = UDim2.fromOffset(14, 8),
        Size = UDim2.new(1, -28, 0, 20),
        Font = Fonts.Bold,
        TextSize = FontSizes.H3,
        Parent = card,
    })
    NewLabel(isPremium and "Premium active - pick a color that fades on your nickname." or "The channel keeps its rainbow glow. Animated nickname colors are Premium only.", {
        Position = UDim2.fromOffset(14, 26),
        Size = UDim2.new(1, -28, 0, 14),
        TextSize = FontSizes.Caption,
        TextColor3 = Palette.Muted,
        Parent = card,
    })
    local tbl = {
    }
    for key, val in ipairs(palettes) do
        local flag = key == paletteIndex
        local num, row = (key - 1) % 2, math.floor((key - 1) / 2)
        local btn = New("TextButton", {
            Text = "",
            AutoButtonColor = false,
            BackgroundColor3 = Palette.Panel,
            BorderSizePixel = 0,
            Position = num == 0 and UDim2.new(0, 12, 0, 46 + row * 28) or UDim2.new(0.5, 6, 0, 46 + row * 28),
            Size = UDim2.new(0.5, -18, 0, 24),
            Parent = card,
        })
        AddCorner(8, btn)
        local stroke = AddStroke(flag and Palette.Accent or Palette.Edge, flag and 1.6 or 1, flag and 0 or 0.6, btn)
        local frame = New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 8, 0.5, 0),
            Size = UDim2.fromOffset(13, 13),
            BackgroundColor3 = val.A,
            BorderSizePixel = 0,
            Parent = btn,
        })
        AddCorner(99, frame)
        local parent = New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 16, 0.5, 0),
            Size = UDim2.fromOffset(13, 13),
            BackgroundColor3 = val.B,
            BorderSizePixel = 0,
            Parent = btn,
        })
        AddCorner(99, parent)
        NewLabel(val.Name, {
            Position = UDim2.fromOffset(36, 0),
            Size = UDim2.new(1, -42, 1, 0),
            Font = Fonts.Medium,
            TextSize = FontSizes.Caption,
            Parent = btn,
        })
        NewLabel(isPremium and "" or "Exclusive", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -8, 0.5, 0),
            Size = UDim2.fromOffset(66, 14),
            Font = Fonts.Bold,
            TextSize = FontSizes.Badge - 1,
            TextColor3 = Palette.Dim,
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = btn,
        })
        tbl[key] = {
            Button = btn,
            Stroke = stroke,
        }
        track(btn.MouseButton1Click:Connect(function()
            if not IsPremium() then
                logLine("Nickname colors are a Premium feature.", Color3.fromRGB(255, 200, 100))
                return 
            end
            paletteIndex = key
            SetSetting("nick_palette", tostring(key))
            for key, val in ipairs(tbl) do
                local flag = key == paletteIndex
                val.Stroke.Color = flag and Palette.Accent or Palette.Edge
                val.Stroke.Transparency = flag and 0 or 0.6
                val.Stroke.Thickness = flag and 1.6 or 1
            end
            reapplyTheme()
        end))
    end
    local cn = NewCard({
        Name = "Custom NickName",
        Size = UDim2.new(1, -8, 0, 88),
        BackgroundColor3 = Palette.Panel2,
        LayoutOrder = 3,
        Parent = scroll,
    }, 12)
    NewLabel("Custom NickName", {
        Position = UDim2.fromOffset(14, 8),
        Size = UDim2.new(1, -110, 0, 20),
        Font = Fonts.Bold,
        TextSize = FontSizes.H3,
        Parent = cn,
    })
    NewLabel("Shown above your head until you turn it off.", {
        Position = UDim2.fromOffset(14, 28),
        Size = UDim2.new(1, -28, 0, 14),
        TextSize = FontSizes.Caption,
        TextColor3 = Palette.Muted,
        Parent = cn,
    })
    local cnBox = New("TextBox", {
        Name = "CustomNick",
        Text = cnTxt,
        PlaceholderText = "Type a nickname...",
        Font = Fonts.Medium,
        TextSize = FontSizes.Body,
        TextColor3 = Palette.Text,
        BackgroundColor3 = Palette.Panel,
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        Position = UDim2.fromOffset(14, 48),
        Size = UDim2.new(1, -28, 0, 26),
        Parent = cn,
    })
    AddCorner(8, cnBox)
    cnBox.FocusLost:Connect(function()
        cnTxt = cnBox.Text or ""
        SetSetting("custom_nick", cnTxt)
        if cnOn then
            applyCustNick()
        end
        logLine("Custom NickName saved.", Color3.fromRGB(100, 255, 150))
    end)
    NewToggle(cn, cnOn, function(cnb)
        cnOn = cnb
        SetBool("custom_nick_on", cnb)
        applyCustNick()
        logLine(cnb and "Custom NickName on." or "Custom NickName off - your own name is back.", Color3.fromRGB(100, 255, 150))
    end, {
        Position = UDim2.new(1, -12, 0, 18),
    })
    local perksCard = NewCard({
        Name = "Perks",
        Size = UDim2.new(1, -8, 0, 92),
        BackgroundColor3 = Palette.Panel2,
        LayoutOrder = 4,
        Parent = scroll,
    }, 12)
    NewLabel("What Premium unlocks", {
        Position = UDim2.fromOffset(14, 8),
        Size = UDim2.new(1, -28, 0, 20),
        Font = Fonts.Bold,
        TextSize = FontSizes.H3,
        Parent = perksCard,
    })
    NewLabel("Animated nickname colors above your head (6 palettes) and priority access to new tools like Hisanno AI. Ask in our Discord.", {
        Position = UDim2.fromOffset(14, 30),
        Size = UDim2.new(1, -28, 0, 48),
        TextSize = FontSizes.Small,
        TextColor3 = Palette.Muted,
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
        Parent = perksCard,
    })
end
do
    local antiLagConn = nil
    local quality = nil
    local on = {
        on = false,
        keys = {
        },
        look = false,
        savedType = nil,
        conn = nil,
    }
    local function isLagEffect(arg)
        local ok, err = pcall(function()
            return arg:IsA("ParticleEmitter") or arg:IsA("Trail") or arg:IsA("Smoke") or arg:IsA("Fire") or arg:IsA("Sparkles") or arg:IsA("Beam") or arg:IsA("Explosion") or arg:IsA("Texture") or arg:IsA("Decal") or arg:IsA("Sound") or arg:IsA("PointLight") or arg:IsA("SpotLight") or arg:IsA("SurfaceLight") or arg:IsA("SpecialMesh") or arg:IsA("ForceField") or arg:IsA("BlurEffect") or arg:IsA("BloomEffect") or arg:IsA("DepthOfFieldEffect") or arg:IsA("ChromaticAbberration")
        end)
        return ok and err
    end
    local function destroy()
        local num = 0
        pcall(function()
            for key, val in ipairs(Workspace:GetDescendants()) do
                if isLagEffect(val) then
                    pcall(function()
                        val:Destroy()
                    end)
                    num = num + 1
                else
                    pcall(function()
                        if val:IsA("BasePart") then
                            val.CastShadow = false
                        end
                    end)
                end
            end
            local result = Workspace:FindFirstChildOfClass("Terrain")
            if result then
                pcall(function()
                    result.WaterWaveSize = 0
                    result.WaterWaveSpeed = 0
                    result.WaterReflectance = 0
                    result.WaterTransparency = 1
                    result.Decoration = false
                end)
            end
        end)
        return num
    end
    local function setAntiLag(arg)
        if arg then
            local result = destroy()
            if not antiLagConn then
                antiLagConn = track(Workspace.DescendantAdded:Connect(function(val)
                    task.spawn(function()
                        pcall(function()
                            if isLagEffect(val) then
                                val:Destroy()
                            elseif val:IsA("BasePart") then
                                val.CastShadow = false
                            end
                        end)
                    end)
                end))
            end
            logLine("Anti-Lag on - cleaned " .. result .. " effects.", Color3.fromRGB(100, 255, 150))
        else
            if antiLagConn then
                pcall(function()
                    antiLagConn:Disconnect()
                end)
                antiLagConn = nil
            end
            logLine("Anti-Lag off.", Color3.fromRGB(200, 220, 255))
        end
    end
    local ultraOn = false
    local parts = nil
    local ultraConn = nil
    local lightingConn = nil
    local stripMap = {
        ParticleEmitter = true,
        Trail = true,
        Smoke = true,
        Fire = true,
        Sparkles = true,
        Beam = true,
        Texture = true,
        Decal = true,
        PointLight = true,
        SpotLight = true,
        SurfaceLight = true,
        SpecialMesh = true,
        ForceField = true,
        BlurEffect = true,
        BloomEffect = true,
        SunRaysEffect = true,
        ColorCorrectionEffect = true,
        DepthOfFieldEffect = true,
        ChromaticAberrationEffect = true,
        Atmosphere = true,
        Sky = true,
        Explosion = true,
        Highlight = true,
        VideoFrame = true,
        Shirt = true,
        Pants = true,
        ShirtGraphic = true,
        BlockMesh = true,
        CylinderMesh = true,
    }
    local function runCleanup()
        local num = 0
        pcall(function()
            for key, val in ipairs(Workspace:GetDescendants()) do
                if val.Name ~= "HisannoOverhead" then
                    if stripMap[val.ClassName] then
                        pcall(function()
                            val:Destroy()
                        end)
                        num = num + 1
                    elseif parts and val:IsA("BasePart") then
                        pcall(function()
                            local st = parts.parts[val]
                            if not st then
                                st = {
                                    cs = val.CastShadow,
                                }
                                if val.ClassName == "MeshPart" then
                                    st.tid = val.TextureID
                                end
                                parts.parts[val] = st
                            end
                            val.CastShadow = false
                            pcall(function()
                                if val.ClassName == "MeshPart" then
                                    val.TextureID = ""
                                end
                            end)
                        end)
                    end
                end
            end
            local tr = Workspace:FindFirstChildOfClass("Terrain")
            if tr then
                pcall(function()
                    if parts and not parts.terrain then
                        parts.terrain = {
                            wv = tr.WaterWaveSize,
                            ws = tr.WaterWaveSpeed,
                            wr = tr.WaterReflectance,
                            wt = tr.WaterTransparency,
                            dec = tr.Decoration,
                        }
                    end
                    tr.WaterWaveSize = 0
                    tr.WaterWaveSpeed = 0
                    tr.WaterReflectance = 0
                    tr.WaterTransparency = 1
                    tr.Decoration = false
                end)
            end
            for key, val in ipairs(game:GetService("Lighting"):GetDescendants()) do
                if stripMap[val.ClassName] then
                    pcall(function()
                        val:Destroy()
                    end)
                    num = num + 1
                end
            end
        end)
        return num
    end
    local function getService(arg)
        arg = (arg == true)
        if arg == ultraOn then
            return 
        end
        ultraOn = arg
        if arg then
            parts = {
                parts = {
                },
                terrain = nil,
                quality = nil,
                shadows = nil,
            }
            pcall(function()
                parts.quality = settings().Rendering.QualityLevel
            end)
            pcall(function()
                parts.shadows = game:GetService("Lighting").GlobalShadows
            end)
            task.spawn(function()
                while ultraOn do
                    task.wait(10)
                    pcall(runCleanup)
                end
            end)
            local result = runCleanup()
            if not ultraConn then
                ultraConn = track(Workspace.DescendantAdded:Connect(function(arg)
                    task.spawn(function()
                        pcall(function()
                            if arg.Name == "HisannoOverhead" then
                                return 
                            end
                            if stripMap[arg.ClassName] then
                                arg:Destroy()
                            elseif parts and arg:IsA("BasePart") then
                                pcall(function()
                                    local st = parts.parts[arg]
                                    if not st then
                                        st = {
                                            cs = arg.CastShadow,
                                        }
                                        if arg.ClassName == "MeshPart" then
                                            st.tid = arg.TextureID
                                        end
                                        parts.parts[arg] = st
                                    end
                                    arg.CastShadow = false
                                    pcall(function()
                                        if arg.ClassName == "MeshPart" then
                                            arg.TextureID = ""
                                        end
                                    end)
                                end)
                            end
                        end)
                    end)
                end))
                lightingConn = track(game:GetService("Lighting").DescendantAdded:Connect(function(arg)
                    task.spawn(function()
                        pcall(function()
                            if stripMap[arg.ClassName] then
                                arg:Destroy()
                            end
                        end)
                    end)
                end))
            end
            pcall(function()
                local ulLight = game:GetService("Lighting")
                ulLight.GlobalShadows = false
            end)
            pcall(function()
                settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
            end)
            logLine("ULTRA MODE on - stripped " .. result .. " laggy objects, watching events.", Color3.fromRGB(255, 140, 100))
        else
            if ultraConn then
                pcall(function()
                    ultraConn:Disconnect()
                end)
                ultraConn = nil
            end
            if lightingConn then
                pcall(function()
                    lightingConn:Disconnect()
                end)
                lightingConn = nil
            end
            if parts then
                pcall(function()
                    if parts.shadows ~= nil then
                        game:GetService("Lighting").GlobalShadows = parts.shadows
                    end
                    if parts.quality ~= nil then
                        settings().Rendering.QualityLevel = parts.quality
                    end
                end)
                pcall(function()
                    for val, cs in pairs(parts.parts) do
                        pcall(function()
                            if val.Parent then
                                val.CastShadow = cs.cs
                                if cs.tid ~= nil and val.ClassName == "MeshPart" then
                                    val.TextureID = cs.tid
                                end
                            end
                        end)
                    end
                end)
                pcall(function()
                    if parts.terrain then
                        local tr = Workspace:FindFirstChildOfClass("Terrain")
                        if tr then
                            tr.WaterWaveSize = parts.terrain.wv
                            tr.WaterWaveSpeed = parts.terrain.ws
                            tr.WaterReflectance = parts.terrain.wr
                            tr.WaterTransparency = parts.terrain.wt
                            tr.Decoration = parts.terrain.dec
                        end
                    end
                end)
                parts = nil
            end
            logLine("ULTRA MODE off.", Color3.fromRGB(200, 220, 255))
        end
    end
    local function setFpsBoost(arg)
        local result = game:GetService("Lighting")
        if arg then
            if quality then
                return 
            end
            quality = {
            }
            pcall(function()
                quality.quality = settings().Rendering.QualityLevel
                settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
            end)
            pcall(function()
                quality.mesh = settings().Rendering.MeshPartDetail
                settings().Rendering.MeshPartDetail = Enum.MeshDetailLevel.Low
            end)
            pcall(function()
                quality.shadows = result.GlobalShadows
                result.GlobalShadows = false
                quality.brightness = result.Brightness
                result.Brightness = 3
                quality.fogEnd = result.FogEnd
                result.FogEnd = 100000
                quality.ambient = result.Ambient
                result.Ambient = Color3.fromRGB(255, 255, 255)
                quality.outdoor = result.OutdoorAmbient
                result.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
                quality.clockTime = result.ClockTime
                result.ClockTime = 12
                quality.envDiffuse = result.EnvironmentDiffuseScale
                result.EnvironmentDiffuseScale = 0
                quality.envSpecular = result.EnvironmentSpecularScale
                result.EnvironmentSpecularScale = 0
            end)
            pcall(function()
                for key, val in ipairs(result:GetChildren()) do
                    if val:IsA("PostEffect") or val:IsA("Sky") or val:IsA("Atmosphere") or val:IsA("Clouds") then
                        val:Destroy()
                    end
                end
            end)
            logLine("FPS Boost applied - graphics lowered (Fullbright / Low Graphics).", Color3.fromRGB(100, 255, 150))
        else
            if not quality then
                return 
            end
            pcall(function()
                settings().Rendering.QualityLevel = quality.quality or Enum.QualityLevel.Automatic
                settings().Rendering.MeshPartDetail = quality.mesh or Enum.MeshDetailLevel.Automatic
            end)
            pcall(function()
                if quality.shadows ~= nil then
                    result.GlobalShadows = quality.shadows
                end
                if quality.brightness then
                    result.Brightness = quality.brightness
                end
                if quality.fogEnd then
                    result.FogEnd = quality.fogEnd
                end
                if quality.ambient then
                    result.Ambient = quality.ambient
                end
                if quality.outdoor then
                    result.OutdoorAmbient = quality.outdoor
                end
                if quality.clockTime then
                    result.ClockTime = quality.clockTime
                end
                if quality.envDiffuse then
                    result.EnvironmentDiffuseScale = quality.envDiffuse
                end
                if quality.envSpecular then
                    result.EnvironmentSpecularScale = quality.envSpecular
                end
            end)
            quality = nil
            logLine("FPS Boost off - graphics restored.", Color3.fromRGB(200, 220, 255))
        end
    end
    local function setFpsUnlock(arg)
        local val = nil
        pcall(function()
            val = setfpscap
        end)
        if type(val) ~= "function" then
            pcall(function()
                local genv = getgenv()
                if type(rawget(genv, "setfpscap")) == "function" then
                    val = rawget(genv, "setfpscap")
                end
            end)
        end
        if arg then
            if type(val) == "function" then
                pcall(function()
                    val(0)
                end)
                logLine("FPS Unlocker on - frame cap removed.", Color3.fromRGB(100, 255, 150))
            else
                logLine("FPS Unlocker needs setfpscap in your executor.", Color3.fromRGB(255, 200, 100))
            end
        else
            if type(val) == "function" then
                pcall(function()
                    val(60)
                end)
            end
            logLine("FPS Unlocker off - frame cap back to 60.", Color3.fromRGB(200, 220, 255))
        end
    end
    local function applyFov(arg)
        local num = tonumber(arg)
        if not num then
            return nil
        end
        num = math.floor(num)
        if num < 30 then
            num = 30
        end
        if num > 120 then
            num = 120
        end
        pcall(function()
            local currentcamera = Workspace.CurrentCamera
            if currentcamera then
                currentcamera.FieldOfView = num
            end
        end)
        return num
    end
    local function cross(arg, right, cos)
        local num, sine = math.cos(cos), math.sin(cos)
        local result = right:Cross(arg)
        return arg * num + result * sine + right * (right:Dot(arg)) * (1 - num)
    end
    local freeCamPad = nil
    local function buildPanel()
        if freeCamPad then
            return freeCamPad
        end
        freeCamPad = New("Frame", {
            Name = "FreeCamPad",
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(156, 156),
            Position = UDim2.new(1, -168, 1, -168),
            ZIndex = 30,
            Visible = false,
            Parent = absoluteSize,
        })
        local function fcBtn(fcT, fcX, fcY, fcK)
            local result = New("TextButton", {
                Text = fcT,
                AutoButtonColor = false,
                BackgroundColor3 = Palette.Panel2,
                BackgroundTransparency = 0.25,
                TextColor3 = Palette.Text,
                Font = Fonts.Bold,
                TextSize = 24,
                Size = UDim2.fromOffset(46, 46),
                Position = UDim2.fromOffset(fcX, fcY),
                ZIndex = 31,
                Parent = freeCamPad,
            })
            AddCorner(12, result)
            result.MouseButton1Down:Connect(function()
                if on.on then
                    on.keys[fcK] = "pad"
                end
            end)
            result.MouseButton1Up:Connect(function()
                on.keys[fcK] = nil
            end)
            result.MouseLeave:Connect(function()
                on.keys[fcK] = nil
            end)
            return result
        end
        fcBtn("W", 55, 0, "W")
        fcBtn("A", 5, 55, "A")
        fcBtn("S", 55, 55, "S")
        fcBtn("D", 105, 55, "D")
        fcBtn("E", 5, 110, "E")
        fcBtn("Q", 105, 110, "Q")
        local img = New("ImageLabel", {
            Name = "PadHat",
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, -30),
            Size = UDim2.fromOffset(34, 34),
            Image = resolveImage("santa_hat.png", nil),
            ZIndex = 32,
            Visible = ThemeName == "winter",
            Parent = freeCamPad,
        })
        table.insert(xmasDecos, img)
        return freeCamPad
    end
    local function findFirstChildOfClass(arg)
        local currentcamera = Workspace.CurrentCamera
        if arg then
            if on.on or not currentcamera then
                return 
            end
            on.on = true
            on.keys = {
            }
            on.look = false
            on.savedType = currentcamera.CameraType
            pcall(function()
                if not (UserInputService and UserInputService.KeyboardEnabled) then
                    return 
                end
                local arg = LocalPlayer and LocalPlayer.Character
                local result = arg and arg:FindFirstChildOfClass("Humanoid")
                if result then
                    on.savedWS = result.WalkSpeed
                    result.WalkSpeed = 0
                end
            end)
            pcall(function()
                currentcamera.CameraType = Enum.CameraType.Scriptable
            end)
            pcall(function()
                local val = buildPanel()
                val.Visible = (UserInputService and UserInputService.TouchEnabled == true and UserInputService.KeyboardEnabled ~= true)
            end)
            local fcTouch = nil
            on.conn2 = track(UserInputService.InputChanged:Connect(function(fcInp, fcGp)
                if fcGp or not on.on then
                    return 
                end
                if fcInp.UserInputType == Enum.UserInputType.Touch then
                    local fcPos = fcInp.Position
                    if fcTouch then
                        local fcDx = -(fcPos.X - fcTouch.X) * 0.005
                        local fcDy = -(fcPos.Y - fcTouch.Y) * 0.005
                        pcall(function()
                            local fcCam = Workspace.CurrentCamera
                            if not fcCam then
                                return 
                            end
                            local fcCf = fcCam.CFrame
                            local fcLook = cross(fcCf.LookVector, fcCf.RightVector, fcDy)
                            local fcUp = cross(fcCf.UpVector, fcCf.RightVector, fcDy)
                            fcLook = cross(fcLook, Vector3.new(0, 1, 0), fcDx)
                            fcUp = cross(fcUp, Vector3.new(0, 1, 0), fcDx)
                            fcCam.CFrame = CFrame.lookAt(fcCf.Position, fcCf.Position + fcLook, fcUp)
                        end)
                    end
                    fcTouch = fcPos
                end
            end))
            on.conn3 = track(UserInputService.InputEnded:Connect(function(fcInp)
                if fcInp.UserInputType == Enum.UserInputType.Touch then
                    fcTouch = nil
                end
            end))
            on.conn = track(RunService.RenderStepped:Connect(function(arg)
                pcall(function()
                    local currentcamera = Workspace.CurrentCamera
                    if not currentcamera then
                        return 
                    end
                    for key in pairs(on.keys) do
                        if key == "Shift" then
                            if not (UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)) then
                                on.keys.Shift = nil
                            end
                        elseif on.keys[key] ~= "pad" and not UserInputService:IsKeyDown(Enum.KeyCode[key]) then
                            on.keys[key] = nil
                        end
                    end
                    local cframe = currentcamera.CFrame
                    local new = Vector3.new(0, 0, 0)
                    if on.keys.W then
                        new = new + cframe.LookVector
                    end
                    if on.keys.S then
                        new = new - cframe.LookVector
                    end
                    if on.keys.D then
                        new = new + cframe.RightVector
                    end
                    if on.keys.A then
                        new = new - cframe.RightVector
                    end
                    if on.keys.E then
                        new = new + cframe.UpVector
                    end
                    if on.keys.Q then
                        new = new - cframe.UpVector
                    end
                    local magnitude = new.Magnitude
                    if magnitude > 0 then
                        local flag = on.keys.Shift and 26 or 68
                        local num = cframe.Position + new.Unit * (flag * (arg or 0.016))
                        currentcamera.CFrame = CFrame.lookAt(num, num + cframe.LookVector, cframe.UpVector)
                    end
                    if on.look then
                        local result = UserInputService:GetMouseDelta()
                        local driftX = -(result.X or 0) * 0.005
                        local driftY = -(result.Y or 0) * 0.005
                        local card = cross(cframe.LookVector, cframe.RightVector, driftY)
                        local cFrame = cross(cframe.UpVector, cframe.RightVector, driftY)
                        card = cross(card, Vector3.new(0, 1, 0), driftX)
                        cFrame = cross(cFrame, Vector3.new(0, 1, 0), driftX)
                        local position = cframe.Position
                        currentcamera.CFrame = CFrame.lookAt(position, position + card, cFrame)
                    end
                end)
            end))
            logLine("Free Camera on - WASD + QE to fly, hold right mouse to look.", Color3.fromRGB(100, 255, 150))
        else
            if not on.on then
                return 
            end
            on.on = false
            if on.conn then
                pcall(function()
                    on.conn:Disconnect()
                end)
                on.conn = nil
            end
            if on.conn2 then
                pcall(function()
                    on.conn2:Disconnect()
                end)
                on.conn2 = nil
            end
            if on.conn3 then
                pcall(function()
                    on.conn3:Disconnect()
                end)
                on.conn3 = nil
            end
            pcall(function()
                if freeCamPad then
                    freeCamPad.Visible = false
                end
            end)
            pcall(function()
                if currentcamera and on.savedType then
                    currentcamera.CameraType = on.savedType
                end
            end)
            pcall(function()
                local val = LocalPlayer and LocalPlayer.Character
                local arg = val and val:FindFirstChildOfClass("Humanoid")
                if arg and on.savedWS then
                    arg.WalkSpeed = on.savedWS
                end
                on.savedWS = nil
            end)
            logLine("Free Camera off.", Color3.fromRGB(200, 220, 255))
        end
    end
    track(UserInputService.InputBegan:Connect(function(arg, processed)
        if processed or not on.on then
            return 
        end
        if arg.UserInputType == Enum.UserInputType.Keyboard then
            local flag = arg.KeyCode and arg.KeyCode.Name or ""
            if flag == "W" or flag == "A" or flag == "S" or flag == "D" or flag == "Q" or flag == "E" then
                on.keys[flag] = true
            elseif flag == "LeftShift" or flag == "RightShift" then
                on.keys.Shift = true
            end
        elseif arg.UserInputType == Enum.UserInputType.MouseButton2 then
            on.look = true
        end
    end))
    track(UserInputService.InputEnded:Connect(function(arg)
        if arg.UserInputType == Enum.UserInputType.Keyboard then
            local flag = arg.KeyCode and arg.KeyCode.Name or ""
            if flag == "W" or flag == "A" or flag == "S" or flag == "D" or flag == "Q" or flag == "E" then
                on.keys[flag] = nil
            elseif flag == "LeftShift" or flag == "RightShift" then
                on.keys.Shift = nil
            end
        elseif arg.UserInputType == Enum.UserInputType.MouseButton2 then
            on.look = false
        end
    end))
    cleanupUi = function()
        findFirstChildOfClass(false)
        setAntiLag(false)
        getService(false)
    end
    pages["Misc"] = function(arg)
        local frame = New("Frame", {
            Name = "MiscRoot",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Parent = arg,
        })
        local scroll = New("ScrollingFrame", {
            Name = "List",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Palette.Accent,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Parent = frame,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = scroll,
        })
        local result, val = addSection(scroll, "Anti-Lag", "Removes particles, decals and shadows that cause lag", 1, 62)
        NewToggle(val, GetBool("anti_lag", false), function(arg)
            setAntiLag(arg)
            SetBool("anti_lag", arg)
        end)
        local card, parent = addSection(scroll, "ULTRA MODE", "Strips ALL effects, textures, part GUIs and shadows - keeps watching", 2, 62)
        NewToggle(parent, GetBool("ultra", false), function(arg)
            getService(arg)
            SetBool("ultra", arg)
        end)
        local boostCard, newToggle = addSection(scroll, "FPS Boost", "Lowers graphics quality and adds fullbright for more FPS", 3, 62)
        NewToggle(newToggle, GetBool("fps_boost", false), function(arg)
            setFpsBoost(arg)
            SetBool("fps_boost", arg)
        end)
        local unlockCard, header = addSection(scroll, "FPS Unlocker", "Removes the 60 FPS cap (needs executor support)", 4, 62)
        NewToggle(header, GetBool("fps_unlock", false), function(arg)
            setFpsUnlock(arg)
            SetBool("fps_unlock", arg)
        end)
        local fovCard, fovHeader = addSection(scroll, "Camera FOV", "Camera field of view, 30-120", 5, 62)
        local input = New("TextBox", {
            Text = tostring(tonumber(SettingsStore.fov or "") or 70),
            PlaceholderText = "70",
            Font = Fonts.Medium,
            TextSize = FontSizes.Caption,
            TextColor3 = Palette.Text,
            BackgroundColor3 = Palette.Panel2,
            BorderSizePixel = 0,
            ClearTextOnFocus = false,
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -12, 0.5, 0),
            Size = UDim2.fromOffset(64, 22),
            Parent = fovHeader,
        })
        AddCorner(6, input)
        local function fn()
            local result = applyFov(input.Text)
            if result then
                input.Text = tostring(result)
                SetSetting("fov", tostring(result))
            end
        end
        track(input.FocusLost:Connect(fn))
        local freeCamCard, freeCamHeader = addSection(scroll, "Free Camera", "Fly around the map freely", 6, 86)
        NewToggle(freeCamHeader, false, function(arg)
            findFirstChildOfClass(arg)
            SetBool("free_cam", arg)
        end)
        NewLabel("WASD + QE to fly, hold right mouse to look around. Shift is slow.", {
            Position = UDim2.fromOffset(14, 44),
            Size = UDim2.new(1, -28, 0, 14),
            TextSize = FontSizes.Caption,
            TextColor3 = Palette.Dim,
            Parent = freeCamCard,
        })
        local acs, cutsceneHeader = addSection(scroll, "Anti Cutscene", "Removes all cutscenes and blocks new ones (keeps HISANNO intro).", 7, 62)
        NewToggle(cutsceneHeader, GetBool("anti_cutscene", false), function(acs)
            pages["r10_anti"](acs)
            SetBool("anti_cutscene", acs)
        end)
        if GetBool("anti_lag", false) then
            setAntiLag(true)
        end
        if GetBool("ultra", false) then
            getService(true)
        end
        if GetBool("fps_boost", false) then
            setFpsBoost(true)
        end
        if GetBool("fps_unlock", false) then
            setFpsUnlock(true)
        end
        local num = tonumber(SettingsStore.fov or "")
        if num then
            applyFov(num)
        end
        if GetBool("auto_load", false) then
            autoLoadQueue(true)
        end
        if GetBool("anti_cutscene", false) then
            pages["r10_anti"](true)
        end
    end
end
local srvState = {
    small = false,
    hop = false,
    normal = false,
}
local srvTok = {
    small = 0,
    hop = 0,
    normal = 0,
}
local function srvRead(k)
    return GetBool("server_" .. k, false)
end
local function srvSave(k, arg)
    SetBool("server_" .. k, arg)
end
local function srvUrl(cursor)
    local str = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100&excludeFullGames=true"
    if cursor and cursor ~= "" then
        str = str .. "&cursor=" .. tostring(cursor)
    end
    return str
end
local function srvBody(url)
    local ok, res = pcall(function()
        return game:HttpGet(url)
    end)
    if ok and typeof(res) == "string" and res ~= "" then
        return res
    end
    local rq = nil
    pcall(function()
        if type(request) == "function" then
            rq = request
        end
    end)
    if not rq then
        pcall(function()
            if type(http_request) == "function" then
                rq = http_request
            end
        end)
    end
    if not rq then
        pcall(function()
            if typeof(syn) == "table" and type(syn.request) == "function" then
                rq = syn.request
            end
        end)
    end
    if rq then
        local passed, reply = pcall(function()
            local body = rq({
                Url = url,
                Method = "GET",
            })
            return body and (body.Body or body.body)
        end)
        if passed and typeof(reply) == "string" and reply ~= "" then
            return reply
        end
    end
    local done, response = pcall(function()
        return game:GetService("HttpService"):GetAsync(url)
    end)
    if done and typeof(response) == "string" and response ~= "" then
        return response
    end
    return nil
end
local function srvFetch(cursor)
    local body = srvBody(srvUrl(cursor))
    if not body then
        return nil, "network"
    end
    local ok, data = pcall(function()
        return game:GetService("HttpService"):JSONDecode(body)
    end)
    if not ok or typeof(data) ~= "table" then
        return nil, "json"
    end
    return data, nil
end
local function srvPick(mode)
    local mine = game.JobId
    local bestId, bestN, bestP
    local cursor
    local pages = mode == "small" and 3 or 1
    for _ = 1, pages do
        local res, err = srvFetch(cursor)
        if not res then
            logLine("Server list failed: " .. tostring(err or "network"), Color3.fromRGB(255, 100, 100))
            break
        end
        local list = res.data or res.Servers or {
        }
        for _, s in ipairs(list) do
            local id = s.id or s.Id or s.JobId
            if id and id ~= mine then
                local flag = tonumber(s.playing or s.PlayerCount or s.players) or 0
                local ping = tonumber(s.ping) or 9999
                if mode == "hop" then
                    if not bestId or math.random(1, 3) == 1 then
                        bestId, bestN, bestP = id, flag, ping
                    end
                elseif not bestId or flag < bestN or (flag == bestN and ping < bestP) then
                    bestId, bestN, bestP = id, flag, ping
                end
            end
        end
        cursor = res.nextPageCursor or res.NextPageCursor
        if not cursor then
            break
        end
    end
    if not bestId then
        return nil
    end
    return {
        Id = bestId,
        N = bestN,
        Ping = bestP,
    }
end
local function srvGo(srv)
    if not srv then
        logLine("No servers found - try again.", Color3.fromRGB(255, 170, 90))
        return 
    end
    logLine("Teleporting - be first for codes!", Color3.fromRGB(100, 255, 150))
    local srvOk = pcall(function()
        game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, srv.Id, LocalPlayer)
    end)
    if not srvOk then
        pcall(function()
            game:GetService("TeleportService"):Teleport(game.PlaceId)
        end)
    end
end
local function srvStop(mode)
    srvTok[mode] = (srvTok[mode] or 0) + 1
    srvState[mode] = false
end
local function srvRun(mode)
    srvTok[mode] = (srvTok[mode] or 0) + 1
    local srvMy = srvTok[mode]
    srvState[mode] = true
    task.spawn(function()
        while srvTok[mode] == srvMy do
            local srv = srvPick(mode)
            srvGo(srv)
            for _ = 1, 10 do
                if srvTok[mode] ~= srvMy then
                    return 
                end
                task.wait(1)
            end
        end
    end)
end
pages["Server"] = function(srvFrame)
    local srvRoot = New("Frame", {
        Name = "ServerRoot",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Palette.BG,
        BorderSizePixel = 0,
        Parent = srvFrame,
    })
    local srvScroll = New("ScrollingFrame", {
        Name = "Inner",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 340),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 4,
        Parent = srvRoot,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = srvScroll,
    })
    local result, val = addSection(srvScroll, "Small Server", "Smallest live servers - teleport right away.", 1, 62)
    NewToggle(val, false, function(on)
        srvSave("small", on)
        if on then
            srvRun("small")
        else
            srvStop("small")
        end
    end)
    local card, parent = addSection(srvScroll, "Server Hop", "Hop servers to catch codes early.", 2, 62)
    NewToggle(parent, false, function(on)
        srvSave("hop", on)
        if on then
            srvRun("hop")
        else
            srvStop("hop")
        end
    end)
    local serverCard, newToggle = addSection(srvScroll, "Normal Server", "Nearest server, zero delay - first for codes.", 3, 62)
    NewToggle(newToggle, false, function(on)
        srvSave("normal", on)
        if on then
            srvRun("normal")
        else
            srvStop("normal")
        end
    end)
end
for key, val in ipairs(tbl) do
    if val ~= "Home" then
        local result = addPage(val)
        local page = pages[val]
        if page then
            page(result)
        end
    end
end
for key, val in ipairs(tbl) do
    if val ~= "Home" and val ~= "Hisanno AI" and val ~= "Console" then
        local page = home[val]
        if page then
            local oldPage = nil
            pcall(function()
                for _, val in ipairs(page:GetDescendants()) do
                    if val.ClassName == "ScrollingFrame" then
                        oldPage = val
                        break
                    end
                end
            end)
            if not oldPage then
                pcall(function()
                    for _, val in ipairs(page:GetDescendants()) do
                        if val:FindFirstChildOfClass("UIListLayout") then
                            oldPage = val
                            break
                        end
                    end
                end)
            end
            if oldPage then
                local bannerBase = secBnPick(val, ThemeName) or bannerWinter.Banner or ""
                local bBase = bannerBase
                local img = New("ImageLabel", {
                    Name = "SectionBanner",
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 100),
                    LayoutOrder = -100,
                    ScaleType = Enum.ScaleType.Crop,
                    Image = bBase or "",
                    Parent = oldPage,
                })
                table.insert(sectionBanners, img)
                secBnName[img] = val
                sectionBannerBase[img] = bannerBase
                if val == "Premium" then
                    local insert = New("ImageLabel", {
                        Name = "XmasCane",
                        BackgroundTransparency = 1,
                        AnchorPoint = Vector2.new(1, 0),
                        Position = UDim2.new(1, -8, 0, -6),
                        Size = UDim2.fromOffset(44, 62),
                        Image = resolveImage("candy.png", nil),
                        Visible = ThemeName == "winter",
                        ZIndex = 4,
                        Parent = img,
                    })
                    table.insert(xmasDecos, insert)
                end
            end
        end
    end
end
local pillBtn = New("TextButton", {
    Name = "Pill",
    Text = "",
    AutoButtonColor = false,
    Size = UDim2.fromOffset(200, 48),
    BackgroundColor3 = Palette.Panel,
    BorderSizePixel = 0,
    Visible = false,
    Parent = absoluteSize,
})
AddCorner(999, pillBtn)
AddStroke(Palette.Accent, 1.2, 0.2, pillBtn)
local markFrame = New("Frame", {
    Size = UDim2.fromOffset(36, 36),
    BackgroundColor3 = Palette.Panel2,
    BorderSizePixel = 0,
    Parent = pillBtn,
})
AddCorner(999, markFrame)
AddStroke(Palette.Accent, 1.2, 0, markFrame)
if bannerWinter.Mark then
    NewImage(bannerWinter.Mark, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.78, 0.78),
        Parent = markFrame,
    })
else
    NewLabel("H", {
        Size = UDim2.fromScale(1, 1),
        Font = Fonts.Black,
        TextSize = 16,
        TextColor3 = Palette.Accent2,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = markFrame,
    })
end
local textSize = NewLabel("HISANNO", {
    Font = Fonts.Bold,
    TextSize = FontSizes.H3,
    Parent = pillBtn,
})
local discordLabel = NewLabel(Config.Discord, {
    Font = Fonts.Medium,
    TextSize = FontSizes.Caption,
    TextColor3 = Palette.Accent2,
    Parent = pillBtn,
})
local iconBtn = New("TextButton", {
    Name = "CollapsedIcon",
    Text = "",
    AutoButtonColor = false,
    Size = UDim2.fromOffset(54, 54),
    BackgroundColor3 = Palette.Panel,
    BorderSizePixel = 0,
    Visible = false,
    Parent = absoluteSize,
})
AddCorner(16, iconBtn)
AddStroke(Palette.Accent, 1.5, 0.2, iconBtn)
if bannerWinter.Mark then
    NewImage(bannerWinter.Mark, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.76, 0.76),
        Parent = iconBtn,
    })
else
    NewLabel("H", {
        Size = UDim2.fromScale(1, 1),
        Font = Fonts.Black,
        TextSize = FontSizes.Mega,
        TextColor3 = Palette.Accent2,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = iconBtn,
    })
end
layoutChildren = function()
    local result = y()
    local clamped = clamp(uiScale, 0.8, 1.45)
    local num, markW = math.floor(200 * clamped), math.floor(48 * clamped)
    pillBtn.Size = UDim2.fromOffset(num, markW)
    fromOffset = clampMid(format * (result.X - num), 0, result.X - num)
    pillPosY = clampMid(pillY * (result.Y - markW), 0, result.Y - markW)
    pillBtn.Position = UDim2.fromOffset(fromOffset, pillPosY)
    local markSize = math.floor(36 * clamped)
    markFrame.Size = UDim2.fromOffset(markSize, markSize)
    markFrame.Position = UDim2.fromOffset(math.floor(6 * clamped), math.floor((markW - markSize) / 2))
    textSize.Position = UDim2.fromOffset(math.floor(52 * clamped), math.floor(7 * clamped))
    textSize.Size = UDim2.new(1, -math.floor(60 * clamped), 0, math.floor(18 * clamped))
    textSize.TextSize = math.max(FontSizes.Caption, math.floor(FontSizes.H3 * clamped))
    discordLabel.Position = UDim2.fromOffset(math.floor(52 * clamped), math.floor(25 * clamped))
    discordLabel.Size = UDim2.new(1, -math.floor(60 * clamped), 0, math.floor(14 * clamped))
    discordLabel.TextSize = math.max(FontSizes.Badge, math.floor(FontSizes.Caption * clamped))
    size = math.floor(54 * clamped)
    iconBtn.Size = UDim2.fromOffset(size, size)
    iconPosX = clampMid(iconX * (result.X - size), 8, result.X - size - 8)
    iconPosY = clampMid(iconY * (result.Y - size), 8, result.Y - size - 8)
    iconBtn.Position = UDim2.fromOffset(iconPosX, iconPosY)
end
makeDraggable = function(arg, onStart, onDrag, onEnd)
    local flag, moved = false, false
    local num, startY = 0, 0
    track(arg.InputBegan:Connect(function(arg)
        local userinputtype = arg.UserInputType
        if userinputtype ~= Enum.UserInputType.MouseButton1 and userinputtype ~= Enum.UserInputType.Touch then
            return 
        end
        flag, moved = true, false
        num, startY = arg.Position.X, arg.Position.Y
        onStart()
    end))
    track(UserInputService.InputChanged:Connect(function(arg)
        if not flag then
            return 
        end
        local userinputtype = arg.UserInputType
        if userinputtype ~= Enum.UserInputType.MouseMovement and userinputtype ~= Enum.UserInputType.Touch then
            return 
        end
        local deltaX, deltaY = arg.Position.X - num, arg.Position.Y - startY
        if not moved and deltaX * deltaX + deltaY * deltaY < 36 then
            return 
        end
        moved = true
        onDrag(deltaX, deltaY)
    end))
    track(UserInputService.InputEnded:Connect(function(arg)
        if not flag then
            return 
        end
        local userinputtype = arg.UserInputType
        if userinputtype ~= Enum.UserInputType.MouseButton1 and userinputtype ~= Enum.UserInputType.Touch then
            return 
        end
        flag = false
        onEnd(moved)
    end))
end
relayout = function()
    local result = x()
    local flag = result.Y > result.X
    local val
    if flag then
        val = math.min(1.1, (result.X - 16) / LayoutTall.W, (result.Y - 16) / LayoutTall.H)
        frame.Size = UDim2.fromOffset(LayoutTall.W, LayoutTall.H)
    else
        val = math.min(1.25, (result.X - 24) / LayoutWide.W, (result.Y - 24) / LayoutWide.H)
        frame.Size = UDim2.fromOffset(LayoutWide.W, LayoutWide.H)
    end
    local getScale = GetScale()
    uiScale = math.max(val, 0.35) * getScale
    if frame.Visible then
        scale.Scale = uiScale
    end
    if flag then
        mouseEnter.Position = UDim2.fromOffset(position, position)
        mouseEnter.Size = UDim2.new(1, -position * 2, 0, LayoutTall.TOP - position)
        arg.Position = UDim2.fromOffset(position, LayoutTall.TOP + position)
        arg.Size = UDim2.new(1, -position * 2, 0, LayoutTall.NAV)
        bodyFrame.Position = UDim2.fromOffset(0, LayoutTall.TOP + LayoutTall.NAV + position * 2)
        bodyFrame.Size = UDim2.new(1, 0, 1, -(LayoutTall.TOP + LayoutTall.NAV + position * 2))
        visible.Visible = false
        label.Visible = false
        card.Visible = false
        dragHint.Visible = false
        scroll.Position = UDim2.fromOffset(6, 0)
        scroll.Size = UDim2.new(1, -12, 1, 0)
        scroll.CanvasPosition = Vector2.new(0, 0)
        scroll.ScrollingDirection = Enum.ScrollingDirection.X
        listLayout.FillDirection = Enum.FillDirection.Horizontal
        listLayout.Padding = UDim.new(0, 6)
        hero.hero.Position = UDim2.fromOffset(0, 0)
        hero.hero.Size = UDim2.new(1, 0, 0, 150)
        hero.news.Position = UDim2.fromOffset(0, 162)
        hero.news.Size = UDim2.new(1, 0, 0, 238)
        hero.profile.Position = UDim2.fromOffset(0, 412)
        hero.profile.Size = UDim2.new(0.5, -6, 0, 96)
        hero.premium.Position = UDim2.new(0.5, 6, 0, 412)
        hero.premium.Size = UDim2.new(0.5, -6, 0, 96)
        hero.features.Position = UDim2.fromOffset(0, 520)
        hero.features.Size = UDim2.new(1, 0, 0, 140)
        hero.avatar.Position = UDim2.fromOffset(8, 26)
        hero.avatar.Size = UDim2.fromOffset(44, 44)
        for key, val in ipairs(hero.rows) do
            local num = 12 + (key - 1) * 21
            val.Label.Position = UDim2.new(0, 60, 0, num)
            val.Value.Position = UDim2.new(0, 132, 0, num)
            val.Value.Size = UDim2.new(1, -138, 0, 18)
        end
    else
        arg.Position = UDim2.fromOffset(position, position)
        arg.Size = UDim2.new(0, LayoutWide.SIDE - position * 2, 1, -position * 2)
        mouseEnter.Position = UDim2.fromOffset(LayoutWide.SIDE, position)
        mouseEnter.Size = UDim2.new(1, -LayoutWide.SIDE - position, 0, LayoutWide.TOP - position)
        bodyFrame.Position = UDim2.fromOffset(LayoutWide.SIDE, LayoutWide.TOP)
        bodyFrame.Size = UDim2.new(1, -LayoutWide.SIDE, 1, -LayoutWide.TOP)
        visible.Visible = true
        label.Visible = true
        card.Visible = true
        dragHint.Visible = true
        scroll.Position = UDim2.fromOffset(12, 106)
        scroll.Size = UDim2.new(1, -14, 1, -106 - 70)
        scroll.CanvasPosition = Vector2.new(0, 0)
        scroll.ScrollingDirection = Enum.ScrollingDirection.Y
        listLayout.FillDirection = Enum.FillDirection.Vertical
        listLayout.Padding = UDim.new(0, 8)
        hero.hero.Position = UDim2.fromOffset(0, 0)
        hero.hero.Size = UDim2.new(1, 0, 0, 118)
        hero.news.Position = UDim2.fromOffset(0, 130)
        hero.news.Size = UDim2.new(0, 300, 0, 180)
        hero.profile.Position = UDim2.fromOffset(312, 130)
        hero.profile.Size = UDim2.new(0, 220, 0, 88)
        hero.premium.Position = UDim2.fromOffset(312, 230)
        hero.premium.Size = UDim2.new(0, 220, 0, 80)
        hero.features.Position = UDim2.fromOffset(0, 322)
        hero.features.Size = UDim2.new(1, 0, 0, 84)
        hero.avatar.Position = UDim2.fromOffset(10, 14)
        hero.avatar.Size = UDim2.fromOffset(56, 56)
        for key, val in ipairs(hero.rows) do
            local num = 12 + (key - 1) * 21
            val.Label.Position = UDim2.new(0, 76, 0, num)
            val.Value.Position = UDim2.new(0, 150, 0, num)
            val.Value.Size = UDim2.new(1, -156, 0, 18)
        end
    end
    for key, val in pairs(navItems) do
        if flag then
            val.Button.Size = UDim2.fromOffset(118, 34)
            val.Icon.Visible = false
            val.Label.Position = UDim2.new(0, 0, 0, 0)
            val.Label.Size = UDim2.new(1, 0, 1, 0)
            val.Label.TextXAlignment = Enum.TextXAlignment.Center
            if val.Badge then
                val.Badge.Visible = false
            end
        else
            val.Button.Size = UDim2.new(1, -10, 0, 40)
            val.Icon.Visible = true
            val.Label.Position = UDim2.new(0, 40, 0, 0)
            val.Label.Size = UDim2.new(1, val.Badge and -108 or -56, 1, 0)
            val.Label.TextXAlignment = Enum.TextXAlignment.Left
            if val.Badge then
                val.Badge.Visible = true
            end
        end
    end
    local size = flag and 140 or 84
    for key, val in ipairs(hero.feats) do
        local num, rowIdx = 0, key - 1
        if not flag then
            num = ((key - 1) % 2 == 0) and 0 or 0.5
            rowIdx = math.floor((key - 1) / 2)
        end
        local position = 36 + rowIdx * 24
        if val.IsImage then
            val.Mark.Position = UDim2.new(num, 14, 0, position + 2)
        else
            val.Mark.Position = UDim2.new(num, 18, 0, position + 6)
        end
        val.Text.Position = UDim2.new(num, 38, 0, position)
        val.Text.Size = flag and UDim2.new(1, -52, 0, 20) or UDim2.new(0.5, -50, 0, 20)
    end
    hero.features.Size = UDim2.new(1, 0, 0, size)
    layoutChildren()
    local function hbCalc(hbN, hbTop, hbPH)
        local hbP, hbS = hbN.Position, hbN.Size
        local hbY = hbTop + hbP.Y.Scale * hbPH + hbP.Y.Offset
        local hbH = hbS.Y.Scale * hbPH + hbS.Y.Offset
        local hbM = hbY + hbH
        for _, val in ipairs(hbN:GetChildren()) do
            pcall(function()
                if val.Visible ~= false and val:IsA("GuiObject") then
                    local hbSub = hbCalc(val, hbY, hbH)
                    if hbSub > hbM then
                        hbM = hbSub
                    end
                end
            end)
        end
        return hbM
    end
    local hb = 0
    for _, val in ipairs(canvasSize:GetChildren()) do
        pcall(function()
            if val.Visible ~= false and val:IsA("GuiObject") then
                local newBeat = hbCalc(val, 0, 0)
                if newBeat > hb then
                    hb = newBeat
                end
            end
        end)
    end
    if hb > 0 then
        canvasSize.CanvasSize = UDim2.new(0, 0, 0, hb + 64)
        canvasSize.AutomaticCanvasSize = Enum.AutomaticSize.None
    end
end
local mode = "open"
local function shrinkMenu()
    local tween = PlayTween(scale, TweenSlow, {
        Scale = uiScale * 0.92,
    })
    tween.Completed:Connect(function()
        if mode ~= "open" then
            frame.Visible = false
        end
    end)
end
setMode = function(arg)
    mode = arg
    if arg == "open" then
        frame.Visible = true
        scale.Scale = uiScale * 0.92
        PlayTween(scale, TweenSlow, {
            Scale = uiScale,
        })
        pillBtn.Visible = false
        iconBtn.Visible = false
    elseif arg == "pill" then
        shrinkMenu()
        iconBtn.Visible = false
        layoutChildren()
        pillBtn.Visible = true
        pillBtn.Position = UDim2.fromOffset(fromOffset, pillPosY - 16)
        PlayTween(pillBtn, TweenSlow, {
            Position = UDim2.fromOffset(fromOffset, pillPosY),
        })
    elseif arg == "icon" then
        shrinkMenu()
        pillBtn.Visible = false
        layoutChildren()
        iconBtn.Visible = true
        iconBtn.Size = UDim2.fromOffset(size - 12, size - 12)
        PlayTween(iconBtn, TweenSlow, {
            Size = UDim2.fromOffset(size, size),
        })
    end
end
gotoPage = function(arg)
    if arg == pageName and home[arg] and home[arg].Visible then
        return 
    end
    local val = home[pageName]
    if val then
        val.Visible = false
    end
    pageName = arg
    text.Text = arg
    for key in pairs(navItems) do
        setNavActive(key, key == arg)
    end
    local visible = home[arg]
    if visible then
        visible.Visible = true
        visible.Position = UDim2.fromOffset(14, 0)
        PlayTween(visible, TweenSlow, {
            Position = UDim2.fromOffset(0, 0),
        })
    end
end
home.Home.Visible = true
gotoPage("Home")
track(mouseButton1Click.MouseButton1Click:Connect(function()
    setMode("pill")
end))
track(closeBtn.MouseButton1Click:Connect(function()
    setMode("icon")
end))
local savedX, savedY = 0, 0
makeDraggable(pillBtn, function()
    savedX, savedY = fromOffset, pillPosY
end, function(arg, deltaY)
    local result = y()
    fromOffset = clampMid(savedX + arg, 0, result.X - pillBtn.Size.X.Offset)
    pillPosY = clampMid(savedY + deltaY, 0, result.Y - pillBtn.Size.Y.Offset)
    pillBtn.Position = UDim2.fromOffset(fromOffset, pillPosY)
end, function(arg)
    if not arg then
        setMode("open")
        return 
    end
    local result = y()
    format = fromOffset / math.max(result.X - pillBtn.Size.X.Offset, 1)
    pillY = pillPosY / math.max(result.Y - pillBtn.Size.Y.Offset, 1)
    if GetBool("save_layout", true) then
        saveConfig()
    end
end)
local keepX, keepY = 0, 0
makeDraggable(iconBtn, function()
    keepX, keepY = iconPosX, iconPosY
end, function(arg, deltaY)
    local result = y()
    iconPosX = clampMid(keepX + arg, 8, result.X - iconBtn.Size.X.Offset - 8)
    iconPosY = clampMid(keepY + deltaY, 8, result.Y - iconBtn.Size.Y.Offset - 8)
    iconBtn.Position = UDim2.fromOffset(iconPosX, iconPosY)
end, function(arg)
    if not arg then
        setMode("open")
        return 
    end
    local result = y()
    iconX = iconPosX / math.max(result.X - iconBtn.Size.X.Offset, 1)
    iconY = iconPosY / math.max(result.Y - iconBtn.Size.Y.Offset, 1)
    if GetBool("save_layout", true) then
        saveConfig()
    end
end)
local dragging = false
local dragStart, frameStart
track(mouseEnter.InputBegan:Connect(function(arg)
    if arg.UserInputType == Enum.UserInputType.MouseButton1 or arg.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = arg.Position
        frameStart = frame.Position
        track(arg.Changed:Connect(function()
            if arg.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end))
    end
end))
track(UserInputService.InputChanged:Connect(function(arg)
    if dragging and (arg.UserInputType == Enum.UserInputType.MouseMovement or arg.UserInputType == Enum.UserInputType.Touch) then
        local num = arg.Position - dragStart
        local result = x()
        local min = frame.Size.X.Offset * uiScale / 2
        local halfH = frame.Size.Y.Offset * uiScale / 2
        local limitX = math.max(result.X / 2 - math.min(min, result.X / 2) * 0.4, 0)
        local limitY = math.max(result.Y / 2 - math.min(halfH, result.Y / 2) * 0.4, 0)
        local position = clampMid(frameStart.X.Offset + num.X, -limitX, limitX)
        local new = clampMid(frameStart.Y.Offset + num.Y, -limitY, limitY)
        frame.Position = UDim2.new(frameStart.X.Scale, position, frameStart.Y.Scale, new)
    end
end))
track(UserInputService.InputBegan:Connect(function(arg, processed)
    if processed then
        return 
    end
    if mode == "open" and arg.KeyCode == ToggleKey then
        setMode("icon")
    elseif mode ~= "open" and arg.KeyCode == ToggleKey then
        setMode("open")
    end
end))
local viewportConn
local function bindViewport()
    if viewportConn then
        viewportConn:Disconnect()
    end
    local currentcamera = Workspace.CurrentCamera
    if currentcamera then
        viewportConn = track(currentcamera:GetPropertyChangedSignal("ViewportSize"):Connect(relayout))
    end
    relayout()
end
track(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindViewport))
waitCamera()
bindViewport()
setMode("open")
stage("open")
reapplyTheme()
pcall(function()
    track(LocalPlayer.CharacterAdded:Connect(function()
        task.wait(0.6)
        reapplyTheme()
    end))
end)
if typeof(getgenv) == "function" then
    local done, hISANNO_UNLOAD = pcall(getgenv)
    if done and hISANNO_UNLOAD then
        hISANNO_UNLOAD.HISANNO_UNLOAD = function()
            pcall(function()
                if hISANNO_UNLOAD.HISANNO_R11 and hISANNO_UNLOAD.HISANNO_R11.destroy then
                    hISANNO_UNLOAD.HISANNO_R11.destroy()
                end
            end)
            disconnect()
        end
    end
end
stage("ready")
toast("GOTOVO - HISANNO v" .. Config.Version)
print("HISANNO v" .. Config.Version .. " | loaded OK")
