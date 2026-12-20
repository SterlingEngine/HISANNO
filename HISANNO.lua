local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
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

local PreviousGui = PlayerGui:FindFirstChild(Config.Name)
if PreviousGui then
	PreviousGui:Destroy()
end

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

local function Magnifier(Parent, X, Y, Scale, ZIndex)
	local Diameter = 17 * Scale
	local Lens = Create("Frame", {
		Position = UDim2.new(0, X, 0, Y),
		Size = UDim2.new(0, Diameter, 0, Diameter),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = ZIndex or 2,
	}, Parent)
	Corner(Lens, Diameter / 2)
	Create("UIStroke", {
		Color = Palette.Text,
		Thickness = 2 * Scale,
		Transparency = 0,
	}, Lens)
	local Handle = Create("Frame", {
		Position = UDim2.new(0, X + 13 * Scale, 0, Y + 13 * Scale),
		Size = UDim2.new(0, 2.5 * Scale, 0, 8 * Scale),
		BackgroundColor3 = Palette.Text,
		BorderSizePixel = 0,
		Rotation = -45,
		ZIndex = (ZIndex or 2) + 1,
	}, Parent)
	Corner(Handle, 2 * Scale)
	return Lens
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
	SectionBanner = LoadImage("section-banner.png"),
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
local MobileSectionValues = {}
local ExternalConnections = {}
local ActiveDrag
local SelectPage

local function TrackConnection(Connection)
	table.insert(ExternalConnections, Connection)
	return Connection
end

ScreenGui.Destroying:Connect(function()
	for _, Connection in ipairs(ExternalConnections) do
		Connection:Disconnect()
	end
	ExternalConnections = {}
	ActiveDrag = nil
end)

local function GetPlayerCountText()
	return tostring(#Players:GetPlayers()) .. " / " .. tostring(Players.MaxPlayers)
end

local function GetUptimeText()
	local Elapsed = math.max(0, math.floor(tick() - StartTime))
	return tostring(math.floor(Elapsed / 3600)) .. "h " .. tostring(math.floor((Elapsed % 3600) / 60)) .. "m"
end

local function GetServerText()
	local JobId = game.JobId
	return type(JobId) == "string" and JobId ~= "" and string.sub(JobId, 1, 8) .. "..." or "Unknown"
end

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
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Visible = false,
	ZIndex = 10,
}, Desktop)
Corner(PageOverlay, 18)
Outline(PageOverlay, 0.25)

local PageHero = Create("ImageLabel", {
	Name = "PageBanner",
	Size = UDim2.new(1, 0, 0, 308),
	BackgroundColor3 = Palette.Card,
	BorderSizePixel = 0,
	Image = Images.SectionBanner,
	ScaleType = Enum.ScaleType.Fit,
	ZIndex = 11,
}, PageOverlay)
Corner(PageHero, 20)
local PageWelcome = Text(PageHero, "Welcome to", {
	Position = UDim2.new(0, 48, 0, 84),
	Size = UDim2.new(0, 310, 0, 28),
	TextSize = 18,
	ZIndex = 13,
})
local DesktopPageTitle = Text(PageHero, "", {
	Position = UDim2.new(0, 46, 0, 110),
	Size = UDim2.new(0, 500, 0, 62),
	Font = Enum.Font.GothamBlack,
	TextSize = 46,
	ZIndex = 13,
})
local PageSubtitle = Text(PageHero, "Enjoy your time!", {
	Position = UDim2.new(0, 48, 0, 177),
	Size = UDim2.new(0, 300, 0, 28),
	TextColor3 = Palette.Muted,
	TextSize = 17,
	ZIndex = 13,
})

