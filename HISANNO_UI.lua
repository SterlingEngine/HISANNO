-- HISANNO | Monochrome Lunar UI Hub v2.5.0 (Mobile / Tablet / PC Edition)
-- 8 Sections • Lunar Toast Notifications • Obsidian Action Buttons • Multi-User HISANNO System Message (Hop / Cancel)

if getgenv and getgenv().HISANNO_UNLOAD then pcall(getgenv().HISANNO_UNLOAD) end

local Players         = game:GetService("Players")
local TS              = game:GetService("TweenService")
local UIS             = game:GetService("UserInputService")
local RunService      = game:GetService("RunService")
local Stats           = game:GetService("Stats")
local HttpService     = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local CoreGui         = game:GetService("CoreGui")
local WS              = game:GetService("Workspace")
local LP              = Players.LocalPlayer

------------------------------------------------------------------ GITHUB AUTO-SYNC CONFIG (SterlingEngine/HISANNO)
local GITHUB_USER = (getgenv and getgenv().HISANNO_USER) or "SterlingEngine"
local GITHUB_REPO = (getgenv and getgenv().HISANNO_REPO) or "HISANNO"

local function gh(fileName)
	if not GITHUB_USER or GITHUB_USER == "" or GITHUB_USER == "YOUR_GITHUB_USERNAME" then return "" end
	return "gh://" .. GITHUB_USER .. "/" .. GITHUB_REPO .. "/" .. fileName
end

local CFG = {
	Name    = "HISANNO",
	Sub     = "Premium UI Hub",
	Tag     = "—  Customize  •  Create  •  Enjoy  —",
	Ver     = "2.5.0",
	Key     = "RightShift",
	PillSub = "HISANNO  ·  tap to open",
	Prefix  = "hisanno4_",

	Images = {
		Logo      = gh("logo_h.png"),
		TopBanner = gh("top_banner_hd.png"),
		HasTitle  = true,
		Welcome   = gh("welcome_banner_hd.png"),
		Sidebar   = gh("sidebar_chibi_hd.png"),
		News      = gh("news_thumb_hd.png"),
		Footer    = gh("footer_banner_hd.png"),
	},
	Icons = {
		Moon     = gh("crescent_moon.png"),
		GitHub   = gh("github.png"),
		Discord  = gh("discord.png"),
		Telegram = gh("telegram.png"),
	},
	Links = {
		GitHub   = (GITHUB_USER ~= "" and ("https://github.com/" .. GITHUB_USER .. "/" .. GITHUB_REPO)) or "https://github.com",
		Discord  = "https://discord.gg",
		Telegram = "https://t.me",
	},
}

