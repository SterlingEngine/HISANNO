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
	Discord = "discord.gg/qDYTj6ykD",
	DiscordUrl = "https://discord.gg/qDYTj6ykD",
	AssetBaseUrl = "https://raw.githubusercontent.com/SterlingEngine/HISANNO/main/assets/",
	BannerImage = "",
	ServerImage = "",
	LogoImage = "",
	DiscordImage = "",
}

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

local function LoadAsset(FileName)
	local Loader = getcustomasset or getsynasset
	if type(Loader) ~= "function" then
		return ""
	end

	local CachePath = "HISANNO/" .. FileName
	if type(makefolder) == "function" then
		pcall(makefolder, "HISANNO")
		pcall(makefolder, "HISANNO/assets")
	end

	local Body = Download(Config.AssetBaseUrl .. FileName)
	if Body and type(writefile) == "function" then
		pcall(writefile, CachePath, Body)
	end

	for _, Path in ipairs({ CachePath, FileName }) do
		local Success, Asset = pcall(Loader, Path)
		if Success and type(Asset) == "string" and Asset ~= "" then
			return Asset
		end
	end
	return ""
end

Config.BannerImage = LoadAsset("assets/banner.png")
Config.ServerImage = LoadAsset("assets/server.png")
Config.LogoImage = LoadAsset("assets/logo.png")
Config.DiscordImage = LoadAsset("assets/discord.png")

local Colors = {
	Main = Color3.fromRGB(11, 11, 14),
	Sidebar = Color3.fromRGB(8, 8, 10),
	Card = Color3.fromRGB(17, 17, 21),
	CardInner = Color3.fromRGB(22, 22, 27),
	Button = Color3.fromRGB(20, 20, 25),
	Selected = Color3.fromRGB(34, 34, 41),
	Stroke = Color3.fromRGB(42, 42, 50),
	StrokeSoft = Color3.fromRGB(32, 32, 38),
	Text = Color3.fromRGB(245, 245, 248),
	Gray = Color3.fromRGB(155, 155, 165),
	Silver = Color3.fromRGB(200, 200, 210),
}

local StartTime = tick()
local PlaceName = Config.PlaceFallback

local function Create(ClassName, Props, Parent)
	local Obj = Instance.new(ClassName)
	for Key, Value in pairs(Props) do
		if Key ~= "Parent" then
			Obj[Key] = Value
		end
	end
	Obj.Parent = Parent
	return Obj
end

local function Corner(Parent, Radius)
	return Create("UICorner", { CornerRadius = UDim.new(0, Radius) }, Parent)
end

local function Stroke(Parent, Color, Thickness, Transparency)
	return Create("UIStroke", {
		Color = Color or Colors.Stroke,
		Thickness = Thickness or 1,
		Transparency = Transparency or 0.25,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, Parent)
end

local function Gradient(Parent, Color1, Color2, Rotation)
	return Create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color1),
			ColorSequenceKeypoint.new(1, Color2),
		}),
		Rotation = Rotation or 90,
	}, Parent)
end

local function Label(Parent, Props)
	local Default = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Font = Enum.Font.Gotham,
		TextColor3 = Colors.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
	}
	for Key, Value in pairs(Props) do
		Default[Key] = Value
	end
	return Create("TextLabel", Default, Parent)
end

local function Button(Parent, Props)
	local Default = {
		BackgroundColor3 = Colors.Button,
		BorderSizePixel = 0,
		Font = Enum.Font.Gotham,
		TextColor3 = Colors.Text,
		AutoButtonColor = false,
	}
	for Key, Value in pairs(Props) do
		Default[Key] = Value
	end
	return Create("TextButton", Default, Parent)
end

local function IconLabel(Parent, Text, Size, Pos, TextSize)
	return Label(Parent, {
		Text = Text,
		Size = Size,
		Position = Pos or UDim2.new(0, 0, 0, 0),
		Font = Enum.Font.GothamBold,
		TextSize = TextSize or 20,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
	})
end