local PageInfoCard = Create("Frame", {
	Name = "SectionInformation",
	Position = UDim2.new(0, 0, 0, 322),
	Size = UDim2.new(0.55, -8, 0, 306),
	BackgroundColor3 = Palette.Card,
	BorderSizePixel = 0,
	ZIndex = 11,
}, PageOverlay)
Corner(PageInfoCard, 16)
Outline(PageInfoCard, 0.3)
Text(PageInfoCard, "Information", {
	Position = UDim2.new(0, 18, 0, 8),
	Size = UDim2.new(1, -36, 0, 34),
	Font = Enum.Font.GothamBold,
	TextSize = 17,
	ZIndex = 12,
})
local PageInfoInner = Create("Frame", {
	Position = UDim2.new(0, 14, 0, 50),
	Size = UDim2.new(1, -28, 1, -64),
	BackgroundColor3 = Palette.Inner,
	BorderSizePixel = 0,
	ZIndex = 11,
}, PageInfoCard)
Corner(PageInfoInner, 12)
local function AddPageInfoRow(Label, Value, Y)
	Text(PageInfoInner, Label, {
		Position = UDim2.new(0, 18, 0, Y),
		Size = UDim2.new(0.45, 0, 0, 34),
		TextColor3 = Palette.Muted,
		TextSize = 14,
		ZIndex = 12,
	})
	return Text(PageInfoInner, Value, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, Y),
		Size = UDim2.new(0.5, 0, 0, 34),
		Font = Enum.Font.GothamMedium,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 12,
	})
end

local PageSectionValue = AddPageInfoRow("Section", "Home", 7)
local PageStatusValue = AddPageInfoRow("Status", "Active", 49)
local PagePlayersValue = AddPageInfoRow("Players", GetPlayerCountText(), 91)
local PageUptimeValue = AddPageInfoRow("Uptime", GetUptimeText(), 133)
local PageServerValue = AddPageInfoRow("Server", GetServerText(), 175)
for Y = 42, 168, 42 do
	Create("Frame", {
		Position = UDim2.new(0, 18, 0, Y),
		Size = UDim2.new(1, -36, 0, 1),
		BackgroundColor3 = Palette.Stroke,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = 11,
	}, PageInfoInner)
end

local PageServerCard = Create("Frame", {
	Name = "SectionServer",
	Position = UDim2.new(0.55, 8, 0, 322),
	Size = UDim2.new(0.45, -8, 0, 306),
	BackgroundColor3 = Palette.Card,
	BorderSizePixel = 0,
	ZIndex = 11,
}, PageOverlay)
Corner(PageServerCard, 16)
Outline(PageServerCard, 0.3)
Text(PageServerCard, "Server Info", {
	Position = UDim2.new(0, 18, 0, 8),
	Size = UDim2.new(1, -36, 0, 34),
	Font = Enum.Font.GothamBold,
	TextSize = 17,
	ZIndex = 12,
})
local PageServerImage = Create("ImageLabel", {
	Position = UDim2.new(0, 14, 0, 50),
	Size = UDim2.new(1, -28, 0, 150),
	BackgroundColor3 = Palette.Inner,
	BorderSizePixel = 0,
	Image = Images.Server,
	ScaleType = Enum.ScaleType.Fit,
	ZIndex = 12,
}, PageServerCard)
Corner(PageServerImage, 12)
local PageJoinButton = Button(PageServerCard, {
	Position = UDim2.new(0, 14, 1, -62),
	Size = UDim2.new(1, -28, 0, 48),
	BackgroundColor3 = Palette.Inner,
	Text = "Join Discord",
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	ZIndex = 12,
})
Corner(PageJoinButton, 12)
Outline(PageJoinButton, 0.35)

local DesktopTabs = {
	{ "Home", 20, 220, 330, 60 },
	{ "Admin Abuse", 20, 282, 330, 57 },
	{ "Misc", 20, 340, 330, 58 },
	{ "Windows", 20, 442, 330, 55 },
	{ "Server", 20, 498, 330, 55 },
	{ "Console", 20, 554, 330, 57 },
	{ "Settings", 20, 626, 330, 61 },
}
local DesktopTabGeometry = {}
local DesktopHomeShade = Create("Frame", {
	Name = "HomeUnselectedTint",
	Position = UDim2.new(0, 20, 0, 220),
	Size = UDim2.new(0, 330, 0, 60),
	BackgroundColor3 = Palette.Background,
	BackgroundTransparency = 0.58,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 2,
}, Desktop)
Corner(DesktopHomeShade, 17)
local DesktopSelectedFrame = Create("Frame", {
	Name = "SelectedNavigation",
	Position = UDim2.new(0, 20, 0, 220),
	Size = UDim2.new(0, 330, 0, 60),
	BackgroundColor3 = Palette.Selected,
	BackgroundTransparency = 0.68,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 3,
}, Desktop)
Corner(DesktopSelectedFrame, 17)
Create("UIStroke", {
	Color = Color3.fromRGB(200, 200, 207),
	Thickness = 1,
	Transparency = 0.48,
}, DesktopSelectedFrame)

