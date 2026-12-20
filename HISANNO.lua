local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")
local GuiService = game:GetService("GuiService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera

local Config = {
	Name = "HISANNO",
	PlaceFallback = "SAB RNG",
	DiscordUrl = "https://discord.gg/qDYTj6ykD",
	AssetBaseUrl = "https://raw.githubusercontent.com/SterlingEngine/HISANNO/main/assets/",
	CacheFolder = "HISANNO",
}

local Palette = {
	Background = Color3.fromRGB(10, 10, 13),
	Card = Color3.fromRGB(17, 17, 21),
	Inner = Color3.fromRGB(22, 22, 27),
	Stroke = Color3.fromRGB(48, 48, 56),
	Text = Color3.fromRGB(245, 245, 248),
	Muted = Color3.fromRGB(157, 157, 167),
	Selected = Color3.fromRGB(38, 38, 45),
}

local function Create(ClassName, Properties, Parent)
	local Object = Instance.new(ClassName)
	for Key, Value in pairs(Properties) do
		Object[Key] = Value
	end
	Object.Parent = Parent
	return Object
end

local function Corner(Parent, Radius)
	return Create("UICorner", { CornerRadius = UDim.new(0, Radius) }, Parent)
end

local function Outline(Parent, Transparency)
	return Create("UIStroke", {
		Color = Palette.Stroke,
		Thickness = 1,
		Transparency = Transparency or 0.25,
	}, Parent)
end

local function Text(Parent, Value, Properties)
	local Defaults = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Font = Enum.Font.Gotham,
		Text = Value,
		TextColor3 = Palette.Text,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
	}
	for Key, Value2 in pairs(Properties or {}) do
		Defaults[Key] = Value2
	end
	return Create("TextLabel", Defaults, Parent)
end

local function Button(Parent, Properties)
	local Defaults = {
		BackgroundColor3 = Palette.Card,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = Enum.Font.Gotham,
		Text = "",
		TextColor3 = Palette.Text,
	}
	for Key, Value in pairs(Properties or {}) do
		Defaults[Key] = Value
	end
	return Create("TextButton", Defaults, Parent)
end

local function Download(Url)
	local HttpRequest = request or http_request
	if type(HttpRequest) ~= "function" and type(syn) == "table" then
		HttpRequest = syn.request
	end
	if type(HttpRequest) == "function" then
		local Success, Response = pcall(HttpRequest, { Url = Url, Method = "GET" })
		if Success and type(Response) == "table" then
			local Status = tonumber(Response.StatusCode or Response.Status or 200)
			local Body = Response.Body or Response.body
			if Status and Status >= 200 and Status < 300 and type(Body) == "string" and #Body > 0 then
				return Body
			end
		elseif Success and type(Response) == "string" and #Response > 0 then
			return Response
		end
	end
	local Success, Body = pcall(function()
		return game:HttpGet(Url)
	end)
	if Success and type(Body) == "string" and #Body > 0 then
		return Body
	end
	return nil
end

local function LoadImage(FileName)
	local Path = Config.CacheFolder .. "/assets/" .. FileName
	if type(makefolder) == "function" then
		pcall(makefolder, Config.CacheFolder)
		pcall(makefolder, Config.CacheFolder .. "/assets")
	end
	local Body = Download(Config.AssetBaseUrl .. FileName)
	if Body and type(writefile) == "function" then
		pcall(writefile, Path, Body)
	end
	local Loader = getcustomasset or getsynasset
	if type(Loader) ~= "function" then
		return ""
	end
	for _, Candidate in ipairs({ Path, "assets/" .. FileName }) do
		local Success, Image = pcall(Loader, Candidate)
		if Success and type(Image) == "string" and Image ~= "" then
			return Image
		end
	end
	return ""
end

local Images = {
	Menu = LoadImage("menu.png"),
	Pill = LoadImage("pill.png"),
	Logo = LoadImage("logo.png"),
	Brand = LoadImage("brand.png"),
	Banner = LoadImage("banner.png"),
	Server = LoadImage("server.png"),
	Discord = LoadImage("discord.png"),
}

