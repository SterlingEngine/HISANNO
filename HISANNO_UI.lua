--// HISANNO UI v2.0 — Roblox (Luau)
--// Только интерфейс: кнопки и переключатели подключаются к функциям позже.
--// Показать / скрыть меню: RightShift

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")

local LocalPlayer = Players.LocalPlayer

--==================== НАСТРОЙКИ ====================
local CONFIG = {
	Version = "1.0.0",
	Plan = "Free",
	ToggleKey = Enum.KeyCode.RightShift,

	PlaceName = nil, -- nil = название плейса Roblox подставится автоматически

	-- Вставьте свои ID в формате rbxassetid://... Пока пусто — показывается текст.
	LogoImage = "rbxassetid://107134074743039", -- логотип HISANNO
	BannerImage = "rbxassetid://88496977106953", -- баннер HISANNO
	AvatarImage = "rbxassetid://78769200177578", -- аватар H (пусто = буква H)
	NavIcons = {
		["Home"] = "",
		["Admin Abuse"] = "",
		["Hisanno AI"] = "",
		["Premium"] = "",
		["Misc"] = "",
		["Settings"] = "",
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
}

local WIN_W, WIN_H = 780, 480
local TOP_H, SIDE_W, PAD = 46, 200, 14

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
	outline(Color3.fromRGB(120, 80, 200), 1, 0.6, f)
	return f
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

local function getGuiParent()
	if typeof(gethui) == "function" then
		local ok, ui = pcall(gethui)
		if ok and ui then
			return ui
		end
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

--==================== GUI ====================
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

-- Окно
local window = new("Frame", {
	Name = "Window",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(WIN_W, WIN_H),
	BackgroundColor3 = C.BG,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Parent = gui,
})
round(16, window)
outline(C.Accent, 1.5, 0.2, window)

--==================== SIDEBAR ====================
local sidebar = new("Frame", {
	Name = "Sidebar",
	Size = UDim2.new(0, SIDE_W, 1, 0),
	BackgroundColor3 = C.Panel,
	BorderSizePixel = 0,
	Parent = window,
})

new("Frame", {
	Name = "Divider",
	Position = UDim2.new(1, -1, 0, 0),
	Size = UDim2.new(0, 1, 1, 0),
	BackgroundColor3 = C.Accent,
	BackgroundTransparency = 0.7,
	BorderSizePixel = 0,
	Parent = sidebar,
})

-- Логотип HISANNO
if hasImage(CONFIG.LogoImage) then
	local logoImg = image(CONFIG.LogoImage, {
		Name = "Logo",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 14),
		Size = UDim2.fromOffset(120, 48),
		Parent = sidebar,
	})
	logoImg.Parent = sidebar
else
	text("HISANNO", {
		Name = "Logo",
		Position = UDim2.new(0, 0, 0, 16),
		Size = UDim2.new(1, 0, 0, 44),
		Font = Enum.Font.GothamBlack,
		TextSize = 24,
		TextColor3 = C.Text,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = sidebar,
	})
end

-- Название плейса Roblox (вместо SCRIPT UI)
text(string.upper(getPlaceName()), {
	Name = "PlaceName",
	Position = UDim2.new(0, 12, 0, 66),
	Size = UDim2.new(1, -24, 0, 16),
	Font = Enum.Font.GothamMedium,
	TextSize = 11,
	TextColor3 = C.Muted,
	TextXAlignment = Enum.TextXAlignment.Center,
	Parent = sidebar,
})

-- Навигация
local navItems = {}
local pages = {}
local currentPage = "Home"

local function setNavActive(name, active)
	local item = navItems[name]
	if not item then
		return
	end
	TweenService:Create(item.Button, TweenInfo.new(0.2), {
		BackgroundTransparency = active and 0 or 0.5,
	}):Play()
	item.Stroke.Transparency = active and 0 or 1
end

local showPage -- объявлено ниже

for i, name in ipairs(NAV) do
	local btn = new("TextButton", {
		Name = name,
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = C.Panel2,
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		Size = UDim2.new(1, -24, 0, 40),
		Position = UDim2.new(0, 12, 0, 96 + (i - 1) * 48),
		Parent = sidebar,
	})
	round(10, btn)
	local stroke = outline(C.Accent, 1.5, 1, btn)

	local iconId = CONFIG.NavIcons[name]
	if hasImage(iconId) then
		image(iconId, {
			Size = UDim2.fromOffset(18, 18),
			Position = UDim2.new(0, 14, 0.5, -9),
			ImageColor3 = C.Text,
			Parent = btn,
		})
	else
		text(string.sub(name, 1, 1), {
			Size = UDim2.fromOffset(18, 18),
			Position = UDim2.new(0, 14, 0.5, -9),
			Font = Enum.Font.GothamBold,
			TextSize = 13,
			TextColor3 = C.Accent2,
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = btn,
		})
	end

	text(name, {
		Position = UDim2.new(0, 42, 0, 0),
		Size = UDim2.new(1, -110, 1, 0),
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		Parent = btn,
	})

	if name == "Premium" then
		local badge = new("TextLabel", {
			Text = "PREMIUM",
			Font = Enum.Font.GothamBold,
			TextSize = 9,
			TextColor3 = C.Text,
			BackgroundColor3 = C.Accent,
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(60, 16),
			Position = UDim2.new(1, -70, 0.5, -8),
			Parent = btn,
		})
		round(8, badge)
	end

	navItems[name] = { Button = btn, Stroke = stroke }

	track(btn.MouseEnter:Connect(function()
		if currentPage ~= name then
			TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundTransparency = 0.25 }):Play()
		end
	end))
	track(btn.MouseLeave:Connect(function()
		if currentPage ~= name then
			TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundTransparency = 0.5 }):Play()
		end
	end))
	btn.MouseButton1Click:Connect(function()
		showPage(name)
	end)