------------------------------------------------------------------ BASE HELPERS
local Conns      = {}
local SigTracks  = {}
local function conn(s, fn) local c = s:Connect(fn) Conns[#Conns + 1] = c return c end

local function guiParent()
	local ok, h = pcall(function() return gethui and gethui() end)
	if ok and h then return h end
	if pcall(function() return CoreGui.Name end) then return CoreGui end
	return LP:WaitForChild("PlayerGui")
end

local u2o, u2s, v2, rgb = UDim2.fromOffset, UDim2.fromScale, Vector2.new, Color3.fromRGB
local nsk, csk, AC = NumberSequenceKeypoint.new, ColorSequenceKeypoint.new, Enum.TextXAlignment.Center

local C = {
	bg = rgb(8,8,10), card = rgb(14,14,17), inner = rgb(19,19,24), btnBg = rgb(22,22,29),
	pill = rgb(234,234,240), txt = rgb(246,246,250), sub = rgb(162,162,174), dark = rgb(14,14,18),
	trOn = rgb(236,236,244), trOff = rgb(28,28,34), mOn = rgb(16,16,20), mOff = rgb(228,228,238),
	w = Color3.new(1,1,1), b = Color3.new(0,0,0),
	fpsGood = rgb(110,235,145), fpsMid = rgb(245,205,85), fpsBad = rgb(235,85,85),
}
local F = { black = Enum.Font.GothamBlack, bold = Enum.Font.GothamBold, med = Enum.Font.GothamMedium, reg = Enum.Font.Gotham }
local P = { bg = "BackgroundColor3", bt = "BackgroundTransparency", bp = "BorderSizePixel", cd = "ClipsDescendants", ab = "AutoButtonColor", tc = "TextColor3", ts = "TextSize", p = "Position", s = "Size", ap = "AnchorPoint", z = "ZIndex", rot = "Rotation", tx = "Text", f = "Font" }

local function new(cls, pr, par)
	local o = Instance.new(cls)
	for k, v in pairs(pr or {}) do o[P[k] or k] = v end
	o.Parent = par
	return o
end
local function rnd(o, r) return new("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function stk(o, col, th, tr) return new("UIStroke", { Color = col or C.w, Thickness = th or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o) end
local function rim(o, th, bt)
	local s = stk(o, C.w, th or 1, bt or 0.28)
	new("UIGradient", { rot = 38, Transparency = NumberSequence.new({ nsk(0,0.18), nsk(0.35,0.82), nsk(0.72,0.84), nsk(1,0.30) }) }, s)
	return s
end
local function italic(l)
	pcall(function() l.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy, Enum.FontStyle.Italic) end)
end
local function T(par, txt, sz, x, y, w, h, f, col, al, z)
	return new("TextLabel", { bt = 1, tx = txt, ts = sz, p = u2o(x,y), s = u2o(w,h), f = f or F.med, tc = col or C.txt, TextXAlignment = al or Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, z = z or 4 }, par)
end
local function B(par, pos, sz, col, rot, r, z, ap)
	local f = new("Frame", { ap = ap or v2(.5,.5), p = pos, s = sz, rot = rot or 0, bg = col, bp = 0, z = z or 4 }, par)
	if r then rnd(f, r) end
	return f
end
local function card(par, x, y, w, h, r)
	local f = new("Frame", { p = u2o(x,y), s = u2o(w,h), bg = C.card, bt = 0.05, bp = 0, cd = true }, par)
	rnd(f, r or 15) rim(f, 1.15, 0.25)
	new("UIGradient", { rot = 45, Transparency = NumberSequence.new({ nsk(0,0.93), nsk(0.4,0.985), nsk(1,0.96) }) }, B(f, u2s(0,0), u2s(1,1), C.w, 0, r or 15, 1, v2(0,0)))
	return f
end

------------------------------------------------------------------ VECTOR SHAPES (ZERO [] GLYPHS ON ANDROID!)
local function drawSparkle(par, x, y, sz, col, z, tr)
	col, z, tr = col or C.txt, z or 5, tr or 0
	local h = new("Frame", { p = u2o(x,y), s = u2o(sz,sz), bt = 1, z = z }, par)
	local thick = math.max(2, math.floor(sz * 0.22))
	local vBar = B(h, u2s(.5,.5), u2o(thick, sz), col, 0, 9, z) vBar.BackgroundTransparency = tr
	local hBar = B(h, u2s(.5,.5), u2o(sz, thick), col, 0, 9, z) hBar.BackgroundTransparency = tr
	local core = B(h, u2s(.5,.5), u2o(math.max(3, math.floor(sz * 0.42)), math.max(3, math.floor(sz * 0.42))), col, 45, 2, z)
	core.BackgroundTransparency = tr
	return h, { vBar, hBar, core }
end

local function drawCloseX(par, sz, col, z)
	col, z = col or C.txt, z or 6
	local h = new("Frame", { ap = v2(.5,.5), p = u2s(.5,.5), s = u2o(sz,sz), bt = 1, z = z }, par)
	local b1 = B(h, u2s(.5,.5), u2o(sz, 2), col, 45, 2, z)
	local b2 = B(h, u2s(.5,.5), u2o(sz, 2), col, -45, 2, z)
	return h, b1, b2
end

local function drawChevron(par, x, y, sz, col, z)
	col, z = col or C.sub, z or 5
	local h = new("Frame", { ap = v2(.5,.5), p = u2o(x,y), s = u2o(sz,sz), bt = 1, z = z }, par)
	B(h, u2s(.34,.52), u2o(math.max(5, math.floor(sz*.48)), 1.8), col, 38, 2, z)
	B(h, u2s(.66,.52), u2o(math.max(5, math.floor(sz*.48)), 1.8), col, -38, 2, z)
	return h
end

local function drawPulseIcon(par, sz, col, z)
	col, z = col or C.txt, z or 6
	local h = new("Frame", { ap = v2(.5,.5), p = u2s(.5,.5), s = u2o(sz,sz), bt = 1, z = z }, par)
	B(h, u2s(.16,.52), u2s(.22,.10), col, 0, 2, z)
	B(h, u2s(.34,.36), u2s(.10,.42), col, 22, 2, z)
	B(h, u2s(.48,.52), u2s(.10,.56), col, -20, 2, z)
	B(h, u2s(.62,.60), u2s(.10,.36), col, 24, 2, z)
	B(h, u2s(.80,.52), u2s(.22,.10), col, 0, 2, z)
	return h
end

------------------------------------------------------------------ ASYNC GITHUB & ASSET RESOLVER (Android + PC Bulletproof!)
local GENV         = (getgenv and getgenv()) or _G or {}
local _writefile   = writefile or GENV.writefile
local _readfile    = readfile or GENV.readfile
local _isfile      = isfile or GENV.isfile
local _customasset = getcustomasset or getsynasset or GENV.getcustomasset or GENV.getsynasset

local AssetMemCache = {}
local AssetWaiters  = {}

local function isValidImageBytes(d)
	if type(d) ~= "string" or #d < 64 then return false end
	local b1, b2, b3, b4 = d:byte(1, 4)
	return (b1 == 137 and b2 == 80 and b3 == 78 and b4 == 71) or (b1 == 255 and b2 == 216 and b3 == 255)
end

local function httpFetchText(url)
	local ok0, b0 = pcall(function() return game:HttpGet(url, true) end)
	if ok0 and type(b0) == "string" and #b0 > 0 then return b0 end
	local ok1, b1 = pcall(function() return game:HttpGet(url) end)
	if ok1 and type(b1) == "string" and #b1 > 0 then return b1 end
	local reqFn = request or http_request or GENV.request or GENV.http_request or (syn and syn.request) or (http and http.request)
	if reqFn then
		local ok2, res = pcall(reqFn, { Url = url, Method = "GET" })
		if ok2 and res and type(res.Body) == "string" then return res.Body end
	end
	return nil
end

local function httpFetchBytes(url)
	local b = httpFetchText(url)
	if b and isValidImageBytes(b) then return b end
	return nil
end

local function fetchAndCacheUrl(url, fname)
	if not (_writefile and _customasset) then return "" end
	local cachedOk = false
	if _isfile then
		local okI, ex = pcall(_isfile, fname)
		cachedOk = (okI and ex == true)
	end
	if cachedOk and _readfile then
		local okR, old = pcall(_readfile, fname)
		if okR and not isValidImageBytes(old) then cachedOk = false end
	elseif (not _isfile) and _readfile then
		local okR, old = pcall(_readfile, fname)
		cachedOk = (okR and isValidImageBytes(old))
	end
	if not cachedOk then
		local body = httpFetchBytes(url)
		if not body then return "" end
		if not pcall(_writefile, fname, body) then return "" end
	end
	local okA, asset = pcall(_customasset, fname)
	if okA and type(asset) == "string" and asset ~= "" then return asset end
	return ""
end

local function resolveAssetSync(src)
	if not src or src == "" then return "" end
	local ghUser, ghRepo, ghFile = src:match("^gh://([^/]+)/([^/]+)/(.+)$")
	if ghUser then
		local flatName = CFG.Prefix .. ghFile:gsub("[^%w%._%-]", "_")
		local base = "https://raw.githubusercontent.com/" .. ghUser .. "/" .. ghRepo
		local res = fetchAndCacheUrl(base .. "/main/" .. ghFile, flatName)
		if res ~= "" then return res end
		return fetchAndCacheUrl(base .. "/master/" .. ghFile, flatName)
	end
	if src:match("^https?://") then
		local ext = src:match("%.jpe?g") and ".jpg" or ".png"
		local fname = CFG.Prefix .. tostring(#src) .. "_" .. src:sub(-18):gsub("%W", "") .. ext
		return fetchAndCacheUrl(src, fname)
	end
	local digits = tostring(src):match("(%d+)")
	if digits then return "rbxassetid://" .. digits end
	return src
end

local function loadAssetAsync(src, onReady)
	if not src or src == "" then return end
	if AssetMemCache[src] ~= nil then
		if AssetMemCache[src] ~= "" then task.spawn(onReady, AssetMemCache[src]) end
		return
	end
	if AssetWaiters[src] then
		table.insert(AssetWaiters[src], onReady)
		return
	end
	AssetWaiters[src] = { onReady }
	task.spawn(function()
		local res = resolveAssetSync(src)
		AssetMemCache[src] = res
		local list = AssetWaiters[src]
		AssetWaiters[src] = nil
		if res ~= "" and list then
			for _, cb in ipairs(list) do task.spawn(cb, res) end
		end
	end)
end

local function isDirectVerifiedAsset(u)
	return type(u) == "string" and u ~= "" and (not u:match("^rbxassetid://")) and (not u:match("^rbxthumb://"))
end

-- Helper to attach crisp H logo inside any badge (notifications, modals, floating button)
local function attachMiniLogo(par, sz, fontSz, z)
	local fb = T(par, "H", fontSz or math.floor(sz * 0.62), 0, 0, sz, sz, F.black, C.txt, AC, z)
	fb.Size = u2s(1, 1)
	italic(fb)
	loadAssetAsync(CFG.Images.Logo, function(resLogo)
		if not par or not par.Parent then return end
		local isLocal = isDirectVerifiedAsset(resLogo)
		if isLocal then fb.Visible = false end
		local lg = new("ImageLabel", {
			ap = v2(.5,.5), p = u2s(.5,.5), s = u2o(math.floor(sz * 0.72), math.floor(sz * 0.72)),
			bt = 1, Image = resLogo, ImageTransparency = isLocal and 0 or 0.96,
			ScaleType = Enum.ScaleType.Fit, z = z + 1,
		}, par)
		if isLocal then return end
		for _ = 1, 20 do
			if not lg or not lg.Parent then return end
			if lg.IsLoaded then lg.ImageTransparency, fb.Visible = 0, false return end
			task.wait(0.12)
		end
	end)
end

-- Procedural dark monochrome anime scene while HD banners download
local function buildMonoScene(w, style)
	if style == "hero" or style == "footer" or style == "welcome" then
		local tx = (style == "hero") and 0.62 or 0.74
		local pc = rgb(26,26,32)
		B(w, u2s(tx, .55), u2o(7, 90), pc, -4, nil, 1)
		B(w, u2s(tx + .08, .54), u2o(7, 90), pc, -4, nil, 1)
		B(w, u2s(tx + .04, .26), u2o(115, 8), pc, -5, 2, 1)
		B(w, u2s(tx + .04, .40), u2o(95, 5), pc, -5, 2, 1)
		B(w, u2s(tx + .04, .38), u2o(170, 110), rgb(210,210,225), 0, 99, 1).BackgroundTransparency = 0.91
	elseif style == "chibi" then
		local head = B(w, u2s(.5, .64), u2o(58, 48), rgb(30,30,37), 0, 26, 1)
		stk(head, rgb(140,140,155), 1.2, 0.45)
		B(head, u2s(.34,.54), u2o(9, 2), C.txt, -8, 2, 2)
		B(head, u2s(.66,.54), u2o(9, 2), C.txt, 8, 2, 2)
		T(w, "♡", 10, 10, 6, 16, 16, F.bold, C.txt, AC, 2)
	end
end

local function art(par, key, r, dim, style, cb)
	local w = new("Frame", { s = u2s(1,1), bg = C.w, bp = 0, cd = true, z = 1 }, par)
	if r and r > 0 then rnd(w, r) end
	new("UIGradient", { rot = 25, Color = ColorSequence.new({ csk(0,rgb(13,13,17)), csk(0.5,rgb(28,28,35)), csk(1,rgb(15,15,20)) }) }, w)
	local scene = new("Frame", { s = u2s(1,1), bt = 1, z = 1 }, w)
	buildMonoScene(scene, style)

	loadAssetAsync(CFG.Images[key], function(resolved)
		if not w or not w.Parent then return end
		local isLocal = isDirectVerifiedAsset(resolved)
		if isLocal then
			if scene and scene.Parent then scene.Visible = false end
			if cb then cb(true) end
		end
		local im = new("ImageLabel", {
			s = u2s(1,1), bt = 1, Image = resolved,
			ImageTransparency = isLocal and 0 or 0.96,
			ScaleType = Enum.ScaleType.Crop, z = 3,
		}, w)
		if r and r > 0 then rnd(im, r) end
		if isLocal then
			if dim and dim > 0 then
				B(w, u2s(0,0), u2s(1,1), C.b, 0, nil, 4, v2(0,0)).BackgroundTransparency = 1 - dim
			end
			return
		end
		for _ = 1, 25 do
			if not im or not im.Parent then return end
			if im.IsLoaded then
				im.ImageTransparency = 0
				if scene and scene.Parent then scene.Visible = false end
				if dim and dim > 0 then
					B(w, u2s(0,0), u2s(1,1), C.b, 0, nil, 4, v2(0,0)).BackgroundTransparency = 1 - dim
				end
				if cb then cb(true) end
				return
			end
			task.wait(0.12)
		end
	end)
	return w
end

------------------------------------------------------------------ MONOCHROME VECTOR ICONS (All 8 Sections + Socials!)
local function icon(par, k, x, y, sz, col, z)
	col, z = col or C.txt, z or 4
	local h = new("Frame", { p = u2o(x,y), s = u2o(sz,sz), bt = 1, z = z }, par)
	local fb = new("Frame", { s = u2s(1,1), bt = 1, z = z }, h)

	if k == "Home" then
		B(fb, u2s(.34,.3), u2o(math.floor(sz*.48),2.2), col, -40, 2, z) B(fb, u2s(.66,.3), u2o(math.floor(sz*.48),2.2), col, 40, 2, z)
		B(fb, u2s(.5,.88), u2s(.62,.48), col, 0, 3, z, v2(.5,1))
	elseif k == "Gameplay" then
		-- Crisp monochrome gamepad icon
		local body = new("Frame", { ap = v2(.5,.5), p = u2s(.5,.52), s = u2s(.88,.56), bt = 1, z = z }, fb)
		rnd(body, 5) stk(body, col, 1.6)
		B(body, u2s(.28,.5), u2o(5, 1.8), col, 0, 1, z)
		B(body, u2s(.28,.5), u2o(1.8, 5), col, 0, 1, z)
		B(body, u2s(.70,.42), u2o(2.5, 2.5), col, 0, 9, z)
		B(body, u2s(.78,.58), u2o(2.5, 2.5), col, 0, 9, z)
	elseif k == "Ball" then
		-- Crisp monochrome sphere + tilted orbital seam
		local c = new("Frame", { ap = v2(.5,.5), p = u2s(.5,.5), s = u2s(.84,.84), bt = 1, z = z }, fb)
		rnd(c, 99) stk(c, col, 1.6)
		B(c, u2s(.5,.5), u2s(.86,.12), col, -28, 2, z)
		B(c, u2s(.5,.5), u2s(.30,.30), col, 0, 99, z)
	elseif k == "Movement" then
		-- Crisp double forward speed chevrons ">>"
		B(fb, u2s(.34,.36), u2o(math.floor(sz*.44), 2), col, 38, 2, z)
		B(fb, u2s(.34,.64), u2o(math.floor(sz*.44), 2), col, -38, 2, z)
		B(fb, u2s(.68,.36), u2o(math.floor(sz*.44), 2), col, 38, 2, z)
		B(fb, u2s(.68,.64), u2o(math.floor(sz*.44), 2), col, -38, 2, z)
	elseif k == "Visuals" then
		-- Crisp monochrome eye icon
		local eye = new("Frame", { ap = v2(.5,.5), p = u2s(.5,.5), s = u2s(.88,.54), bt = 1, z = z }, fb)
		rnd(eye, 99) stk(eye, col, 1.6)
		B(eye, u2s(.5,.5), u2o(math.max(4, math.floor(sz*.28)), math.max(4, math.floor(sz*.28))), col, 0, 99, z)
	elseif k == "Automation" or k == "Bolt" then
		-- Crisp lightning bolt / automation spark
		B(fb, u2s(.46,.34), u2s(.24,.54), col, 24, 2, z) B(fb, u2s(.5,.5), u2s(.52,.16), col, 0, 2, z) B(fb, u2s(.54,.66), u2s(.24,.54), col, 24, 2, z)
	elseif k == "Cube" then
		local b = new("Frame", { ap = v2(.5,.5), p = u2s(.5,.5), s = u2s(.68,.68), rot = 45, bt = 1, z = z }, fb)
		stk(b, col, 1.8) rnd(b, 3) B(fb, u2s(.5,.5), u2s(.32,.32), col, 45, nil, z)
	elseif k == "Gear" then
		for d = 0, 135, 45 do B(fb, u2s(.5,.5), u2s(.88,.24), col, d, 2, z) end
		B(fb, u2s(.5,.5), u2s(.66,.66), col, 0, 99, z) B(fb, u2s(.5,.5), u2s(.3,.3), C.card, 0, 99, z+1).Name = "Cut"
	elseif k == "Info" then
		local r = B(fb, u2s(.5,.5), u2s(.84,.84), col, 0, 99, z)
		local it = T(r, "i", math.floor(sz*.62), 0, 0, sz, sz, F.black, C.card, AC, z+1) it.Name, it.Size = "Cut", u2s(1,1)
	elseif k == "Mega" then
		B(fb, u2s(.46,.48), u2s(.56,.42), col, 0, 3, z) B(fb, u2s(.74,.48), u2s(.16,.68), col, 0, 2, z) B(fb, u2s(.32,.62), u2s(.16,.28), col, 18, 2, z, v2(.5,0))
	elseif k == "Clock" then
		local c = new("Frame", { ap = v2(.5,.5), p = u2s(.5,.5), s = u2s(.84,.84), bt = 1, z = z }, fb)
		rnd(c, 99) stk(c, col, 1.4)
		B(c, u2s(.46,.22), u2s(.12,.32), col, 0, nil, z, v2(0,0)) B(c, u2s(.46,.48), u2s(.28,.12), col, 0, nil, z, v2(0,0))
	elseif k == "PC" then
		local s = new("Frame", { ap = v2(.5,0), p = u2s(.5,.14), s = u2s(.84,.58), bt = 1, z = z }, fb)
		rnd(s, 3) stk(s, col, 1.4) B(fb, u2s(.5,.80), u2s(.48,.12), col, 0, 2, z)
	elseif k == "Cal" then
		local c = new("Frame", { ap = v2(.5,.5), p = u2s(.5,.52), s = u2s(.82,.76), bt = 1, z = z }, fb)
		rnd(c, 3) stk(c, col, 1.4) B(c, u2s(0,0), u2s(1,.28), col, 0, nil, z, v2(0,0))
	elseif k == "GitHub" then
		B(fb, u2s(.5,.54), u2s(.82,.82), col, 0, 99, z)
		B(fb, u2s(.26,.18), u2s(.22,.22), col, 18, 2, z) B(fb, u2s(.74,.18), u2s(.22,.22), col, -18, 2, z)
		B(fb, u2s(.5,.98), u2s(.32,.26), C.inner, 0, 4, z+1, v2(.5,1)).Name = "Cut"
	elseif k == "Discord" then
		local pad = B(fb, u2s(.5,.5), u2s(.88,.66), col, 0, 7, z)
		B(pad, u2s(.34,.48), u2o(4,4), C.inner, 0, 9, z+1).Name = "Cut"
		B(pad, u2s(.66,.48), u2o(4,4), C.inner, 0, 9, z+1).Name = "Cut"
	elseif k == "Telegram" then
		B(fb, u2s(.48,.44), u2s(.78,.22), col, -24, 3, z)
		B(fb, u2s(.56,.58), u2s(.56,.24), col, -58, 3, z)
	else
		T(fb, "★", math.floor(sz*.92), 0, 0, sz, sz, F.black, col, AC, z)
	end

	loadAssetAsync(CFG.Icons[k], function(res)
		if not h or not h.Parent then return end
		local isLocal = isDirectVerifiedAsset(res)
		if isLocal and fb and fb.Parent then fb.Visible = false end
		local im = new("ImageLabel", { s = u2s(1,1), bt = 1, Image = res, ImageColor3 = col, ImageTransparency = isLocal and 0 or 0.96, ScaleType = Enum.ScaleType.Fit, z = z+2 }, h)
		if isLocal then return end
		for _ = 1, 20 do
			if not im or not im.Parent then return end
			if im.IsLoaded then im.ImageTransparency, fb.Visible = 0, false return end
			task.wait(0.12)
		end
	end)
	return h
end

------------------------------------------------------------------ CRESCENT MOON SWITCH
local function moonSwitch(par, defOn, cb)
	local st = (defOn == true)
	local tr = new("TextButton", { tx = "", ab = false, ap = v2(1,.5), p = UDim2.new(1,-16,.5,0), s = u2o(52,26), bg = st and C.trOn or C.trOff, bp = 0, cd = true, z = 4 }, par)
	rnd(tr, 13) local trS = stk(tr, C.w, 1, st and 0.25 or 0.72)

	local _, sLParts = drawSparkle(tr, 9, 8, 9, C.mOn, 5, st and 0.15 or 1)
	local _, sRParts = drawSparkle(tr, 32, 8, 9, C.mOff, 5, st and 1 or 0.35)

	local mh = new("Frame", { ap = v2(0,.5), p = UDim2.new(0, st and 29 or 4, .5, 0), s = u2o(19,19), rot = st and -18 or 12, bt = 1, z = 6 }, tr)
	local mOut = B(mh, u2s(0,0), u2s(1,1), st and C.mOn or C.mOff, 0, 99, 6, v2(0,0))
	local mCut = B(mh, u2o(6,-3), u2o(16,16), st and C.trOn or C.trOff, 0, 99, 7, v2(0,0))

	local mIm
	loadAssetAsync(CFG.Icons.Moon, function(resMoon)
		if not mh or not mh.Parent then return end
		local isLocal = isDirectVerifiedAsset(resMoon)
		if isLocal then mOut.Visible, mCut.Visible = false, false end
		mIm = new("ImageLabel", { s = u2s(1,1), bt = 1, Image = resMoon, ImageColor3 = st and C.mOn or C.mOff, ImageTransparency = isLocal and 0 or 0.96, ScaleType = Enum.ScaleType.Fit, z = 8 }, mh)
		if isLocal then
			mIm.ImageColor3 = st and C.mOn or C.mOff
			return
		end
		for _ = 1, 20 do
			if not mIm or not mIm.Parent then return end
			if mIm.IsLoaded then
				mIm.ImageColor3 = st and C.mOn or C.mOff
				mIm.ImageTransparency, mOut.Visible, mCut.Visible = 0, false, false
				return
			end
			task.wait(0.12)
		end
	end)

	tr.Activated:Connect(function()
		st = not st
		local ti, bg, fg = TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), st and C.trOn or C.trOff, st and C.mOn or C.mOff
		TS:Create(tr, ti, { BackgroundColor3 = bg }):Play() TS:Create(trS, ti, { Transparency = st and 0.25 or 0.72 }):Play()
		TS:Create(mh, ti, { Position = UDim2.new(0, st and 29 or 4, .5, 0), Rotation = st and -18 or 12 }):Play()
		TS:Create(mOut, ti, { BackgroundColor3 = fg }):Play() TS:Create(mCut, ti, { BackgroundColor3 = bg }):Play()
		if mIm then TS:Create(mIm, ti, { ImageColor3 = fg }):Play() end
		for _, p in ipairs(sLParts) do TS:Create(p, ti, { BackgroundTransparency = st and 0.15 or 1 }):Play() end
		for _, p in ipairs(sRParts) do TS:Create(p, ti, { BackgroundTransparency = st and 1 or 0.35 }):Play() end
		if cb then cb(st) end
	end)
end

------------------------------------------------------------------ GUI ROOT & UNLOAD
local gui = new("ScreenGui", { Name = "HISANNO_" .. math.random(1000,9999), ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999 })
pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
gui.Parent = guiParent()

local alive = true
local function unload()
	alive = false
	for _, trk in ipairs(SigTracks) do pcall(function() trk:Stop(0) trk:Destroy() end) end
	SigTracks = {}
	for _, c in ipairs(Conns) do pcall(function() c:Disconnect() end) end
	pcall(function() gui:Destroy() end)
	if getgenv then getgenv().HISANNO_UNLOAD = nil end
end
if getgenv then getgenv().HISANNO_UNLOAD = unload end

local State = {
	notif = true,
	peerDetect = true,
	scale = "Auto",
	favs = { gp_ready = true, bl_ind = true, mv_hud = true, vs_lunar = true, au_det = true },
	favOnly = false,
}

------------------------------------------------------------------ SIGNATURE HISANNO MONOCHROME TOAST NOTIFICATIONS
local toasts = new("Frame", { ap = v2(1,0), p = UDim2.new(1,-16,0,16), s = u2o(300,380), bt = 1, z = 60 }, gui)
new("UIListLayout", { Padding = UDim.new(0,8), HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Top }, toasts)

local function notify(msg, force)
	if not State.notif and not force then return end
	local slot = new("Frame", { s = u2o(292, 58), bt = 1, z = 60 }, toasts)

	local box = new("Frame", {
		p = u2o(320, 0), s = u2o(292, 58),
		bg = rgb(12, 12, 16), bt = 0.04, bp = 0, cd = true, z = 61,
	}, slot)
	rnd(box, 13)
	rim(box, 1.2, 0.22)
	new("UIGradient", {
		rot = 35,
		Color = ColorSequence.new({ csk(0, rgb(28,28,36)), csk(0.55, rgb(14,14,19)), csk(1, rgb(10,10,14)) }),
	}, B(box, u2s(0,0), u2s(1,1), C.w, 0, 13, 61, v2(0,0))).Parent.BackgroundTransparency = 0.35

	-- Left rounded-square H logo badge inside toast
	local badge = B(box, u2o(29, 28), u2o(36, 36), rgb(20, 20, 27), 0, 10, 63)
	rim(badge, 1, 0.35)
	attachMiniLogo(badge, 36, 20, 64)

	-- Header + vector sparkle + message
	T(box, CFG.Name, 11, 56, 8, 120, 14, F.black, rgb(205, 205, 218), nil, 63)
	drawSparkle(box, 116, 11, 8, C.sub, 63, 0.25)
	T(box, os.date("%H:%M"), 10, 238, 8, 42, 14, F.reg, C.sub, Enum.TextXAlignment.Right, 63)

	local lb = T(box, msg, 12, 56, 24, 224, 22, F.bold, C.txt, nil, 63)
	lb.TextTruncate = Enum.TextTruncate.AtEnd

	-- Bottom lunar silver countdown progress bar
	local barTrack = B(box, u2o(0, 55), u2o(292, 3), rgb(28, 28, 36), 0, nil, 63, v2(0,0))
	local barFill  = B(barTrack, u2s(0,0), u2s(1,1), C.pill, 0, 2, 64, v2(0,0))

	TS:Create(box, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = u2o(0, 0) }):Play()
	TS:Create(barFill, TweenInfo.new(2.8, Enum.EasingStyle.Linear), { Size = u2s(0, 1) }):Play()

	task.delay(2.85, function()
		pcall(function()
			TS:Create(box, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = u2o(320, 0) }):Play()
			task.wait(0.26)
			slot:Destroy()
		end)
	end)