local ScreenGui = Create("ScreenGui", {
	Name = "HISANNO",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 999,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)

local StartTime = tick()
local PlaceName = Config.PlaceFallback
local CurrentPage = "Home"
local CurrentState = "open"
local CompactLayout = false
local MobileTabs = {}
local MobileValues = {}

local function OpenDiscord()
	if type(setclipboard) == "function" then
		pcall(setclipboard, Config.DiscordUrl)
	end
	pcall(function()
		GuiService:OpenBrowserWindow(Config.DiscordUrl)
	end)
end

local Desktop = Create("Frame", {
	Name = "DesktopMenu",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 5, 0.5, 17),
	Size = UDim2.new(0, 1480, 0, 802),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = false,
}, ScreenGui)
local DesktopScale = Create("UIScale", { Scale = 1 }, Desktop)
local DesktopImage = Create("ImageLabel", {
	Name = "ReferenceMenu",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Image = Images.Menu,
	ScaleType = Enum.ScaleType.Fit,
	ZIndex = 1,
}, Desktop)

local function DesktopHit(Name, Position, Size)
	return Button(Desktop, {
		Name = Name,
		Position = Position,
		Size = Size,
		BackgroundTransparency = 1,
		TextTransparency = 1,
		ZIndex = 20,
	})
end

local PageOverlay = Create("Frame", {
	Name = "PageOverlay",
	Position = UDim2.new(0, 375, 0, 82),
	Size = UDim2.new(1, -397, 1, -158),
	BackgroundColor3 = Palette.Background,
	BackgroundTransparency = 0.025,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 10,
}, Desktop)
Corner(PageOverlay, 18)
Outline(PageOverlay, 0.25)
local DesktopPageTitle = Text(PageOverlay, "", {
	Position = UDim2.new(0, 34, 0, 26),
	Size = UDim2.new(1, -68, 0, 34),
	Font = Enum.Font.GothamBold,
	TextSize = 22,
	ZIndex = 11,
})
Text(PageOverlay, "HISANNO", {
	Position = UDim2.new(0, 34, 0, 68),
	Size = UDim2.new(1, -68, 0, 22),
	TextColor3 = Palette.Muted,
	TextSize = 13,
	ZIndex = 11,
})

local DesktopTabs = {
	{ "Home", 20, 220, 330, 60 },
	{ "Admin Abuse", 20, 282, 330, 57 },
	{ "Misc", 20, 340, 330, 58 },
	{ "Windows", 20, 442, 330, 55 },
	{ "Server", 20, 498, 330, 55 },
	{ "Console", 20, 554, 330, 57 },
	{ "Settings", 20, 626, 330, 61 },
}

for _, Item in ipairs(DesktopTabs) do
	local Name = Item[1]
	local Tab = DesktopHit("Tab_" .. Name, UDim2.new(0, Item[2], 0, Item[3]), UDim2.new(0, Item[4], 0, Item[5]))
	Tab.Activated:Connect(function()
		CurrentPage = Name
		PageOverlay.Visible = Name ~= "Home"
		DesktopPageTitle.Text = Name
	end)
end

local DesktopSearchCover = Create("Frame", {
	Name = "SearchFocusBackground",
	Position = UDim2.new(0, 888, 0, 14),
	Size = UDim2.new(0, 334, 0, 58),
	BackgroundColor3 = Color3.fromRGB(18, 18, 22),
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 20,
}, Desktop)
Corner(DesktopSearchCover, 29)
Outline(DesktopSearchCover, 0.25)
Text(DesktopSearchCover, "⌕", {
	Position = UDim2.new(0, 15, 0, 0),
	Size = UDim2.new(0, 38, 1, 0),
	Font = Enum.Font.Gotham,
	TextSize = 24,
	TextXAlignment = Enum.TextXAlignment.Center,
	ZIndex = 21,
})

local DesktopSearch = Create("TextBox", {
	Name = "SearchInput",
	Position = UDim2.new(0, 888, 0, 14),
	Size = UDim2.new(0, 334, 0, 58),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Font = Enum.Font.Gotham,
	Text = "",
	TextColor3 = Palette.Text,
	TextSize = 16,
	PlaceholderText = "",
	ClearTextOnFocus = false,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 21,
}, Desktop)
Create("UIPadding", {
	PaddingLeft = UDim.new(0, 68),
	PaddingRight = UDim.new(0, 12),
}, DesktopSearch)