end

-- Нижняя часть сайдбара: баннер HISANNO
local sideFoot = new("Frame", {
	Name = "SideFoot",
	Position = UDim2.new(0, 12, 1, -58),
	Size = UDim2.new(1, -24, 0, 46),
	BackgroundTransparency = 1,
	Parent = sidebar,
})
if hasImage(CONFIG.BannerImage) then
	image(CONFIG.BannerImage, {
		Size = UDim2.fromScale(1, 1),
		ScaleType = Enum.ScaleType.Crop,
		Parent = sideFoot,
	})
	round(10, sideFoot)
else
	local footBox = panel({ Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.Panel2, Parent = sideFoot }, 10)
	text("HISANNO", {
		Size = UDim2.fromScale(1, 1),
		Font = Enum.Font.GothamBlack,
		TextSize = 18,
		TextColor3 = C.Accent2,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = footBox,
	})
end

--==================== MAIN ====================
local main = new("Frame", {
	Name = "Main",
	Position = UDim2.new(0, SIDE_W, 0, 0),
	Size = UDim2.new(1, -SIDE_W, 1, 0),
	BackgroundTransparency = 1,
	Parent = window,
})

-- Верхняя панель (за неё можно тащить окно)
local topbar = new("Frame", {
	Name = "TopBar",
	Size = UDim2.new(1, 0, 0, TOP_H),
	BackgroundColor3 = C.Panel,
	BorderSizePixel = 0,
	Parent = main,
})

local titleLabel = text("Home", {
	Name = "Title",
	Position = UDim2.new(0, 16, 0, 0),
	Size = UDim2.new(0, 220, 1, 0),
	Font = Enum.Font.GothamBold,
	TextSize = 16,
	Parent = topbar,
})

text("Перетащите окно", {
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
	TweenService:Create(btnClose, TweenInfo.new(0.15), { BackgroundColor3 = C.Red }):Play()
end))
track(btnClose.MouseLeave:Connect(function()
	TweenService:Create(btnClose, TweenInfo.new(0.15), { BackgroundColor3 = C.Panel2 }):Play()
end))

-- Тело окна
local body = new("Frame", {
	Name = "Body",
	Position = UDim2.new(0, 0, 0, TOP_H),
	Size = UDim2.new(1, 0, 1, -TOP_H),
	BackgroundTransparency = 1,
	Parent = main,
})

local inner = new("Frame", {
	Name = "Inner",
	Position = UDim2.fromOffset(PAD, PAD),
	Size = UDim2.new(1, -PAD * 2, 1, -PAD * 2),
	BackgroundTransparency = 1,
	Parent = body,
})

--==================== PAGE: HOME ====================
local home = new("Frame", {
	Name = "Home",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Parent = inner,
})
pages.Home = home

-- Баннер
local hero = panel({
	Name = "Hero",
	Size = UDim2.new(1, 0, 0, 120),
	BackgroundColor3 = C.Panel2,
	ClipsDescendants = true,
	Parent = home,
}, 14)

if hasImage(CONFIG.BannerImage) then
	image(CONFIG.BannerImage, {
		Size = UDim2.fromScale(1, 1),
		ScaleType = Enum.ScaleType.Crop,
		Parent = hero,
	})
else
	text("HISANNO", {
		Size = UDim2.fromScale(1, 1),
		Font = Enum.Font.GothamBlack,
		TextSize = 44,
		TextColor3 = C.Accent2,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = hero,
	})
end

-- Новости (внутри ScrollingFrame — не выходят за границы карточки)
local newsCard = panel({
	Name = "News",
	Position = UDim2.new(0, 0, 0, 132),
	Size = UDim2.new(0, 330, 0, 172),
	Parent = home,
}, 12)

