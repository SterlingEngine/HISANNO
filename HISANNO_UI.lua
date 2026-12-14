--// HISANNO UI v2.1 — Roblox (Luau)
--// Адаптивный интерфейс: ПК, планшет, телефон (альбомная и портретная ориентация).
--// Показать / скрыть: RightShift. На телефоне — кнопка HISANNO после сворачивания.
--// Интерфейс без функций: кнопки и переключатели подключаются позже.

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

	-- Картинки: "github" — скачиваются из папки assets/ этой ветки и сохраняются через writefile.
	-- Если экзекутор этого не умеет, используются ID Roblox ниже.
	ImageSource = "github",
	GithubRawBase = "https://raw.githubusercontent.com/SterlingEngine/HISANNO/arena/b54cd83a-hisanno/assets/",
	ImageFiles = { Logo = "logo_v2.png", Banner = "banner.png", Avatar = "avatar_v2.png" },

	-- ID картинок (rbxassetid://...). Если картинка не грузится — видна текстовая подпись.
	LogoImage = "rbxassetid://107134074743039",
	BannerImage = "rbxassetid://88496977106953",
	AvatarImage = "rbxassetid://78769200177578",
	-- Иконки вкладок (файлы в assets/, как и картинки выше)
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
}

-- Размеры макета (до масштабирования под экран)
local LAND = { W = 780, H = 480, SIDE = 200, TOP = 46 }
local PORT = { W = 440, H = 800, TOP = 46, NAV = 44 }
local PAD = 14
local GAP = 8 -- отступ карточек от края окна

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
	if CONFIG.ImageSource == "github" then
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
}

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