local function MakeDraggable(Frame, Handle)
	Handle = Handle or Frame
	local Dragging = false
	local DragStart
	local StartPos
	Handle.InputBegan:Connect(function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
			Dragging = true
			DragStart = Input.Position
			StartPos = Frame.Position
			Input.Changed:Connect(function()
				if Input.UserInputState == Enum.UserInputState.End then
					Dragging = false
				end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(Input)
		if Dragging and (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch) then
			local Delta = Input.Position - DragStart
			Frame.Position = UDim2.new(StartPos.X.Scale, StartPos.X.Offset + Delta.X, StartPos.Y.Scale, StartPos.Y.Offset + Delta.Y)
		end
	end)
end

local function CopyDiscord()
	if setclipboard then
		pcall(function()
			setclipboard(Config.DiscordUrl)
		end)
	end
	pcall(function()
		GuiService:OpenBrowserWindow(Config.DiscordUrl)
	end)
end

local ScreenGui = Create("ScreenGui", {
	Name = Config.Name,
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 10,
}, PlayerGui)

local Main = Create("CanvasGroup", {
	Name = "Main",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.new(0, 980, 0, 620),
	BackgroundColor3 = Colors.Main,
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, ScreenGui)
local MainScale = Create("UIScale", { Scale = 1 }, Main)
Corner(Main, 22)
Stroke(Main, Colors.Stroke, 1, 0.2)

local Sidebar = Create("Frame", {
	Name = "Sidebar",
	Size = UDim2.new(0.27, 0, 1, 0),
	BackgroundColor3 = Colors.Sidebar,
	BorderSizePixel = 0,
}, Main)

local Content = Create("Frame", {
	Name = "Content",
	Position = UDim2.new(0.27, 0, 0, 0),
	Size = UDim2.new(0.73, 0, 1, 0),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
}, Main)

local LogoArea = Create("Frame", {
	Name = "LogoArea",
	Size = UDim2.new(1, 0, 0, 108),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
}, Sidebar)

local LogoH = Label(LogoArea, {
	Text = "H",
	Position = UDim2.new(0, 22, 0, 10),
	Size = UDim2.new(0, 72, 0, 72),
	Font = Enum.Font.GothamBlack,
	TextSize = 64,
	TextXAlignment = Enum.TextXAlignment.Center,
})
Gradient(LogoH, Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 150, 160), 45)
local LogoPicture
if Config.LogoImage ~= "" then
	LogoH.Visible = false
	LogoPicture = Create("ImageLabel", {
		Name = "LogoImage",
		Position = UDim2.new(0, 12, 0, 4),
		Size = UDim2.new(0, 88, 0, 88),
		BackgroundTransparency = 1,
		Image = Config.LogoImage,
		ScaleType = Enum.ScaleType.Fit,
	}, LogoArea)
end

local LogoSparkle = Label(LogoArea, {
	Text = "✦",
	Position = UDim2.new(0, 78, 0, 6),
	Size = UDim2.new(0, 24, 0, 24),
	Font = Enum.Font.GothamBold,
	TextSize = 18,
	TextXAlignment = Enum.TextXAlignment.Center,
})

local NameLabel = Label(LogoArea, {
	Text = Config.Name,
	Position = UDim2.new(0, 108, 0, 22),
	Size = UDim2.new(1, -116, 0, 30),
	Font = Enum.Font.GothamBlack,
	TextSize = 22,
})
Gradient(NameLabel, Color3.fromRGB(255, 255, 255), Color3.fromRGB(170, 170, 180), 90)

local PlaceLabel = Label(LogoArea, {
	Text = PlaceName,
	Position = UDim2.new(0, 108, 0, 52),
	Size = UDim2.new(1, -116, 0, 22),
	Font = Enum.Font.Gotham,
	TextSize = 13,
	TextColor3 = Colors.Gray,
})

local NavList = Create("ScrollingFrame", {
	Name = "NavList",
	Position = UDim2.new(0, 0, 0, 112),
	Size = UDim2.new(1, 0, 1, -212),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 0,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, Sidebar)

local NavLayout = Create("UIListLayout", {
	Padding = UDim.new(0, 6),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, NavList)

local NavPadding = Create("UIPadding", {
	PaddingLeft = UDim.new(0, 14),
	PaddingRight = UDim.new(0, 14),
	PaddingTop = UDim.new(0, 4),
}, NavList)

local NavButtons = {}
local NavSections = {}

local function SectionLabel(Parent, Text, Order)
	local Holder = Create("Frame", {
		Name = "Section_" .. Text,
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = Order,
	}, Parent)
	NavSections[#NavSections + 1] = Holder
	Label(Holder, {
		Text = Text,
		Size = UDim2.new(0, 60, 1, 0),
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = Colors.Gray,
	})
	Create("Frame", {
		Position = UDim2.new(0, 62, 0.5, -0.5),
		Size = UDim2.new(1, -62, 0, 1),
		BackgroundColor3 = Colors.StrokeSoft,
		BorderSizePixel = 0,
	}, Holder)
	return Holder
end

local function NavButton(Parent, Icon, Text, Order)
	local Btn = Button(Parent, {
		Text = "",
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundTransparency = 1,
		LayoutOrder = Order,
	})
	Corner(Btn, 12)
	local NavIcon = IconLabel(Btn, Icon, UDim2.new(0, 44, 1, 0), UDim2.new(0, 0, 0, 0), 20)
	NavIcon.Name = "NavIcon"
	local NavText = Label(Btn, {
		Text = Text,
		Position = UDim2.new(0, 46, 0, 0),
		Size = UDim2.new(1, -50, 1, 0),
		Font = Enum.Font.Gotham,
		TextSize = 15,
		TextColor3 = Colors.Gray,
	})
	NavText.Name = "NavText"
	Btn:SetAttribute("NavText", Text)
	NavButtons[Text] = Btn
	return Btn
end

SectionLabel(NavList, "MAIN", 1)
NavButton(NavList, "⌂", "Home", 2)
NavButton(NavList, "⛨", "Admin Abuse", 3)
NavButton(NavList, "⬡", "Misc", 4)
SectionLabel(NavList, "TOOLS", 5)
NavButton(NavList, "⊞", "Windows", 6)
NavButton(NavList, "☰", "Server", 7)
NavButton(NavList, ">_", "Console", 8)
Create("Frame", {
	Size = UDim2.new(1, 0, 0, 1),
	BackgroundColor3 = Colors.StrokeSoft,
	BorderSizePixel = 0,
	LayoutOrder = 9,
}, NavList)
NavButton(NavList, "⚙", "Settings", 10)

local DiscordCard = Button(Sidebar, {
	Text = "",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 14, 1, -14),
	Size = UDim2.new(1, -28, 0, 62),
	BackgroundColor3 = Colors.Card,
})
Corner(DiscordCard, 14)
Stroke(DiscordCard, Colors.StrokeSoft, 1, 0.3)

local DiscordIcon = IconLabel(DiscordCard, "◉", UDim2.new(0, 52, 1, 0), UDim2.new(0, 0, 0, 0), 26)
local DiscordLogo
if Config.DiscordImage ~= "" then
	DiscordIcon.Visible = false
	DiscordLogo = Create("ImageLabel", {
		Position = UDim2.new(0, 12, 0.5, -14),
		Size = UDim2.new(0, 28, 0, 28),
		BackgroundTransparency = 1,
		Image = Config.DiscordImage,
		ScaleType = Enum.ScaleType.Fit,
	}, DiscordCard)
end

local DiscordTitle = Label(DiscordCard, {
	Text = "Join our Discord",
	Position = UDim2.new(0, 52, 0, 10),
	Size = UDim2.new(1, -84, 0, 20),
	Font = Enum.Font.GothamBold,
	TextSize = 13,
})
local DiscordSubtitle = Label(DiscordCard, {
	Text = "Stay updated!",
	Position = UDim2.new(0, 52, 0, 32),
	Size = UDim2.new(1, -84, 0, 18),
	Font = Enum.Font.Gotham,
	TextSize = 12,
	TextColor3 = Colors.Gray,
})
local DiscordArrow = IconLabel(DiscordCard, "↗", UDim2.new(0, 28, 0, 28), UDim2.new(1, -34, 0.5, -14), 16)

local TopBar = Create("Frame", {
	Name = "TopBar",
	Size = UDim2.new(1, 0, 0, 56),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
}, Content)

local SearchBox = Create("TextBox", {
	Name = "Search",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -158, 0.5, 0),
	Size = UDim2.new(0, 300, 0, 38),
	BackgroundColor3 = Colors.Card,
	BorderSizePixel = 0,
	Font = Enum.Font.Gotham,
	TextSize = 14,
	TextColor3 = Colors.Text,
	PlaceholderText = "Search...",
	PlaceholderColor3 = Colors.Dim,
	TextXAlignment = Enum.TextXAlignment.Left,
	ClearTextOnFocus = false,
}, TopBar)
Corner(SearchBox, 19)
Stroke(SearchBox, Colors.StrokeSoft, 1, 0.3)
Create("UIPadding", {
	PaddingLeft = UDim.new(0, 36),
	PaddingRight = UDim.new(0, 12),
}, SearchBox)
IconLabel(SearchBox, "⌕", UDim2.new(0, 32, 1, 0), UDim2.new(0, 0, 0, 0), 18)

local function TopButton(Icon, OffsetX)
	local Btn = Button(TopBar, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, OffsetX, 0.5, 0),
		Size = UDim2.new(0, 38, 0, 38),
		BackgroundColor3 = Colors.Card,
	})
	Corner(Btn, 10)
	Stroke(Btn, Colors.StrokeSoft, 1, 0.3)
	IconLabel(Btn, Icon, UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0), 18)
	return Btn