for _, Item in ipairs(DesktopTabs) do
	local Name = Item[1]
	DesktopTabGeometry[Name] = { Item[2], Item[3], Item[4], Item[5] }
	local Tab = DesktopHit("Tab_" .. Name, UDim2.new(0, Item[2], 0, Item[3]), UDim2.new(0, Item[4], 0, Item[5]))
	Tab.Activated:Connect(function()
		SelectPage(Name)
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
Magnifier(DesktopSearchCover, 23, 20, 1, 22)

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
	PlaceholderText = "Search...",
	PlaceholderColor3 = Palette.Muted,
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
		{ "Players", GetPlayerCountText },
		{ "Uptime", GetUptimeText },
		{ "Server", GetServerText },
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
			TextTruncate = Enum.TextTruncate.AtEnd,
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
local MobileScale = Create("UIScale", { Scale = 1 }, Mobile)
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
Create("UIPadding", { PaddingLeft = UDim.new(0, 46), PaddingRight = UDim.new(0, 12) }, MobileSearch)
Magnifier(Mobile, 27, 81, 0.9, 4)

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

local MobileHome = Create("Frame", {
	Name = "HomePage",
	Position = UDim2.new(0, 0, 0, 0),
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
	Position = UDim2.new(0, 0, 0, 0),
	Size = UDim2.new(1, -5, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = false,
	LayoutOrder = 2,
}, MobileContent)
Create("UIListLayout", {
	Padding = UDim.new(0, 12),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, MobilePlaceholder)

local MobileSectionHero = Create("ImageLabel", {
	Name = "PageBanner",
	Size = UDim2.new(1, 0, 0, 96),
	BackgroundColor3 = Palette.Card,
	BorderSizePixel = 0,
	Image = Images.SectionBanner,
	ScaleType = Enum.ScaleType.Fit,
	ClipsDescendants = true,
	LayoutOrder = 1,
}, MobilePlaceholder)
Corner(MobileSectionHero, 16)
Outline(MobileSectionHero, 0.25)
local MobileSectionWelcome = Text(MobileSectionHero, "Welcome to", {
	Position = UDim2.new(0, 20, 0, 20),
	Size = UDim2.new(0, 220, 0, 20),
	TextSize = 13,
	ZIndex = 3,
})
local MobilePageTitle = Text(MobileSectionHero, "", {
	Position = UDim2.new(0, 18, 0, 37),
	Size = UDim2.new(0.7, -18, 0, 34),
	Font = Enum.Font.GothamBlack,
	TextSize = 25,
	ZIndex = 3,
})
local MobilePageSubtitle = Text(MobileSectionHero, "", {
	Position = UDim2.new(0, 20, 0, 68),
	Size = UDim2.new(0, 300, 0, 18),
	TextColor3 = Palette.Muted,
	TextSize = 12,
	ZIndex = 3,
})

local MobileSectionInfo = Create("Frame", {
	Name = "SectionInformation",
	Size = UDim2.new(1, 0, 0, 204),
	BackgroundColor3 = Palette.Card,
	BorderSizePixel = 0,
	LayoutOrder = 2,
}, MobilePlaceholder)
Corner(MobileSectionInfo, 16)
Outline(MobileSectionInfo, 0.3)
Text(MobileSectionInfo, "Information", {
	Position = UDim2.new(0, 16, 0, 8),
	Size = UDim2.new(1, -32, 0, 28),
	Font = Enum.Font.GothamBold,
	TextSize = 16,
})
local function AddMobileSectionRow(Label, Value, Y)
	Text(MobileSectionInfo, Label, {
		Position = UDim2.new(0, 16, 0, Y),
		Size = UDim2.new(0.45, 0, 0, 30),
		TextColor3 = Palette.Muted,
		TextSize = 14,
	})
	return Text(MobileSectionInfo, Value, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, Y),
		Size = UDim2.new(0.5, 0, 0, 30),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Font = Enum.Font.GothamMedium,
		TextSize = 14,
	})
end
local MobileSectionValue = AddMobileSectionRow("Section", "Home", 39)
AddMobileSectionRow("Status", "Active", 77)
MobileSectionValues.Players = AddMobileSectionRow("Players", GetPlayerCountText(), 115)
MobileSectionValues.Uptime = AddMobileSectionRow("Uptime", GetUptimeText(), 153)
for Y = 74, 150, 38 do
	Create("Frame", {
		Position = UDim2.new(0, 16, 0, Y),
		Size = UDim2.new(1, -32, 0, 1),
		BackgroundColor3 = Palette.Stroke,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
	}, MobileSectionInfo)
end

local MobileSectionServer = Create("Frame", {
	Name = "SectionServer",
	Size = UDim2.new(1, 0, 0, 190),
	BackgroundColor3 = Palette.Card,
	BorderSizePixel = 0,
	LayoutOrder = 3,
}, MobilePlaceholder)
Corner(MobileSectionServer, 16)
Outline(MobileSectionServer, 0.3)
Text(MobileSectionServer, "Server Info", {
	Position = UDim2.new(0, 16, 0, 8),
	Size = UDim2.new(1, -32, 0, 28),
	Font = Enum.Font.GothamBold,
	TextSize = 16,
})
local MobileSectionServerImage = Create("ImageLabel", {
	Position = UDim2.new(0, 12, 0, 42),
	Size = UDim2.new(1, -24, 0, 108),
	BackgroundColor3 = Palette.Inner,
	BorderSizePixel = 0,
	Image = Images.Server,
	ScaleType = Enum.ScaleType.Fit,
}, MobileSectionServer)
Corner(MobileSectionServerImage, 12)
local MobileSectionJoin = Button(MobileSectionServer, {
	Position = UDim2.new(0, 12, 1, -52),
	Size = UDim2.new(1, -24, 0, 40),
	BackgroundColor3 = Palette.Inner,
	Text = "Join Discord",
	Font = Enum.Font.GothamBold,
	TextSize = 14,
})
Corner(MobileSectionJoin, 12)
Outline(MobileSectionJoin, 0.35)

local MobilePageNames = { "Home", "Admin Abuse", "Misc", "Windows", "Server", "Console", "Settings" }
local SectionDescriptions = {
	["Admin Abuse"] = "Admin Abuse tools and status",
	Misc = "General tools and session information",
	Windows = "Window controls and layout options",
	Server = "Live server and player information",
	Console = "Console status and session information",
	Settings = "Interface preferences and menu controls",
}
local PageTween
SelectPage = function(Name)
	if Name ~= "Home" and not DesktopTabGeometry[Name] then
		return
	end
	CurrentPage = Name
	if PageTween then
		PageTween:Cancel()
		PageTween = nil
	end
	if Name == "Home" then
		PageOverlay.Visible = false
		PageOverlay.Position = UDim2.new(0, 375, 0, 82)
	else
		PageOverlay.Position = UDim2.new(0, 375, 0, 90)
		PageOverlay.Visible = true
		PageTween = TweenService:Create(PageOverlay, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.new(0, 375, 0, 82),
		})
		PageTween:Play()
	end
	DesktopPageTitle.Text = Name
	PageSubtitle.Text = SectionDescriptions[Name] or "Enjoy your time!"
	PageSectionValue.Text = Name
	PageStatusValue.Text = Name == "Home" and "Ready" or "Active"
	DesktopHomeShade.Visible = Name ~= "Home"
	if Name ~= "Home" then
		local Geometry = DesktopTabGeometry[Name]
		if Geometry then
			DesktopSelectedFrame.Position = UDim2.new(0, Geometry[1], 0, Geometry[2])
			DesktopSelectedFrame.Size = UDim2.new(0, Geometry[3], 0, Geometry[4])
			DesktopSelectedFrame.Visible = true
		end
	else
		DesktopSelectedFrame.Visible = false
	end
	MobileHome.Visible = Name == "Home"
	MobilePlaceholder.Visible = Name ~= "Home"
	MobilePageTitle.Text = Name
	MobilePageSubtitle.Text = SectionDescriptions[Name] or "Enjoy your time!"
	MobileSectionValue.Text = Name
	MobileContent.CanvasPosition = Vector2.new(0, 0)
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
	end)
