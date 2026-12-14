--// HISANNO UI v2.2 — Roblox (Luau)
--// ПК / планшет / телефон (альбом и портрет).
--// «-» — сворачивает в пилюлю сверху по центру, «X» — в иконку H слева.
--// Открыть / закрыть: RightShift.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer

--==================== НАСТРОЙКИ ====================
local CONFIG = {
	Version = "1.0.0",
	Plan = "Free",
	ToggleKey = Enum.KeyCode.RightShift,

	PlaceName = nil, -- nil = название плейса Roblox подставится автоматически

	-- Картинки: "github" — скачиваются из папки assets/ этой ветки (writefile / getcustomasset).
	-- Если экзекутор этого не умеет — используются ID Roblox ниже, а если и их нет — текст.
	ImageSource = "github",
	GithubRawBase = "https://raw.githubusercontent.com/SterlingEngine/HISANNO/arena/b54cd83a-hisanno/assets/",
	ImageFiles = {
		Logo = "logo_v2.png",
		Banner = "banner.png",
		Avatar = "avatar_v3.png",
		Mark = "h_mark.png",
		PremiumBg = "premium_bg.png",
	},
	LogoImage = "rbxassetid://107134074743039",
	BannerImage = "rbxassetid://88496977106953",
	AvatarImage = "rbxassetid://78769200177578",

	-- Иконки вкладок (файлы в assets/)
	NavIcons = {
		["Home"] = "icon_home.png",
		["Admin Abuse"] = "icon_shield.png",
		["Hisanno AI"] = "icon_ai.png",
		["Premium"] = "icon_crown.png",
		["Misc"] = "icon_layers.png",
		["Settings"] = "icon_gear.png",
	},

	News = {
		{ Date = "14 дек 2026", Title = "Версия 1.0.0", Text = "Новый интерфейс и стабильная работа." },
		{ Date = "10 дек 2026", Title = "Обновление меню", Text = "Исправлены отступы и сетка." },
		{ Date = "05 дек 2026", Title = "Новый раздел", Text = "Добавлена вкладка Misc." },
		{ Date = "01 дек 2026", Title = "Премиум", Text = "Открыты новые премиум-настройки." },
	},

	Features = {
		"Премиум дизайн интерфейса",
		"Мощные функции",
		"Регулярные обновления",
		"Поддержка на всех устройствах",
	},
}

local NAV = { "Home", "Admin Abuse", "Hisanno AI", "Premium", "Misc", "Settings" }

local C = {
	BG = Color3.fromRGB(12, 10, 18),
	Panel = Color3.fromRGB(20, 16, 30),
	Panel2 = Color3.fromRGB(30, 24, 46),
	Accent = Color3.fromRGB(168, 85, 247),
	Accent2 = Color3.fromRGB(216, 180, 254),
	Text = Color3.fromRGB(240, 236, 250),
	Muted = Color3.fromRGB(150, 140, 175),
	Green = Color3.fromRGB(74, 222, 128),
	Red = Color3.fromRGB(239, 68, 68),
	Edge = Color3.fromRGB(120, 80, 200),
}

-- Размеры макета (до масштабирования под экран)
local LAND = { W = 780, H = 480, SIDE = 220, TOP = 46 }
local PORT = { W = 440, H = 800, TOP = 46, NAV = 44 }
local PAD = 14
local GAP = 8

local FAST = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local SOFT = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

--==================== HELPERS ====================
local function hasImage(id)
	return typeof(id) == "string" and id ~= "" and id ~= "rbxassetid://0"
end

local function new(className, props, children)
	local obj = Instance.new(className)
	local parent = nil
	for key, value in pairs(props or {}) do
		if key == "Parent" then
			parent = value
		else
			obj[key] = value
		end
	end
	for _, child in ipairs(children or {}) do
		child.Parent = obj
	end
	if parent then
		obj.Parent = parent
	end
	return obj
end

local function round(radius, parent)
	return new("UICorner", { CornerRadius = UDim.new(0, radius), Parent = parent })
end

local function outline(color, thickness, transparency, parent)
	return new("UIStroke", {
		Color = color,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent,
	})
end

local function text(str, props)
	local p = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Font = Enum.Font.GothamMedium,
		TextColor3 = C.Text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = str,
	}
	for k, v in pairs(props or {}) do
		p[k] = v
	end
	return new("TextLabel", p)
end

local function image(id, props)
	local p = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScaleType = Enum.ScaleType.Fit,
		Image = id,
	}
	for k, v in pairs(props or {}) do
		p[k] = v
	end
	return new("ImageLabel", p)
end