end

------------------------------------------------------------------ SERVER HOP & MULTI-USER "HISANNO SYSTEM MESSAGE" MODAL
local hoppingBusy = false
local function serverHop()
	if hoppingBusy then return end
	hoppingBusy = true
	notify("Поиск другого сервера...", true)
	task.spawn(function()
		local targetId = nil
		local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100"
		local raw = httpFetchText(url)
		if raw then
			local okJ, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
			if okJ and type(decoded) == "table" and type(decoded.data) == "table" then
				for _, srv in ipairs(decoded.data) do
					local id = srv.id
					local playing = tonumber(srv.playing) or 0
					local maxP = tonumber(srv.maxPlayers) or 0
					if type(id) == "string" and id ~= game.JobId and playing > 0 and playing < maxP then
						targetId = id
						break
					end
				end
			end
		end
		local okTp = pcall(function()
			if targetId then
				TeleportService:TeleportToPlaceInstance(game.PlaceId, targetId, LP)
			else
				TeleportService:Teleport(game.PlaceId, LP)
			end
		end)
		if not okTp then
			hoppingBusy = false
			notify("Не удалось сменить сервер", true)
		end
	end)
end

local activeSysModal = nil
local function showSystemMessage(peerLabel)
	if activeSysModal and activeSysModal.Parent then return end

	local ov = new("Frame", {
		Name = "HISANNO_SystemMessage", s = u2s(1,1),
		bg = C.b, bt = 1, Active = true, z = 80,
	}, gui)
	activeSysModal = ov
	TS:Create(ov, TweenInfo.new(0.2), { BackgroundTransparency = 0.42 }):Play()

	local box = new("Frame", {
		ap = v2(.5,.5), p = u2s(.5,.5), s = u2o(430, 206),
		bg = rgb(12, 12, 16), bt = 0.02, bp = 0, cd = true, z = 81,
	}, ov)
	rnd(box, 16)
	rim(box, 1.4, 0.18)

	local mScale = new("UIScale", { Scale = 0.84 }, box)
	local cam = WS.CurrentCamera
	local vp = (cam and cam.ViewportSize) or v2(1280, 720)
	local targetModalScale = math.clamp(math.min(vp.X * 0.9 / 430, vp.Y * 0.9 / 206, 1.08), 0.65, 1.08)
	TS:Create(mScale, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = targetModalScale }):Play()

	-- Subtle monochrome anime banner backdrop inside System Message
	art(box, "Welcome", 16, 0.78, "welcome")
	new("UIGradient", {
		Transparency = NumberSequence.new({ nsk(0, 0.08), nsk(0.65, 0.25), nsk(1, 0.50) }),
	}, B(box, u2s(0,0), u2s(1,1), C.card, 0, 16, 82, v2(0,0)))

	-- Header bar: H badge + "HISANNO System Message"
	local hBadge = B(box, u2o(34, 30), u2o(32, 32), rgb(20, 20, 27), 0, 9, 84)
	rim(hBadge, 1, 0.32)
	attachMiniLogo(hBadge, 32, 18, 85)

	T(box, "HISANNO System Message", 16, 58, 14, 270, 20, F.black, C.txt, nil, 84)
	T(box, peerLabel and ("Обнаружен: " .. peerLabel) or "Активность на сервере", 11, 58, 33, 270, 14, F.reg, C.sub, nil, 84)
	drawSparkle(box, 396, 20, 12, C.txt, 84, 0.18)

	B(box, u2o(18, 56), u2o(394, 1), C.w, 0, nil, 84, v2(0,0)).BackgroundTransparency = 0.85

	-- Main Russian prompt
	local msgLbl = T(
		box,
		"В этом сервере есть пользователь HISANNO.\nЖелаете поменять сервер?",
		14, 22, 68, 386, 62, F.bold, C.txt, nil, 84
	)
	msgLbl.TextWrapped = true
	msgLbl.LineHeight = 1.25

	local function closeModal()
		if not ov or not ov.Parent then return end
		activeSysModal = nil
		TS:Create(mScale, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = targetModalScale * 0.85 }):Play()
		TS:Create(ov, TweenInfo.new(0.16), { BackgroundTransparency = 1 }):Play()
		task.delay(0.17, function() pcall(function() ov:Destroy() end) end)
	end

	-- "Cancel" button (sleek dark obsidian glass)
	local cancelBtn = new("TextButton", {
		tx = "Cancel", f = F.bold, ts = 13, tc = C.txt, ab = false,
		p = u2o(22, 148), s = u2o(186, 40), bg = C.btnBg, bt = 0.06, z = 85,
	}, box)
	rnd(cancelBtn, 10)
	rim(cancelBtn, 1.1, 0.32)
	cancelBtn.Activated:Connect(function()
		closeModal()
		notify("Остаёмся на текущем сервере", true)
	end)

	-- "Hop" button (sleek lunar contrast accent with arrow badge)
	local hopBtn = new("TextButton", {
		tx = "", ab = false,
		p = u2o(222, 148), s = u2o(186, 40), bg = C.pill, bt = 0.02, z = 85,
	}, box)
	rnd(hopBtn, 10)
	new("UIGradient", {
		rot = 90,
		Color = ColorSequence.new({ csk(0, rgb(250,250,255)), csk(1, rgb(205,205,216)) }),
	}, hopBtn)
	T(hopBtn, "Hop", 14, 0, 0, 166, 40, F.black, C.dark, AC, 86)
	local hopAr = B(hopBtn, u2o(158, 20), u2o(22, 22), C.dark, 0, 11, 86)
	T(hopAr, "→", 12, 0, 0, 22, 22, F.black, C.txt, AC, 87)
	hopBtn.Activated:Connect(function()
		closeModal()
		serverHop()
	end)