text("НОВОСТИ И ОБНОВЛЕНИЯ", {
	Position = UDim2.new(0, 14, 0, 10),
	Size = UDim2.new(1, -90, 0, 20),
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	Parent = newsCard,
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
	Parent = newsCard,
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
	Parent = newsCard,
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
local profile = panel({
	Name = "Profile",
	Position = UDim2.new(0, 342, 0, 132),
	Size = UDim2.new(0, 210, 0, 84),
	Parent = home,
}, 12)

local avatar = new("Frame", {
	Position = UDim2.new(0, 12, 0.5, -28),
	Size = UDim2.fromOffset(56, 56),
	BackgroundColor3 = C.Panel2,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Parent = profile,
})
round(28, avatar)
outline(C.Accent, 2, 0, avatar)

if hasImage(CONFIG.AvatarImage) then
	image(CONFIG.AvatarImage, {
		Size = UDim2.new(1, -8, 1, -8),
		Position = UDim2.fromOffset(4, 4),
		Parent = avatar,
	})
else
	text("H", {
		Size = UDim2.fromScale(1, 1),
		Font = Enum.Font.GothamBlack,
		TextSize = 26,
		TextColor3 = C.Accent2,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = avatar,
	})
end

local profileRows = {
	{ "Статус:", "● Онлайн", C.Green },
	{ "Версия:", CONFIG.Version, C.Text },
	{ "Пользователь:", CONFIG.Plan, C.Text },
}
for i, row in ipairs(profileRows) do
	local y = 14 + (i - 1) * 22
	text(row[1], {
		Position = UDim2.new(0, 78, 0, y),
		Size = UDim2.new(0, 74, 0, 18),
		TextSize = 11,
		TextColor3 = C.Muted,
		Parent = profile,
	})
	text(row[2], {
		Position = UDim2.new(0, 152, 0, y),
		Size = UDim2.new(0, 50, 0, 18),
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = row[3],
		Parent = profile,
	})
end

-- Premium
local premium = panel({
	Name = "Premium",
	Position = UDim2.new(0, 342, 0, 228),
	Size = UDim2.new(0, 210, 0, 76),
	BackgroundColor3 = C.Panel2,
	Parent = home,
}, 12)

new("UIGradient", {
	Color = ColorSequence.new(Color3.fromRGB(78, 34, 130), Color3.fromRGB(20, 16, 30)),
	Rotation = 20,
	Parent = premium,
})

text("Premium Status", {
	Position = UDim2.new(0, 12, 0, 8),
	Size = UDim2.new(1, -24, 0, 18),
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	TextColor3 = C.Accent2,
	Parent = premium,
})
text("Откройте все премиум функции", {
	Position = UDim2.new(0, 12, 0, 26),
	Size = UDim2.new(1, -24, 0, 14),
	TextSize = 10,
	TextColor3 = C.Muted,
	Parent = premium,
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
	Parent = premium,
})
round(11, premiumBtn)
track(premiumBtn.MouseButton1Click:Connect(function()
	showPage("Premium")
end))

-- Возможности
local features = panel({
	Name = "Features",
	Position = UDim2.new(0, 0, 0, 316),
	Size = UDim2.new(1, 0, 0, 90),
	Parent = home,
}, 12)

text("ВОЗМОЖНОСТИ", {
	Position = UDim2.new(0, 14, 0, 10),
	Size = UDim2.new(1, -28, 0, 18),
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	Parent = features,
})

for i, feature in ipairs(CONFIG.Features) do
	local col = (i - 1) % 2
	local rowIndex = math.floor((i - 1) / 2)
	local x = 14 + col * 268
	local y = 38 + rowIndex * 24

	local dot = new("Frame", {
		Position = UDim2.new(0, x, 0, y + 6),
		Size = UDim2.fromOffset(8, 8),
		BackgroundColor3 = C.Accent,
		BorderSizePixel = 0,
		Parent = features,
	})
	round(4, dot)

	text(feature, {
		Position = UDim2.new(0, x + 16, 0, y),
		Size = UDim2.new(0, 230, 0, 20),
		TextSize = 12,
		Parent = features,
	})
end

--==================== OTHER PAGES ====================
for _, name in ipairs(NAV) do
	if name ~= "Home" then
		local page = new("Frame", {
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

--==================== LOGIC ====================
showPage = function(name)
	currentPage = name
	for pageName, page in pairs(pages) do
		page.Visible = (pageName == name)
	end
	titleLabel.Text = name
	for navName in pairs(navItems) do
		setNavActive(navName, navName == name)
	end
end
showPage("Home")

-- Восстановление окна после сворачивания
local restoreBtn = new("TextButton", {
	Name = "Restore",
	Text = "HISANNO",
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	TextColor3 = C.Text,
	AutoButtonColor = false,
	BackgroundColor3 = C.Panel,
	BorderSizePixel = 0,
	Size = UDim2.fromOffset(110, 30),
	Position = UDim2.new(0, 16, 0, 16),
	Visible = false,
	Parent = gui,
})
round(8, restoreBtn)
outline(C.Accent, 1, 0.3, restoreBtn)

local function setMenuVisible(state)
	window.Visible = state
	restoreBtn.Visible = not state
end

btnMin.MouseButton1Click:Connect(function()
	setMenuVisible(false)
end)
restoreBtn.MouseButton1Click:Connect(function()
	setMenuVisible(true)
end)

local function unload()
	for _, conn in ipairs(connections) do
		conn:Disconnect()
	end
	gui:Destroy()
end
btnClose.MouseButton1Click:Connect(unload)

-- Перетаскивание окна за верхнюю панель
local dragging = false
local dragStart, startPos

topbar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = window.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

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

-- Показать / скрыть клавишей
track(UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == CONFIG.ToggleKey then
		setMenuVisible(not window.Visible)
	end
end))