local function panel(props, radius)
	local p = { BackgroundColor3 = C.Panel, BorderSizePixel = 0 }
	for k, v in pairs(props or {}) do
		p[k] = v
	end
	local f = new("Frame", p)
	round(radius or 12, f)
	outline(C.Edge, 1, 0.6, f)
	return f
end

local function tween(obj, info, props)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

local function getPlaceName()
	if CONFIG.PlaceName and CONFIG.PlaceName ~= "" then
		return CONFIG.PlaceName
	end
	local ok, info = pcall(function()
		return MarketplaceService:GetProductInfo(game.PlaceId)
	end)
	if ok and info and info.Name then
		return info.Name
	end
	return "ROBLOX"
end

-- Загрузка картинок: GitHub -> файл в папке экзекутора -> getcustomasset
local function fetchImage(fileName)
	if typeof(writefile) ~= "function" or typeof(isfile) ~= "function" or typeof(getcustomasset) ~= "function" then
		return nil
	end
	local path = "HISANNO/" .. fileName
	local ok, asset = pcall(function()
		if typeof(makefolder) == "function" and typeof(isfolder) == "function" and not isfolder("HISANNO") then
			makefolder("HISANNO")
		end
		if not isfile(path) then
			local data = game:HttpGet(CONFIG.GithubRawBase .. fileName)
			-- Сохраняем только настоящие PNG (защита от ответа 404 в виде текста)
			if string.sub(data, 1, 4) ~= "\137PNG" then
				error("not a png")
			end
			writefile(path, data)
		end
		return getcustomasset(path)
	end)
	if ok and typeof(asset) == "string" then
		return asset
	end
	return nil
end

local function resolveImage(fileName, robloxId)
	if CONFIG.ImageSource == "github" and fileName then
		local url = fetchImage(fileName)
		if url then
			return url
		end
	end
	if hasImage(robloxId) then
		return robloxId
	end
	return nil
end

local IMG = {
	Logo = resolveImage(CONFIG.ImageFiles.Logo, CONFIG.LogoImage),
	Banner = resolveImage(CONFIG.ImageFiles.Banner, CONFIG.BannerImage),
	Avatar = resolveImage(CONFIG.ImageFiles.Avatar, CONFIG.AvatarImage),
	Mark = resolveImage(CONFIG.ImageFiles.Mark, nil),
	PremiumBg = resolveImage(CONFIG.ImageFiles.PremiumBg, nil),
}

--==================== GUI ====================
local function getGuiParent()
	if typeof(gethui) == "function" then
		local ok, ui = pcall(gethui)
		if ok and ui then
			return ui
		end
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local guiParent = getGuiParent()
local old = guiParent:FindFirstChild("HISANNO_UI")
if old then
	old:Destroy()
end

local gui = new("ScreenGui", {
	Name = "HISANNO_UI",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 999,
	Parent = guiParent,
})

local connections = {}
local function track(conn)
	table.insert(connections, conn)
	return conn
end

-- Главное окно (CanvasGroup — умеет плавно гаснуть)
local window = new("CanvasGroup", {
	Name = "Window",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(LAND.W, LAND.H),
	BackgroundColor3 = C.BG,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	GroupTransparency = 0,
	Parent = gui,
})
round(16, window)
outline(C.Accent, 1.5, 0.2, window)
new("UIGradient", {
	Color = ColorSequence.new(Color3.fromRGB(26, 19, 44), Color3.fromRGB(10, 8, 16)),
	Rotation = 90,
	Parent = window,
})
local uiScale = new("UIScale", { Scale = 1, Parent = window })
local fitScale = 1

--==================== SIDEBAR ====================
local sidebar = new("Frame", {
	Name = "Sidebar",
	BackgroundColor3 = C.Panel,
	BorderSizePixel = 0,
	Parent = window,
})
round(14, sidebar)
outline(C.Edge, 1, 0.5, sidebar)

-- Логотип (виден на ПК / планшете)
local logoHolder = new("Frame", {
	Name = "Logo",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 12),
	Size = UDim2.fromOffset(150, 56),
	BackgroundTransparency = 1,
	Parent = sidebar,
})
if IMG.Logo then
	image(IMG.Logo, { Size = UDim2.fromScale(1, 1), Parent = logoHolder })
else
	text("HISANNO", {
		Size = UDim2.fromScale(1, 1),
		Font = Enum.Font.GothamBlack,
		TextSize = 22,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = logoHolder,
	})
end