end

local Pill = Create("Frame", {
	Name = "Pill",
	AnchorPoint = Vector2.new(0, 0),
	Position = UDim2.fromOffset(0, 0),
	Size = UDim2.fromOffset(0, 0),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = false,
}, ScreenGui)
local PillImage = Create("ImageLabel", {
	Name = "Artwork",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Image = Images.Pill,
	ScaleType = Enum.ScaleType.Fit,
	ZIndex = 1,
}, Pill)
local PillDragHandle = Button(Pill, {
	Name = "DragAndRestore",
	Position = UDim2.new(0, 0, 0, 0),
	Size = UDim2.new(0.82, 0, 1, 0),
	BackgroundTransparency = 1,
	TextTransparency = 1,
	ZIndex = 3,
})
local PillDiscord = Button(Pill, {
	Name = "PillDiscord",
	Position = UDim2.new(0.83, 0, 0, 0),
	Size = UDim2.new(0.17, 0, 1, 0),
	BackgroundTransparency = 1,
	TextTransparency = 1,
	ZIndex = 4,
})

local PillDragged = false
local IconDragged = false
local IconButton = Create("ImageButton", {
	Name = "HIcon",
	AnchorPoint = Vector2.new(0, 0),
	Position = UDim2.fromOffset(0, 0),
	Size = UDim2.fromOffset(64, 64),
	BackgroundColor3 = Palette.Background,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	AutoButtonColor = false,
	Image = Images.Logo,
	ScaleType = Enum.ScaleType.Fit,
	Visible = false,
}, ScreenGui)
Corner(IconButton, 16)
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