end

-- Silent Zero-Weight Roblox Animator Presence Handshake (Detects 2+ HISANNO users on the same server natively!)
local SIG_R15_A, SIG_R15_B = "507770453", "507770677"
local SIG_R6_A,  SIG_R6_B  = "128853357", "129423131"
local AlertedUsers = {}

local function applyHisannoSignature(char)
	if not char or not alive then return end
	task.spawn(function()
		local hum = char:WaitForChild("Humanoid", 8)
		if not hum or not alive then return end
		local animator = hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 5)
		if not animator or not alive then return end

		for _, old in ipairs(SigTracks) do pcall(function() old:Stop(0) old:Destroy() end) end
		SigTracks = {}

		local isR6 = (hum.RigType == Enum.HumanoidRigType.R6)
		local ids = isR6 and { SIG_R6_A, SIG_R6_B } or { SIG_R15_A, SIG_R15_B }
		for _, id in ipairs(ids) do
			pcall(function()
				local anim = Instance.new("Animation")
				anim.AnimationId = "rbxassetid://" .. id
				local trk = animator:LoadAnimation(anim)
				trk.Priority = Enum.AnimationPriority.Idle
				trk.Looped = true
				trk:Play(0, 0.0001, 0)
				trk:AdjustWeight(0.0001, 0)
				trk:AdjustSpeed(0)
				SigTracks[#SigTracks + 1] = trk
			end)
		end
	end)
end

local function isPlayerUsingHisanno(plr)
	if not plr or plr == LP then return false end
	local ok, matched = pcall(function()
		local ch = plr.Character
		if not ch then return false end
		local hum = ch:FindFirstChildOfClass("Humanoid")
		local anim = hum and hum:FindFirstChildOfClass("Animator")
		if not anim then return false end
		local hasA, hasB = false, false
		for _, trk in ipairs(anim:GetPlayingAnimationTracks()) do
			local aid = tostring(trk.Animation and trk.Animation.AnimationId or "")
			if aid:find(SIG_R15_A, 1, true) or aid:find(SIG_R6_A, 1, true) then hasA = true end
			if aid:find(SIG_R15_B, 1, true) or aid:find(SIG_R6_B, 1, true) then hasB = true end
		end
		return hasA and hasB
	end)
	return ok and matched == true
end

if LP.Character then applyHisannoSignature(LP.Character) end
if LP.CharacterAdded then conn(LP.CharacterAdded, applyHisannoSignature) end

task.spawn(function()
	while alive do
		task.wait(3)
		if not alive then break end
		if State.peerDetect and Players.GetPlayers then
			local okP, list = pcall(function() return Players:GetPlayers() end)
			if okP and type(list) == "table" then
				for _, plr in ipairs(list) do
					if plr ~= LP and not AlertedUsers[plr.UserId] and isPlayerUsingHisanno(plr) then
						AlertedUsers[plr.UserId] = true
						showSystemMessage("@" .. tostring(plr.Name))
						break
					end
				end
			end
		end
	end
end)

------------------------------------------------------------------ MAIN WINDOW, TOP ISLAND [–] & FLOATING H LOGO [X]
local win = new("Frame", { Name = "Window", ap = v2(.5,.5), p = u2s(.5,.5), s = u2o(1000,563), bg = C.bg, bp = 0, cd = true }, gui)
rnd(win, 18) rim(win, 1.4, 0.25)

local uiscale = new("UIScale", {}, win)
local function getTargetScale()
	local cam = WS.CurrentCamera
	if not cam or cam.ViewportSize.X <= 0 then return 1 end
	local vp = cam.ViewportSize
	local margin = (UIS.TouchEnabled and not UIS.KeyboardEnabled) and 0.88 or 0.93
	local base = math.min(vp.X * margin / 1000, vp.Y * margin / 563, 1.4)
	return math.max(0.32, base * (({ Auto = 1, ["85%"] = 0.85, ["100%"] = 1, ["115%"] = 1.15 })[State.scale] or 1))
end
local function updateScale() uiscale.Scale = getTargetScale() end
updateScale()
if WS.CurrentCamera then conn(WS.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), updateScale) end

-- [–] TOP-CENTER DYNAMIC ISLAND PILL
local topPillWrap = new("Frame", {
	Name = "TopIslandPill", ap = v2(.5,0), p = UDim2.new(.5, 0, 0, -70), s = u2o(226, 48),
	bt = 1, Visible = false, z = 30,
}, gui)
new("UIScale", { Scale = (UIS.TouchEnabled and not UIS.KeyboardEnabled) and 0.92 or 1 }, topPillWrap)