-- Название плейса Roblox
local placeName = text(string.upper(getPlaceName()), {
	Name = "PlaceName",
	Position = UDim2.new(0, 12, 0, 70),
	Size = UDim2.new(1, -24, 0, 16),
	Font = Enum.Font.GothamMedium,
	TextSize = 11,
	TextColor3 = C.Muted,
	TextXAlignment = Enum.TextXAlignment.Center,
	Parent = sidebar,
})

-- Навигация (вертикально на ПК, горизонтально на телефоне)
local navHolder = new("ScrollingFrame", {
	Name = "Nav",
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 2,
	ScrollBarImageColor3 = C.Accent,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.XY,
	Parent = sidebar,
})
local navLayout = new("UIListLayout", {
	Padding = UDim.new(0, 8),
	SortOrder = Enum.SortOrder.LayoutOrder,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Parent = navHolder,
})

local navItems = {}
local pages = {}
local currentPage = "Home"
local showPage -- объявлено ниже

local function setNavActive(name, active)
	local item = navItems[name]
	if not item then
		return
	end
	tween(item.Button, SOFT, { BackgroundTransparency = active and 0 or 0.5 })
	item.Stroke.Transparency = active and 0 or 1
end

for i, name in ipairs(NAV) do
	local btn = new("TextButton", {
		Name = name,
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = C.Panel2,
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 40),
		LayoutOrder = i,
		Parent = navHolder,
	})
	round(10, btn)
	local stroke = outline(C.Accent, 1.5, 1, btn)
	local press = new("UIScale", { Scale = 1, Parent = btn })

	local iconId = resolveImage(CONFIG.NavIcons[name], nil)
	local icon
	if iconId then
		icon = image(iconId, {
			Size = UDim2.fromOffset(20, 20),
			Position = UDim2.new(0, 14, 0.5, -10),
			ImageColor3 = C.Text,
			Parent = btn,
		})
	else
		icon = text(string.sub(name, 1, 1), {
			Size = UDim2.fromOffset(20, 20),
			Position = UDim2.new(0, 14, 0.5, -10),
			Font = Enum.Font.GothamBold,
			TextSize = 13,
			TextColor3 = C.Accent2,
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = btn,
		})
	end

	local label = text(name, {
		Position = UDim2.new(0, 42, 0, 0),
		Size = UDim2.new(1, -56, 1, 0),
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		Parent = btn,
	})

	local badge = nil
	if name == "Premium" then
		badge = new("TextLabel", {
			Text = "PREMIUM",
			Font = Enum.Font.GothamBold,
			TextSize = 9,
			TextColor3 = C.Text,
			BackgroundColor3 = C.Accent,
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(52, 16),
			Position = UDim2.new(1, -60, 0.5, -8),
			Parent = btn,
		})
		round(8, badge)
	end

	navItems[name] = { Button = btn, Stroke = stroke, Icon = icon, Label = label, Badge = badge }

	track(btn.MouseEnter:Connect(function()
		if currentPage ~= name then
			tween(btn, SOFT, { BackgroundTransparency = 0.25 })
		end
	end))
	track(btn.MouseLeave:Connect(function()
		if currentPage ~= name then
			tween(btn, SOFT, { BackgroundTransparency = 0.5 })
		end
		tween(press, SOFT, { Scale = 1 })
	end))
	track(btn.MouseButton1Down:Connect(function()
		tween(press, SOFT, { Scale = 0.95 })
	end))
	track(btn.MouseButton1Up:Connect(function()
		tween(press, SOFT, { Scale = 1 })
	end))
	track(btn.MouseButton1Click:Connect(function()
		showPage(name)
	end))
end

-- Нижняя карточка сайдбара (без баннера): знак H и версия
local footCard = panel({
	Name = "Footer",
	Position = UDim2.new(0, 12, 1, -62),
	Size = UDim2.new(1, -24, 0, 50),
	BackgroundColor3 = C.Panel2,
	Parent = sidebar,
}, 12)
local footMark = nil
if IMG.Mark then
	footMark = image(IMG.Mark, {
		Position = UDim2.fromOffset(10, 9),
		Size = UDim2.fromOffset(32, 32),
		Parent = footCard,
	})
end
local footTitle = text("HISANNO UI", {
	Position = UDim2.fromOffset(50, 8),
	Size = UDim2.new(1, -58, 0, 18),
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	Parent = footCard,
})
text("v" .. CONFIG.Version .. " · стабильно", {
	Position = UDim2.fromOffset(50, 26),
	Size = UDim2.new(1, -58, 0, 16),
	TextSize = 10,
	TextColor3 = C.Muted,
	Parent = footCard,
})