end

local BellBtn = TopButton("", -110)
local BellBody = Create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, -1),
	Size = UDim2.new(0, 14, 0, 16),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
}, BellBtn)
Corner(BellBody, 7)
Stroke(BellBody, Colors.Text, 1, 0)
local BellBase = Create("Frame", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, 1),
	Size = UDim2.new(0, 18, 0, 2),
	BackgroundColor3 = Colors.Text,
	BorderSizePixel = 0,
}, BellBody)
Corner(BellBase, 2)
local BellClapper = Create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 1, 2),
	Size = UDim2.new(0, 4, 0, 3),
	BackgroundColor3 = Colors.Text,
	BorderSizePixel = 0,
}, BellBody)
Corner(BellClapper, 2)
local MinBtn = TopButton("−", -64)
local CloseBtn = TopButton("✕", -18)

local PageScroll = Create("ScrollingFrame", {
	Name = "PageScroll",
	Position = UDim2.new(0, 16, 0, 60),
	Size = UDim2.new(1, -32, 1, -76),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 0,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, Content)

local PageLayout = Create("UIListLayout", {
	Padding = UDim.new(0, 14),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, PageScroll)

local HomePage = Create("Frame", {
	Name = "HomePage",
	Size = UDim2.new(1, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	LayoutOrder = 1,
}, PageScroll)

local HomeLayout = Create("UIListLayout", {
	Padding = UDim.new(0, 14),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, HomePage)

local Banner = Create("Frame", {
	Name = "Banner",
	Size = UDim2.new(1, 0, 0, 208),
	BackgroundColor3 = Color3.fromRGB(14, 14, 18),
	BorderSizePixel = 0,
	ClipsDescendants = true,
	LayoutOrder = 1,
}, HomePage)
Corner(Banner, 20)
Stroke(Banner, Colors.Stroke, 1, 0.2)

if Config.BannerImage ~= "" then
	Create("ImageLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Image = Config.BannerImage,
		ScaleType = Enum.ScaleType.Crop,
		ImageTransparency = 0.15,
	}, Banner)
end

local BannerShade = Create("Frame", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundColor3 = Color3.fromRGB(0, 0, 0),
	BackgroundTransparency = 0.35,
	BorderSizePixel = 0,
}, Banner)
Gradient(BannerShade, Color3.fromRGB(0, 0, 0), Color3.fromRGB(0, 0, 0), 0)

local BannerWelcome = Label(Banner, {
	Text = "Welcome to",
	Position = UDim2.new(0, 28, 0, 52),
	Size = UDim2.new(0, 200, 0, 24),
	Font = Enum.Font.Gotham,
	TextSize = 17,
})
local BannerTitle = Label(Banner, {
	Text = Config.Name,
	Position = UDim2.new(0, 28, 0, 76),
	Size = UDim2.new(0, 420, 0, 58),
	Font = Enum.Font.GothamBlack,
	TextSize = 52,
})
Gradient(BannerTitle, Color3.fromRGB(255, 255, 255), Color3.fromRGB(165, 165, 175), 90)
local BannerSubtitle = Label(Banner, {
	Text = "Enjoy your time!",
	Position = UDim2.new(0, 28, 0, 136),
	Size = UDim2.new(0, 240, 0, 24),
	Font = Enum.Font.Gotham,
	TextSize = 16,
	TextColor3 = Colors.Silver,
})
IconLabel(Banner, "✦", UDim2.new(0, 28, 0, 28), UDim2.new(0, 250, 0, 18), 20)
IconLabel(Banner, "✦", UDim2.new(0, 22, 0, 22), UDim2.new(0, 180, 0, 150), 16)
IconLabel(Banner, "✦", UDim2.new(0, 20, 0, 20), UDim2.new(0, 230, 0, 140), 14)
IconLabel(Banner, "✦", UDim2.new(1, -70, 0, 30), UDim2.new(0, 36, 0, 36), 24)
IconLabel(Banner, "✧", UDim2.new(1, -44, 0, 62), UDim2.new(0, 24, 0, 24), 16)

local CardsRow = Create("Frame", {
	Name = "CardsRow",
	Size = UDim2.new(1, 0, 0, 216),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	LayoutOrder = 2,
}, HomePage)

local CardsLayout = Create("UIListLayout", {
	Padding = UDim.new(0, 14),
	SortOrder = Enum.SortOrder.LayoutOrder,
	FillDirection = Enum.FillDirection.Horizontal,
}, CardsRow)

local InfoCard = Create("Frame", {
	Name = "InfoCard",
	Size = UDim2.new(0.52, -7, 1, 0),
	BackgroundColor3 = Colors.Card,
	BorderSizePixel = 0,
	LayoutOrder = 1,
}, CardsRow)
Corner(InfoCard, 16)
Stroke(InfoCard, Colors.StrokeSoft, 1, 0.3)

local InfoHeader = Create("Frame", {
	Size = UDim2.new(1, 0, 0, 48),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
}, InfoCard)
IconLabel(InfoHeader, "◉", UDim2.new(0, 44, 1, 0), UDim2.new(0, 0, 0, 0), 20)
Label(InfoHeader, {
	Text = "Information",
	Position = UDim2.new(0, 44, 0, 0),
	Size = UDim2.new(1, -44, 1, 0),
	Font = Enum.Font.GothamBold,
	TextSize = 16,
})

local InfoRows = Create("Frame", {
	Position = UDim2.new(0, 14, 0, 50),
	Size = UDim2.new(1, -28, 1, -64),
	BackgroundColor3 = Colors.CardInner,
	BorderSizePixel = 0,
}, InfoCard)
Corner(InfoRows, 12)
Stroke(InfoRows, Colors.StrokeSoft, 1, 0.4)

local InfoList = Create("UIListLayout", {
	Padding = UDim.new(0, 0),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, InfoRows)

local InfoValues = {}

local function InfoRow(Icon, Name, Order)
	local Row = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = Order,
	}, InfoRows)
	IconLabel(Row, Icon, UDim2.new(0, 40, 1, 0), UDim2.new(0, 0, 0, 0), 18)
	Label(Row, {
		Text = Name,
		Position = UDim2.new(0, 42, 0, 0),
		Size = UDim2.new(0, 110, 1, 0),
		Font = Enum.Font.Gotham,
		TextSize = 14,
		TextColor3 = Colors.Gray,
	})
	local Value = Label(Row, {
		Text = "-",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 0),
		Size = UDim2.new(0, 150, 1, 0),
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	InfoValues[Name] = Value
	if Order < 4 then
		Create("Frame", {
			Position = UDim2.new(0, 14, 1, -1),
			Size = UDim2.new(1, -28, 0, 1),
			BackgroundColor3 = Colors.StrokeSoft,
			BorderSizePixel = 0,
		}, Row)
	end
	return Row
end

InfoRow("⌂", "Game", 1)
InfoRow("☰", "Players", 2)
InfoRow("⛨", "Uptime", 3)
InfoRow("⬡", "Server", 4)

local ServerCard = Create("Frame", {
	Name = "ServerCard",
	Size = UDim2.new(0.48, -7, 1, 0),
	BackgroundColor3 = Colors.Card,
	BorderSizePixel = 0,
	LayoutOrder = 2,
}, CardsRow)
Corner(ServerCard, 16)
Stroke(ServerCard, Colors.StrokeSoft, 1, 0.3)

local ServerHeader = Create("Frame", {
	Size = UDim2.new(1, 0, 0, 48),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
}, ServerCard)
IconLabel(ServerHeader, "◉", UDim2.new(0, 44, 1, 0), UDim2.new(0, 0, 0, 0), 20)
Label(ServerHeader, {
	Text = "Server Info",
	Position = UDim2.new(0, 44, 0, 0),
	Size = UDim2.new(1, -44, 1, 0),
	Font = Enum.Font.GothamBold,
	TextSize = 16,
})

local ServerInner = Create("Frame", {
	Position = UDim2.new(0, 14, 0, 50),
	Size = UDim2.new(1, -28, 0, 92),
	BackgroundColor3 = Colors.CardInner,
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, ServerCard)
Corner(ServerInner, 12)
Stroke(ServerInner, Colors.StrokeSoft, 1, 0.4)

local ServerThumb = Create("Frame", {
	Size = UDim2.new(0, 150, 1, 0),
	BackgroundColor3 = Color3.fromRGB(28, 28, 34),
	BorderSizePixel = 0,
}, ServerInner)
local ServerFallback = IconLabel(ServerThumb, "⛩", UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0), 36)
if Config.ServerImage ~= "" then
	ServerFallback.Visible = false
	Create("ImageLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Image = Config.ServerImage,
		ScaleType = Enum.ScaleType.Crop,
	}, ServerThumb)
end

local ServerTitle = Label(ServerInner, {
	Text = Config.Name,
	Position = UDim2.new(0, 164, 0, 22),
	Size = UDim2.new(1, -178, 0, 24),
	Font = Enum.Font.GothamBlack,
	TextSize = 17,
})
local OnlineDot = Create("Frame", {
	Position = UDim2.new(0, 164, 0, 52),
	Size = UDim2.new(0, 10, 0, 10),
	BackgroundColor3 = Colors.Text,
	BorderSizePixel = 0,
}, ServerInner)
Corner(OnlineDot, 5)
local OnlineLabel = Label(ServerInner, {
	Text = "0 Online",
	Position = UDim2.new(0, 180, 0, 46),
	Size = UDim2.new(1, -194, 0, 22),
	Font = Enum.Font.Gotham,
	TextSize = 13,
	TextColor3 = Colors.Silver,
})

local JoinBtn = Button(ServerCard, {
	Position = UDim2.new(0, 14, 1, -62),
	Size = UDim2.new(1, -28, 0, 48),
	BackgroundColor3 = Colors.CardInner,
	Text = "",
})
Corner(JoinBtn, 12)
Stroke(JoinBtn, Colors.StrokeSoft, 1, 0.3)
local JoinDiscordIcon = IconLabel(JoinBtn, "◉", UDim2.new(0, 48, 1, 0), UDim2.new(0.5, -110, 0, 0), 24)
if Config.DiscordImage ~= "" then
	JoinDiscordIcon.Visible = false
	Create("ImageLabel", {
		Position = UDim2.new(0.5, -98, 0.5, -14),
		Size = UDim2.new(0, 28, 0, 28),
		BackgroundTransparency = 1,
		Image = Config.DiscordImage,
		ScaleType = Enum.ScaleType.Fit,
	}, JoinBtn)
end
Label(JoinBtn, {
	Text = "Join Discord",
	Position = UDim2.new(0.5, -62, 0, 0),
	Size = UDim2.new(0, 110, 1, 0),
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Center,
})
IconLabel(JoinBtn, "›", UDim2.new(0, 32, 1, 0), UDim2.new(1, -36, 0, 0), 22)

local Footer = Create("Frame", {
	Size = UDim2.new(1, 0, 0, 46),
	BackgroundColor3 = Colors.Card,
	BorderSizePixel = 0,
	LayoutOrder = 3,
}, HomePage)
Corner(Footer, 12)
Stroke(Footer, Colors.StrokeSoft, 1, 0.3)
IconLabel(Footer, "✦", UDim2.new(0, 40, 1, 0), UDim2.new(0, 0, 0, 0), 16)
local FooterTitle = Label(Footer, {
	Text = Config.Name .. "  |  " .. PlaceName,
	Position = UDim2.new(0, 40, 0, 0),
	Size = UDim2.new(0, 300, 1, 0),
	Font = Enum.Font.Gotham,
	TextSize = 13,
	TextColor3 = Colors.Silver,
})
local FooterTag = Label(Footer, {
	Text = "Dream Bigger. ✦",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -16, 0, 0),
	Size = UDim2.new(0, 180, 1, 0),
	Font = Enum.Font.Gotham,
	TextSize = 13,
	TextColor3 = Colors.Gray,
	TextXAlignment = Enum.TextXAlignment.Right,
})