local function MakeDraggable(Target, Handle, OnClick, OnDragged)
	local DragState = {
		Moved = false,
		SuppressClickUntil = 0,
	}

	Handle.InputBegan:Connect(function(Input)
		if ActiveDrag then
			return
		end
		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
			DragState.Moved = false
			ActiveDrag = {
				Target = Target,
				Input = Input,
				PointerStart = Input.Position,
				TargetStart = Target.AbsolutePosition,
				State = DragState,
				OnDragged = OnDragged,
			}
		end
	end)

	Handle.Activated:Connect(function()
		if DragState.Moved or tick() < DragState.SuppressClickUntil then
			DragState.Moved = false
			DragState.SuppressClickUntil = tick() + 0.25
			return
		end
		OnClick()
	end)
end

TrackConnection(UserInputService.InputChanged:Connect(function(Input)
	local Drag = ActiveDrag
	if not Drag or not Drag.Target.Parent then
		ActiveDrag = nil
		return
	end
	if Input.UserInputType == Enum.UserInputType.MouseMovement or Input == Drag.Input then
		local Delta = Input.Position - Drag.PointerStart
		if Delta.Magnitude > 5 and not Drag.State.Moved then
			Drag.State.Moved = true
			if Drag.OnDragged then
				Drag.OnDragged()
			end
		end
		local Viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(0, 0)
		local Size = Drag.Target.AbsoluteSize
		local X = math.clamp(Drag.TargetStart.X + Delta.X, 0, math.max(0, Viewport.X - Size.X))
		local Y = math.clamp(Drag.TargetStart.Y + Delta.Y, 0, math.max(0, Viewport.Y - Size.Y))
		Drag.Target.Position = UDim2.fromOffset(X, Y)
	end
end))