--==================== TOPBAR & BODY ====================
local topbar = new("Frame", {
	Name = "TopBar",
	BackgroundColor3 = C.Panel,
	BorderSizePixel = 0,
	Parent = window,
})
round(14, topbar)
outline(C.Edge, 1, 0.5, topbar)

local titleLabel = text("Home", {
	Name = "Title",
	Position = UDim2.new(0, 16, 0, 0),
	Size = UDim2.new(0, 220, 1, 0),
	Font = Enum.Font.GothamBold,
	TextSize = 16,
	Parent = topbar,
})

local dragHint = text("Перетащите окно", {
	Position = UDim2.new(1, -300, 0, 0),
	Size = UDim2.new(0, 200, 1, 0),
	TextSize = 12,
	TextColor3 = C.Muted,
	TextXAlignment = Enum.TextXAlignment.Right,
	Parent = topbar,
})

local function windowButton(label, xOffset, parent)
	local b = new("TextButton", {
		Text = label,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = C.Text,
		AutoButtonColor = false,
		BackgroundColor3 = C.Panel2,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(28, 28),
		Position = UDim2.new(1, xOffset, 0.5, -14),
		Parent = parent,
	})
	round(8, b)
	return b
end

local btnMin = windowButton("-", -74, topbar)
local btnClose = windowButton("X", -40, topbar)

track(btnClose.MouseEnter:Connect(function()
	tween(btnClose, SOFT, { BackgroundColor3 = C.Red })
end))
track(btnClose.MouseLeave:Connect(function()
	tween(btnClose, SOFT, { BackgroundColor3 = C.Panel2 })
end))

local body = new("Frame", {
	Name = "Body",
	BackgroundTransparency = 1,
	Parent = window,
})

local inner = new("Frame", {
	Name = "Inner",
	Position = UDim2.fromOffset(PAD, PAD),
	Size = UDim2.new(1, -PAD * 2, 1, -PAD * 2),
	BackgroundTransparency = 1,
	Parent = body,
})

--==================== PAGE: HOME ====================
local home = new("CanvasGroup", {
	Name = "Home",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Parent = inner,
})
pages.Home = home

local E = { feats = {} } -- элементы главной страницы (для раскладки)

-- Баннер (текст HISANNO — только если картинка не загрузилась)
E.hero = panel({ Name = "Hero", BackgroundColor3 = C.Panel2, ClipsDescendants = true, Parent = home }, 14)
new("UIGradient", {
	Color = ColorSequence.new(Color3.fromRGB(70, 32, 120), Color3.fromRGB(14, 10, 22)),
	Rotation = 90,
	Parent = E.hero,
})
if IMG.Banner then
	image(IMG.Banner, {
		Size = UDim2.fromScale(1, 1),
		ScaleType = Enum.ScaleType.Crop,
		Parent = E.hero,
	})
else
	text("HISANNO", {
		Size = UDim2.fromScale(1, 1),
		Font = Enum.Font.GothamBlack,
		TextSize = 40,
		TextColor3 = C.Accent2,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = E.hero,
	})
end

-- Новости (прокрутка внутри карточки)
E.news = panel({ Name = "News", Parent = home }, 12)

text("НОВОСТИ И ОБНОВЛЕНИЯ", {
	Position = UDim2.new(0, 14, 0, 10),
	Size = UDim2.new(1, -90, 0, 20),
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	Parent = E.news,
})

local newChip = new("TextLabel", {
	Text = "NEW",
	Font = Enum.Font.GothamBold,
	TextSize = 10,
	TextColor3 = C.Text,
	BackgroundColor3 = C.Accent,
	BorderSizePixel = 0,
	Size = UDim2.fromOffset(40, 16),
	Position = UDim2.new(1, -54, 0, 12),
	Parent = E.news,
})
round(8, newChip)

local newsList = new("ScrollingFrame", {
	Name = "List",
	Position = UDim2.new(0, 10, 0, 38),
	Size = UDim2.new(1, -20, 1, -46),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = C.Accent,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	Parent = E.news,
})
new("UIListLayout", {
	Padding = UDim.new(0, 6),
	SortOrder = Enum.SortOrder.LayoutOrder,
	Parent = newsList,
})

for i, news in ipairs(CONFIG.News) do
	local item = panel({
		Size = UDim2.new(1, -6, 0, 50),
		BackgroundColor3 = C.Panel2,
		LayoutOrder = i,
		Parent = newsList,
	}, 8)
	text(news.Date, {
		Position = UDim2.new(0, 10, 0, 6),
		Size = UDim2.new(1, -20, 0, 12),
		Font = Enum.Font.GothamMedium,
		TextSize = 10,
		TextColor3 = C.Accent2,
		Parent = item,
	})
	text(news.Title, {
		Position = UDim2.new(0, 10, 0, 18),
		Size = UDim2.new(1, -20, 0, 16),
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		Parent = item,
	})
	text(news.Text, {
		Position = UDim2.new(0, 10, 0, 33),
		Size = UDim2.new(1, -20, 0, 14),
		TextSize = 11,
		TextColor3 = C.Muted,
		Parent = item,
	})