local Pages = { Home = HomePage }

local function PlaceholderPage(Name, Order)
	local Page = Create("Frame", {
		Name = Name .. "Page",
		Size = UDim2.new(1, 0, 0, 220),
		BackgroundColor3 = Colors.Card,
		BorderSizePixel = 0,
		LayoutOrder = Order,
		Visible = false,
	}, PageScroll)
	Corner(Page, 16)
	Stroke(Page, Colors.StrokeSoft, 1, 0.3)
	Label(Page, {
		Text = Name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, -12),
		Size = UDim2.new(0, 300, 0, 30),
		Font = Enum.Font.GothamBlack,
		TextSize = 22,
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	Pages[Name] = Page
	return Page
end

PlaceholderPage("Admin Abuse", 2)
PlaceholderPage("Misc", 3)
PlaceholderPage("Windows", 4)
PlaceholderPage("Server", 5)
PlaceholderPage("Console", 6)
PlaceholderPage("Settings", 7)

local function SelectNav(Name)
	for NavName, Btn in pairs(NavButtons) do
		local IsSelected = NavName == Name
		Btn.BackgroundTransparency = IsSelected and 0 or 1
		Btn.BackgroundColor3 = Colors.Selected
		local TextLabelObj = Btn:FindFirstChild("NavText")
		local IconLabelObj = Btn:FindFirstChild("NavIcon")
		if TextLabelObj then
			TextLabelObj.TextColor3 = IsSelected and Colors.Text or Colors.Gray
		end
		if IconLabelObj then
			IconLabelObj.TextColor3 = IsSelected and Colors.Text or Colors.Gray
		end
	end
	for PageName, Page in pairs(Pages) do
		Page.Visible = PageName == Name
	end
end

for NavName, Btn in pairs(NavButtons) do
	Btn.MouseButton1Click:Connect(function()
		SelectNav(NavName)
	end)
end
SelectNav("Home")

SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
	local Query = string.lower(SearchBox.Text)
	for NavName, Btn in pairs(NavButtons) do
		Btn.Visible = Query == "" or string.find(string.lower(NavName), Query, 1, true) ~= nil
	end
end)