TrackConnection(UserInputService.InputEnded:Connect(function(Input)
	local Drag = ActiveDrag
	if Drag and (Input == Drag.Input or
		(Drag.Input.UserInputType == Enum.UserInputType.MouseButton1 and Input.UserInputType == Enum.UserInputType.MouseButton1) or
		(Drag.Input.UserInputType == Enum.UserInputType.Touch and Input.UserInputType == Enum.UserInputType.Touch)) then
		if Drag.State.Moved then
			Drag.State.SuppressClickUntil = tick() + 0.25
		end
		ActiveDrag = nil
	end
end))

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
MakeDraggable(Pill, PillDragHandle, function()
	SetState("open")
end, function()
	PillDragged = true
end)
PillDiscord.Activated:Connect(OpenDiscord)
MakeDraggable(IconButton, IconButton, function()
	SetState("open")
end, function()
	IconDragged = true
end)
DesktopDiscordLeft.Activated:Connect(OpenDiscord)
DesktopDiscordJoin.Activated:Connect(OpenDiscord)
PageJoinButton.Activated:Connect(OpenDiscord)
MobileJoin.Activated:Connect(OpenDiscord)
MobileSectionJoin.Activated:Connect(OpenDiscord)

local function UpdateData()
	for _, Entry in pairs(MobileValues) do
		Entry.Value.Text = Entry.Get()
	end
	PagePlayersValue.Text = GetPlayerCountText()
	PageUptimeValue.Text = GetUptimeText()
	PageServerValue.Text = GetServerText()
	MobileSectionValues.Players.Text = GetPlayerCountText()
	MobileSectionValues.Uptime.Text = GetUptimeText()
end

local function FitMovable(Target, ViewWidth, ViewHeight, Width, Height, WasDragged, DefaultY)
	local X
	local Y
	if WasDragged then
		X = Target.Position.X.Offset
		Y = Target.Position.Y.Offset
	else
		X = (ViewWidth - Width) / 2
		Y = DefaultY or (ViewHeight - Height) / 2
	end
	Target.Size = UDim2.fromOffset(Width, Height)
	X = math.clamp(X, 0, math.max(0, ViewWidth - Width))
	Y = math.clamp(Y, 0, math.max(0, ViewHeight - Height))
	Target.Position = UDim2.fromOffset(X, Y)
end