end

-- Профиль
E.profile = panel({ Name = "Profile", Parent = home }, 12)

E.avatar = new("Frame", {
	Name = "Avatar",
	Size = UDim2.fromOffset(56, 56),
	BackgroundTransparency = 1,
	Parent = E.profile,
})
if IMG.Avatar then
	image(IMG.Avatar, { Size = UDim2.fromScale(1, 1), Parent = E.avatar })
else
	local circ = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.Panel2,
		BorderSizePixel = 0,
		Parent = E.avatar,
	})
	round(28, circ)
	outline(C.Accent, 2, 0, circ)
	text("H", {
		Size = UDim2.fromScale(1, 1),
		Font = Enum.Font.GothamBlack,
		TextSize = 26,
		TextColor3 = C.Accent2,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = circ,
	})
end

E.rows = {}
local profileRows = {
	{ "Статус:", "● Онлайн", C.Green },
	{ "Версия:", CONFIG.Version, C.Text },
	{ "Пользователь:", CONFIG.Plan, C.Text },
}
for i, row in ipairs(profileRows) do
	local y = 14 + (i - 1) * 22
	local lbl = text(row[1], {
		Position = UDim2.new(0, 76, 0, y),
		Size = UDim2.new(0, 84, 0, 18),
		TextSize = 11,
		TextColor3 = C.Muted,
		Parent = E.profile,
	})
	local val = text(row[2], {
		Position = UDim2.new(0, 160, 0, y),
		Size = UDim2.new(1, -166, 0, 18),
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = row[3],
		Parent = E.profile,
	})
	E.rows[i] = { Label = lbl, Value = val }
end

-- Premium: фон-баннер с затемнением слева
E.premium = panel({ Name = "Premium", BackgroundColor3 = C.Panel2, ClipsDescendants = true, Parent = home }, 12)
if IMG.PremiumBg then
	image(IMG.PremiumBg, {
		Size = UDim2.fromScale(1, 1),
		ScaleType = Enum.ScaleType.Crop,
		ImageTransparency = 0.2,
		Parent = E.premium,
	})
end
local shade = new("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(12, 8, 20),
	BorderSizePixel = 0,
	Parent = E.premium,
})
new("UIGradient", {
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(1, 0.65),
	}),
	Rotation = 0,
	Parent = shade,
})
text("Premium Status", {
	Position = UDim2.new(0, 12, 0, 8),
	Size = UDim2.new(1, -24, 0, 18),
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	TextColor3 = C.Accent2,
	Parent = E.premium,
})
text("Откройте все премиум функции", {
	Position = UDim2.new(0, 12, 0, 26),
	Size = UDim2.new(1, -24, 0, 14),
	TextSize = 10,
	TextColor3 = C.Muted,
	Parent = E.premium,
})
local premiumBtn = new("TextButton", {
	Text = "Узнать больше",
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	TextColor3 = C.Text,
	AutoButtonColor = false,
	BackgroundColor3 = C.Accent,
	BorderSizePixel = 0,
	Size = UDim2.fromOffset(110, 22),
	Position = UDim2.new(0, 12, 0, 46),
	Parent = E.premium,
})
round(11, premiumBtn)
local premiumScale = new("UIScale", { Scale = 1, Parent = premiumBtn })
track(premiumBtn.MouseEnter:Connect(function()
	tween(premiumScale, SOFT, { Scale = 1.05 })
end))
track(premiumBtn.MouseLeave:Connect(function()
	tween(premiumScale, SOFT, { Scale = 1 })
end))
track(premiumBtn.MouseButton1Click:Connect(function()
	showPage("Premium")
end))

-- Возможности (знак H вместо точек)
E.features = panel({ Name = "Features", Parent = home }, 12)
text("ВОЗМОЖНОСТИ", {
	Position = UDim2.new(0, 14, 0, 10),
	Size = UDim2.new(1, -28, 0, 18),
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	Parent = E.features,
})