local Pill = Create("CanvasGroup", {
	Name = "Pill",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.new(0, 560, 0, 110),
	BackgroundColor3 = Color3.fromRGB(10, 10, 13),
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Visible = false,
}, ScreenGui)
local PillScale = Create("UIScale", { Scale = 1 }, Pill)
Corner(Pill, 55)
Stroke(Pill, Colors.Stroke, 1, 0.15)
local PillOpenBtn = Button(Pill, {
	Name = "Expand",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = "",
	ZIndex = 1,
})

local PillGloss = Create("Frame", {
	Size = UDim2.new(1, 0, 0.5, 0),
	BackgroundColor3 = Color3.fromRGB(255, 255, 255),
	BackgroundTransparency = 0.94,
	BorderSizePixel = 0,
}, Pill)

local PillLogo = Create("Frame", {
	Position = UDim2.new(0, 13, 0.5, -42),
	Size = UDim2.new(0, 84, 0, 84),
	BackgroundColor3 = Color3.fromRGB(18, 18, 23),
	BorderSizePixel = 0,
}, Pill)
Corner(PillLogo, 42)
Stroke(PillLogo, Colors.Silver, 1, 0.4)
local PillH = Label(PillLogo, {
	Text = "H",
	Size = UDim2.new(1, 0, 1, 0),
	Font = Enum.Font.GothamBlack,
	TextSize = 48,
	TextXAlignment = Enum.TextXAlignment.Center,
})
Gradient(PillH, Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 150, 160), 45)
local PillLogoSparkle = IconLabel(PillLogo, "✦", UDim2.new(0, 18, 0, 18), UDim2.new(1, -22, 0, 4), 12)
if Config.LogoImage ~= "" then
	PillH.Visible = false
	PillLogoSparkle.Visible = false
	Create("ImageLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Image = Config.LogoImage,
		ScaleType = Enum.ScaleType.Fit,
	}, PillLogo)