-- Главное окно (размер и масштаб подстраиваются под экран в applyLayout)
local window = new("Frame", {
	Name = "Window",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(LAND.W, LAND.H),
	BackgroundColor3 = C.BG,
	BorderSizePixel = 0,
	ClipsDescendants = true,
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

--==================== SIDEBAR ====================
local sidebar = new("Frame", {
	Name = "Sidebar",
	BackgroundColor3 = C.Panel,
	BorderSizePixel = 0,
	Parent = window,
})
round(14, sidebar)
outline(Color3.fromRGB(120, 80, 200), 1, 0.5, sidebar)


-- Логотип: текст HISANNO под картинкой (виден, если картинка не загрузилась)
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
	TweenService:Create(item.Button, TweenInfo.new(0.2), {
		BackgroundTransparency = active and 0 or 0.5,
	}):Play()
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

	local iconId = resolveImage(CONFIG.NavIcons[name], nil)
	local icon
	if hasImage(iconId) then
		icon = image(iconId, {
			Size = UDim2.fromOffset(18, 18),
			Position = UDim2.new(0, 14, 0.5, -9),
			ImageColor3 = C.Text,
			Parent = btn,
		})
	else
		icon = text(string.sub(name, 1, 1), {
			Size = UDim2.fromOffset(18, 18),
			Position = UDim2.new(0, 14, 0.5, -9),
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
			Size = UDim2.fromOffset(60, 16),
			Position = UDim2.new(1, -70, 0.5, -8),
			Parent = btn,
		})
		round(8, badge)
	end

	navItems[name] = { Button = btn, Stroke = stroke, Icon = icon, Label = label, Badge = badge }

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
	track(btn.MouseButton1Click:Connect(function()
		showPage(name)
	end))
end

-- Нижний баннер сайдбара (только на ПК / планшете)
local sideFoot = new("Frame", {
	Name = "SideFoot",
	Position = UDim2.new(0, 12, 1, -58),
	Size = UDim2.new(1, -24, 0, 46),
	BackgroundTransparency = 1,
	Parent = sidebar,
})
local footBox = panel({ Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.Panel2, Parent = sideFoot }, 10)
if IMG.Banner then
	image(IMG.Banner, {
		Size = UDim2.fromScale(1, 1),
		ScaleType = Enum.ScaleType.Crop,
		Parent = footBox,
	})
else
	text("HISANNO", {
		Size = UDim2.fromScale(1, 1),
		Font = Enum.Font.GothamBlack,
		TextSize = 18,
		TextColor3 = C.Accent2,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = footBox,
	})
end

--==================== TOPBAR & BODY ====================
local topbar = new("Frame", {
	Name = "TopBar",
	BackgroundColor3 = C.Panel,
	BorderSizePixel = 0,
	Parent = window,
})
round(14, topbar)
outline(Color3.fromRGB(120, 80, 200), 1, 0.5, topbar)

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
	TweenService:Create(btnClose, TweenInfo.new(0.15), { BackgroundColor3 = C.Red }):Play()
end))
track(btnClose.MouseLeave:Connect(function()
	TweenService:Create(btnClose, TweenInfo.new(0.15), { BackgroundColor3 = C.Panel2 }):Play()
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
local home = new("Frame", {
	Name = "Home",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Parent = inner,
})
pages.Home = home

local E = {} -- элементы главной страницы (для раскладки)

-- Баннер (подпись HISANNO видна, если картинка не загрузилась)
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

-- Новости (прокрутка внутри карточки — ничего не выходит за границы)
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

local avatar = new("Frame", {
	Position = UDim2.new(0, 12, 0.5, -28),
	Size = UDim2.fromOffset(56, 56),
	BackgroundColor3 = C.Panel2,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Parent = E.profile,
})
round(28, avatar)
outline(C.Accent, 2, 0, avatar)

if IMG.Avatar then
	image(IMG.Avatar, {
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
		Size = UDim2.new(0, 70, 0, 18),
		TextSize = 11,
		TextColor3 = C.Muted,
		Parent = E.profile,
	})
	text(row[2], {
		Position = UDim2.new(0, 150, 0, y),
		Size = UDim2.new(1, -156, 0, 18),
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = row[3],
		Parent = E.profile,
	})
end

-- Premium
E.premium = panel({ Name = "Premium", BackgroundColor3 = C.Panel2, Parent = home }, 12)
new("UIGradient", {
	Color = ColorSequence.new(Color3.fromRGB(78, 34, 130), Color3.fromRGB(20, 16, 30)),
	Rotation = 20,
	Parent = E.premium,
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
track(premiumBtn.MouseButton1Click:Connect(function()
	showPage("Premium")
end))

-- Возможности
E.features = panel({ Name = "Features", Parent = home }, 12)
text("ВОЗМОЖНОСТИ", {
	Position = UDim2.new(0, 14, 0, 10),
	Size = UDim2.new(1, -28, 0, 18),
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	Parent = E.features,
})

E.feats = {}
for i, feature in ipairs(CONFIG.Features) do
	local dot = new("Frame", {
		Size = UDim2.fromOffset(8, 8),
		BackgroundColor3 = C.Accent,
		BorderSizePixel = 0,
		Parent = E.features,
	})
	round(4, dot)
	local lbl = text(feature, {
		Size = UDim2.new(0.5, -40, 0, 20),
		TextSize = 12,
		Parent = E.features,
	})
	E.feats[i] = { Dot = dot, Text = lbl }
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
	uiScale.Scale = math.max(s, 0.35)

	if portrait then
		-- Телефон (портрет): верх — заголовок, навигация полосой, карточки в столбик
		topbar.Position = UDim2.fromOffset(GAP, GAP)
		topbar.Size = UDim2.new(1, -GAP * 2, 0, PORT.TOP - GAP)
		sidebar.Position = UDim2.fromOffset(GAP, PORT.TOP + GAP)
		sidebar.Size = UDim2.new(1, -GAP * 2, 0, PORT.NAV)
		body.Position = UDim2.fromOffset(0, PORT.TOP + PORT.NAV + GAP * 2)
		body.Size = UDim2.new(1, 0, 1, -(PORT.TOP + PORT.NAV + GAP * 2))

		logoHolder.Visible = false
		placeName.Visible = false
		sideFoot.Visible = false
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
		sideFoot.Visible = true
		dragHint.Visible = true

		navHolder.Position = UDim2.fromOffset(12, 96)
		navHolder.Size = UDim2.new(1, -24, 1, -96 - 70)
		navHolder.ScrollingDirection = Enum.ScrollingDirection.Y
		navLayout.FillDirection = Enum.FillDirection.Vertical
		navLayout.Padding = UDim.new(0, 8)

		E.hero.Position = UDim2.fromOffset(0, 0)
		E.hero.Size = UDim2.new(1, 0, 0, 120)
		E.news.Position = UDim2.fromOffset(0, 132)
		E.news.Size = UDim2.new(0, 330, 0, 172)
		E.profile.Position = UDim2.fromOffset(342, 132)
		E.profile.Size = UDim2.new(0, 210, 0, 84)
		E.premium.Position = UDim2.fromOffset(342, 228)
		E.premium.Size = UDim2.new(0, 210, 0, 76)
		E.features.Position = UDim2.fromOffset(0, 316)
		E.features.Size = UDim2.new(1, 0, 0, 90)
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
			item.Label.Size = UDim2.new(1, item.Badge and -124 or -56, 1, 0)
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
		feat.Dot.Position = UDim2.new(cs, 14, 0, y + 6)
		feat.Text.Position = UDim2.new(cs, 30, 0, y)
		feat.Text.Size = portrait and UDim2.new(1, -44, 0, 20) or UDim2.new(0.5, -40, 0, 20)
	end
	E.features.Size = UDim2.new(1, 0, 0, featH)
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

-- Кнопка восстановления (после сворачивания)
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

track(btnMin.MouseButton1Click:Connect(function()
	setMenuVisible(false)
end))
track(restoreBtn.MouseButton1Click:Connect(function()
	setMenuVisible(true)
end))

local function unload()
	for _, conn in ipairs(connections) do
		conn:Disconnect()
	end
	gui:Destroy()
end
track(btnClose.MouseButton1Click:Connect(unload))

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

-- Показать / скрыть клавишей (на ПК)
track(UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == CONFIG.ToggleKey then
		setMenuVisible(not window.Visible)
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