for i, feature in ipairs(CONFIG.Features) do
	local mark
	local isImage = IMG.Mark ~= nil
	if isImage then
		mark = image(IMG.Mark, { Size = UDim2.fromOffset(16, 16), Parent = E.features })
	else
		mark = new("Frame", {
			Size = UDim2.fromOffset(8, 8),
			BackgroundColor3 = C.Accent,
			BorderSizePixel = 0,
			Parent = E.features,
		})
		round(4, mark)
	end
	local lbl = text(feature, {
		Size = UDim2.new(0.5, -50, 0, 20),
		TextSize = 12,
		Parent = E.features,
	})
	E.feats[i] = { Mark = mark, IsImage = isImage, Text = lbl }
end

--==================== OTHER PAGES ====================
for _, name in ipairs(NAV) do
	if name ~= "Home" then
		local page = new("CanvasGroup", {
			Name = name,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Visible = false,
			Parent = inner,
		})
		pages[name] = page
		text("Раздел «" .. name .. "» — в разработке", {
			Size = UDim2.fromScale(1, 1),
			Font = Enum.Font.GothamMedium,
			TextSize = 14,
			TextColor3 = C.Muted,
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = page,
		})
	end
end

--==================== MINI BAR (пилюля «-») ====================
local pill = new("TextButton", {
	Name = "Pill",
	Text = "",
	AutoButtonColor = false,
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, -60),
	Size = UDim2.fromOffset(200, 48),
	BackgroundColor3 = C.Panel,
	BorderSizePixel = 0,
	Visible = false,
	Parent = gui,
})
round(24, pill)
outline(C.Accent, 1.2, 0.3, pill)

local pillCircle = new("Frame", {
	Position = UDim2.fromOffset(6, 6),
	Size = UDim2.fromOffset(36, 36),
	BackgroundColor3 = C.Panel2,
	BorderSizePixel = 0,
	Parent = pill,
})
round(18, pillCircle)
outline(C.Accent, 1.2, 0, pillCircle)
if IMG.Mark then
	image(IMG.Mark, {
		Size = UDim2.fromOffset(24, 24),
		Position = UDim2.fromOffset(6, 6),
		Parent = pillCircle,
	})
else
	text("H", {
		Size = UDim2.fromScale(1, 1),
		Font = Enum.Font.GothamBlack,
		TextSize = 16,
		TextColor3 = C.Accent2,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = pillCircle,
	})
end
text("HISANNO", {
	Position = UDim2.fromOffset(52, 7),
	Size = UDim2.new(1, -60, 0, 18),
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	Parent = pill,
})
text("● Онлайн · " .. CONFIG.Version, {
	Position = UDim2.fromOffset(52, 25),
	Size = UDim2.new(1, -60, 0, 14),
	TextSize = 10,
	TextColor3 = C.Green,
	Parent = pill,
})

--==================== ICON (кнопка «X» → квадратная иконка H) ====================
local collapsedIcon = new("TextButton", {
	Name = "CollapsedIcon",
	Text = "",
	AutoButtonColor = false,
	Position = UDim2.new(0, 14, 0.5, -27),
	Size = UDim2.fromOffset(54, 54),
	BackgroundColor3 = C.Panel,
	BorderSizePixel = 0,
	Visible = false,
	Parent = gui,
})
round(16, collapsedIcon)
outline(C.Accent, 1.5, 0.2, collapsedIcon)
if IMG.Mark then
	image(IMG.Mark, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(34, 34),
		Parent = collapsedIcon,
	})
else
	text("H", {
		Size = UDim2.fromScale(1, 1),
		Font = Enum.Font.GothamBlack,
		TextSize = 24,
		TextColor3 = C.Accent2,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = collapsedIcon,
	})
end