local earL = B(topPillWrap, u2s(0,.5), u2o(12, 30), C.fpsBad, 0, 8, 30, v2(0,.5))
local earR = B(topPillWrap, u2s(1,.5), u2o(12, 30), C.fpsBad, 0, 8, 30, v2(1,.5))

local pillBody = new("TextButton", {
	tx = "", ab = false, ap = v2(.5,.5), p = u2s(.5,.5), s = u2o(218, 48),
	bg = rgb(16,17,21), bp = 0, z = 31,
}, topPillWrap)
rnd(pillBody, 16) stk(pillBody, rgb(55,58,68), 1.2, 0.25)

local pulseCircle = B(pillBody, u2o(26, 24), u2o(34, 34), rgb(26,28,34), 0, 17, 32)
stk(pulseCircle, rgb(70,74,86), 1, 0.35)
drawPulseIcon(pulseCircle, 18, C.txt, 33)

local fpsPingLbl = new("TextLabel", {
	bt = 1, RichText = true, tx = '<b><font color="#6EEB91">60</font> FPS  ·  <font color="#F5CD55">40</font> ms</b>',
	ts = 14, p = u2o(52, 6), s = u2o(156, 19), f = F.bold, tc = C.txt,
	TextXAlignment = Enum.TextXAlignment.Left, z = 33,
}, pillBody)
local pillSubLbl = T(pillBody, CFG.PillSub, 11, 52, 25, 156, 16, F.med, C.sub, nil, 33)
pillSubLbl.TextTruncate = Enum.TextTruncate.AtEnd

do
	local acc, frames = 0, 0
	conn(RunService.RenderStepped, function(dt)
		acc = acc + dt
		frames = frames + 1
		if acc < 0.6 then return end
		local fps = math.floor(frames / acc + 0.5)
		acc, frames = 0, 0
		if not topPillWrap.Visible then return end

		local fpsHex = (fps >= 50 and "#6EEB91") or (fps >= 28 and "#F5CD55") or "#EB5555"
		local earCol = (fps >= 50 and rgb(225,225,235)) or (fps >= 28 and C.fpsMid) or C.fpsBad
		earL.BackgroundColor3, earR.BackgroundColor3 = earCol, earCol

		local okP, pingVal = pcall(function() return math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
		local ping = (okP and pingVal) or 42
		local pingHex = (ping <= 90 and "#6EEB91") or (ping <= 170 and "#F5CD55") or "#EB5555"

		fpsPingLbl.Text = string.format('<font color="%s">%d</font> FPS  ·  <font color="%s">%d</font> ms', fpsHex, fps, pingHex, ping)
	end)
end

-- [X] FLOATING DRAGGABLE ROUNDED-SQUARE "H" LOGO BUTTON
local hiddenMode, animBusy = nil, false
local isTouchOnly = (UIS.TouchEnabled and not UIS.KeyboardEnabled)
local hBtnTargetScale = isTouchOnly and 0.95 or 1.0

local hBtnWrap = new("Frame", {
	Name = "HISANNO_LogoButton", ap = v2(.5,.5),
	p = UDim2.new(0, 48, 0.28, 0), s = u2o(58, 58),
	bt = 1, Visible = false, z = 35,
}, gui)
local hBtnScale = new("UIScale", { Scale = 0 }, hBtnWrap)

B(hBtnWrap, u2s(.5,.5), u2o(64, 64), C.b, 0, 18, 34).BackgroundTransparency = 0.58

local hBtn = new("TextButton", {
	tx = "", ab = false, ap = v2(.5,.5), p = u2s(.5,.5), s = u2o(56, 56),
	bg = rgb(13, 13, 17), bt = 0.03, bp = 0, cd = true, z = 35,
}, hBtnWrap)
rnd(hBtn, 15)
rim(hBtn, 1.4, 0.18)
new("UIGradient", {
	rot = 45,
	Transparency = NumberSequence.new({ nsk(0, 0.88), nsk(0.45, 0.98), nsk(1, 0.93) }),
}, B(hBtn, u2s(0,0), u2s(1,1), C.w, 0, 15, 35, v2(0,0)))
attachMiniLogo(hBtn, 54, 32, 36)

local function minimizeToPill()
	if animBusy or hiddenMode ~= nil then return end
	animBusy, hiddenMode = true, "pill"
	topPillWrap.Visible = true
	TS:Create(uiscale, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = getTargetScale() * 0.85 }):Play()
	task.delay(0.17, function()
		win.Visible = false
		TS:Create(topPillWrap, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = UDim2.new(topPillWrap.Position.X.Scale, topPillWrap.Position.X.Offset, 0, 10)
		}):Play()
		animBusy = false
	end)
end

local function collapseToHLogo()
	if animBusy or hiddenMode ~= nil then return end
	animBusy, hiddenMode = true, "hlogo"
	hBtnScale.Scale = 0
	hBtnWrap.Visible = true
	TS:Create(uiscale, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = getTargetScale() * 0.82 }):Play()
	task.delay(0.16, function()
		win.Visible = false
		TS:Create(hBtnScale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = hBtnTargetScale }):Play()
		animBusy = false
	end)
end

local function restoreWindow()
	if animBusy or hiddenMode == nil then return end
	local mode = hiddenMode
	animBusy, hiddenMode = true, nil
	if mode == "pill" then
		TS:Create(topPillWrap, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Position = UDim2.new(topPillWrap.Position.X.Scale, topPillWrap.Position.X.Offset, 0, -70)
		}):Play()
		task.delay(0.16, function()
			topPillWrap.Visible = false
			uiscale.Scale = getTargetScale() * 0.86
			win.Visible = true
			TS:Create(uiscale, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = getTargetScale() }):Play()
			animBusy = false
		end)
	elseif mode == "hlogo" then
		TS:Create(hBtnScale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0 }):Play()
		task.delay(0.15, function()
			hBtnWrap.Visible = false
			uiscale.Scale = getTargetScale() * 0.84
			win.Visible = true
			TS:Create(uiscale, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = getTargetScale() }):Play()
			animBusy = false
		end)
	end
end

do
	local pDrag, pStart, pOrigin, movedDist = false, nil, nil, 0
	pillBody.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			pDrag, pStart, pOrigin, movedDist = true, i.Position, topPillWrap.Position, 0
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End and pDrag then
					pDrag = false
					if movedDist < 10 then restoreWindow() end
				end
			end)
		end
	end)
	conn(UIS.InputChanged, function(i)
		if pDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local delta = i.Position - pStart
			movedDist = math.max(movedDist, delta.Magnitude)
			if movedDist >= 10 then
				topPillWrap.Position = UDim2.new(pOrigin.X.Scale, pOrigin.X.Offset + delta.X, pOrigin.Y.Scale, math.max(4, pOrigin.Y.Offset + delta.Y))
			end
		end
	end)
end

do
	local hDrag, hStart, hOriginAbs, hMoved = false, nil, nil, 0
	hBtn.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			local cam = WS.CurrentCamera
			local vp = (cam and cam.ViewportSize) or v2(1280, 720)
			local curX = hBtnWrap.Position.X.Scale * vp.X + hBtnWrap.Position.X.Offset
			local curY = hBtnWrap.Position.Y.Scale * vp.Y + hBtnWrap.Position.Y.Offset
			hDrag, hStart, hOriginAbs, hMoved = true, i.Position, v2(curX, curY), 0
			TS:Create(hBtnScale, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = hBtnTargetScale * 0.92 }):Play()
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End and hDrag then
					hDrag = false
					if hMoved < 10 then
						restoreWindow()
					else
						TS:Create(hBtnScale, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = hBtnTargetScale }):Play()
					end
				end
			end)
		end
	end)
	conn(UIS.InputChanged, function(i)
		if hDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local delta = i.Position - hStart
			hMoved = math.max(hMoved, delta.Magnitude)
			if hMoved >= 10 then
				local cam = WS.CurrentCamera
				local vp = (cam and cam.ViewportSize) or v2(1280, 720)
				local nx = math.clamp(hOriginAbs.X + delta.X, 34, math.max(34, vp.X - 34))
				local ny = math.clamp(hOriginAbs.Y + delta.Y, 34, math.max(34, vp.Y - 34))
				hBtnWrap.Position = u2o(nx, ny)
			end
		end
	end)
end

conn(UIS.InputBegan, function(i, gp)
	if gp then return end
	local ok, kc = pcall(function() return Enum.KeyCode[CFG.Key] end)
	if ok and kc and i.KeyCode == kc then
		if hiddenMode ~= nil then restoreWindow() else collapseToHLogo() end
	end
end)

------------------------------------------------------------------ TOP HERO BANNER
local hero = new("Frame", { s = u2o(1000,192), bt = 1, Active = true, cd = true }, win)
local fbT = new("Frame", { s = u2s(1,1), bt = 1, z = 5 }, hero)

do
	local cr = new("Frame", { ap = v2(.5,0), p = u2o(500, 32), s = u2o(34, 22), bt = 1, z = 5 }, fbT)
	B(cr, u2s(.5,.88), u2o(26, 4), C.txt, 0, 2, 5)
	B(cr, u2s(.22,.55), u2o(4, 14), C.txt, -18, 2, 5)
	B(cr, u2s(.50,.48), u2o(4, 17), C.txt, 0, 2, 5)
	B(cr, u2s(.78,.55), u2o(4, 14), C.txt, 18, 2, 5)
end
local bigH = T(fbT, CFG.Name, 66, 200, 62, 600, 78, F.black, C.txt, AC, 5) italic(bigH)
T(fbT, CFG.Tag, 13, 300, 146, 400, 20, F.med, C.txt, AC, 5)
drawSparkle(fbT, 340, 64, 14, C.txt, 5, 0.15)
drawSparkle(fbT, 648, 132, 11, C.txt, 5, 0.25)

art(hero, "TopBanner", 18, 0.04, "hero", function(ok)
	if ok and CFG.Images.HasTitle and fbT.Parent then fbT.Visible = false end
end)
new("UIGradient", { rot = 90, Transparency = NumberSequence.new({ nsk(0,1), nsk(0.75,0.2), nsk(1,0) }) }, B(hero, u2o(0,128), u2o(1000,65), C.bg, 0, nil, 4, v2(0,0)))