end

Create("Frame", {
	Position = UDim2.new(0, 112, 0.5, -30),
	Size = UDim2.new(0, 1, 0, 60),
	BackgroundColor3 = Colors.Stroke,
	BorderSizePixel = 0,
}, Pill)

local PillTitle = Label(Pill, {
	Text = Config.Name,
	Position = UDim2.new(0, 132, 0, 22),
	Size = UDim2.new(0, 280, 0, 36),
	Font = Enum.Font.GothamBlack,
	TextSize = 30,
})
Gradient(PillTitle, Color3.fromRGB(255, 255, 255), Color3.fromRGB(165, 165, 175), 90)
Label(Pill, {
	Text = Config.Discord,
	Position = UDim2.new(0, 132, 0, 60),
	Size = UDim2.new(0, 280, 0, 28),
	Font = Enum.Font.Gotham,
	TextSize = 18,
	TextColor3 = Colors.Gray,
})

Create("Frame", {
	Position = UDim2.new(1, -112, 0.5, -30),
	Size = UDim2.new(0, 1, 0, 60),
	BackgroundColor3 = Colors.Stroke,
	BorderSizePixel = 0,
}, Pill)

local PillDiscord = Button(Pill, {
	Position = UDim2.new(1, -98, 0.5, -42),
	Size = UDim2.new(0, 84, 0, 84),
	BackgroundTransparency = 1,
	Text = "",
})
local PillDiscordIcon = IconLabel(PillDiscord, "◉", UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0), 52)
if Config.DiscordImage ~= "" then
	PillDiscordIcon.Visible = false
	Create("ImageLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Image = Config.DiscordImage,
		ScaleType = Enum.ScaleType.Fit,
	}, PillDiscord)
end

IconLabel(Pill, "✦", UDim2.new(0, 22, 0, 22), UDim2.new(0.5, 40, 0, 8), 16)
IconLabel(Pill, "✦", UDim2.new(0, 18, 0, 18), UDim2.new(1, -150, 1, -26), 14)