--==================== ADAPTIVE LAYOUT ====================
local function applyLayout()
	local cam = Workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local portrait = vp.Y > vp.X

	-- Масштаб: окно целиком помещается на экране
	local s
	if portrait then
		s = math.min(1.1, (vp.X - 16) / PORT.W, (vp.Y - 16) / PORT.H)
		window.Size = UDim2.fromOffset(PORT.W, PORT.H)
	else
		s = math.min(1.25, (vp.X - 24) / LAND.W, (vp.Y - 24) / LAND.H)
		window.Size = UDim2.fromOffset(LAND.W, LAND.H)
	end
	fitScale = math.max(s, 0.35)
	if window.Visible then
		uiScale.Scale = fitScale
	end

	if portrait then
		-- Телефон (портрет): заголовок сверху, навигация полосой, карточки в столбик
		topbar.Position = UDim2.fromOffset(GAP, GAP)
		topbar.Size = UDim2.new(1, -GAP * 2, 0, PORT.TOP - GAP)
		sidebar.Position = UDim2.fromOffset(GAP, PORT.TOP + GAP)
		sidebar.Size = UDim2.new(1, -GAP * 2, 0, PORT.NAV)
		body.Position = UDim2.fromOffset(0, PORT.TOP + PORT.NAV + GAP * 2)
		body.Size = UDim2.new(1, 0, 1, -(PORT.TOP + PORT.NAV + GAP * 2))

		logoHolder.Visible = false
		placeName.Visible = false
		footCard.Visible = false
		dragHint.Visible = false

		navHolder.Position = UDim2.fromOffset(6, 0)
		navHolder.Size = UDim2.new(1, -12, 1, 0)
		navHolder.ScrollingDirection = Enum.ScrollingDirection.X
		navLayout.FillDirection = Enum.FillDirection.Horizontal
		navLayout.Padding = UDim.new(0, 6)

		E.hero.Position = UDim2.fromOffset(0, 0)
		E.hero.Size = UDim2.new(1, 0, 0, 150)
		E.news.Position = UDim2.fromOffset(0, 162)
		E.news.Size = UDim2.new(1, 0, 0, 230)
		E.profile.Position = UDim2.fromOffset(0, 404)
		E.profile.Size = UDim2.new(0.5, -6, 0, 96)
		E.premium.Position = UDim2.new(0.5, 6, 0, 404)
		E.premium.Size = UDim2.new(0.5, -6, 0, 96)
		E.features.Position = UDim2.fromOffset(0, 512)
		E.features.Size = UDim2.new(1, 0, 0, 136)

		E.avatar.Position = UDim2.fromOffset(8, 26)
		E.avatar.Size = UDim2.fromOffset(44, 44)
		for i, row in ipairs(E.rows) do
			local y = 14 + (i - 1) * 22
			row.Label.Position = UDim2.new(0, 62, 0, y)
			row.Value.Position = UDim2.new(0, 146, 0, y)
			row.Value.Size = UDim2.new(1, -152, 0, 18)
		end
	else
		-- ПК / планшет / телефон (альбом): боковое меню слева
		sidebar.Position = UDim2.fromOffset(GAP, GAP)
		sidebar.Size = UDim2.new(0, LAND.SIDE - GAP * 2, 1, -GAP * 2)
		topbar.Position = UDim2.fromOffset(LAND.SIDE, GAP)
		topbar.Size = UDim2.new(1, -LAND.SIDE - GAP, 0, LAND.TOP - GAP)
		body.Position = UDim2.fromOffset(LAND.SIDE, LAND.TOP)
		body.Size = UDim2.new(1, -LAND.SIDE, 1, -LAND.TOP)

		logoHolder.Visible = true
		placeName.Visible = true
		footCard.Visible = true
		dragHint.Visible = true

		navHolder.Position = UDim2.fromOffset(12, 96)
		navHolder.Size = UDim2.new(1, -24, 1, -96 - 70)
		navHolder.ScrollingDirection = Enum.ScrollingDirection.Y
		navLayout.FillDirection = Enum.FillDirection.Vertical
		navLayout.Padding = UDim.new(0, 8)

		E.hero.Position = UDim2.fromOffset(0, 0)
		E.hero.Size = UDim2.new(1, 0, 0, 120)
		E.news.Position = UDim2.fromOffset(0, 132)
		E.news.Size = UDim2.new(0, 300, 0, 172)
		E.profile.Position = UDim2.fromOffset(312, 132)
		E.profile.Size = UDim2.new(0, 220, 0, 84)
		E.premium.Position = UDim2.fromOffset(312, 228)
		E.premium.Size = UDim2.new(0, 220, 0, 76)
		E.features.Position = UDim2.fromOffset(0, 316)
		E.features.Size = UDim2.new(1, 0, 0, 90)

		E.avatar.Position = UDim2.fromOffset(10, 14)
		E.avatar.Size = UDim2.fromOffset(56, 56)
		for i, row in ipairs(E.rows) do
			local y = 14 + (i - 1) * 22
			row.Label.Position = UDim2.new(0, 76, 0, y)
			row.Value.Position = UDim2.new(0, 160, 0, y)
			row.Value.Size = UDim2.new(1, -166, 0, 18)
		end
	end

	-- Кнопки навигации
	for _, item in pairs(navItems) do
		if portrait then
			item.Button.Size = UDim2.fromOffset(118, 34)
			item.Icon.Visible = false
			item.Label.Position = UDim2.new(0, 0, 0, 0)
			item.Label.Size = UDim2.new(1, 0, 1, 0)
			item.Label.TextXAlignment = Enum.TextXAlignment.Center
			if item.Badge then
				item.Badge.Visible = false
			end
		else
			item.Button.Size = UDim2.new(1, 0, 0, 40)
			item.Icon.Visible = true
			item.Label.Position = UDim2.new(0, 42, 0, 0)
			item.Label.Size = UDim2.new(1, item.Badge and -104 or -56, 1, 0)
			item.Label.TextXAlignment = Enum.TextXAlignment.Left
			if item.Badge then
				item.Badge.Visible = true
			end
		end
	end

	-- Возможности: две колонки (ПК) или один столбик (телефон)
	local featH = portrait and 136 or 90
	for i, feat in ipairs(E.feats) do
		local cs, row = 0, i - 1
		if not portrait then
			cs = ((i - 1) % 2 == 0) and 0 or 0.5
			row = math.floor((i - 1) / 2)
		end
		local y = 38 + row * 24
		if feat.IsImage then
			feat.Mark.Position = UDim2.new(cs, 14, 0, y + 2)
		else
			feat.Mark.Position = UDim2.new(cs, 18, 0, y + 6)
		end
		feat.Text.Position = UDim2.new(cs, 38, 0, y)
		feat.Text.Size = portrait and UDim2.new(1, -52, 0, 20) or UDim2.new(0.5, -50, 0, 20)
	end
	E.features.Size = UDim2.new(1, 0, 0, featH)