local function UpdateLayout()
	Camera = workspace.CurrentCamera
	if not Camera then
		return
	end
	local Viewport = Camera.ViewportSize
	local Width = Viewport.X
	local Height = Viewport.Y
	if Width <= 0 or Height <= 0 then
		return
	end
	CompactLayout = Width < 640 or Width < Height * 1.45

	local DesktopFit = math.min((Width * 0.885) / 1480, (Height * 0.852) / 802, 1.25)
	DesktopScale.Scale = math.max(0.2, DesktopFit)

	local MobileScaleFactor = math.clamp(math.min(Width / 390, Height / 844), 0.75, 1.18)
	MobileScale.Scale = MobileScaleFactor
	local MobileWidth = math.max(240, math.min(620, Width - 20))
	local MobileHeight = math.max(240, Height - 20)
	local LayoutWidth = MobileWidth / MobileScaleFactor
	local LayoutHeight = MobileHeight / MobileScaleFactor
	Mobile.Size = UDim2.fromOffset(LayoutWidth, LayoutHeight)
	local BannerWidth = math.max(1, LayoutWidth - 24)
	local BannerHeight = math.max(1, math.floor(BannerWidth * 308 / 1085))
	local SectionBannerWidth = math.max(1, LayoutWidth - 29)
	local SectionBannerHeight = math.max(1, math.floor(SectionBannerWidth * 308 / 1085))
	local BannerScale = SectionBannerHeight / 96
	MobileBanner.Size = UDim2.new(1, -24, 0, BannerHeight)
	MobileSectionWelcome.Position = UDim2.new(0, 20 * BannerScale, 0, 20 * BannerScale)
	MobileSectionWelcome.Size = UDim2.new(0, 220 * BannerScale, 0, 20 * BannerScale)
	MobileSectionWelcome.TextSize = 13 * BannerScale
	MobilePageTitle.Position = UDim2.new(0, 18 * BannerScale, 0, 37 * BannerScale)
	MobilePageTitle.Size = UDim2.new(0.7, -18 * BannerScale, 0, 34 * BannerScale)
	MobilePageTitle.TextSize = (LayoutWidth < 350 and 21 or 25) * BannerScale
	MobilePageSubtitle.Position = UDim2.new(0, 20 * BannerScale, 0, 68 * BannerScale)
	MobilePageSubtitle.Size = UDim2.new(0, 300 * BannerScale, 0, 18 * BannerScale)
	MobilePageSubtitle.TextSize = 12 * BannerScale
	MobileNav.Position = UDim2.new(0, 12, 0, 120 + BannerHeight + 10)
	MobileContent.Position = UDim2.new(0, 12, 0, 120 + BannerHeight + 58)
	MobileContent.Size = UDim2.new(1, -24, 1, -(120 + BannerHeight + 70))
	MobileSectionHero.Size = UDim2.new(1, -5, 0, SectionBannerHeight)

	local PreviewWidth = LayoutWidth - 48
	local PreviewHeight = math.floor(PreviewWidth * 149 / 439)
	MobileServerPreview.Size = UDim2.new(1, -24, 0, PreviewHeight)
	MobileJoin.Position = UDim2.new(0, 12, 0, 52 + PreviewHeight + 8)
	MobileServer.Size = UDim2.new(1, -5, 0, 52 + PreviewHeight + 56)
	MobileSectionServerImage.Size = UDim2.new(1, -24, 0, PreviewHeight)
	MobileSectionJoin.Position = UDim2.new(0, 12, 0, 52 + PreviewHeight + 8)
	MobileSectionServer.Size = UDim2.new(1, -5, 0, 52 + PreviewHeight + 56)

	local PillFit = math.min((Width * 0.5) / 1984, (Height * 0.225) / 430, 0.5)
	local PillWidth = 1984 * PillFit
	local PillHeight = 430 * PillFit
	local TopInset = GuiService:GetGuiInset().Y
	local PillTop = math.max(270, TopInset + 180)
	FitMovable(Pill, Width, Height, PillWidth, PillHeight, PillDragged, PillTop)

	local IconSize = math.clamp(math.min(Width * 0.06, Height * 0.11, 64), 48, 64)
	FitMovable(IconButton, Width, Height, IconSize, IconSize, IconDragged)

	Desktop.Visible = CurrentState == "open" and not CompactLayout
	Mobile.Visible = CurrentState == "open" and CompactLayout
end

local function FindPage(Query)
	local Normalized = string.lower(string.match(Query, "^%s*(.-)%s*$") or "")
	if Normalized == "" then
		return nil
	end
	for _, Item in ipairs(DesktopTabs) do
		if string.lower(Item[1]) == Normalized then
			return Item[1]
		end
	end
	for _, Item in ipairs(DesktopTabs) do
		if string.sub(string.lower(Item[1]), 1, #Normalized) == Normalized then
			return Item[1]
		end
	end
	for _, Item in ipairs(DesktopTabs) do
		if string.find(string.lower(Item[1]), Normalized, 1, true) then
			return Item[1]
		end
	end
	return nil
end

DesktopSearch.Focused:Connect(function()
	DesktopSearchCover.Visible = true
end)

DesktopSearch.FocusLost:Connect(function()
	local Match = FindPage(DesktopSearch.Text)
	if Match then
		SelectPage(Match)
	end
	DesktopSearch.Text = ""
	DesktopSearchCover.Visible = false
end)

MobileSearch:GetPropertyChangedSignal("Text"):Connect(function()
	local Query = string.lower(string.match(MobileSearch.Text, "^%s*(.-)%s*$") or "")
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

local CameraViewportConnection
local function BindCamera()
	if CameraViewportConnection then
		CameraViewportConnection:Disconnect()
		CameraViewportConnection = nil
	end
	Camera = workspace.CurrentCamera
	if Camera then
		CameraViewportConnection = TrackConnection(Camera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateLayout))
	end
	UpdateLayout()
end

TrackConnection(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(BindCamera))
TrackConnection(Players.PlayerAdded:Connect(UpdateData))
TrackConnection(Players.PlayerRemoving:Connect(UpdateData))
BindCamera()

task.spawn(function()
	while ScreenGui.Parent do
		UpdateData()
		task.wait(1)
	end
end)