local DesktopMinimize = DesktopHit("Minimize", UDim2.new(0, 1317, 0, 14), UDim2.new(0, 58, 0, 58))
local DesktopClose = DesktopHit("Close", UDim2.new(0, 1395, 0, 14), UDim2.new(0, 60, 0, 58))
local DesktopBell = DesktopHit("Notifications", UDim2.new(0, 1238, 0, 14), UDim2.new(0, 58, 0, 58))
local DesktopDiscordLeft = DesktopHit("DiscordSidebar", UDim2.new(0, 20, 0, 705), UDim2.new(0, 332, 0, 80))
local DesktopDiscordJoin = DesktopHit("DiscordJoin", UDim2.new(0, 1004, 0, 641), UDim2.new(0, 444, 0, 73))

local function BuildMobileInfo(Parent)
	local Card = Create("Frame", {
		Name = "InformationCard",
		Size = UDim2.new(1, 0, 0, 216),
		BackgroundColor3 = Palette.Card,
		BorderSizePixel = 0,
	}, Parent)
	Corner(Card, 16)
	Outline(Card, 0.3)
	Text(Card, "Information", {
		Position = UDim2.new(0, 16, 0, 8),
		Size = UDim2.new(1, -32, 0, 30),
		Font = Enum.Font.GothamBold,
		TextSize = 17,
	})
	local Rows = {
		{ "Game", function() return PlaceName end },
		{ "Players", function() return tostring(#Players:GetPlayers()) .. " / " .. tostring(Players.MaxPlayers) end },
		{ "Uptime", function()
			local Elapsed = math.floor(tick() - StartTime)
			return tostring(math.floor(Elapsed / 3600)) .. "h " .. tostring(math.floor((Elapsed % 3600) / 60)) .. "m"
		end },
		{ "Server", function() return game.JobId ~= "" and string.sub(game.JobId, 1, 8) .. "..." or "Unknown" end },
	}
	for Index, Row in ipairs(Rows) do
		local Y = 43 + (Index - 1) * 40
		Text(Card, Row[1], {
			Position = UDim2.new(0, 16, 0, Y),
			Size = UDim2.new(0.48, 0, 0, 34),
			TextColor3 = Palette.Muted,
			TextSize = 14,
		})
		local Value = Text(Card, Row[2](), {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -16, 0, Y),
			Size = UDim2.new(0.48, 0, 0, 34),
			Font = Enum.Font.GothamMedium,
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Right,
		})
		MobileValues[Row[1]] = { Value = Value, Get = Row[2] }
		if Index < #Rows then
			Create("Frame", {
				Position = UDim2.new(0, 16, 0, Y + 38),
				Size = UDim2.new(1, -32, 0, 1),
				BackgroundColor3 = Palette.Stroke,
				BackgroundTransparency = 0.55,
				BorderSizePixel = 0,
			}, Card)
		end
	end
	return Card
end

local Mobile = Create("Frame", {
	Name = "MobileMenu",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.new(0, 360, 0, 800),
	BackgroundColor3 = Palette.Background,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Visible = false,
}, ScreenGui)
Corner(Mobile, 20)
Outline(Mobile, 0.18)

local MobileBrand = Create("ImageLabel", {
	Name = "Brand",
	Position = UDim2.new(0, 10, 0, 4),
	Size = UDim2.new(0, 146, 0, 61),
	BackgroundTransparency = 1,
	Image = Images.Brand,
	ScaleType = Enum.ScaleType.Fit,
}, Mobile)

local MobileMinimize = Button(Mobile, {
	Name = "Minimize",
	Position = UDim2.new(1, -94, 0, 12),
	Size = UDim2.new(0, 38, 0, 38),
	BackgroundColor3 = Palette.Card,
	Text = "−",
	TextSize = 23,
	ZIndex = 5,
})
Corner(MobileMinimize, 11)
Outline(MobileMinimize, 0.3)

local MobileClose = Button(Mobile, {
	Name = "Close",
	Position = UDim2.new(1, -48, 0, 12),
	Size = UDim2.new(0, 38, 0, 38),
	BackgroundColor3 = Palette.Card,
	Text = "×",
	TextSize = 23,
	ZIndex = 5,
})
Corner(MobileClose, 11)
Outline(MobileClose, 0.3)

local MobileSearch = Create("TextBox", {
	Name = "Search",
	Position = UDim2.new(0, 12, 0, 70),
	Size = UDim2.new(1, -24, 0, 40),
	BackgroundColor3 = Palette.Card,
	BorderSizePixel = 0,
	Font = Enum.Font.Gotham,
	Text = "",
	TextColor3 = Palette.Text,
	TextSize = 14,
	PlaceholderText = "Search...",
	PlaceholderColor3 = Palette.Muted,
	ClearTextOnFocus = false,
	TextXAlignment = Enum.TextXAlignment.Left,
}, Mobile)
Corner(MobileSearch, 20)
Outline(MobileSearch, 0.35)
Create("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 12) }, MobileSearch)

local MobileBanner = Create("ImageLabel", {
	Name = "WelcomeBanner",
	Position = UDim2.new(0, 12, 0, 120),
	Size = UDim2.new(1, -24, 0, 96),
	BackgroundColor3 = Palette.Card,
	BorderSizePixel = 0,
	Image = Images.Banner,
	ScaleType = Enum.ScaleType.Fit,
	ClipsDescendants = true,
}, Mobile)
Corner(MobileBanner, 16)
Outline(MobileBanner, 0.25)

local MobileNav = Create("ScrollingFrame", {
	Name = "Navigation",
	Position = UDim2.new(0, 12, 0, 226),
	Size = UDim2.new(1, -24, 0, 40),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 0,
	ScrollingDirection = Enum.ScrollingDirection.X,
	AutomaticCanvasSize = Enum.AutomaticSize.X,
	CanvasSize = UDim2.new(0, 0, 0, 0),
}, Mobile)
local MobileNavLayout = Create("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	Padding = UDim.new(0, 7),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, MobileNav)
Create("UIPadding", { PaddingRight = UDim.new(0, 6) }, MobileNav)

local MobileContent = Create("ScrollingFrame", {
	Name = "Content",
	Position = UDim2.new(0, 12, 0, 274),
	Size = UDim2.new(1, -24, 1, -286),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = Palette.Stroke,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(0, 0, 0, 0),
}, Mobile)
local MobileContentLayout = Create("UIListLayout", {
	Padding = UDim.new(0, 12),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, MobileContent)
Create("UIPadding", {
	PaddingBottom = UDim.new(0, 10),
	PaddingRight = UDim.new(0, 5),
}, MobileContent)

local MobileHome = Create("Frame", {
	Name = "HomePage",
	Size = UDim2.new(1, -5, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	LayoutOrder = 1,
}, MobileContent)
Create("UIListLayout", {
	Padding = UDim.new(0, 12),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, MobileHome)

BuildMobileInfo(MobileHome)

local MobileServer = Create("Frame", {
	Name = "ServerCard",
	Size = UDim2.new(1, 0, 0, 190),
	BackgroundColor3 = Palette.Card,
	BorderSizePixel = 0,
	LayoutOrder = 2,
}, MobileHome)
Corner(MobileServer, 16)
Outline(MobileServer, 0.3)
Text(MobileServer, "Server Info", {
	Position = UDim2.new(0, 16, 0, 8),
	Size = UDim2.new(1, -32, 0, 29),
	Font = Enum.Font.GothamBold,
	TextSize = 17,
})
local MobileServerPreview = Create("ImageLabel", {
	Name = "ServerPreview",
	Position = UDim2.new(0, 12, 0, 42),
	Size = UDim2.new(1, -24, 0, 108),
	BackgroundColor3 = Palette.Inner,
	BorderSizePixel = 0,
	Image = Images.Server,
	ScaleType = Enum.ScaleType.Fit,
}, MobileServer)
Corner(MobileServerPreview, 12)

local MobileJoin = Button(MobileServer, {
	Name = "JoinDiscord",
	Position = UDim2.new(0, 12, 1, -52),
	Size = UDim2.new(1, -24, 0, 40),
	BackgroundColor3 = Palette.Inner,
	Text = "Join Discord",
	Font = Enum.Font.GothamBold,
	TextSize = 14,
})
Corner(MobileJoin, 12)
Outline(MobileJoin, 0.35)
if Images.Discord ~= "" then
	Create("ImageLabel", {
		Position = UDim2.new(0, 13, 0.5, -10),
		Size = UDim2.new(0, 26, 0, 20),
		BackgroundTransparency = 1,
		Image = Images.Discord,
		ScaleType = Enum.ScaleType.Fit,
	}, MobileJoin)
end

local MobileFooter = Create("Frame", {
	Name = "Footer",
	Size = UDim2.new(1, -5, 0, 38),
	BackgroundColor3 = Palette.Card,
	BorderSizePixel = 0,
	LayoutOrder = 3,
}, MobileHome)
Corner(MobileFooter, 12)
Outline(MobileFooter, 0.35)
Text(MobileFooter, "HISANNO  |  SAB RNG", {
	Position = UDim2.new(0, 14, 0, 0),
	Size = UDim2.new(1, -28, 1, 0),
	Font = Enum.Font.Gotham,
	TextColor3 = Palette.Muted,
	TextSize = 12,
})

local MobilePlaceholder = Create("Frame", {
	Name = "Page",
	Size = UDim2.new(1, -5, 0, 190),
	BackgroundColor3 = Palette.Card,
	BorderSizePixel = 0,
	Visible = false,
	LayoutOrder = 2,
}, MobileContent)
Corner(MobilePlaceholder, 16)
Outline(MobilePlaceholder, 0.3)
local MobilePageTitle = Text(MobilePlaceholder, "", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.new(1, -30, 0, 34),
	Font = Enum.Font.GothamBold,
	TextSize = 19,
	TextXAlignment = Enum.TextXAlignment.Center,
})

local MobilePageNames = { "Home", "Admin Abuse", "Misc", "Windows", "Server", "Console", "Settings" }
local function SelectPage(Name)
	CurrentPage = Name
	PageOverlay.Visible = Name ~= "Home"
	DesktopPageTitle.Text = Name
	MobileHome.Visible = Name == "Home"
	MobilePlaceholder.Visible = Name ~= "Home"
	MobilePageTitle.Text = Name
	for TabName, Tab in pairs(MobileTabs) do
		local Selected = TabName == Name
		Tab.BackgroundColor3 = Selected and Palette.Selected or Palette.Card
		Tab.TextColor3 = Selected and Palette.Text or Palette.Muted
	end
end

for Index, Name in ipairs(MobilePageNames) do
	local Tab = Button(MobileNav, {
		Name = "Tab_" .. Name,
		Size = UDim2.new(0, Name == "Admin Abuse" and 108 or 84, 0, 36),
		BackgroundColor3 = Name == "Home" and Palette.Selected or Palette.Card,
		Text = Name,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = Name == "Home" and Palette.Text or Palette.Muted,
		LayoutOrder = Index,
	})
	Corner(Tab, 11)
	MobileTabs[Name] = Tab
	Tab.Activated:Connect(function()
		SelectPage(Name)
		MobileContent.CanvasPosition = Vector2.new(0, 0)
	end)
end

local Pill = Create("ImageButton", {
	Name = "Pill",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.new(0, 1984, 0, 430),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	AutoButtonColor = false,
	Image = Images.Pill,
	ScaleType = Enum.ScaleType.Fit,
	Visible = false,
}, ScreenGui)
local PillScale = Create("UIScale", { Scale = 0.72 }, Pill)
local PillDiscord = Button(Pill, {
	Name = "PillDiscord",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -16, 0, 0),
	Size = UDim2.new(0.17, 0, 1, 0),
	BackgroundTransparency = 1,
	TextTransparency = 1,
	ZIndex = 3,
})

local IconButton = Create("ImageButton", {
	Name = "HIcon",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.new(0, 78, 0, 78),
	BackgroundColor3 = Palette.Background,
	BorderSizePixel = 0,
	AutoButtonColor = false,
	Image = Images.Logo,
	ScaleType = Enum.ScaleType.Fit,
	Visible = false,
}, ScreenGui)
Corner(IconButton, 19)
Outline(IconButton, 0.15)

local function SetState(State)
	CurrentState = State
	if State ~= "open" then
		DesktopSearchCover.Visible = false
		DesktopSearch:ReleaseFocus()
	end
	Desktop.Visible = State == "open" and not CompactLayout
	Mobile.Visible = State == "open" and CompactLayout
	Pill.Visible = State == "pill"
	IconButton.Visible = State == "icon"
	if State == "open" then
		SelectPage(CurrentPage)
	end
end

DesktopMinimize.Activated:Connect(function()
	SetState("pill")
end)
DesktopClose.Activated:Connect(function()
	SetState("icon")
end)
MobileMinimize.Activated:Connect(function()
	SetState("pill")
end)
MobileClose.Activated:Connect(function()
	SetState("icon")
end)
Pill.Activated:Connect(function()
	SetState("open")
end)
PillDiscord.Activated:Connect(OpenDiscord)
IconButton.Activated:Connect(function()
	SetState("open")
end)
DesktopDiscordLeft.Activated:Connect(OpenDiscord)
DesktopDiscordJoin.Activated:Connect(OpenDiscord)
MobileJoin.Activated:Connect(OpenDiscord)

local function UpdateData()
	for _, Entry in pairs(MobileValues) do
		Entry.Value.Text = Entry.Get()
	end
end

local function UpdateLayout()
	Camera = workspace.CurrentCamera
	if not Camera then
		return
	end
	local Viewport = Camera.ViewportSize
	local Width = Viewport.X
	local Height = Viewport.Y
	CompactLayout = Width < 640 or Width < Height * 1.45

	local DesktopFit = math.min((Width * 0.885) / 1480, (Height * 0.852) / 802, 1.25)
	DesktopScale.Scale = math.max(0.2, DesktopFit)

	local MobileWidth = math.max(280, math.min(620, Width - 20))
	local MobileHeight = math.max(300, Height - 20)
	Mobile.Size = UDim2.new(0, MobileWidth, 0, MobileHeight)
	local BannerWidth = MobileWidth - 24
	local BannerHeight = math.floor(BannerWidth * 308 / 1085)
	MobileBanner.Size = UDim2.new(1, -24, 0, BannerHeight)
	MobileNav.Position = UDim2.new(0, 12, 0, 120 + BannerHeight + 10)
	MobileContent.Position = UDim2.new(0, 12, 0, 120 + BannerHeight + 58)
	MobileContent.Size = UDim2.new(1, -24, 1, -(120 + BannerHeight + 70))
	local PreviewWidth = MobileWidth - 48
	local PreviewHeight = math.floor(PreviewWidth * 149 / 439)
	MobileServerPreview.Size = UDim2.new(1, -24, 0, PreviewHeight)
	MobileJoin.Position = UDim2.new(0, 12, 0, 52 + PreviewHeight + 8)
	MobileServer.Size = UDim2.new(1, -5, 0, 52 + PreviewHeight + 56)

	local FitPill = math.min((Width - 24) / 1984, (Height - 24) / 430, 0.72)
	PillScale.Scale = math.max(0.12, FitPill)
	local IconSize = math.max(54, math.min(88, Width - 32, Height - 32))
	IconButton.Size = UDim2.new(0, IconSize, 0, IconSize)

	Desktop.Visible = CurrentState == "open" and not CompactLayout
	Mobile.Visible = CurrentState == "open" and CompactLayout
end

DesktopSearch.Focused:Connect(function()
	DesktopSearchCover.Visible = true
end)

DesktopSearch.FocusLost:Connect(function()
	if DesktopSearch.Text ~= "" then
		for _, Item in ipairs(DesktopTabs) do
			if string.find(string.lower(Item[1]), string.lower(DesktopSearch.Text), 1, true) then
				SelectPage(Item[1])
				break
			end
		end
		DesktopSearch.Text = ""
	end
	DesktopSearchCover.Visible = false
end)

MobileSearch:GetPropertyChangedSignal("Text"):Connect(function()
	local Query = string.lower(MobileSearch.Text)
	for Name, Tab in pairs(MobileTabs) do
		Tab.Visible = Query == "" or string.find(string.lower(Name), Query, 1, true) ~= nil
	end
end)

SelectPage("Home")
UpdateLayout()
UpdateData()
SetState("open")

task.spawn(function()
	local Success, ProductInfo = pcall(function()
		return MarketplaceService:GetProductInfo(game.PlaceId)
	end)
	if Success and ProductInfo and type(ProductInfo.Name) == "string" and ProductInfo.Name ~= "" then
		PlaceName = ProductInfo.Name
		UpdateData()
	end
end)

if Camera then
	Camera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateLayout)
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	Camera = workspace.CurrentCamera
	if Camera then
		Camera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateLayout)
	end
	UpdateLayout()
end)

Players.PlayerAdded:Connect(UpdateData)
Players.PlayerRemoving:Connect(UpdateData)

task.spawn(function()
	while ScreenGui.Parent do
		UpdateData()
		task.wait(1)
	end
end)