local Icon = Create("CanvasGroup", {
	Name = "Icon",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.new(0, 64, 0, 64),
	BackgroundColor3 = Color3.fromRGB(10, 10, 13),
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Visible = false,
}, ScreenGui)
local IconScale = Create("UIScale", { Scale = 1 }, Icon)
Corner(Icon, 18)
Stroke(Icon, Colors.Stroke, 1, 0.15)
local IconButton = Button(Icon, {
	Name = "Expand",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = "",
	ZIndex = 1,
})
local IconH = Label(Icon, {
	Text = "H",
	Size = UDim2.new(1, 0, 1, 0),
	Font = Enum.Font.GothamBlack,
	TextSize = 36,
	TextXAlignment = Enum.TextXAlignment.Center,
})
Gradient(IconH, Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 150, 160), 45)
local IconSparkle = IconLabel(Icon, "✦", UDim2.new(0, 14, 0, 14), UDim2.new(1, -16, 0, 2), 10)
if Config.LogoImage ~= "" then
	IconH.Visible = false
	IconSparkle.Visible = false
	Create("ImageLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Image = Config.LogoImage,
		ScaleType = Enum.ScaleType.Fit,
	}, Icon)
end

local CurrentState = "open"

local function TweenGroup(Group, From, To, Duration)
	Group.GroupTransparency = From
	TweenService:Create(Group, TweenInfo.new(Duration or 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		GroupTransparency = To,
	}):Play()
end

local function ShowState(State)
	CurrentState = State
	Main.Visible = State == "open"
	Pill.Visible = State == "pill"
	Icon.Visible = State == "icon"
	if State == "open" then
		TweenGroup(Main, 1, 0)
	elseif State == "pill" then
		TweenGroup(Pill, 1, 0)
	else
		TweenGroup(Icon, 1, 0)
	end
end

MinBtn.MouseButton1Click:Connect(function()
	ShowState("pill")
end)

CloseBtn.MouseButton1Click:Connect(function()
	ShowState("icon")
end)

PillOpenBtn.MouseButton1Click:Connect(function()
	ShowState("open")
end)

PillDiscord.MouseButton1Click:Connect(function()
	CopyDiscord()
end)

IconButton.MouseButton1Click:Connect(function()
	ShowState("open")
end)

DiscordCard.MouseButton1Click:Connect(function()
	CopyDiscord()
end)

JoinBtn.MouseButton1Click:Connect(function()
	CopyDiscord()
end)

MakeDraggable(Main, TopBar)
MakeDraggable(Main, LogoArea)
MakeDraggable(Pill, PillOpenBtn)
MakeDraggable(Icon, IconButton)

local function UpdateData()
	local Count = #Players:GetPlayers()
	InfoValues["Game"].Text = PlaceName
	InfoValues["Players"].Text = tostring(Count) .. " / " .. tostring(Players.MaxPlayers)
	local Elapsed = math.floor(tick() - StartTime)
	local Hours = math.floor(Elapsed / 3600)
	local Minutes = math.floor((Elapsed % 3600) / 60)
	InfoValues["Uptime"].Text = tostring(Hours) .. "h " .. tostring(Minutes) .. "m"
	InfoValues["Server"].Text = game.JobId ~= "" and string.sub(game.JobId, 1, 8) .. "..." or "Unknown"
	OnlineLabel.Text = tostring(Count) .. " Online"
end