local hLogo = T(hero, "H", 42, 16, 8, 44, 44, F.black, C.txt, AC, 6) italic(hLogo)
loadAssetAsync(CFG.Images.Logo, function(resLogo)
	if not hero or not hero.Parent then return end
	local isLocal = isDirectVerifiedAsset(resLogo)
	if isLocal then hLogo.Visible = false end
	local lg = new("ImageLabel", { p = u2o(16,12), s = u2o(40,40), bt = 1, Image = resLogo, ImageTransparency = isLocal and 0 or 0.96, ScaleType = Enum.ScaleType.Fit, z = 7 }, hero)
	if isLocal then return end
	for _ = 1, 20 do
		if not lg or not lg.Parent then return end
		if lg.IsLoaded then lg.ImageTransparency, hLogo.Visible = 0, false return end
		task.wait(0.12)
	end
end)
T(hero, CFG.Name, 18, 64, 13, 200, 20, F.bold, C.txt, nil, 6)
T(hero, CFG.Sub, 11, 64, 33, 200, 15, F.reg, C.sub, nil, 6)

local ctl = new("Frame", { p = u2o(910,12), s = u2o(76,34), bg = C.card, bt = 0.14, z = 7 }, hero)
rnd(ctl, 10) rim(ctl, 1, 0.35)

local minBtn = new("TextButton", { tx = "", ab = false, s = u2o(38,34), bt = 1, z = 8 }, ctl)
B(minBtn, u2s(.5,.5), u2o(12, 2), C.txt, 0, 2, 9)
minBtn.Activated:Connect(minimizeToPill)

local clsBtn = new("TextButton", { tx = "", ab = false, p = u2o(38,0), s = u2o(38,34), bt = 1, z = 8 }, ctl)
drawCloseX(clsBtn, 13, C.txt, 9)
clsBtn.Activated:Connect(collapseToHLogo)

do
	local drag, sM, sP
	hero.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			drag, sM, sP = true, i.Position, win.Position
			i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then drag = false end end)
		end
	end)
	conn(UIS.InputChanged, function(i)
		if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = (i.Position - sM) / math.max(uiscale.Scale, 0.1)
			win.Position = UDim2.new(sP.X.Scale, sP.X.Offset + d.X, sP.Y.Scale, sP.Y.Offset + d.Y)
		end
	end)
end

------------------------------------------------------------------ SIDEBAR (8 SECTIONS: Home, Gameplay, Ball, Movement, Visuals, Automation, Settings, About)
local side    = card(win, 10, 198, 142, 353, 15)
local content = new("Frame", { p = u2o(160,198), s = u2o(830,353), bt = 1 }, win)
local pages, navs, showTab = {}, {}, nil
local function newPage(id) local p = new("Frame", { s = u2s(1,1), bt = 1, Visible = false }, content) pages[id] = p return p end

local SECTIONS = {
	{ "Home",       "Home" },
	{ "Gameplay",   "Gameplay" },
	{ "Ball",       "Ball" },
	{ "Movement",   "Movement" },
	{ "Visuals",    "Visuals" },
	{ "Automation", "Automation" },
	{ "Settings",   "Gear" },
	{ "About",      "Info" },
}

for idx, it in ipairs(SECTIONS) do
	local b = new("TextButton", {
		tx = "", ab = false,
		p = u2o(7, 7 + (idx - 1) * 30), s = u2o(128, 28),
		bg = C.pill, bt = 1, z = 4,
	}, side)
	rnd(b, 9)
	new("UIGradient", { Color = ColorSequence.new({ csk(0,rgb(238,238,244)), csk(0.7,rgb(165,165,176)), csk(1,rgb(95,95,106)) }) }, b)
	navs[it[1]] = {
		b  = b,
		ic = icon(b, it[2], 10, 6, 16, C.txt, 5),
		tx = T(b, it[1], 12, 32, 0, 90, 28, F.bold, C.txt, nil, 5),
	}
	b.Activated:Connect(function() showTab(it[1]) end)
end

art(new("Frame", { p = u2o(8, 250), s = u2o(126, 68), bt = 1, cd = true, z = 3 }, side), "Sidebar", 10, 0, "chibi")
B(side, u2o(10, 321), u2o(122, 1), C.w, 0, nil, 4, v2(0,0)).BackgroundTransparency = 0.84
T(side, CFG.Name, 12, 0, 324, 142, 15, F.bold, C.txt, AC, 4)
T(side, "v" .. CFG.Ver, 10, 0, 338, 142, 13, F.reg, C.sub, AC, 4)

function showTab(id)
	for k, p in pairs(pages) do p.Visible = (k == id) end
	for k, v in pairs(navs) do
		local on = (k == id)
		TS:Create(v.b, TweenInfo.new(.16), { BackgroundTransparency = on and 0.04 or 1 }):Play()
		local col = on and C.dark or C.txt
		local cutCol = on and rgb(208, 208, 218) or C.card
		v.tx.TextColor3 = col
		for _, d in ipairs(v.ic:GetDescendants()) do
			if d.Name == "Cut" then
				if d:IsA("TextLabel") then d.TextColor3 = cutCol
				elseif d:IsA("Frame") then d.BackgroundColor3 = cutCol end
			else
				if d:IsA("ImageLabel") then d.ImageColor3 = col elseif d:IsA("TextLabel") then d.TextColor3 = col
				elseif d:IsA("Frame") and d.BackgroundTransparency < 1 then d.BackgroundColor3 = col elseif d:IsA("UIStroke") then d.Color = col end
			end
		end
	end
end

------------------------------------------------------------------ HOME PAGE
local home = newPage("Home")

local wel = card(home, 0, 0, 608, 154, 15)
art(wel, "Welcome", 15, 0, "welcome")
new("UIGradient", { Transparency = NumberSequence.new({ nsk(0,0.12), nsk(0.42,0.55), nsk(0.6,1), nsk(1,1) }) }, B(wel, u2s(0,0), u2s(1,1), C.card, 0, nil, 2, v2(0,0)))
drawSparkle(wel, 20, 18, 15, C.txt, 5, 0.05)
drawSparkle(wel, 39, 23, 9, C.sub, 5, 0.25)
T(wel, "Welcome to", 14, 54, 16, 200, 20, F.reg, C.sub, nil, 5)
local wt = T(wel, CFG.Name .. "!", 38, 22, 36, 400, 46, F.black, C.txt, nil, 5) italic(wt)
T(wel, "Your ultimate customizable hub for Roblox.", 13, 24, 83, 360, 18, F.reg, C.sub, nil, 5)

local cta = new("TextButton", { tx = "", ab = false, p = u2o(22,108), s = u2o(152,34), bg = C.pill, z = 5 }, wel)
rnd(cta, 10)
new("UIGradient", { rot = 90, Color = ColorSequence.new({ csk(0, rgb(250,250,255)), csk(1, rgb(206,206,218)) }) }, cta)
T(cta, "Open Hub", 13, 16, 0, 96, 34, F.black, C.dark, nil, 6)
local ctaAr = B(cta, u2o(130, 17), u2o(20, 20), C.dark, 0, 10, 6)
T(ctaAr, "→", 11, 0, 0, 20, 20, F.black, C.txt, AC, 7)
cta.Activated:Connect(function() showTab("Gameplay") end)

local stat = card(home, 618, 0, 212, 154, 15)
local ring = new("Frame", { p = u2o(16,16), s = u2o(44,44), bt = 1, z = 3 }, stat)
rnd(ring, 22) stk(ring, C.txt, 2) T(ring, "✓", 22, 0, 0, 44, 44, F.black, C.txt, AC)
T(stat, "Status", 12, 70, 14, 100, 16, F.reg, C.sub) T(stat, "Ready!", 24, 70, 30, 120, 28, F.black, C.txt)
drawSparkle(stat, 184, 36, 14, C.txt, 5, 0.1)
T(stat, "Enjoy using " .. CFG.Name .. " ♡", 11, 70, 58, 138, 16, F.reg, C.sub)
B(stat, u2o(16,82), u2o(180,1), C.w, 0, nil, 3, v2(0,0)).BackgroundTransparency = 0.88
local plat = isTouchOnly and "Mobile" or "PC"
for i, r in ipairs({ { "Clock", "Version:", CFG.Ver }, { "PC", "Platform:", plat }, { "Cal", "Loaded:", os.date("%d.%m.%Y") } }) do
	local y = 89 + (i-1)*19
	icon(stat, r[1], 16, y+2, 13, C.sub, 4) T(stat, r[2], 11, 36, y, 66, 17, F.reg, C.sub) T(stat, r[3], 11, 104, y, 96, 17, F.bold, C.txt)
end

local qa = card(home, 0, 164, 608, 122, 15)
icon(qa, "Cube", 14, 10, 18, C.txt, 4) T(qa, "Quick Actions", 15, 38, 8, 120, 22, F.bold, C.txt)
drawSparkle(qa, 154, 13, 11, C.txt, 5, 0.15)
B(qa, u2o(176,19), u2o(416,1), C.w, 0, nil, 3, v2(0,0)).BackgroundTransparency = 0.86
for i, a in ipairs({
	{ "Gameplay",   "Gameplay",   "Core controls",   function() showTab("Gameplay") end },
	{ "Ball",       "Ball",       "Ball interface",  function() showTab("Ball") end },
	{ "Visuals",    "Visuals",    "Theme & effects", function() showTab("Visuals") end },
	{ "Automation", "Automation", "Hop & detector",  function() showTab("Automation") end },
}) do
	local tl = new("TextButton", { tx = "", ab = false, p = u2o(12+(i-1)*148,38), s = u2o(140,72), bg = C.inner, bt = 0.10, z = 4 }, qa)
	rnd(tl, 12) rim(tl, 1, 0.35) icon(tl, a[1], 14, 10, 20, C.txt, 5)
	T(tl, a[2], 13, 14, 36, 92, 16, F.bold, C.txt, nil, 5) T(tl, a[3], 10, 14, 52, 92, 14, F.reg, C.sub, nil, 5)
	local ar = new("Frame", { p = u2o(106,38), s = u2o(24,24), bt = 1, z = 5 }, tl)
	rnd(ar, 12) stk(ar, C.txt, 1, 0.55) T(ar, "→", 12, 0, 0, 24, 24, F.bold, C.txt, AC, 6)
	tl.Activated:Connect(a[4])
end

local news = card(home, 618, 164, 212, 122, 15)
icon(news, "Mega", 12, 9, 17, C.txt, 4) T(news, "News", 14, 34, 8, 90, 20, F.bold, C.txt)
new("TextButton", { tx = "View all →", f = F.reg, ts = 10, tc = C.sub, bt = 1, p = u2o(142,9), s = u2o(60,18), z = 4 }, news).Activated:Connect(function() showTab("About") end)
B(news, u2o(12,31), u2o(188,1), C.w, 0, nil, 3, v2(0,0)).BackgroundTransparency = 0.88
local nThumb = new("Frame", { p = u2o(12,38), s = u2o(58,74), bt = 1, cd = true, z = 4 }, news)
art(nThumb, "News", 8, 0.05, "chibi") stk(nThumb, C.w, 1, 0.8)
T(news, CFG.Name .. " v" .. CFG.Ver .. "\nReleased!", 12, 78, 38, 124, 32, F.bold, C.txt).TextWrapped = true
T(news, os.date("%d.%m.%Y"), 10, 78, 72, 120, 14, F.reg, C.sub)
T(news, "Thanks for using our hub! ♡", 10, 78, 88, 126, 24, F.reg, C.sub).TextWrapped = true