end

--==================== STATES & LOGIC ====================
-- "open" — окно, "pill" — пилюля сверху по центру, "icon" — квадратная иконка H
local state = "open"

local function hideWindowAnimated()
	local t = tween(window, FAST, { GroupTransparency = 1 })
	tween(uiScale, FAST, { Scale = fitScale * 0.92 })
	t.Completed:Connect(function()
		if state ~= "open" then
			window.Visible = false
		end
	end)
end

local function setState(newState)
	state = newState
	if newState == "open" then
		window.Visible = true
		window.GroupTransparency = 1
		uiScale.Scale = fitScale * 0.92
		tween(window, FAST, { GroupTransparency = 0 })
		tween(uiScale, FAST, { Scale = fitScale })
		pill.Visible = false
		pill.Position = UDim2.new(0.5, 0, 0, -60)
		collapsedIcon.Visible = false
	elseif newState == "pill" then
		hideWindowAnimated()
		collapsedIcon.Visible = false
		pill.Visible = true
		pill.Position = UDim2.new(0.5, 0, 0, -60)
		tween(pill, FAST, { Position = UDim2.new(0.5, 0, 0, 12) })
	elseif newState == "icon" then
		hideWindowAnimated()
		pill.Visible = false
		collapsedIcon.Visible = true
		collapsedIcon.Size = UDim2.fromOffset(40, 40)
		tween(collapsedIcon, FAST, { Size = UDim2.fromOffset(54, 54) })
	end
end

showPage = function(name)
	if name == currentPage and pages[name] and pages[name].Visible then
		return
	end
	local prev = pages[currentPage]
	if prev then
		prev.Visible = false
	end
	currentPage = name
	titleLabel.Text = name
	for navName in pairs(navItems) do
		setNavActive(navName, navName == name)
	end
	local page = pages[name]
	if page then
		page.Visible = true
		page.GroupTransparency = 1
		page.Position = UDim2.fromOffset(14, 0)
		tween(page, FAST, { GroupTransparency = 0, Position = UDim2.fromOffset(0, 0) })
	end
end

-- Hook up the page, state, and window controls
pages.Home.Visible = true
showPage("Home")

track(btnMin.MouseButton1Click:Connect(function()
	setState("pill")
end))
track(btnClose.MouseButton1Click:Connect(function()
	setState("icon")
end))
track(pill.MouseButton1Click:Connect(function()
	setState("open")
end))
track(collapsedIcon.MouseButton1Click:Connect(function()
	setState("open")
end))

-- Перетаскивание окна за верхнюю панель (мышь и касание)
local dragging = false
local dragStart, startPos

track(topbar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = window.Position
		track(input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end))
	end
end))

track(UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		window.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end))

-- RightShift: открыть / свернуть в иконку (на ПК)
track(UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == CONFIG.ToggleKey then
		if state == "open" then
			setState("icon")
		else
			setState("open")
		end
	end
end))

-- Пересчёт размеров при повороте экрана и смене камеры
local camConn
local function bindCamera()
	if camConn then
		camConn:Disconnect()
	end
	local cam = Workspace.CurrentCamera
	if cam then
		camConn = track(cam:GetPropertyChangedSignal("ViewportSize"):Connect(applyLayout))
	end
	applyLayout()
end
track(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera))
bindCamera()