local function UpdateLayout()
	if not Camera then
		return
	end
	local Viewport = Camera.ViewportSize
	local Width = Viewport.X
	local Height = Viewport.Y
	local Compact = Width < 620 or Height < 500
	local MainWidth
	local MainHeight
	local Scale
	if Width < 1100 then
		MainWidth = math.max(280, math.min(980, Width - 24))
		MainHeight = math.max(320, math.min(620, Height - 24))
		Main.Size = UDim2.new(0, MainWidth, 0, MainHeight)
		Scale = 1
	else
		MainWidth = 980
		MainHeight = 620
		Main.Size = UDim2.new(0, MainWidth, 0, MainHeight)
		Scale = math.min(1.32, (Width - 32) / 980, (Height - 32) / 620)
		Scale = math.max(0.4, Scale)
	end
	MainScale.Scale = Scale
	local ContentWidth = (MainWidth - (Compact and 64 or MainWidth * 0.27)) * Scale
	local NarrowContent = ContentWidth < 470 or Height < 500
	local VerticalCards = ContentWidth < 620
	local PillSizing = math.min((Width - 24) / 560, (Height - 24) / 110)
	PillScale.Scale = math.max(0.25, math.min(1.2, PillSizing))
	IconScale.Scale = math.max(0.7, math.min(1.35, math.min(Width - 32, Height - 32) / 64))

	Sidebar.Size = Compact and UDim2.new(0, 64, 1, 0) or UDim2.new(0.27, 0, 1, 0)
	Content.Position = Compact and UDim2.new(0, 64, 0, 0) or UDim2.new(0.27, 0, 0, 0)
	Content.Size = Compact and UDim2.new(1, -64, 1, 0) or UDim2.new(0.73, 0, 1, 0)
	LogoArea.Size = UDim2.new(1, 0, 0, Compact and 78 or 108)
	NameLabel.Visible = not Compact
	PlaceLabel.Visible = not Compact
	LogoSparkle.Visible = not Compact
	LogoH.Position = Compact and UDim2.new(0, 0, 0, 4) or UDim2.new(0, 22, 0, 10)
	LogoH.Size = Compact and UDim2.new(0, 64, 0, 64) or UDim2.new(0, 72, 0, 72)
	if LogoPicture then
		LogoPicture.Position = Compact and UDim2.new(0, 4, 0, 4) or UDim2.new(0, 12, 0, 4)
		LogoPicture.Size = Compact and UDim2.new(0, 56, 0, 56) or UDim2.new(0, 88, 0, 88)
	end
	NavList.Position = UDim2.new(0, 0, 0, Compact and 82 or 112)
	NavList.Size = UDim2.new(1, 0, 1, Compact and -182 or -212)
	NavPadding.PaddingLeft = UDim.new(0, Compact and 4 or 14)
	NavPadding.PaddingRight = UDim.new(0, Compact and 4 or 14)
	for _, Section in ipairs(NavSections) do
		Section.Visible = not Compact
		Section.Size = UDim2.new(1, 0, 0, Compact and 0 or 28)
	end
	for _, Btn in pairs(NavButtons) do
		local NavIcon = Btn:FindFirstChild("NavIcon")
		local NavText = Btn:FindFirstChild("NavText")
		if NavIcon then
			NavIcon.Position = Compact and UDim2.new(0, 0, 0, 0) or UDim2.new(0, 0, 0, 0)
			NavIcon.Size = Compact and UDim2.new(1, 0, 1, 0) or UDim2.new(0, 44, 1, 0)
		end
		if NavText then
			NavText.Visible = not Compact
		end
	end
	DiscordCard.Position = UDim2.new(0, Compact and 8 or 14, 1, Compact and -10 or -14)
	DiscordCard.Size = UDim2.new(1, Compact and -16 or -28, 0, Compact and 48 or 62)
	DiscordIcon.Position = Compact and UDim2.new(0, 0, 0, 0) or UDim2.new(0, 0, 0, 0)
	DiscordIcon.Size = Compact and UDim2.new(1, 0, 1, 0) or UDim2.new(0, 52, 1, 0)
	DiscordTitle.Visible = not Compact
	DiscordSubtitle.Visible = not Compact
	DiscordArrow.Visible = not Compact
	if DiscordLogo then
		DiscordLogo.Position = Compact and UDim2.new(0, 10, 0.5, -14) or UDim2.new(0, 12, 0.5, -14)
	end

	SearchBox.Visible = ContentWidth >= 470
	if SearchBox.Visible then
		SearchBox.Size = UDim2.new(0, math.min(300, ContentWidth - 170), 0, 38)
	end
	Banner.Size = UDim2.new(1, 0, 0, NarrowContent and 158 or 208)
	BannerWelcome.Position = UDim2.new(0, 28, 0, NarrowContent and 34 or 52)
	BannerTitle.Position = UDim2.new(0, 28, 0, NarrowContent and 58 or 76)
	BannerTitle.Size = UDim2.new(1, -56, 0, NarrowContent and 42 or 58)
	BannerTitle.TextSize = NarrowContent and 36 or 52
	BannerSubtitle.Position = UDim2.new(0, 28, 0, NarrowContent and 102 or 136)
	BannerSubtitle.TextSize = NarrowContent and 14 or 16

	CardsLayout.FillDirection = VerticalCards and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
	CardsRow.Size = UDim2.new(1, 0, 0, VerticalCards and 446 or 216)
	if VerticalCards then
		InfoCard.Size = UDim2.new(1, 0, 0, 216)
		ServerCard.Size = UDim2.new(1, 0, 0, 216)
	else
		InfoCard.Size = UDim2.new(0.52, -7, 1, 0)
		ServerCard.Size = UDim2.new(0.48, -7, 1, 0)
	end

	local ThumbnailWidth = NarrowContent and 96 or 150
	ServerThumb.Size = UDim2.new(0, ThumbnailWidth, 1, 0)
	ServerTitle.Position = UDim2.new(0, ThumbnailWidth + 14, 0, 20)
	ServerTitle.Size = UDim2.new(1, -(ThumbnailWidth + 28), 0, 24)
	OnlineDot.Position = UDim2.new(0, ThumbnailWidth + 14, 0, 52)
	OnlineLabel.Position = UDim2.new(0, ThumbnailWidth + 30, 0, 46)
	OnlineLabel.Size = UDim2.new(1, -(ThumbnailWidth + 42), 0, 22)

	FooterTitle.Text = NarrowContent and Config.Name or Config.Name .. "  |  " .. PlaceName
	FooterTitle.Size = UDim2.new(1, -56, 1, 0)
	FooterTag.Visible = not NarrowContent
end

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
UpdateLayout()
UpdateData()

task.spawn(function()
	local Success, Info = pcall(function()
		return MarketplaceService:GetProductInfo(game.PlaceId)
	end)
	if Success and Info and type(Info.Name) == "string" and Info.Name ~= "" then
		PlaceName = Info.Name
		PlaceLabel.Text = PlaceName
		UpdateData()
		UpdateLayout()
	end
end)

task.spawn(function()
	while true do
		UpdateData()
		task.wait(1)
	end
end)

ShowState("open")