local foot = card(home, 0, 296, 676, 57, 14) art(foot, "Footer", 14, 0, "footer")
new("UIGradient", { Transparency = NumberSequence.new({ nsk(0,0.15), nsk(0.45,0.65), nsk(0.7,1), nsk(1,1) }) }, B(foot, u2s(0,0), u2s(1,1), C.card, 0, nil, 2, v2(0,0)))
T(foot, "“", 28, 18, 4, 26, 30, F.bold, C.sub, AC, 5)
local qt = T(foot, "More than just an interface.", 25, 56, 4, 360, 32, Enum.Font.Garamond, C.txt, nil, 5)
pcall(function() qt.FontFace = Font.new("rbxasset://fonts/families/RomanAntique.json", Enum.FontWeight.Regular, Enum.FontStyle.Italic) end)
T(foot, "— " .. CFG.Name .. " —", 10, 130, 37, 160, 14, F.reg, C.sub, nil, 5)

local dock = card(home, 686, 296, 144, 57, 14)
for i, s in ipairs({ "GitHub", "Discord", "Telegram" }) do
	local b = new("TextButton", { tx = "", ab = false, p = u2o(8+(i-1)*44,8), s = u2o(40,41), bg = C.inner, bt = 0.1, z = 4 }, dock)
	rnd(b, 10) rim(b, 1, 0.45) icon(b, s, 9, 9, 22, C.txt, 5)
	b.Activated:Connect(function() if setclipboard then pcall(setclipboard, CFG.Links[s]) end notify(s .. " link copied", true) end)
end

------------------------------------------------------------------ REDESIGNED OBSIDIAN CONTROLS (Buttons, Dropdowns, Sliders, Rows)
local function scrollBox(par, y, h)
	local s = new("ScrollingFrame", { p = u2o(0,y), s = u2o(830,h), bt = 1, bp = 0, ScrollBarThickness = 4, ScrollBarImageColor3 = C.sub, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, par)
	new("UIListLayout", { Padding = UDim.new(0,8), SortOrder = Enum.SortOrder.LayoutOrder }, s)
	return s
end

local function picker(title, opts, cur, cb)
	local ov = new("TextButton", { tx = "", ab = false, s = u2s(1,1), bg = C.b, bt = 0.45, z = 50 }, win)
	local m = card(ov, 340, 150, 320, 260, 14) m.ZIndex = 51 T(m, title, 15, 16, 12, 240, 24, F.bold, C.txt, nil, 52)
	local cls = new("TextButton", { tx = "", ab = false, p = u2o(282,10), s = u2o(28,28), bt = 1, z = 53 }, m)
	drawCloseX(cls, 11, C.sub, 54) cls.Activated:Connect(function() ov:Destroy() end)
	local ls = new("ScrollingFrame", { p = u2o(14,44), s = u2o(292,202), bt = 1, bp = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, z = 52 }, m)
	new("UIListLayout", { Padding = UDim.new(0,6) }, ls)
	for _, o in ipairs(opts) do
		local selected = (o == cur)
		local ib = new("TextButton", {
			tx = (selected and "★  " or "    ") .. o,
			f = selected and F.bold or F.med, ts = 13,
			tc = selected and C.dark or C.txt,
			TextXAlignment = Enum.TextXAlignment.Left,
			bg = selected and C.pill or C.inner,
			s = UDim2.new(1,-6,0,34), z = 53,
		}, ls)
		rnd(ib, 9)
		if not selected then rim(ib, 1, 0.45) end
		ib.Activated:Connect(function() ov:Destroy() cb(o) end)
	end
	ov.Activated:Connect(function() ov:Destroy() end)
end

-- Sleek Obsidian Glass Row Action Button (replaces the old bright white oval button!)
local function obsidianActionBtn(par, label, fn)
	local b = new("TextButton", {
		tx = "", ab = false, ap = v2(1,.5), p = UDim2.new(1,-16,.5,0),
		s = u2o(124, 32), bg = C.btnBg, bt = 0.04, bp = 0, cd = true, z = 4,
	}, par)
	rnd(b, 9)
	local bRim = rim(b, 1.15, 0.24)
	new("UIGradient", {
		rot = 90,
		Color = ColorSequence.new({ csk(0, rgb(36,36,46)), csk(1, rgb(18,18,24)) }),
	}, B(b, u2s(0,0), u2s(1,1), C.w, 0, 9, 4, v2(0,0))).Parent.BackgroundTransparency = 0.45

	local lbl = T(b, label or "Execute", 12, 12, 0, 80, 32, F.bold, C.txt, nil, 6)
	lbl.TextTruncate = Enum.TextTruncate.AtEnd

	local arRing = new("Frame", { ap = v2(1,.5), p = UDim2.new(1,-8,.5,0), s = u2o(20,20), bg = rgb(30,30,38), bt = 0.1, z = 6 }, b)
	rnd(arRing, 6) stk(arRing, C.w, 1, 0.62)
	local arTxt = T(arRing, "→", 11, 0, 0, 20, 20, F.bold, C.txt, AC, 7)

	b.Activated:Connect(function()
		local tiFast = TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local tiBack = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TS:Create(b, tiFast, { BackgroundColor3 = C.pill }):Play()
		TS:Create(lbl, tiFast, { TextColor3 = C.dark }):Play()
		TS:Create(arRing, tiFast, { BackgroundColor3 = C.dark }):Play()
		TS:Create(arTxt, tiFast, { TextColor3 = C.txt }):Play()
		TS:Create(bRim, tiFast, { Transparency = 0.05 }):Play()
		task.delay(0.12, function()
			if not b or not b.Parent then return end
			TS:Create(b, tiBack, { BackgroundColor3 = C.btnBg }):Play()
			TS:Create(lbl, tiBack, { TextColor3 = C.txt }):Play()
			TS:Create(arRing, tiBack, { BackgroundColor3 = rgb(30,30,38) }):Play()
			TS:Create(bRim, tiBack, { Transparency = 0.24 }):Play()
		end)
		if fn then fn() end
	end)
end

-- Sleek Obsidian Glass Dropdown (with crisp vector chevron!)
local function obsidianDropdown(par, title, opts, defVal, fn)
	local cur = defVal
	local b = new("TextButton", {
		tx = "", ab = false, ap = v2(1,.5), p = UDim2.new(1,-16,.5,0),
		s = u2o(148, 32), bg = C.inner, bt = 0.04, bp = 0, z = 4,
	}, par)
	rnd(b, 9) rim(b, 1.1, 0.30)
	local valLbl = T(b, cur, 12, 12, 0, 106, 32, F.bold, C.txt, nil, 5)
	valLbl.TextTruncate = Enum.TextTruncate.AtEnd
	drawChevron(b, 132, 16, 12, C.sub, 5)

	b.Activated:Connect(function()
		picker(title, opts, cur, function(v)
			cur = v
			valLbl.Text = v
			if fn then fn(v) end
		end)
	end)
end

-- Sleek Monochrome Lunar Slider (Touch + Mouse!)
local function lunarSlider(par, minV, maxV, defV, suffix, fn)
	suffix = suffix or ""
	local cur = math.clamp(defV or minV, minV, maxV)
	local wrap = new("Frame", { ap = v2(1,.5), p = UDim2.new(1,-16,.5,0), s = u2o(164, 34), bt = 1, z = 4 }, par)
	local valTxt = T(wrap, tostring(cur) .. suffix, 11, 0, 1, 164, 14, F.bold, C.sub, Enum.TextXAlignment.Right, 5)

	local hit = new("TextButton", { tx = "", ab = false, p = u2o(0, 16), s = u2o(164, 16), bt = 1, z = 5 }, wrap)
	local track = B(hit, u2s(.5,.5), u2o(164, 6), rgb(28, 28, 36), 0, 3, 5)
	stk(track, C.w, 1, 0.80)

	local pct0 = (cur - minV) / math.max(1, maxV - minV)
	local fill = B(track, u2s(0,.5), u2o(math.floor(164 * pct0), 6), C.pill, 0, 3, 6, v2(0,.5))
	local knob = B(track, u2o(math.floor(164 * pct0), 3), u2o(13, 13), C.txt, 0, 5, 7)
	stk(knob, C.dark, 1.5, 0.2)

	local dragging = false
	local function setFromX(absX)
		local rel = math.clamp((absX - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
		local nv = math.floor(minV + rel * (maxV - minV) + 0.5)
		if nv ~= cur then
			cur = nv
			local px = math.floor(164 * ((cur - minV) / math.max(1, maxV - minV)))
			fill.Size = u2o(px, 6)
			knob.Position = u2o(px, 3)
			valTxt.Text = tostring(cur) .. suffix
			if fn then fn(cur) end
		end
	end

	hit.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			pcall(setFromX, i.Position.X)
			i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
		end
	end)
	conn(UIS.InputChanged, function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			pcall(setFromX, i.Position.X)
		end
	end)
end

local function addRow(list, ord, sp, reg, refreshFn)
	local r = card(list, 0, 0, 0, 58, 13) r.Size, r.LayoutOrder = UDim2.new(1,-6,0,58), ord
	local tx = sp.fav and 48 or 16
	if sp.fav then
		local st = new("TextButton", { tx = State.favs[sp.id] and "★" or "☆", f = F.bold, ts = 18, tc = C.txt, bt = 1, p = u2o(10,14), s = u2o(30,30), z = 4 }, r)
		st.Activated:Connect(function()
			State.favs[sp.id] = not State.favs[sp.id] or nil
			st.Text = State.favs[sp.id] and "★" or "☆"
			if refreshFn then refreshFn() end
		end)
	end
	T(r, sp.t, 14, tx, 10, 410, 18, F.bold, C.txt)
	T(r, sp.d, 11, tx, 30, 440, 16, F.reg, C.sub)

	if sp.k == "toggle" then
		moonSwitch(r, sp.def, sp.fn)
	elseif sp.k == "btn" then
		obsidianActionBtn(r, sp.bt or "Execute", sp.fn)
	elseif sp.k == "drop" then
		obsidianDropdown(r, sp.t, sp.opts, sp.v, sp.fn)
	elseif sp.k == "slider" then
		lunarSlider(r, sp.min or 0, sp.max or 100, sp.v or 50, sp.suf or "%", sp.fn)
	end
	if reg then reg[#reg + 1] = { f = r, id = sp.id, q = (sp.t .. " " .. sp.d):lower() } end
end

local function buildSectionPage(pageId, titleText, items)
	local pg = newPage(pageId)
	T(pg, titleText, 20, 4, 0, 260, 30, F.black, C.txt)
	local sBox = new("TextBox", {
		PlaceholderText = "Search " .. pageId:lower() .. "...", tx = "", ClearTextOnFocus = false,
		f = F.reg, ts = 13, tc = C.txt, PlaceholderColor3 = C.sub, bg = C.card,
		p = u2o(402, 2), s = u2o(296, 28),
	}, pg)
	rnd(sBox, 9) rim(sBox, 1, 0.38)

	local favOnly = false
	local fBtn = new("TextButton", {
		tx = "★  Favorites", f = F.bold, ts = 12, tc = C.txt, ab = false,
		bg = C.card, p = u2o(708, 2), s = u2o(116, 28),
	}, pg)
	rnd(fBtn, 9) rim(fBtn, 1, 0.38)

	local list, rows = scrollBox(pg, 38, 315), {}
	local function refresh()
		local q = sBox.Text:lower()
		fBtn.BackgroundColor3 = favOnly and C.pill or C.card
		fBtn.TextColor3 = favOnly and C.dark or C.txt
		for _, r in ipairs(rows) do
			r.f.Visible = (not favOnly or State.favs[r.id]) and (q == "" or r.q:find(q, 1, true) ~= nil)
		end
	end
	for i, it in ipairs(items) do addRow(list, i, it, rows, refresh) end
	fBtn.Activated:Connect(function() favOnly = not favOnly refresh() end)
	sBox:GetPropertyChangedSignal("Text"):Connect(refresh)
	return pg
end

------------------------------------------------------------------ SECTIONS: Gameplay, Ball, Movement, Visuals, Automation
buildSectionPage("Gameplay", "Gameplay", {
	{ id = "gp_ready", t = "Auto Ready State",       d = "Toggle gameplay ready indicator state",       k = "toggle", def = true,  fav = true, fn = function(v) notify("Auto Ready: " .. (v and "ON" or "OFF")) end },
	{ id = "gp_mode",  t = "Gameplay Profile",       d = "Select active gameplay configuration preset", k = "drop",   v = "Competitive", opts = { "Standard", "Competitive", "Practice" }, fav = true, fn = function(v) notify("Profile: " .. v) end },
	{ id = "gp_react", t = "Timing Window Scale",    d = "Adjust interface timing bar sensitivity",     k = "slider", min = 0, max = 100, v = 65, suf = "%", fav = true, fn = function() end },
	{ id = "gp_reset", t = "Reset Gameplay Preset",  d = "Restore default gameplay section settings",   k = "btn",    bt = "Reset", fav = true, fn = function() notify("Gameplay preset restored") end },
})

buildSectionPage("Ball", "Ball", {
	{ id = "bl_ind",   t = "Ball Indicator HUD",     d = "Display monochrome status ring on HUD",       k = "toggle", def = true,  fav = true, fn = function(v) notify("Ball HUD: " .. (v and "ON" or "OFF")) end },
	{ id = "bl_trail", t = "Lunar Trajectory Style", d = "Choose visual style for ball indicator",      k = "drop",   v = "Lunar Ring", opts = { "Lunar Ring", "Minimal Dot", "Monochrome Pulse" }, fav = true, fn = function(v) notify("Ball Style: " .. v) end },
	{ id = "bl_opac",  t = "Indicator Opacity",      d = "Control HUD indicator transparency level",    k = "slider", min = 10, max = 100, v = 85, suf = "%", fav = true, fn = function() end },
	{ id = "bl_cal",   t = "Calibrate Marker",       d = "Test ball indicator alignment on screen",     k = "btn",    bt = "Calibrate", fav = true, fn = function() notify("Ball marker calibrated") end },
})

buildSectionPage("Movement", "Movement", {
	{ id = "mv_hud",   t = "Velocity Counter HUD",   d = "Show sleek monochrome movement speed bar",    k = "toggle", def = true,  fav = true, fn = function(v) notify("Velocity HUD: " .. (v and "ON" or "OFF")) end },
	{ id = "mv_smth",  t = "Camera Motion Smooth",   d = "Smooth visual transition while sprinting",    k = "toggle", def = false, fav = true, fn = function(v) notify("Camera Smooth: " .. (v and "ON" or "OFF")) end },
	{ id = "mv_curve", t = "Response Curve",         d = "Select movement input response profile",      k = "drop",   v = "Responsive", opts = { "Linear", "Smooth", "Responsive" }, fav = true, fn = function(v) notify("Curve: " .. v) end },
	{ id = "mv_sync",  t = "Sync Controls",          d = "Refresh mobile/controller touch bindings",    k = "btn",    bt = "Sync", fav = true, fn = function() notify("Controls synchronized") end },
})

buildSectionPage("Visuals", "Visuals", {
	{ id = "vs_lunar", t = "Lunar Contrast Mode",    d = "High-contrast obsidian & silver aesthetic",   k = "toggle", def = true,  fav = true, fn = function(v) notify("Lunar Contrast: " .. (v and "ON" or "OFF")) end },
	{ id = "vs_anim",  t = "Smooth UI Motion",       d = "Enable spring animations across menus",       k = "toggle", def = true,  fav = true, fn = function(v) notify("Smooth Motion: " .. (v and "ON" or "OFF")) end },
	{ id = "vs_rim",   t = "Glass Rim Style",        d = "Select card border highlight appearance",     k = "drop",   v = "Obsidian Glow", opts = { "Obsidian Glow", "Pure Matte", "Silver Rim" }, fav = true, fn = function(v) notify("Rim Style: " .. v) end },
	{ id = "vs_toast", t = "Preview Notification",   d = "Test the new HISANNO monochrome notification", k = "btn",   bt = "Preview", fav = true, fn = function() notify("HISANNO Lunar Notification ♡", true) end },
})

buildSectionPage("Automation", "Automation", {
	{ id = "au_det",   t = "HISANNO User Detector",  d = "Alert if another HISANNO user is in this server", k = "toggle", def = true, fav = true, fn = function(v) State.peerDetect = v notify("HISANNO Detector: " .. (v and "ON" or "OFF")) end },
	{ id = "au_hop",   t = "Server Hop",             d = "Switch to another public server of this game",    k = "btn",    bt = "Hop Now", fav = true, fn = serverHop },
	{ id = "au_sys",   t = "System Message Test",    d = "Preview 'HISANNO System Message' (Hop / Cancel)", k = "btn",    bt = "Test Alert", fav = true, fn = function() showSystemMessage("HISANNO Peer") end },
	{ id = "au_idle",  t = "Session Status Reminder", d = "Periodic toast notification on long sessions",   k = "toggle", def = false, fav = true, fn = function(v) notify("Session Reminder: " .. (v and "ON" or "OFF")) end },
})

------------------------------------------------------------------ SETTINGS & ABOUT
local sp = newPage("Settings")
T(sp, "Settings", 20, 4, 0, 220, 30, F.black, C.txt)
local sList = scrollBox(sp, 38, 315)
addRow(sList, 1, { t = "HISANNO Notifications",   d = "Show monochrome lunar notifications in top-right", k = "toggle", def = true, fn = function(v) State.notif = v end })
addRow(sList, 2, { t = "HISANNO User Detector",   d = "Popup if 2+ HISANNO users are in the same server", k = "toggle", def = true, fn = function(v) State.peerDetect = v end })
addRow(sList, 3, { t = "UI Scale",                d = "Auto-fits Phone / Tablet / PC screen",             k = "drop",   v = "Auto", opts = { "Auto", "85%", "100%", "115%" }, fn = function(v) State.scale = v updateScale() end })
addRow(sList, 4, { t = "Collapse to H Logo [X]",  d = "Turn window into draggable rounded-square H icon", k = "btn",    bt = "H Icon", fn = collapseToHLogo })
addRow(sList, 5, { t = "Minimize to Top Bar [–]", d = "Collapse menu into top-center FPS & Ping island",  k = "btn",    bt = "Top Bar", fn = minimizeToPill })
addRow(sList, 6, { t = "Test System Message",     d = "Open HISANNO System Message (Hop / Cancel)",       k = "btn",    bt = "Open", fn = function() showSystemMessage("HISANNO Peer") end })
addRow(sList, 7, { t = "Menu Toggle Key (PC)",    d = "Keyboard shortcut to collapse/restore HISANNO",    k = "drop",   v = "RightShift", opts = { "RightShift", "RightControl", "Insert", "M", "K" }, fn = function(v) CFG.Key = v end })
addRow(sList, 8, { t = "Unload " .. CFG.Name,     d = "Completely removes the interface from screen",     k = "btn",    bt = "Unload", fn = unload })

local ab = newPage("About")
local abC = card(ab, 0, 0, 830, 353, 15) art(abC, "Welcome", 15, 0.2, "welcome")
new("UIGradient", { Transparency = NumberSequence.new({ nsk(0,0.08), nsk(0.6,0.3), nsk(1,0.65) }) }, B(abC, u2s(0,0), u2s(1,1), C.card, 0, nil, 2, v2(0,0)))
local at = T(abC, CFG.Name, 40, 26, 18, 480, 48, F.black, C.txt, nil, 5) italic(at)
T(abC, CFG.Sub .. "  •  v" .. CFG.Ver .. "  •  Mobile / Tablet / PC Edition", 13, 28, 68, 540, 18, F.med, C.sub, nil, 5)
local bd = T(abC,
	"• 8 Sections: Home, Gameplay, Ball, Movement, Visuals, Automation, Settings, About.\n" ..
	"• Press [X] to turn HISANNO into your draggable rounded-square H logo button.\n" ..
	"• Press [–] to collapse HISANNO into the Top-Center FPS & Ping Island.\n" ..
	"• Automatic HISANNO Peer Detector: alerts you with Hop / Cancel when 2+ HISANNO users share a server!\n\n" ..
	"More than just an interface. ♡",
	14, 28, 104, 740, 220, F.reg, C.txt, nil, 5)
bd.TextWrapped, bd.TextYAlignment, bd.LineHeight = true, Enum.TextYAlignment.Top, 1.35

showTab("Home")
notify(CFG.Name .. " v" .. CFG.Ver .. " ready ♡", true)
