-- HISANNO | Monochrome Lunar UI Hub v3.5.8 (Mobile / Tablet / PC Edition)
-- 10 Sections • Live Chat (cross-place relay) • HISANNO AI Companion v3 (образы · характер · память · реакции) • Lunar Toasts • Multi-User System Message (Hop / Cancel)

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

-- намеренно глобальные (не local): у top-level лимит 200 локальных имён
local GITHUB = {
	user = (getgenv and getgenv().HISANNO_USER) or "SterlingEngine",
	repo = (getgenv and getgenv().HISANNO_REPO) or "HISANNO",
}

local function gh(fileName)
	if not GITHUB.user or GITHUB.user == "" or GITHUB.user == "YOUR_GITHUB_USERNAME" then return "" end
	return "gh://" .. GITHUB.user .. "/" .. GITHUB.repo .. "/" .. fileName
end

local OWNER_USERID = 8605387982
local OWNER_NAME   = "raster22828"

-- ================= ТЕГИ УЧАСТНИКОВ =================
-- Структура расширяемая: добавляй сюда новые роли (MOD, VIP, DEV ...) с двумя цветами пульсации.
-- colorA -> colorB плавно переливается, поэтому OWNER идёт "серебро -> белый",
-- а ADMIN "красный -> серый".
local ROLE_TAGS = {
	[8605387982] = { label = "OWNER", colorA = Color3.fromRGB(150, 150, 165), colorB = Color3.fromRGB(255, 255, 255) },
	-- сюда можно вписать ID администраторов:
	-- [123456789] = { label = "ADMIN", colorA = Color3.fromRGB(232, 72, 78), colorB = Color3.fromRGB(150, 150, 165) },
}
local ROLE_TAGS_BY_NAME = {
	["raster22828"] = "OWNER",
}

local function roleTagFor(uid, name)
	local t = ROLE_TAGS[tonumber(uid) or 0]
	if t then return t, true end
	local label = ROLE_TAGS_BY_NAME[tostring(name or ""):lower()]
	if label == "ADMIN" then
		return { label = "ADMIN", colorA = Color3.fromRGB(232, 72, 78), colorB = Color3.fromRGB(150, 150, 165) }, false
	end
	if label == "OWNER" then
		return ROLE_TAGS[8605387982], true
	end
	return nil, false
end

local G = {}
G.STEALTH_NICKS = {
	"Moonlit", "Nova", "Echo", "Void", "Lunar", "Orbit", "Pixel", "Nyx", "Astra", "Cipher",
	"Ghost", "Onyx", "Solar", "Rune", "Halo", "Zen", "Mirage", "Kite", "Fable", "Aurora",
}

local function pickAnonNick(uid)
	local h = 0
	for i = 1, #uid do h = (h * 31 + uid:byte(i)) % 1000003 end
	local base = G.STEALTH_NICKS[h % #G.STEALTH_NICKS + 1]
	return "@" .. base .. string.format("%03d", h % 1000)
end

local CFG = {
	Name    = "HISANNO",
	Sub     = "Premium UI Hub",
	Tag     = "—  Customize  •  Create  •  Enjoy  —",
	Ver     = "3.5.8",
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
		GitHub   = (GITHUB.user ~= "" and ("https://github.com/" .. GITHUB.user .. "/" .. GITHUB.repo)) or "https://github.com",
		Discord  = "https://discord.gg",
		Telegram = "https://t.me",
	},
	LiveChat = {
		URL = (getgenv and getgenv().HISANNO_CHAT_URL) or "https://hisanno.senasaex.workers.dev",
	},
	AI = {
		API      = "https://text.pollinations.ai/openai",
		Model    = "openai-fast",
		Cooldown = 20,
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
	local h = new("Frame", { p = u2o(x,y), s = u2o(sz,sz), bt = 1, z = z, Active = false }, par)
	-- декоративная графика не должна перехватывать нажатия
	pcall(function() h.Active = false end)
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

-- ================= ПУЛЬСИРУЮЩИЙ БЕЙДЖ РОЛИ =================
-- parent: куда положить, tag: {label, colorA, colorB}, w/h: размер, off: смещение
local function makeRoleBadge(parent, tag, w, h, offX, offY, z)
	if not tag then return nil end
	local holder = new("Frame", {
		p = u2o(offX or 0, offY or 0),
		s = u2o(w or 50, h or 13),
		bg = rgb(24, 24, 30), bp = 0, z = z or 6,
	}, parent)
	rnd(holder, 4)
	local stroke = stk(holder, tag.colorA, 1, 0.45)
	local lbl = T(holder, tag.label, 9, 0, 0, w or 50, h or 13, F.black, tag.colorB, AC, (z or 6) + 1)
	-- плавная пульсация между двумя цветами роли
	task.spawn(function()
		local phase = 0
		while lbl.Parent and holder.Parent do
			phase = (phase + 0.035) % 1
			local k = 0.5 + 0.5 * math.sin(phase * math.pi * 2)
			local col = tag.colorA:Lerp(tag.colorB, k)
			pcall(function()
				lbl.TextColor3 = col
				stroke.Color = tag.colorB:Lerp(tag.colorA, k)
			end)
			task.wait(0.05)
		end
	end)
	return holder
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

-- Universal executor HTTP (GET/POST + headers) for Live Chat & HISANNO AI
-- Несколько бесплатных шлюзов к одной и той же модели: если первый лёг
-- (у Pollinations бывает 502/лимит), пробуем следующий — ИИ не «выключается».
local function saveSetting(name, val)
	if _writefile then pcall(_writefile, CFG.Prefix .. name .. ".txt", tostring(val)) end
end

local function loadSetting(name)
	if _readfile then
		local ok, v = pcall(_readfile, CFG.Prefix .. name .. ".txt")
		if ok and type(v) == "string" and v ~= "" then return v end
	end
	return nil
end

-- Провайдеры с официальным БЕСПЛАТНЫМ ключом (ключ выдаёт сам сервис, ничего воровать не надо).
-- Все совместимы с OpenAI: POST /chat/completions + Authorization: Bearer <key>.
G.PROVIDERS = {
	{ id = "free",   label = "Бесплатно (без ключа)", url = "https://text.pollinations.ai/openai",                 model = "openai" },
	{ id = "gemini", label = "Google Gemini (free)",  url = "https://generativelanguage.googleapis.com/v1beta/openai/chat/completions", model = "gemini-2.0-flash" },
	{ id = "groq",   label = "Groq (free)",           url = "https://api.groq.com/openai/v1/chat/completions",      model = "openai/gpt-oss-20b" },
	{ id = "router", label = "OpenRouter (free)",     url = "https://openrouter.ai/api/v1/chat/completions",        model = "openrouter/free" },
}

-- Применяет провайдера + сохранённый ключ (вызывается при старте и при смене)
-- локальное чтение настройки: applyProvider объявлен выше loadSetting,
-- поэтому имя функции здесь ещё nil — читаем файл напрямую
local function prefRead(name)
	local rf = _readfile or (GENV and GENV.readfile)
	if not rf then return nil end
	local ok, v = pcall(rf, CFG.Prefix .. name .. ".txt")
	if ok and type(v) == "string" and v ~= "" then return v end
	return nil
end

G.applyProvider = function()
	local id = prefRead("ai_provider") or "free"
	local prov
	for _, pv in ipairs(G.PROVIDERS) do if pv.id == id then prov = pv end end
	prov = prov or G.PROVIDERS[1]
	G.aiProvider = prov
	CFG.AI.API = prov.url
	CFG.AI.Model = prefRead("ai_model_" .. prov.id) or prov.model
	G.AI_KEY = prefRead("ai_key_" .. prov.id) or nil
	-- у каждого провайдера свои возможности: сбрасываем «tools не поддержаны»
	if State then State.toolsBroken = false end
	G.aiUsed = nil
	return prov
end

-- применяем выбор сразу, чтобы ИИ стартовал с нужной моделью
G.aiBootPending = true

G.AI_MIRRORS = G.AI_MIRRORS or {
	-- OpenAI-совместимые бесплатные шлюзы (первый рабочий и используется)
	"https://text.pollinations.ai/openai",
	"https://pollinations.ai/p/openai",
}
-- Ключ OpenAI (опционально): getgenv().HISANNO_AI_KEY = "sk-..."
G.AI_KEY = G.AI_KEY or (getgenv and getgenv().HISANNO_AI_KEY) or nil
if (getgenv and getgenv().HISANNO_AI_URL) then CFG.AI.API = getgenv().HISANNO_AI_URL end
if (getgenv and getgenv().HISANNO_AI_MODEL) then CFG.AI.Model = getgenv().HISANNO_AI_MODEL end
local function httpRequest(opts)
	local reqFn = request or http_request or GENV.request or GENV.http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
	if reqFn then
		-- ВАЖНО: если шлюз «висит», pcall ждёт вечно и ИИ молчит. Ставим таймаут.
		local res
		local done = false
		task.spawn(function()
			local ok, r = pcall(reqFn, opts)
			done = true
			if ok then res = r end
		end)
		local waited = 0
		while not done and waited < 12 do
			task.wait(0.1)
			waited += 0.1
		end
		if not done then
			CFG.AI.lastErr = "таймаут запроса"
			return nil
		end
		if type(res) == "table" then
			res.StatusCode = tonumber(res.StatusCode or res.status_code) or 0
			res.Body = res.Body or res.body or ""
			-- request есть, но шлюз блокирует/отдаёт ошибку — пробуем встроенный HTTP игры
			if res.StatusCode >= 200 and res.StatusCode < 300 and #tostring(res.Body) > 1 then
				return res
			end
			G.httpFail = "request вернул HTTP " .. tostring(res.StatusCode)
		else
			G.httpFail = "request не вернул ответ"
		end
	end
	if (opts.Method or "GET") == "GET" then
		local ok, b = pcall(function() return game:HttpGet(opts.Url, true) end)
		if ok and type(b) == "string" and #b > 0 then return { StatusCode = 200, Body = b } end
		G.httpFail = ok and "HttpGet вернул пусто" or ("экзекьютор запретил HTTP-запрос: " .. tostring(b):sub(1, 90))
	else
		local ok, b = pcall(function() return game:HttpPost(opts.Url, opts.Body or "", Enum.HttpContentType.ApplicationJson, false) end)
		if ok and type(b) == "string" and #b > 0 then return { StatusCode = 200, Body = b } end
		G.httpFail = ok and "HttpPost вернул пусто" or ("экзекьютор запретил POST: " .. tostring(b):sub(1, 90))
	end
	return nil
end

-- Безопасный «программный клик»: firesignal в некоторых экзекьюторах отсутствует,
-- а :Fire() на событии не-GUI объекта выбрасывает ошибку и роняет весь скрипт.
local function safePress(btn)
	if not btn then return false end
	if firesignal then
		local ok = pcall(firesignal, btn.Activated)
		if ok then return true end
	end
	return (pcall(function() btn.Activated:Fire() end))
end

-- URL-кодирование без зависимостей (utf8 по байтам)
G.urlenc = G.urlenc or function(txt)
	return (tostring(txt or ""):gsub("[^%w%-%._~]", function(ch)
		return string.format("%%%02X", ch:byte())
	end))
end

-- HTML/страница ошибки — это НЕ ответ ИИ. Раньше такое показывалось как «ответ».
local function looksLikeHtml(txt)
	local t = tostring(txt or ""):gsub("^%s+", ""):sub(1, 200):lower()
	if t:sub(1, 1) == "<" then return true end
	for _, pat in ipairs({ "<!doctype", "<html", "<head", "<body", "<div", "<p>", "<script",
		"<title", "cloudflare", "bad gateway", "error 5", "service unavailable", "not found" }) do
		if t:find(pat, 1, true) then return true end
	end
	return false
end

-- Из GET/Query-режима делаем обычный «openai»-ответ, чтобы вызывающий код не менялся
local function aiFromGet(url)
	local query = table.concat({
		"model=" .. (CFG.AI.Model or "openai"),
		"json=1",
		"system=" .. G.urlenc("Ты — HISANNO Ai, дружелюбная помощница игрока. Отвечай по-русски, коротко."),
		"prompt=" .. (G.aiPendingText or "Привет"):gsub("[^%%w%-%._~]", function(ch) return string.format("%%%02X", ch:byte()) end),
		"seed=" .. tostring(math.floor(os.clock() * 1000) % 100000),
	}, "&")
	local full = url .. (url:find("?", 1, true) and "&" or "?") .. query
	local res = httpRequest({ Url = full, Method = "GET" })
	if type(res) ~= "table" or type(res.Body) ~= "string" or #res.Body < 2 then return nil end
	local body = res.Body
	local okJ, data = pcall(function() return HttpService:JSONDecode(body) end)
	if okJ and type(data) == "table" and type(data.choices) == "table" then
		local c = data.choices[1] and data.choices[1].message and data.choices[1].message.content
		if type(c) == "string" and looksLikeHtml(c) then
			CFG.AI.lastErr = "в ответе пришла HTML-страница"
			return nil
		end
		return data
	end
	if okJ and type(data) == "table" and type(data.answer) == "string" then
		return { choices = { { message = { role = "assistant", content = data.answer } } } }
	end
	if looksLikeHtml(body) then
		CFG.AI.lastErr = "шлюз вернул HTML вместо ответа"
		return nil
	end
	if not okJ and #body > 5 and body:find("[%a%p]") then
		-- пришёл чистый текст, а не JSON
		return { choices = { { message = { role = "assistant", content = body } } } }
	end
	return nil
end

local function aiRequest(payload)
	-- уникальный маркер: у бесплатных шлюзов агрессивный кэш по телу запроса,
	-- из-за него на разные вопросы приходил ОДИН и тот же чужой ответ
	pcall(function()
		payload.seed = (payload.seed or 0) + math.floor(os.clock() * 1000) % 100000
		payload.cache = false
	end)
	local body = HttpService:JSONEncode(payload)
	local seen = {}
	local list = { CFG.AI.API }
	for _, u in ipairs(G.AI_MIRRORS or {}) do list[#list + 1] = u end
	local lastErr = "нет ответа"
	for _, url in ipairs(list) do
		if type(url) == "string" and url ~= "" and not seen[url] then
			seen[url] = true
			G.httpFail = nil
			local hdrs = { ["Content-Type"] = "application/json" }
			if G.AI_KEY and G.AI_KEY ~= "" then hdrs["Authorization"] = "Bearer " .. G.AI_KEY end
			local ok, res = pcall(httpRequest, {
				Url = url, Method = "POST",
				Headers = hdrs,
				Body = body,
			})
			if ok and type(res) == "table" then
				local code = tonumber(res.StatusCode) or 0
				if type(res.Body) == "string" and looksLikeHtml(res.Body) then
					lastErr = "шлюз вернул HTML вместо ответа (HTTP " .. tostring(code) .. ")"
					res = nil
				end
			end
			if ok and type(res) == "table" then
				local code = tonumber(res.StatusCode) or 0
				if code >= 200 and code < 300 and type(res.Body) == "string" and #res.Body > 2 then
					local okJ, data = pcall(function() return HttpService:JSONDecode(res.Body) end)
					if okJ and type(data) == "table" then
						local ch = data.choices
						if type(ch) == "table" and type(ch[1]) == "table" and type(ch[1].message) == "table" then
							G.aiUsed = url
							local msg = ch[1].message.content
							if type(msg) == "string" and looksLikeHtml(msg) then
								lastErr = "в ответе пришла HTML-страница"
							else
								return data
							end
						else
							lastErr = "ответ без choices"
						end
					else
						lastErr = "битый JSON"
					end
				else
					lastErr = "HTTP " .. tostring(code)
				end
			else
				lastErr = G.httpFail or "нет HTTP-клиента"
			end
		end
	end
	-- Второй проход: бесплатный шлюз умеет отдавать ответ простым GET,
	-- такой запрос проходит там, где POST/HTTP-клиент недоступен.
	for _, url in ipairs({ "https://text.pollinations.ai/", CFG.AI.API }) do
		local got = aiFromGet(url)
		if type(got) == "table" then
			CFG.AI.lastErr = nil
			G.aiUsed = url .. " (GET)"
			return got
		end
	end
	CFG.AI.lastErr = lastErr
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
	elseif k == "Chat" then
		-- Crisp monochrome speech bubble with dots
		local b = new("Frame", { ap = v2(.5,.5), p = u2s(.5,.42), s = u2s(.88,.64), bt = 1, z = z }, fb)
		rnd(b, 5) stk(b, col, 1.6)
		B(fb, u2s(.32,.74), u2s(.18,.18), col, 45, 1, z)
		for i = 1, 3 do B(b, u2s(.24 + (i-1)*.26, .5), u2o(2.6, 2.6), col, 0, 99, z) end
	elseif k == "Star" then
		-- четырёхлучевая звезда-снайпер (монохромная, без глифов)
		local c = B(fb, u2s(.5,.5), u2s(.62,.62), col, 45, 2, z, v2(.5,.5))
		B(fb, u2s(.5,.5), u2s(.18,.18), C.card, 0, 99, z+1, v2(.5,.5)).Name = "Cut"
		B(fb, u2s(.5,.5), u2s(.86,.10), col, 0, 1, z, v2(.5,.5))
		B(fb, u2s(.5,.5), u2s(.10,.86), col, 0, 1, z, v2(.5,.5))
	elseif k == "AI" then
		-- Crescent moon + sparkle (HISANNO AI companion)
		B(fb, u2s(.40,.56), u2s(.70,.70), col, 0, 99, z)
		local cut = B(fb, u2s(.58,.42), u2s(.54,.54), C.card, 0, 99, z+1) cut.Name = "Cut"
		drawSparkle(fb, math.floor(sz*.60), math.floor(sz*.06), math.max(4, math.floor(sz*.36)), col, z+2)
	else
		T(fb, "#", math.floor(sz*.92), 0, 0, sz, sz, F.black, col, AC, z)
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
	-- всё это декор: тапы должны доходить до самого переключателя
	for _, d in ipairs({ mh, mOut, mCut }) do
		pcall(function() d.Active = false end)
	end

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
	pcall(function()
		if getgenv and getgenv().HISANNO_AI_MODEL then
			getgenv().HISANNO_AI_MODEL:Destroy()
			getgenv().HISANNO_AI_MODEL = nil
		end
	end)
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
	liveChat = true,
	aiSummoned = false,
	scale = "Auto",
	favs = { gp_ready = true, bl_ind = true, mv_hud = true, vs_lunar = true, au_det = true, au_hop = true },
	favOnly = false,
}


------------------------------------------------------------------ PRESENCE EYE (v3.2)
-- HISANNO Ai «видит» плейс, а не только свой консоль:
--  • чат игры через TextChatService (все каналы) + legacy Chat
--  • анонсы/объявления места (OnMessage/SetCore/SendNotification через хуки)
--  • консоль (print/warn/LogService) — оставляем, но как второстепенное
--  • детект «кодов», которые кидают по частям: USE CODE ... , VAR / VOR / BRO / PROMO ...
local Console = { log = {}, max = 200, hooks = {}, origPrint = print, origWarn = warn }
local ChatFeed = { msgs = {}, max = 120, hooks = {}, seen = {}, seenOrder = {}, polling = false }
local CODE_WORDS = { "code", "promo", "promocode", "reward", "gift", "redeem", "код", "промо", "подарок" }
local FUNCTION_WORDS = { "use code", "enter code", "redeem code", "use the code", "введи код", "используй код", "активируй код" }

local function nowStamp() return os.date("%H:%M:%S") end

local function consolePush(kind, text)
	local line = { k = kind, t = os.clock(), time = nowStamp(), msg = tostring(text or "") }
	Console.log[#Console.log + 1] = line
	while #Console.log > Console.max do table.remove(Console.log, 1) end
	for _, fn in ipairs(Console.hooks) do pcall(fn, line) end
	return line
end

-- ---------- ЧАТ ПЛЕЙСА ----------
-- Rich-text разметка часто приходит «склеенной» в текст чата/анонса:
-- <font color="#25c4fe">…</font>, fontcolor25c4fe, cff0000… Такие куски — не коды.
local function stripMarkup(t)
	t = tostring(t or "")
	t = t:gsub("<[^>]*>", " ")                                    -- <font color=...>…</font>
	t = t:gsub("[%a]-[Ff]ont%s*[Cc]olor%s*[:=]?%s*#?%x%x%x%x%x%x", " ")   -- rolledfontcolor25c4fe
	t = t:gsub("[%a]-[Ff]ont%s*[Cc]olor%s*[:=]?%s*#?%x%x%x", " ")
	t = t:gsub("[%a]-[Tt]ext%s*[Cc]olor%s*[:=]?%s*#?%x%x%x%x%x%x", " ")
	t = t:gsub("[%a]-[Tt]ext%s*[Cc]olor%s*[:=]?%s*#?%x%x%x", " ")
	t = t:gsub("[%a]-[Bb]ackground%s*[Cc]olor%s*[:=]?%s*#?%x%x%x%x%x%x", " ")
	t = t:gsub("%f[%w]#?%x%x%x%x%x%x%f[%A]", " ")                  -- голый хекс
	return (t:gsub("%s+", " "))
end

-- «это склейка разметки/хекса, а не код»: rolledfontcolor25c4feDiamondTimmyBrosfffff
local function looksLikeJunk(tok)
	if tok == nil or tok == "" then return true end
	if not tok:match("^[%w_%-]+$") then return true end        -- только ASCII, без кириллицы
	local lt = tok:lower()
	if lt:find("fontcolor", 1, true) or lt:find("textcolor", 1, true) or lt:find("backgroundcolor", 1, true) then return true end
	if lt:find("stroke", 1, true) or lt:find("span", 1, true) then return true end
	-- «выиграл в ролле»: rolledXxxYyyZzz, даймондтимиброс и прочий брейнрот — это не код
	if lt:find("rolled", 1, true) or lt:find("winner", 1, true) or lt:find("giveaway", 1, true) then return true end
	if #tok > 16 then return true end                          -- длинные склейки
	-- 3+ «горба» CamelCase (SwaggyBrosNachoSpyder) — склейка ников, а не код.
	-- Считаем только слоги со строчными буквами, чтобы VAR/DIAMONDTIMMY не отсекались.
	local humps = 0
	for _ in tok:gmatch("%u%l+") do humps = humps + 1 end
	if humps >= 3 then return true end
	local digits, run, prev = 0, 0, nil
	for i = 1, #tok do
		local ch = tok:sub(i, i)
		if ch:match("%d") then
			digits = digits + 1
			run = (ch == prev) and (run + 1) or 1
			if run >= 5 then return true end                   -- 25c4fe…fffff
			prev = ch
		else
			run = 0
			prev = ch
		end
	end
	if digits >= 6 then return true end                        -- много цифр подряд = хекс
	if tok:match("%x%x%x%x%x%x%x%x?") and digits >= 4 then return true end
	return false
end

local function chatPush(author, text, channel, stamp)
	text = stripMarkup(text)
	if #text == 0 then return end
	-- режем только явный мусор разметки; длинные склейки-коды (PROMO2026SUPER) не выбрасываем
	if #text > 48 and not text:find("%s") then return end
	-- дедуп только «эхо» (poll истории и MessageReceived дают один и тот же пакет):
	-- окно 1.5 с. Иначе код, названный дважды с интервалом, терялся.
	local key = text .. "\1" .. tostring(channel or "chat")
	local prev = ChatFeed.seen[key]
	if type(prev) == "number" and (os.clock() - prev) < 1.5 then return end
	ChatFeed.seen[key] = os.clock()
	ChatFeed.seenOrder[#ChatFeed.seenOrder + 1] = key
	while #ChatFeed.seenOrder > 300 do
		local k = table.remove(ChatFeed.seenOrder, 1)
		if k and ChatFeed.seen[k] and (os.clock() - ChatFeed.seen[k]) >= 6 then ChatFeed.seen[k] = nil end
	end
	local line = { who = tostring(author or "?"), msg = text, time = nowStamp(), ch = channel or "chat", t = os.clock(), stamp = stamp }
	ChatFeed.msgs[#ChatFeed.msgs + 1] = line
	while #ChatFeed.msgs > ChatFeed.max do table.remove(ChatFeed.msgs, 1) end
	for _, fn in ipairs(ChatFeed.hooks) do pcall(fn, line) end
	return line
end

local function bindChatService()
	if ChatFeed.bound then return end
	ChatFeed.bound = true
	pcall(function()
		local TCS = game:GetService("TextChatService")
		local function hookChannel(ch)
			if not ch or ch:GetAttribute("HisannoHooked") then return end
			ch:SetAttribute("HisannoHooked", true)
			ch.MessageReceived:Connect(function(msg)
				local src = msg.TextSource
				chatPush(src and src.DisplayName or "?", msg.Text, ch.Name)
			end)
		end
		local chans = TCS:FindFirstChild("TextChannels")
		if chans then
			for _, ch in ipairs(chans:GetChildren()) do hookChannel(ch) end
			chans.ChildAdded:Connect(function(ch) task.wait(0.2) hookChannel(ch) end)
		end
		-- если игру загрузили до инжекта — сами подтянем каналы позже
		task.spawn(function()
			for _ = 1, 40 do
				local c = TCS:FindFirstChild("TextChannels")
				if c then for _, ch in ipairs(c:GetChildren()) do hookChannel(ch) end end
				task.wait(1)
			end
		end)
	end)
	-- legacy Chat (плейсы со старым чатом)
	pcall(function()
		local Chat = game:GetService("Chat")
		local old = Chat.OnMessageReceived
		Chat.OnMessageReceived = function(sender, message, color)
			chatPush(sender and sender.Name or "?", message, "legacy")
			if typeof(old) == "function" then return old(sender, message, color) end
		end
	end)
	-- «Динамический» опрос чата через TextChatService: история каналов (для мобилок и старых сборок)
	if not ChatFeed.polling then
		ChatFeed.polling = true
		task.spawn(function()
			while true do
				task.wait(2.5)
				pcall(function()
					local TCS = game:GetService("TextChatService")
					local chans = TCS:FindFirstChild("TextChannels")
					if not chans then return end
					for _, ch in ipairs(chans:GetChildren()) do
						local History = ch:FindFirstChild("History") or ch
						for _, msg in ipairs(History:GetChildren()) do
							if msg:IsA("TextLabel") or msg:IsA("TextChatMessage") then
								local txt = msg.Text or (msg:FindFirstChildOfClass("TextLabel") and msg:FindFirstChildOfClass("TextLabel").Text)
								if txt then chatPush("?", txt, ch.Name) end
							end
						end
					end
				end)
			end
		end)
	end
end

-- ---------- АНОНСЫ / ОБЪЯВЛЕНИЯ ПЛЕЙСА ----------
local function bindAnnouncements()
	if ChatFeed.annBound then return end
	ChatFeed.annBound = true
	-- SetCore("SendNotification") — многие хаб-плейсы так кидают промокоды
	pcall(function()
		local StarterGui = game:GetService("StarterGui")
		local old = StarterGui.SetCore
		StarterGui.SetCore = function(self, key, ...)
			if key == "SendNotification" then
				local args = { ... }
				local t = args[1]
				if type(t) == "table" then
					local txt = tostring(t.Title or "") .. " " .. tostring(t.Text or "")
					if #txt >= 3 then chatPush("ANNOUNCE", txt, "notify") end
				end
			end
			if old then return old(self, key, ...) end
		end
	end)
	-- OnMessage / RemoteEvent-анонсы: слушаем те, что уже есть в ReplicatedStorage/PlayerGui
	task.spawn(function()
		local RS = game:GetService("ReplicatedStorage")
		local function hook(inst)
			pcall(function()
				if inst:IsA("RemoteEvent") and (inst.Name:lower():find("announce") or inst.Name:lower():find("message") or inst.Name:lower():find("globalchat") or inst.Name:lower():find("broadcast")) then
					inst.OnClientEvent:Connect(function(...)
						for _, v in ipairs({ ... }) do
							if type(v) == "string" and #v >= 3 then chatPush("ANNOUNCE", v, inst.Name, "fresh") end
						end
					end)
				end
			end)
		end
		for _, d in ipairs(RS:GetDescendants()) do hook(d) end
		RS.DescendantAdded:Connect(hook)
	end)
end

local function consoleInstall()
	if not Console.installed then
		Console.installed = true
		Console.origPrint, Console.origWarn = print, warn
		local function wrap(orig, kind)
			return function(...)
				local parts = {}
				for i = 1, select("#", ...) do parts[i] = tostring((select(i, ...))) end
				pcall(consolePush, kind, table.concat(parts, " "))
				if orig then pcall(orig, ...) end
			end
		end
		print = wrap(Console.origPrint, "print")
		warn = wrap(Console.origWarn, "warn")
		pcall(function()
			Console.logConn = game:GetService("LogService").MessageOut:Connect(function(msg, msgType)
				if msgType == Enum.MessageType.MessageError then consolePush("error", msg)
				elseif msgType == Enum.MessageType.MessageWarning then consolePush("warn", msg) end
			end)
		end)
	end
	bindChatService()
	bindAnnouncements()
	pcall(dumpHookRemotes)
	pcall(dumpWatchLabels)
end

local function consoleUninstall()
	if not Console.installed then return end
	print = Console.origPrint or print
	warn = Console.origWarn or warn
	if Console.logConn then pcall(function() Console.logConn:Disconnect() end) end
	Console.installed = false
end

local function consoleText(limit)
	local out = {}
	local from = math.max(1, #Console.log - (limit or 40) + 1)
	for i = from, #Console.log do
		local l = Console.log[i]
		out[#out + 1] = "[" .. l.time .. "][" .. l.k .. "] " .. l.msg
	end
	return table.concat(out, "\n")
end
local function consoleLastError()
	for i = #Console.log, 1, -1 do
		if Console.log[i].k == "error" then return Console.log[i] end
	end
	return nil
end

ChatFeed.text = function(limit)
	local out = {}
	local from = math.max(1, #ChatFeed.msgs - (limit or 30) + 1)
	for i = from, #ChatFeed.msgs do
		local m = ChatFeed.msgs[i]
		out[#out + 1] = "[" .. m.time .. "][" .. m.ch .. "] " .. m.who .. ": " .. m.msg
	end
	return table.concat(out, "\n")
end

-- ---------- АВТО-ДАМП: находим, КУДА игра присылает анонсы ----------
-- Ищем RemoteEvent'ы/RemoteFunction'ы, похожие на анонсы и коды, слушаем их OnClientEvent,
-- а также читаем любые текстовые баннеры на экране (если анонс рисуется в GUI, а не в чате).
G.DUMP_WORDS = { "announce", "announcement", "broadcast", "globalchat", "message", "notice", "banner",
	"news", "promo", "code", "reward", "gift", "toast", "alert", "update" }

local function dumpWordHit(name)
	local low = tostring(name or ""):lower()
	for _, w in ipairs(G.DUMP_WORDS) do
		if low:find(w, 1, true) then return true end
	end
	return false
end



-- Сканируем ВСЁ, куда игра может прислать код: ReplicatedStorage, Workspace,
-- PlayerGui, сервисы + все OnClientEvent/OnClientInvoke. Собираем с ПУТЯМИ и признаками —
-- пользователь сам выбирает, откуда брать код, а не «глобал чат / обычный чат».
local function dumpScan()
	local function dumpPath(inst)
		local parts = {}
		local cur = inst
		for _ = 1, 6 do
			if not cur or cur == game then break end
			table.insert(parts, 1, cur.Name)
			cur = cur.Parent
		end
		return table.concat(parts, ".")
	end
	local found = { list = {}, remotes = {}, texts = {} }
	local function add(kind, inst, extra)
		local path = dumpPath(inst)
		local item = { kind = kind, path = path, name = inst.Name, class = inst.ClassName, extra = extra }
		found.list[#found.list + 1] = item
		if kind == "remote" then
			found.remotes[#found.remotes + 1] = item
		else
			found.texts[#found.texts + 1] = item
		end
		return item
	end
	local roots = {
		{ game:GetService("ReplicatedStorage"), "ReplicatedStorage" },
		{ game:GetService("Workspace"), "Workspace" },
		{ LP:FindFirstChild("PlayerGui"), "PlayerGui" },
		{ game:GetService("ReplicatedFirst"), "ReplicatedFirst" },
		{ game:FindFirstChild("ServerScriptService"), "ServerScriptService" },
	}
	for _, rt in ipairs(roots) do
		local root = rt[1]
		if root then
			for _, d in ipairs(root:GetDescendants()) do
				local okR, isRemote = pcall(function()
					return d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d:IsA("BindableEvent") or d:IsA("UnreliableRemoteEvent")
				end)
				if okR and isRemote then
					-- скор: сколько «кодовых» слов в имени (message/announce/code/reward…)
					local score = 0
					local low = tostring(d.Name):lower()
					for _, w in ipairs(G.DUMP_WORDS) do if low:find(w, 1, true) then score = score + 1 end end
					add("remote", d, { score = score, root = rt[2] })
				elseif d:IsA("TextLabel") or d:IsA("TextButton") then
					local score = 0
					local low = tostring(d.Name):lower()
					for _, w in ipairs(G.DUMP_WORDS) do if low:find(w, 1, true) then score = score + 1 end end
					if score > 0 or (d:IsA("TextLabel") and d.Text ~= "" and #tostring(d.Text) < 40) then
						add("label", d, { score = score, root = rt[2] })
					end
				end
			end
		end
	end
	-- сортируем: сначала самые «кодовые»
	table.sort(found.list, function(x, y)
		local sx = (x.extra and x.extra.score or 0)
		local sy = (y.extra and y.extra.score or 0)
		if sx ~= sy then return sx > sy end
		return #tostring(x.path) < #tostring(y.path)
	end)
	return found
end

-- Выбор пути: "list" = показать список, "all" = все, "chat" = обычный чат, число/path = путь
local function dumpSelect(which)
	if which == "list" then
		local f = dumpScan()
		Sniper.dumpList = f.list
		local lines = {}
		for i = 1, math.min(#f.list, 12) do
			local it = f.list[i]
			lines[#lines + 1] = i .. ". " .. (it.kind == "remote" and "[R]" or "[T]") .. " " .. it.path:sub(1, 56)
		end
		if #f.list == 0 then
			return "Дамп: пусто. Ни ремоутов, ни баннеров — код приходит только в обычном чате (источник «Чат»)."
		end
		return "Откуда брать код — выбери путь:\n" .. table.concat(lines, "\n")
			.. "\nНажми номер в поле ручного ввода и → в поле."
	end
	local list = Sniper.dumpList or {}
	if which == nil or which == "all" then
		Sniper.sourcePath = nil
		pcall(saveSetting, "sniper_src", "all")
		sniperLog("ok", "источник: все (ремоуты + баннеры + чат)")
		return true
	end
	if which == "chat" then
		Sniper.sourcePath = "chat"
		pcall(saveSetting, "sniper_src", "chat")
		sniperLog("ok", "источник: только обычный чат")
		return true
	end
	local n = tonumber(which)
	local it = n and list[n]
	if not it then
		sniperLog("warn", "нет такого пути в дампе: " .. tostring(which))
		return false
	end
	Sniper.sourcePath = it.path
	Sniper.sourceClass = it.class
	pcall(saveSetting, "sniper_src", it.path)
	sniperLog("ok", "источник: " .. it.path .. "  (" .. tostring(it.class) .. ")")
	-- сразу подключаем найденный ремоут и наблюдаем его
	pcall(function() dumpHookRemotes() end)
	return true
end

-- Подходит ли сообщение под выбранный путь?
local function sourceMatches(ch)
	local want = Sniper.sourcePath
	if not want then return true end
	local c = tostring(ch or "")
	if want == "chat" then
		local lc = c:lower()
		return lc == "chat" or lc == "rbxgeneral" or lc == "general" or lc == "legacy"
	end
	local w = want:lower()
	local lc = c:lower()
	if lc == "" then return false end            -- без источника не совпадаем
	return lc == w or w:find(lc, 1, true) ~= nil or lc:find(w, 1, true) ~= nil
end


-- Подключаемся ко всем найденным ремоутам: любой текст из них идёт в общий поток
local function dumpHookRemotes()
	local RS = game:GetService("ReplicatedStorage")
	local RS2 = game:GetService("RunService")
	local function hook(inst)
		if not (inst:IsA("RemoteEvent") or inst:IsA("BindableEvent")) then return end
		if not dumpWordHit(inst.Name) then return end
		if inst:GetAttribute("HisannoDumpHooked") then return end
		pcall(function() inst:SetAttribute("HisannoDumpHooked", true) end)
		pcall(function()
			inst.OnClientEvent:Connect(function(...)
				for i = 1, select("#", ...) do
					local v = select(i, ...)
					-- код может быть коротким (VAR / VOR / BRO) — берём строки от 3 символов
					if type(v) == "string" and #v >= 3 and #v < 600 then
						chatPush("ANNOUNCE", v, inst.Name, "fresh")
					elseif type(v) == "table" then
						for _, key in ipairs({ "text", "Text", "message", "Message", "code", "Code", "title", "Title", "content" }) do
							if type(v[key]) == "string" and #v[key] > 1 then
								chatPush("ANNOUNCE", v[key], inst.Name, "fresh")
							end
						end
					end
				end
			end)
		end)
	end
	for _, d in ipairs(RS:GetDescendants()) do hook(d) end
	pcall(function()
		RS.DescendantAdded:Connect(function(d) task.wait(0.1) hook(d) end)
	end)
end

-- Читаем текстовые баннеры на экране (анонс может рисоваться в GUI)
G.watchedLabels = {}
local function dumpWatchLabels()
	local function hookLabel(lbl)
		if G.watchedLabels[lbl] then return end
		G.watchedLabels[lbl] = true
		pcall(function()
			lbl:GetPropertyChangedSignal("Text"):Connect(function()
				local t = lbl.Text
				if type(t) == "string" and #t >= 3 and #t < 400 then
					chatPush("BANNER", t, lbl.Name, "screen")
				end
			end)
		end)
	end
	local function scan()
		local gui = LP:FindFirstChild("PlayerGui")
		if not gui then return end
		for _, d in ipairs(gui:GetDescendants()) do
			if d:IsA("TextLabel") and dumpWordHit(d.Name) then hookLabel(d) end
		end
	end
	scan()
	task.spawn(function()
		while true do
			task.wait(5)
			pcall(scan)
		end
	end)
end

-- ---------- ДЕТЕКТ КОДОВ ИЗ ЧАТА/АНОНСОВ ----------
local function isFunctionLine(low)
	for _, w in ipairs(FUNCTION_WORDS) do if low:find(w, 1, true) then return true end end
	return false
end

local function detectCodeBlocks(limit)
	local function isCodeLine(raw, low)
	if #raw == 0 or #raw > 24 then return false end
	-- типичный промокод: 3-16 символов, буквы+цифры, обычно капсом, без пробелов внутри
	if not raw:match("^[%w_%-]+$") then return false end
	if raw:match("^%d+$") then return false end
	local hasLetter = raw:match("%a") ~= nil
	if not hasLetter then return false end
	if raw:match("^%u+$") and #raw >= 3 then return true end
	for _, w in ipairs(CODE_WORDS) do if low == w then return true end end
	return false
	end

-- Собираем последовательность сообщений: строка с «USE CODE» -> затем строка(и) кодов
-- (и отдельно ловим одиночные промокоды капсом: VAR / VOR / BRO ...)
	local list = {}
	local from = math.max(1, #ChatFeed.msgs - (limit or 60) + 1)
	local block = nil
	for i = from, #ChatFeed.msgs do
		local raw = tostring(ChatFeed.msgs[i].msg or ""):gsub("^%s+", ""):gsub("%s+$", "")
		local low = raw:lower()
		if #raw == 0 then
			-- пустая строка = конец блока
			block = nil
		elseif isFunctionLine(low) then
			block = { intro = raw, codes = {}, at = ChatFeed.msgs[i].time }
			list[#list + 1] = block
		elseif isCodeLine(raw, low) then
			if block then
				local dup = false
				for _, c in ipairs(block.codes) do if c:upper() == raw:upper() then dup = true end end
				if not dup then block.codes[#block.codes + 1] = raw end
			else
				-- одиночный код без вступления
				local solo = list[#list]
				if solo and solo.solo and #solo.codes < 8 then
					solo.codes[#solo.codes + 1] = raw
				else
					list[#list + 1] = { intro = "(без вступления)", codes = { raw }, at = ChatFeed.msgs[i].time, solo = true }
				end
			end
		elseif #raw > 28 then
			-- длинная человеческая реплика закрывает блок кодов
			block = nil
		end
	end
	local out = {}
	for _, b in ipairs(list) do
		if #b.codes > 0 then out[#out + 1] = b end
	end
	return out
end

local function codesReport(limit)
	local blocks = detectCodeBlocks(limit)
	if #blocks == 0 then
		local chat = ChatFeed.text(12)
		if chat == "" then return "Чат пока пустой — я слушаю ♡" end
		return "Кодов не вижу. Последнее в чате:\n" .. chat:sub(1, 500)
	end
	local lines = {}
	for _, b in ipairs(blocks) do
		lines[#lines + 1] = "• " .. b.intro .. " → " .. table.concat(b.codes, " · ")
	end
	return "Нашла коды в чате/анонсах:\n" .. table.concat(lines, "\n")
end

-- ---------- СКЛЕЙКА ТЕКСТА, КОТОРЫЙ КИДАЮТ ПО ЧАСТЯМ ----------
-- Если игру/игрок кидает длинный текст кусками подряд — склеиваем в один блок.
local function gluePartsFromChat(minParts)
	minParts = minParts or 2
	local units = {}
	for _, m in ipairs(ChatFeed.msgs) do
		local raw = tostring(m.msg or "")
		if #raw > 0 and not isFunctionLine(raw:lower()) then
			units[#units + 1] = { who = m.who, msg = raw, t = m.t }
		end
	end
	local groups = {}
	local cur = nil
	for _, u in ipairs(units) do
		if cur and cur.who == u.who and (u.t - cur.last) <= 4 and #cur.parts < 30 then
			cur.parts[#cur.parts + 1] = u.msg
			cur.last = u.t
		else
			cur = { who = u.who, parts = { u.msg }, last = u.t }
			groups[#groups + 1] = cur
		end
	end
	local best = nil
	for _, g in ipairs(groups) do
		if #g.parts >= minParts and (not best or #g.parts > #best.parts) then best = g end
	end
	if not best then return nil end
	return best.who, table.concat(best.parts, " ")
end

-- совместимость с прошлой версией: «код из консоли»

------------------------------------------------------------------ CODE SNIPER (v3.3)
-- Отдельный «снайпер кодов»: слушает чат/анонсы плейса, ловит «USE CODE»,
-- затем собирает слова по одному (VAR → VOR → VIR) и СРАЗУ вставляет их
-- в поле ввода кода игры. Сабмит нажимаешь сам (или включи «Авто-сабмит»).
local Sniper = {
	on = false, aiVerify = true, mode = "one", autoSubmit = false,
	-- авто-сабмит: "off" только вставить / "wait" подождать submitWait сек / "now" сразу
	submitMode = "off", submitWait = 3,
	strict = true,   -- сканируем ТОЛЬКО после «USE CODE» (ничего из обычного чата)
	-- «взвод»: последнее USE CODE + кто его написал + откуда (анонс/чат) + что уже забрали
	armAt = 0, armWho = "", armSrc = "", armSeen = {}, armChunk = "", showWho = true,
	-- после «USE CODE» смотрим РОВНО 3 следующих сообщения — не больше
	armLeft = 0, window = {},
	sourcePath = nil, sourceClass = nil, dumpList = {},
	authors = {},   -- ники из анонсов (никогда не считаем кодом)
	seq = {}, armedUntil = 0, field = nil, picking = false,
	hooks = {}, logs = {}, busy = false, lastAt = 0,
	notifier = nil, say = nil, compiles = 0, phrases = {}, matches = 0, pending = {},
}

-- ---------- ИИ: «это код?» (решает модель, а не эвристика) ----------
local SniperAI = { askAt = 0, busy = false, onPick = nil, lastAsk = 0 }

SniperAI.available = function()
	if not Sniper.aiVerify then return false end
	if not (HttpService and CFG and CFG.AI and CFG.AI.API) then return false end
	return os.clock() - (SniperAI.askAt or 0) > 1.2
end

-- Спрашиваем у ИИ, что из сообщений после «USE CODE» — настоящие промокоды.
-- onYes(text) вызывается для тех, что модель признала кодом.

SniperAI.decide = function(messages, onYes)
	if #messages == 0 then return false end
	SniperAI.askAt = os.clock()
	local list = {}
	for i, m in ipairs(messages) do list[i] = i .. ") " .. tostring(m) end
	local prompt = table.concat({
		"Ты фильтр промокодов в Roblox-игре.",
		"После сообщения «USE CODE» игроку называют промокод. Ниже сообщения после него.",
		"Промокод — короткое слово/фраза, которую можно ввести в поле кода (VAR, BRO, Snow2026, x_mas).",
		"НЕ промокод: ник игрока, склейка разметки (fontcolor25c4fe), результат розыгрыша/ролла",
		"(rolledSwaggyBrosNachoSpyder), названия предметов, обычная речь, брейнрот-слова.",
		"Верни СТРОГО JSON: {\"codes\":[{\"i\":номер,\"code\":\"промокод\"}]}. Если кодов нет — {\"codes\":[]}.",
		"",
		table.concat(list, "\n"),
	}, "\n")
	task.spawn(function()
		pcall(function()
			local res = httpRequest({
				Url = CFG.AI.API,
				Method = "POST",
				Headers = { ["Content-Type"] = "application/json" },
				Body = HttpService:JSONEncode({
					model = CFG.AI.Model,
					messages = {
						{ role = "system", content = "Отвечай только JSON." },
						{ role = "user", content = prompt },
					},
					max_tokens = 200,
					temperature = 0,
				}),
			})
			if not res or not res.Body or res.Body == "" then Sniper.aiState = "fail" return end
			local ok, data = pcall(function() return HttpService:JSONDecode(res.Body) end)
			if not ok or type(data) ~= "table" then Sniper.aiState = "fail" return end
			local content = data.choices and data.choices[1] and data.choices[1].message and data.choices[1].message.content
			if type(content) ~= "string" then Sniper.aiState = "fail" return end
			local json = content:match("{%s*\"codes\".*}")
			if not json then return end
			local ok2, parsed = pcall(function() return HttpService:JSONDecode(json) end)
			if not ok2 or type(parsed) ~= "table" then Sniper.aiState = "fail" return end
			Sniper.aiState = "ok"
			-- модель не должна «придумать» код: он обязан быть в проверенных сообщениях
			local pool = table.concat(messages or {}, " "):lower():gsub("[^%w]", "")
			for _, item in ipairs(parsed.codes or {}) do
				local code = type(item) == "table" and tostring(item.code or "") or ""
				code = code:gsub("^%s+", ""):gsub("%s+$", "")
				local lowc = code:lower()
				-- даже ответ ИИ пропускаем через фильтр: ники, мусор и служебные слова — нет
				if code ~= "" and #code <= 24 and code:match("^[%w_%-]+$")
					and pool:find(code:lower():gsub("[^%w]", ""), 1, true)
					and not looksLikeJunk(code) and not G.NOT_CODES[lowc] and not G.STOPWORDS[lowc]
					and not (G.USE_SKIP or {})[lowc]
					and not (Sniper.armWho ~= "" and lowc == Sniper.armWho:lower()) then
					pcall(onYes, code)
				end
			end
		end)
	end)
	return true
end

-- спрашиваем ИИ про все сообщения окна; повторно — только если пришли новые строки
SniperAI.flush = function()
	if SniperAI.busy then return false end
	local n = #(Sniper.window or {})
	if n == 0 then return false end
	if not SniperAI.available() then return false end
	-- если прошлый запрос «висит» дольше 8 с — не ждём вечно, спросим ещё раз (до 3 попыток)
	if (Sniper.aiSent or 0) >= n then
		if Sniper.aiState ~= "asked" or (os.clock() - (SniperAI.askAt or 0)) < 8 then return false end
		if (Sniper.aiTries or 0) >= 3 then return false end
		Sniper.aiTries = (Sniper.aiTries or 0) + 1
	else
		Sniper.aiTries = 1
	end
	Sniper.aiSent = n
	SniperAI.busy = true
	Sniper.aiState = "asked"
	local ok = SniperAI.decide(Sniper.window, function(code)
		if SniperAI.onPick then pcall(SniperAI.onPick, code) end
	end)
	SniperAI.busy = false
	-- статус ставит сам разбор ответа: "ok" / "fail". Здесь только «запрос не ушёл»
	if not ok then Sniper.aiState = "fail" end
	Sniper.aiFail = not ok
	return ok
end

local function sniperLog(kind, text)
	local e = { t = os.clock(), time = nowStamp(), k = kind, msg = tostring(text or "") }
	Sniper.logs[#Sniper.logs + 1] = e
	while #Sniper.logs > 80 do table.remove(Sniper.logs, 1) end
	for _, fn in ipairs(Sniper.hooks) do pcall(fn, e) end
	return e
end

-- ---------- ПОИСК ПОЛЯ ВВОДА КОДА В ИГРЕ ----------
G.SUBMIT_WORDS = { "submit", "redeem", "claim", "enter", "activate", "use", "ok", "ввод", "актив", "примен", "получ" }
G.CODE_FIELD_WORDS = { "code", "код", "promo", "промо", "redeem", "gift", "reward", "enter", "введи", "актив", "claim" }

local function sniperScoreBox(box)
	if not box or not box.Parent or not box.Visible then return -1 end
	local hay = ((box.PlaceholderText or "") .. " " .. box.Name):lower()
	local score = 0
	for _, w in ipairs(G.CODE_FIELD_WORDS) do
		if hay:find(w, 1, true) then score += 6 end
	end
	if box:IsA("TextBox") then score += 2 end
	local sz = box.AbsoluteSize
	if sz and sz.X >= 60 and sz.Y >= 14 then score += 1 end
	return score
end

local function sniperNearbyWord(box)
	-- рядом с полем часто написано «CODE» / «REDEEM» — это лучший признак кодового поля
	local node = box
	for _ = 1, 3 do
		node = node and node.Parent
		if node then
			local ok, txt = pcall(function() return node:GetDescendants() end)
			if ok and type(txt) == "table" then
				for _, d in ipairs(txt) do
					if d:IsA("TextLabel") then
						local t = tostring(d.Text or ""):lower() .. " " .. tostring(d.Name or ""):lower()
						for _, w in ipairs(G.CODE_FIELD_WORDS) do
							if t:find(w, 1, true) then return true end
						end
					end
				end
			end
		end
	end
	return false
end

local function sniperFindField()
	local gui = LP:FindFirstChild("PlayerGui")
	if not gui then return nil end
	local best, bestScore = nil, -1
	local only, onlyScore = nil, -1
	local count = 0
	for _, d in ipairs(gui:GetDescendants()) do
		if d:IsA("TextBox") then
			count = count + 1
			local sc = sniperScoreBox(d)
			if sc > onlyScore then only, onlyScore = d, sc end
			if sc < 6 and sniperNearbyWord(d) then sc = sc + 6 end   -- «CODE» рядом
			if sc > bestScore then best, bestScore = d, sc end
		end
	end
	if bestScore >= 6 then return best end
	-- в игре всего одно поле ввода — значит это оно
	if count == 1 and only then return only end
	-- нет «кодового» поля — можно запомнить любое, что выбрал игрок вручную
	if Sniper.fieldOverride and Sniper.fieldOverride.Parent then return Sniper.fieldOverride end
	return nil
end

-- ЛЮБОЕ поле, в которое игрок встал сам, считаем кодовым (кроме чата) —
-- это самый надёжный способ: он сидит в поле кода и ждёт. Нужно только один раз подключить.
local function sniperTrackFocus()
	if Sniper.focusTracked then return end
	Sniper.focusTracked = true
	pcall(function()
		UIS.TextBoxFocused:Connect(function(box)
			if not box then return end
			local n = tostring(box.Name or ""):lower()
			if n:find("chat") or n:find("чат") then return end
			if not Sniper.field or not Sniper.field.Parent or box ~= Sniper.field then
				Sniper.field = box
				Sniper.fieldOverride = box
				sniperLog("ok", "Поле кода: " .. box.Name .. " (встал сам)")
				if Sniper.hooks then for _, fn in ipairs(Sniper.hooks) do pcall(fn, { k = "field", msg = box.Name }) end end
			end
		end)
	end)
end

-- «Указать поле» — следующий тап/клик игрока по TextBox станет полем кода
local function sniperStartPicking(callback)
	Sniper.picking = true
	sniperLog("warn", "Ткни в поле ввода кода в игре…")
	if Sniper.pickConn then pcall(function() Sniper.pickConn:Disconnect() end) end
	-- основной путь: InputBegan + GetGuiObjectsAtPosition
	Sniper.pickConn = UIS.InputBegan:Connect(function(input)
		if not Sniper.picking then return end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
		local gui = LP:FindFirstChild("PlayerGui")
		local p = input.Position
		local picked
		pcall(function()
			for _, obj in ipairs(gui:GetGuiObjectsAtPosition(p.X, p.Y)) do
				if obj:IsA("TextBox") then picked = obj break end
			end
		end)
		if not picked then
			sniperLog("warn", "Тут нет TextBox — ткни ещё раз или используй «Найти поле»")
			return
		end
		Sniper.field = picked
		Sniper.fieldOverride = picked
		Sniper.picking = false
		pcall(function() Sniper.pickConn:Disconnect() end)
		sniperLog("ok", "Поле выбрано: " .. picked.Name)
		if callback then pcall(callback, picked) end
	end)
	-- запасной путь: любой TextBox, который получит фокус, станет полем кода
	if Sniper.focusConn then pcall(function() Sniper.focusConn:Disconnect() end) end
	task.delay(0.05, function()
		if not Sniper.picking then return end
		local gui = LP:FindFirstChild("PlayerGui")
		if not gui then return end
		local conns = {}
		for _, d in ipairs(gui:GetDescendants()) do
			if d:IsA("TextBox") then
				conns[#conns + 1] = d.Focused:Connect(function()
					if not Sniper.picking then return end
					Sniper.field = d
					Sniper.picking = false
					sniperLog("ok", "Поле выбрано (фокус): " .. d.Name)
					for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
					if callback then pcall(callback, d) end
				end)
			end
		end
		Sniper.focusConn = { Disconnect = function() for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end end }
	end)
end

-- ---------- ВСТАВКА / САБМИТ ----------
local function sniperInsert(text)
	if text == nil or text == "" then return false end
	local box = Sniper.field
	if box and not box.Parent then box = nil Sniper.field = nil end
	box = box or sniperFindField()
	if not box then
		Sniper.best = text            -- не теряем код: вставим, как только поле появится
		sniperLog("warn", "Поле кода не найдено — код " .. text .. " запомнен, вставлю как только появится")
		if Sniper.notifier then pcall(Sniper.notifier, "Код " .. tostring(text) .. " есть, но поле не найдено — ткни в поле кода") end
		if not Sniper.picking then
			local ok, fn = pcall(function() return sniperStartPicking end)
			if ok and type(fn) == "function" then pcall(fn, nil) end
		end
		return false
	end
	Sniper.field = box
	Sniper.fieldOverride = box
	Sniper.best = nil             -- ожидание закрыто: код уходит в поле
	Sniper.pending = {}
	-- 1) обычное присвоение; 2) текстовый ввод (так видят игру скрипты, читающие InputObject);
	-- 3) ещё раз через кадр и через 0.25 с — некоторые игры перезаписывают Text в тот же кадр
	pcall(function() box:CaptureFocus() end)
	pcall(function() box.Text = text end)
	local function write()
		pcall(function() box.Text = text end)
		pcall(function() box.CursorPosition = #text + 1 end)
	end
	-- некоторые игры перезаписывают Text в том же кадре — дописываем и ПРОВЕРЯЕМ,
	-- что код реально в поле (до 4 попыток за 2 с)
	task.defer(function()
		write()
		for i = 1, 4 do
			task.wait(i == 1 and 0.15 or 0.4)
			local cur = tostring(box.Text or "")
			if cur ~= text then
				write()
			elseif i >= 2 then
				break
			end
		end
	end)
	if setclipboard then pcall(setclipboard, text) end
	Sniper.compiles = (Sniper.compiles or 0) + 1
	sniperLog("ok", "Вставлено: " .. text .. " (" .. Sniper.compiles .. ")")
	local tail = (Sniper.showWho and Sniper.armWho and Sniper.armWho ~= "") and (" · от " .. Sniper.armWho) or ""
	if Sniper.notifier then pcall(Sniper.notifier, "Код " .. text .. " в поле — жми Submit" .. tail) end
	return true
end



-- «Отправить в поле» — для ручного ввода (и для кнопки Submit рядом с очередью)
local function sniperTypeQueue()
	if #Sniper.seq == 0 then return false end
	local text = (Sniper.mode == "join") and table.concat(Sniper.seq, "") or Sniper.seq[#Sniper.seq]
	return sniperInsert(text)
end

local function sniperSubmit()
	local box = Sniper.field
	if box and not box.Parent then box = nil Sniper.field = nil end
	box = box or sniperFindField()
	if box then Sniper.field = box end
	local fired = false
	-- 1) программный FocusLost(true) — так большинство игр ловит Enter
	pcall(function()
		if firesignal then firesignal(box.FocusLost, true) fired = true end
	end)
	if not fired then
		pcall(function() box.FocusLost:Fire(true) fired = true end)
	end
	-- 2) настоящий Enter через VirtualInputManager
	pcall(function()
		local VIM = game:GetService("VirtualInputManager")
		VIM:SendKeyEvent(true, Enum.KeyCode.Return, false, game)
		task.wait(0.06)
		VIM:SendKeyEvent(false, Enum.KeyCode.Return, false, game)
		fired = true
	end)
	-- 3) кнопка Submit/Redeem рядом с полем
	if box then
		for _, cand in ipairs({ box.Parent, box.Parent and box.Parent.Parent }) do
			if cand then
				for _, b in ipairs(cand:GetDescendants()) do
					if b:IsA("TextButton") and b.Visible then
						local t = tostring(b.Text or ""):lower()
						for _, w in ipairs(G.SUBMIT_WORDS) do
							if t:find(w, 1, true) then
								pcall(function()
									safePress(b)
								end)
								fired = true
								break
							end
						end
					end
				end
			end
		end
	end
	sniperLog(fired and "ok" or "warn", fired and "Сабмит отправлен" or "Не нашла, куда сабмитить — нажми сам")
	if fired and Sniper.autoSubmit and box then
		task.delay(0.5, function() pcall(function() box.Text = "" end) end)
	end
	return fired
end

-- ---------- КЛАССИФИКАТОР: код или нет ----------
G.STOPWORDS = {
	["hi"] = true, ["ok"] = true, ["gg"] = true, ["lol"] = true, ["yes"] = true, ["no"] = true,
	["да"] = true, ["нет"] = true, ["ла"] = true, ["ну"] = true, ["bruh"] = true,
	["www"] = true, ["wp"] = true, ["nice"] = true, ["hey"] = true, ["yo"] = true, ["sup"] = true,
	["wow"] = true, ["bruh"] = true, ["omg"] = true, ["rip"] = true, ["ez"] = true, ["pvp"] = true,
	["pls"] = true, ["plz"] = true, ["thx"] = true, ["ty"] = true, ["np"] = true, ["afk"] = true,
	["да"] = true, ["ага"] = true, ["угу"] = true, ["прив"] = true, ["привет"] = true, ["хай"] = true,
	["кто"] = true, ["что"] = true, ["где"] = true, ["как"] = true, ["это"] = true, ["там"] = true,
}

-- ---------- ИЗВЛЕЧЕНИЕ КОДОВ/ФРАЗ ИЗ ОДНОГО СООБЩЕНИЯ ----------
G.USE_CODE_PATTERNS = {
	"[Uu][Ss][Ee]%s*[Cc][Oo][Dd][Ee][Ss]?",
	"[Cc][Oo][Dd][Ee][Ss]?%s*[:%-=]",
	"[Pp][Rr][Oo][Mm][Oo]%s*[Cc][Oo][Dd][Ee]",
	"[Rr][Ee][Dd][Ee][Ee][Mm]%s*[Cc][Oo][Dd][Ee]",
	"[Ee][Nn][Tt][Ee][Rr]%s*[Cc][Oo][Dd][Ee]",
	"[Вв]в[её]ди%s*код",
	"[Ии]спользуй%s*код",
	"[Аа]ктивируй%s*код",
	"[Пп]ромокод",
	"[Пп]ромо%s*код",
}
-- слова, которые НЕ являются кодами (мусор из анонсов и обычной речи)
-- слова, которые встречаются ВНУТРИ фразы «use code …» и кодом не являются
G.USE_SKIP = {
	["the"] = true, ["this"] = true, ["that"] = true, ["a"] = true, ["an"] = true, ["now"] = true,
	["here"] = true, ["below"] = true, ["above"] = true, ["in"] = true, ["on"] = true, ["at"] = true,
	["for"] = true, ["to"] = true, ["and"] = true, ["or"] = true,
	["code"] = true, ["codes"] = true, ["promo"] = true, ["promocode"] = true, ["redeem"] = true,
	["enter"] = true, ["use"] = true,
	["get"] = true, ["free"] = true, ["gift"] = true, ["reward"] = true, ["new"] = true,
	["only"] = true, ["today"] = true,
	["код"] = true, ["коды"] = true, ["промокод"] = true, ["введи"] = true, ["ниже"] = true,
	["этот"] = true, ["это"] = true, ["сейчас"] = true, ["получи"] = true,
}
-- частые слова из анонсов/чата, которые кодом не бывают
for _, w in ipairs({
	"hello","hi","hey","coming","more","soon","below","above","today","boss","thanks","please","guys",
	"player","players","everyone","ready","wait","check","look","again","update","event","first","last",
	"next","best","good","great","lucky","enjoy","congrats","welcome","happy","join","stay","come","play",
	"прив","привет","всем","ребята","игроки","удачи","скоро","ниже","выше","сегодня","снова","ждем","ждите",
}) do G.USE_SKIP[w] = true end

G.NOT_CODES = {
	intro = true, note = true, use = true, using = true, the = true, this = true, that = true, your = true,
	you = true, new = true, free = true, get = true, got = true, here = true, now = true, all = true,
	join = true, game = true, play = true, like = true, share = true, enjoy = true, thanks = true,
	["and"] = true, ["or"] = true, ["to"] = true, ["of"] = true, ["in"] = true, ["on"] = true, ["at"] = true,
	["for"] = true, ["with"] = true, ["from"] = true, ["by"] = true, ["is"] = true, ["are"] = true,
	["be"] = true, ["it"] = true, ["we"] = true, ["my"] = true, ["me"] = true,
	["code"] = true, ["codes"] = true, ["promo"] = true, ["promocode"] = true, ["redeem"] = true,
	["enter"] = true, ["type"] = true, ["reward"] = true, ["rewards"] = true, ["gift"] = true,
	["gifts"] = true, ["announcement"] = true, ["announce"] = true, ["update"] = true, ["event"] = true,
	["news"] = true, ["banner"] = true, ["message"] = true, ["notice"] = true, ["alert"] = true,
	["toast"] = true, ["claim"] = true, ["click"] = true, ["link"] = true, ["button"] = true,
	["below"] = true, ["above"] = true, ["soon"] = true, ["today"] = true, ["only"] = true,
	["more"] = true, ["than"] = true, ["just"] = true, ["very"] = true,
	["код"] = true, ["коды"] = true, ["промо"] = true, ["промокод"] = true, ["введи"] = true,
	["получи"] = true, ["подарок"] = true, ["новый"] = true, ["новые"] = true, ["ниже"] = true,
	["выше"] = true, ["сейчас"] = true, ["тоже"] = true, ["этот"] = true, ["эта"] = true,
}

-- настоящий ли это код (а не слово из фразы). Анонсы часто пишут обычным текстом,
-- поэтому «Boss» (заглавная + строчные) кодом НЕ считаем — такие слова всплывают из фраз.
local function sniperSetTruthy(set, k) return type(set) == "table" and set[k] == true end


-- кто автор: в анонсе ник часто внутри текста — «[JUMPSCARE] USE CODE …», «JUMPSCARE: VAR»
local function sniperGuessAuthor(msg, fallback)
	local m = tostring(msg or "")
	local cand
	local a = m:match("^%s*%[%s*([%w_%-]+)%s*%]")
		or m:match("^%s*<%s*([%w_%-]+)%s*>")
		or m:match("^%s*([%w_%-]+)%s*[%]:>]")
		or m:match("[Оо]т%s+([%w_%-]+)")
		or m:match("[Aa]nnounce[ds]?%s+by%s+([%w_%-]+)")
	if a then cand = a end
	if cand then
		local low = cand:lower()
		local okName = (#cand >= 3 and #cand <= 24 and cand:match("%a"))
			and not (G.NOT_CODES and G.NOT_CODES[low]) and not (G.STOPWORDS and G.STOPWORDS[low])
			and low ~= "use" and low ~= "code" and low ~= "codes" and low ~= "promo"
			and low ~= "announcement" and low ~= "admin" and low ~= "system" and low ~= "server"
		if okName then return cand end
	end
	local fb = tostring(fallback or "")
	local fl = fb:lower()
	-- служебные метки источника — это не ник
	if fb == "?" or fl == "announce" or fl == "banner" or fl == "notify" or fl == "system" or fl == "unknown" then return "" end
	return fb
end

-- откуда пришла строка: анонс (ANNOUNCE/notify/имя ремоута/баннер) или обычный чат
local function sniperSourceIsAnnounce(ch)
	local c = tostring(ch or ""):lower()
	if c == "" then return false end
	if c == "chat" or c == "legacy" or c == "rbxgeneral" or c == "general" then return false end
	return true
end

-- ник игрока на сервере — это НЕ код (частая жалоба: «ники считает за код»)
local function isServerNick(tok)
	local low = tostring(tok or ""):lower()
	if low == "" then return false end
	if Sniper.authors and Sniper.authors[low] then return true end
	local ok, plrs = pcall(function() return Players:GetPlayers() end)
	if not ok or type(plrs) ~= "table" then return false end
	for _, plr in ipairs(plrs) do
		if tostring(plr.Name):lower() == low or tostring(plr.DisplayName):lower() == low then return true end
	end
	return false
end

-- «похоже на код»: КАПС, буквы+цифры или смешанный регистр (FeverDream, Dr4g0n)
-- Внутри окна после «USE CODE» код может быть ЛЮБЫМ: игроки пишут FeverDream, x_mas и т.п.

local function isUseCodeText(low)
	for _, pat in ipairs(G.USE_CODE_PATTERNS) do
		if low:find(pat) then return true end
	end
	for _, w in ipairs(FUNCTION_WORDS) do
		if low:find(w, 1, true) then return true end
	end
	return false
end


-- Возвращает tokens: { phrase=..., codes={...} }

-- Проверка «это код?» по одному слову — как раньше, но мягче (для построчного режима)


-- Опциональная AI-проверка «может быть кодом» (1 запрос, не чаще раза в 4 сек)

-- ---------- ОСНОВНОЙ ОБРАБОТЧИК СООБЩЕНИЙ ----------
local function sniperOnLine(line)
	if not Sniper.on then return end
	if not line or not line.msg then return end
	local who = tostring(line.who or "")
	if who == LP.Name or who == LP.DisplayName then return end
	local msg = tostring(line.msg)
	local low = msg:lower()
	local src = tostring(line.ch or "chat")
	-- выбранный в дампе путь: слушаем только его (обычный чат / конкретный ремоут / все)
	if Sniper.sourcePath and not sourceMatches(src) then return end
	local isAnnounce = sniperSourceIsAnnounce(src)

	-- то же сообщение может прийти дважды (poll истории + очередь): дубль только если он свежий.
	-- Повторный «USE CODE» через минуту — уже новое событие, окно надо открыть снова.
	-- эхо (poll + событие) приходит почти одновременно (<0.5 с) и с ТЕМ ЖЕ источником.
	-- Раньше окно 2 с по одному тексту «съедало» второе такое же сообщение в окне после USE CODE.
	if ChatFeed.lastHandled == msg
		and ChatFeed.lastSrc == src
		and (os.clock() - (ChatFeed.lastHandledAt or 0)) < 0.5 then return end
	ChatFeed.lastHandled = msg
	ChatFeed.lastSrc = src
	ChatFeed.lastHandledAt = os.clock()

	local hasUse = isUseCodeText(low)
	local author = sniperGuessAuthor(msg, who)
	if author ~= "" then Sniper.authors[author:lower()] = true end
	-- «USE CODE: PROMO2026» — код в том же сообщении, обрабатываем его ниже как 1-е из трёх
	local inlineTail

	-- ---------- 1. «USE CODE» — открываем окно РОВНО на 3 следующих сообщения ----------
	if hasUse then
		-- «USE CODE» из истории чата (при включении снайпера) — уже мёртвое событие
		if os.clock() - (line.t or 0) > 15 then Sniper.armLeft = 0 return end
		-- повторный «USE CODE» внутри уже открытого окна НЕ обнуляет счётчик:
		-- иначе на 3-м сообщении окно закрывалось и код терялся
		local reopen = not ((Sniper.armLeft or 0) > 0 and os.clock() <= (Sniper.armedUntil or 0))
		Sniper.armAt = os.clock()
		Sniper.armedUntil = os.clock() + 90
		if reopen then
			Sniper.armLeft = 3
			Sniper.window = {}
			Sniper.armSeen = {}
			Sniper.huntSeen = {}
			Sniper.seq = {}
		elseif (Sniper.armLeft or 0) <= 0 then
			Sniper.armLeft = 1        -- окно уже докрутилось: даём ещё одно сообщение
		end
		Sniper.aiSent = 0
		Sniper.aiTries = 0
		Sniper.aiFail = false
		Sniper.aiState = "idle"
		Sniper.armWho = author
		Sniper.armSrc = src
		Sniper.huntUntil = os.clock() + 40
		local txt = msg:gsub("%s+", " "):sub(1, 120)
		Sniper.armChunk = txt
		sniperLog("arm", "USE CODE от " .. (author ~= "" and author or "?") .. " · "
			.. (isAnnounce and ("анонс/" .. src) or "чат") .. " · «" .. txt .. "» · жду 3 сообщения")
		for _, fn in ipairs(Sniper.hooks) do pcall(fn, { k = "arm", msg = txt, who = author }) end

		-- если код назван в этом же сообщении — это 1-е из трёх
		local tail = stripMarkup(msg):gsub("[^%w_%s%-%.%(%)%[%]]", " ")
		local _, e = low:find("use%s*code")
		if e then tail = tail:sub(e + 1) end
		tail = tail:gsub("^[%s:%-=,%.!]+", ""):gsub("%s+$", "")
		if tail ~= "" and #tail <= 40 and (reopen or #Sniper.window == 0) then
			Sniper.window[#Sniper.window + 1] = tail
			Sniper.armLeft = 2
			inlineTail = tail
		end
		if not inlineTail then return end
	end

	-- ---------- 2. окно закрыто — обычный чат не трогаем ----------
	local open = (Sniper.armLeft or 0) > 0 and (os.clock() <= (Sniper.armedUntil or 0))
	-- «охота»: 3 сообщения могли оказаться «hello»/«ник», а код пришёл 4-м.
	-- Пока идёт охота (40 с после USE CODE) обычный чат тоже проверяем, но ровно один раз на сообщение.
	local hunting = (not open) and (os.clock() <= (Sniper.huntUntil or 0))
	if not open and not hunting then
		if isAnnounce then
			-- анонс вне окна: только показываем, код ищем лишь по явному «USE CODE»
			local txt = stripMarkup(msg):gsub("%s+", " "):sub(1, 120)
			if txt ~= "" then
				Sniper.phrases[#Sniper.phrases + 1] = { text = txt, who = author, at = os.clock() }
				while #Sniper.phrases > 8 do table.remove(Sniper.phrases, 1) end
				for _, fn in ipairs(Sniper.hooks) do pcall(fn, { k = "phrase", msg = txt, who = author }) end
			end
		end
		return
	end

	-- ---------- 3. сообщение из окна / из «охоты» ----------
	local windowed = open
	if windowed and not inlineTail then
		Sniper.armLeft = Sniper.armLeft - 1
	elseif not windowed then
		-- «охота»: то же сообщение дважды (poll + событие) не обрабатываем
		if (Sniper.huntSeen or {})[msg] then return end
		Sniper.huntSeen = Sniper.huntSeen or {}
		Sniper.huntSeen[msg] = true
	end
	Sniper.requestSubmit = function()
		if not Sniper.autoSubmit then return end
		if Sniper.mode == "join" and (Sniper.armLeft or 0) > 0 then return end  -- ждём все части
		local d = (Sniper.submitMode == "now") and 0.4 or (tonumber(Sniper.submitWait) or 3)
		Sniper.submitToken = (Sniper.submitToken or 0) + 1
		local token = Sniper.submitToken
		task.delay(d, function()
			if token ~= Sniper.submitToken then return end   -- пришла новая часть — отложили
			sniperSubmit()
		end)
	end

	SniperAI.onPick = function(code)
		if Sniper.armSeen[code:upper()] and Sniper.mode ~= "join" then return end
		Sniper.armSeen[code:upper()] = true
		Sniper.seq[#Sniper.seq + 1] = code
		local text = (Sniper.mode == "join") and table.concat(Sniper.seq, "") or code
		sniperLog("code", "Код #" .. #Sniper.seq .. ": " .. code .. " · ИИ"
			.. (Sniper.armWho ~= "" and (" · от " .. Sniper.armWho) or ""))
		for _, fn in ipairs(Sniper.hooks) do pcall(fn, { k = "seq", msg = code, who = Sniper.armWho }) end
		if not sniperInsert(text) then
			Sniper.best = text            -- код запомнен и вставится, как только появится поле
			pcall(function() sniperStartPicking(nil) end)
		end
	end
	local txt = inlineTail or stripMarkup(msg):gsub("%s+", " "):sub(1, 140)
	if windowed and not inlineTail then Sniper.window[#Sniper.window + 1] = txt end
	sniperLog("warn", (windowed and ("окно " .. (3 - Sniper.armLeft) .. "/3: ") or "охота: ") .. txt)
	for _, fn in ipairs(Sniper.hooks) do pcall(fn, { k = "cand", msg = txt, who = author }) end

	-- самый вероятный кандидат: все «сильные» токены сообщения
	local cands = {}
	local function addCand(tok)
		if tok == nil or tok == "" then return end
		if #tok < 2 or #tok > 24 then return end
		if not tok:match("^[%w_%-]+$") or not tok:match("%a") then return end
		local l = tok:lower()
		if G.NOT_CODES[l] or G.STOPWORDS[l] or (G.USE_SKIP or {})[l] then return end
		if author ~= "" and l == author:lower() then return end
		-- в режиме «склейка» токен не пропускаем: иначе каждое слово считалось
		-- «уже взятым» и в поле попадал только ПОСЛЕДНИЙ кусок (первое слово терялось)
		if Sniper.armSeen[tok:upper()] and Sniper.mode ~= "join" then return end
		if looksLikeJunk(tok) then return end
		if isServerNick(tok) then return end
		cands[#cands + 1] = tok
	end
	if #txt <= 24 and not txt:find("%s") then addCand(txt) end
	for tok in txt:gmatch("[%w_%-]+") do addCand(tok) end
	if not windowed then
		-- в «охоте» берём только явные коды, иначе начнём ловить ники и болтовню
		local strong = {}
		for _, tok in ipairs(cands) do
			local caps = tok:match("^%u[%u%d_%-]+$") and #tok >= 3
			local mixed = #tok >= 6 and tok:match("%u") and tok:match("%l") and tok:match("%d")
			if caps or mixed then strong[#strong + 1] = tok end
		end
		cands = strong
	end

	-- найденный код сначала попадает в очередь; в поле уходит сразу, а если поля нет —
	-- остаётся в очереди и вставляется сам, как только поле найдётся (код не теряется)
	-- Обрывок слова кодом не считается: «Blop» из «BlopFINE», «FINE» из того же слова.
	-- Если токен целиком входит в другое слово этого сообщения — это кусок, а не код.
	local function isFragment(tok)
		if tok == nil or #tok < 2 then return false end
		local lowTok = tok:lower()
		for other in txt:lower():gmatch("[%w_%-]+") do
			if #other > #lowTok then
				if other:sub(1, #lowTok) == lowTok or other:sub(-#lowTok) == lowTok then
					return true
				end
			end
		end
		-- одиночное короткое слово вида «Blop» (одна заглавная + строчные) — тоже не код
		if #tok <= 4 and tok:match("^%u%l+$") then return true end
		return false
	end

	local function emit(tok)
		local join = (Sniper.mode == "join")
		if Sniper.armSeen[tok:upper()] and not join then return end
		if not Sniper.armSeen[tok:upper()] and isFragment(tok) then
			sniperLog("warn", "обрывок слова отброшен: " .. tok)
			return
		end
		Sniper.armSeen[tok:upper()] = true
		Sniper.seq[#Sniper.seq + 1] = tok
		-- склейка: в поле уходит ВСЯ строка («VAR VOR VIR» -> VARVORVIR),
		-- по одному: только что найденный код
		local text = join and table.concat(Sniper.seq, "") or tok
		sniperLog("code", "Код #" .. #Sniper.seq .. ": " .. tok .. (author ~= "" and (" · от " .. author) or ""))
		for _, fn in ipairs(Sniper.hooks) do pcall(fn, { k = "seq", msg = tok, who = author }) end
		if not sniperInsert(text) then
			Sniper.best = text            -- код запомнен и вставится, как только появится поле
			pcall(function() sniperStartPicking(nil) end)
		end
	end

	-- ---------- 4. решение: ИИ, если включён; иначе точное правило ----------
	local function decideByRule()
		for _, tok in ipairs(cands) do
			-- код = ОДНО слово: КАПС (VAR/BRO), с цифрами (Snow2026), смешанный регистр (FeverDream)
			-- или (сразу после USE CODE) строчное слово от 4 символов
			local strong = tok:match("^%u[%u%d_%-]+$")
				or (tok:match("%d") and tok:match("%a"))
				or (tok:match("%u") and tok:match("%l"))
			if not strong and (3 - Sniper.armLeft) == 1 then strong = #tok >= 4 end
			if strong then emit(tok) return true end
		end
		return false
	end

	-- ПРАВИЛО — всегда и сразу. Раньше при включённом ИИ код ждал ответ модели:
	-- «USE CODE» → «omg» → «i» → код на 3-м сообщении уходил с задержкой 2-5 с,
	-- а слова из окна могли «съесться». Теперь вставляем мгновенно, а ИИ потом проверяет.
	decideByRule()
	if Sniper.aiVerify and windowed then
		SniperAI.flush()
		local stale = Sniper.aiState == "asked" and (os.clock() - (SniperAI.askAt or 0)) > 8
		if stale and (Sniper.aiTries or 0) < 3 then Sniper.aiSent = 0 end
	end

	-- Склейка: не жмём Submit, пока окно не закрылось (иначе уйдёт только первая часть).
	-- По умолчанию НЕ жмём вообще: вставляем и ждём тебя (submitMode = "off").
	Sniper.requestSubmit()
	if windowed and Sniper.armLeft <= 0 then
		Sniper.armedUntil = 0
		sniperLog("warn", "окно закрыто (3 сообщения) — дальше только явные коды 40 с")
	end
end

-- подписываемся на единый поток чата/анонсов
ChatFeed.hooks[#ChatFeed.hooks + 1] = sniperOnLine

-- Сторож: код запомнен, но поля не было. Как только поле кода появилось —
-- вставляем сами, без повторного «USE CODE».
task.spawn(function()
	while true do
		task.wait(1)
		if Sniper.on and Sniper.best then
			local text = Sniper.best
			local box = sniperFindField()
			if box then
				Sniper.best = nil
				if sniperInsert(text) then
					sniperLog("ok", "Поле появилось — вставил запомненный код: " .. text)
					if Sniper.requestSubmit then Sniper.requestSubmit() end
				else
					Sniper.best = text
				end
			end
		end
	end
end)

local function sniperReset()
	Sniper.seq = {}
	Sniper.armedUntil = 0
	Sniper.armSeen = {}
	Sniper.armWho = ""
	Sniper.armSrc = ""
	Sniper.armChunk = ""
	for _, fn in ipairs(Sniper.hooks) do pcall(fn, { k = "reset", msg = "" }) end
end

------------------------------------------------------------------ SIGNATURE HISANNO MONOCHROME TOAST NOTIFICATIONS
local toasts = new("Frame", { ap = v2(1,0), p = UDim2.new(1,-16,0,16), s = u2o(300,380), bt = 1, z = 60 }, gui)

local annQueue, annBusy = {}, false
local ANN_DURATION = tonumber(loadSetting("ann_secs") or "") or 8
local function annIconSource()
	local custom = loadSetting("ann_icon") or ""
	return custom ~= "" and custom or CFG.Images.Logo
end

local function showAnnouncement(text, who, uid)
	if not text or text == "" then return end
	annQueue[#annQueue + 1] = { text = text, who = who or "HISANNO", uid = uid }
	if annBusy then return end
	annBusy = true
	task.spawn(function()
		task.delay(600, function() annBusy = false end)
		while #annQueue > 0 do
			local item = table.remove(annQueue, 1)
			local bodyH = 40
			do
				local ok, v = pcall(function()
					return game:GetService("TextService"):GetTextSize(tostring(item.text), 13, Enum.Font.GothamMedium, Vector2.new(254, 4000))
				end)
				if ok and v then bodyH = v.Y end
			end
			local boxH = math.max(70, bodyH + 50)
			local okShow, showErr = pcall(function()
			local holder = new("Frame", { ap = v2(.5, 0), p = UDim2.new(.5, 0, 0, -160), s = u2o(330, boxH), bt = 1, z = 90 }, gui)
			local box = new("Frame", { s = UDim2.fromScale(1, 1), bg = rgb(11, 11, 15), bt = 0.02, bp = 0, z = 91 }, holder)
			rnd(box, 16) rim(box, 1.2, 0.18)
			local annFill = B(box, u2s(0, 0), u2s(1, 1), C.w, 0, 16, 91, v2(0, 0))
			annFill.BackgroundTransparency = 0.3
			new("UIGradient", { rot = 35, Color = ColorSequence.new({ csk(0, rgb(30, 30, 38)), csk(0.6, rgb(13, 13, 18)), csk(1, rgb(9, 9, 13)) }) }, annFill)

			-- квадратная иконка: скругление 10 и рамка через rnd, иначе UIStroke "срезается" и логотип выглядит кривым
			local badge = B(box, u2s(0, .5), u2o(36, 36), rgb(15, 15, 19), 0, 9, 93, v2(0, .5))
			badge.Position = UDim2.new(0, 14, .5, 0)
			rnd(badge, 9)
			stk(badge, rgb(118, 118, 134), 1, 0.6)
			-- Аккуратное векторное "H" на случай, если кастомная иконка не загрузилась
			local letter = T(badge, "H", 17, 0, 0, 36, 36, F.black, C.txt, AC, 94)
			italic(letter)
			local iconSrc = annIconSource()
			if iconSrc and iconSrc ~= "" then
				loadAssetAsync(iconSrc, function(res)
					if not badge.Parent or not res or res == "" then return end
					local im = new("ImageLabel", {
						s = UDim2.fromOffset(24, 24),
						ap = v2(.5, .5), p = u2s(.5, .5), bt = 1,
						Image = res, ImageColor3 = C.txt,
						ScaleType = Enum.ScaleType.Fit,
						z = 95,
					}, badge)
					im.ImageTransparency = 0.06
					if im.IsLoaded then
						letter.Visible = false
					else
						task.spawn(function()
							for _ = 1, 25 do
								task.wait(0.1)
								if not im.Parent then return end
								if im.IsLoaded then
									letter.Visible = false
									return
								end
							end
							-- не загрузилось -> убираем пустую картинку, оставляем "H"
							pcall(function() im:Destroy() end)
						end)
					end
				end)
			end

			local annTagEarly = roleTagFor(item.uid or OWNER_USERID, item.who)
			local titleText = (annTagEarly and annTagEarly.label == "ADMIN") and "ADMIN ANNOUNCEMENT" or "OWNER ANNOUNCEMENT"
			local title = T(box, titleText, 10, 58, 11, 250, 15, F.black, rgb(198, 198, 210), nil, 94)
			local sub = T(box, tostring(item.who), 9, 58, 25, 160, 12, F.reg, rgb(126, 126, 140), nil, 94)
			-- титул роли: OWNER (серебро->белый) или ADMIN (красный->серый)
			local annTag = roleTagFor(item.uid or OWNER_USERID, item.who)
			if annTag then
				makeRoleBadge(box, annTag, 46, 12, 58 + math.min(140, (#tostring(item.who) * 5) + 6), 25, 94)
			end


			local body = T(box, tostring(item.text), 13, 58, 42, 254, bodyH + 4, F.med, C.txt, nil, 94)
			body.TextYAlignment = Enum.TextYAlignment.Top
			body.LineHeight = 1.1

			-- полоса прогресса: тонкая и внутри скругления, чтобы не торчала за краем
			-- полоса: ширина = ширина бокса минус отступы, привязка по центру снизу
			local barTrack = B(box, u2s(0, 1), u2s(1, 0), rgb(34, 34, 42), 0, 1, 96, v2(.5, 1))
			barTrack.Size = UDim2.new(1, -20, 0, 2)
			barTrack.Position = UDim2.new(.5, 0, 1, -5)
			local barFill = B(barTrack, u2s(0, 0), u2s(1, 1), C.pill, 0, 1, 97, v2(0, 0))

			local life = math.clamp(ANN_DURATION, 2, 120)
			TS:Create(holder, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Position = UDim2.new(.5, 0, 0, 64) }):Play()
			TS:Create(barFill, TweenInfo.new(life, Enum.EasingStyle.Linear), { Size = u2s(0, 1) }):Play()

			local token = (holder)
			local closed = false
			local function closeIt()
				if closed then return end
				closed = true
				pcall(function()
					TS:Create(holder, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.In), { Position = UDim2.new(.5, 0, 0, -180) }):Play()
					task.wait(0.32)
					holder:Destroy()
				end)
			end
			task.delay(life, function() task.spawn(closeIt) end)

			task.wait(life + 0.5)
			pcall(function() if holder.Parent then holder:Destroy() end end)
			end)
			if not okShow then
				warn("[HISANNO] announcement render failed:", showErr)
				notify("OWNER: " .. tostring(item.text):sub(1, 90), true)
			end
		end
		annBusy = false
	end)
end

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

	local lb = T(box, msg, 12, 56, 24, 200, 22, F.bold, C.txt, nil, 63)
	lb.TextTruncate = Enum.TextTruncate.AtEnd

	local closeT = new("TextButton", { tx = "", ab = false, bg = rgb(26, 26, 33), p = UDim2.new(1, -28, 0, 8), s = u2o(19, 19), z = 65 }, box)
	rnd(closeT, 10) rim(closeT, 1, 0.5)
	drawCloseX(closeT, 9, C.sub, 66)

	-- Bottom lunar silver countdown progress bar
	local barTrack = B(box, u2o(0, 55), u2o(292, 3), rgb(28, 28, 36), 0, nil, 63, v2(0,0))
	local barFill  = B(barTrack, u2s(0,0), u2s(1,1), C.pill, 0, 2, 64, v2(0,0))

	TS:Create(box, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = u2o(0, 0) }):Play()
	TS:Create(barFill, TweenInfo.new(2.8, Enum.EasingStyle.Linear), { Size = u2s(0, 1) }):Play()

	local toastClosed = false
	local function dismissToast()
		if toastClosed then return end
		toastClosed = true
		pcall(function()
			TS:Create(box, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = u2o(320, 0) }):Play()
			task.wait(0.26)
			slot:Destroy()
		end)
	end
	closeT.Activated:Connect(function() task.spawn(dismissToast) end)

	task.delay(2.85, function() task.spawn(dismissToast) end)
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
local SIG = { R15_A = "507770453", R15_B = "507770677", R6_A = "128853357", R6_B = "129423131" }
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
		local ids = isR6 and { SIG.R6_A, SIG.R6_B } or { SIG.R15_A, SIG.R15_B }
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
		local okT = pcall(function()
			for _, trk in ipairs(anim:GetPlayingAnimationTracks()) do
				local aid = tostring(trk.Animation and trk.Animation.AnimationId or "")
				if aid:find(SIG.R15_A, 1, true) or aid:find(SIG.R6_A, 1, true) then hasA = true end
				if aid:find(SIG.R15_B, 1, true) or aid:find(SIG.R6_B, 1, true) then hasB = true end
			end
		end)
		if not okT then return false end
		return hasA and hasB
	end)
	return ok and matched == true
end

if getgenv then
	getgenv().HISANNO_IS_HISANNO_USER = function(nameOrPlayer)
		local plr = type(nameOrPlayer) == "string" and Players:FindFirstChild(nameOrPlayer) or nameOrPlayer
		return isPlayerUsingHisanno(plr)
	end
end

if LP.Character then applyHisannoSignature(LP.Character) end
if LP.CharacterAdded then conn(LP.CharacterAdded, applyHisannoSignature) end

task.spawn(function()
	while alive do
		task.wait(2)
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
B(pulseCircle, u2s(.5,.5), u2o(3, 14), C.txt, 0, 2, 33, v2(.5,.5))
B(pulseCircle, u2s(.5,.16), u2o(10, 3), C.txt, 0, 2, 33, v2(.5,.5))
B(pulseCircle, u2s(.5,.84), u2o(10, 3), C.txt, 0, 2, 33, v2(.5,.5))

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

------------------------------------------------------------------ SIDEBAR (10 SECTIONS: Home, Gameplay, Ball, Movement, Visuals, Automation, Live Chat, HISANNO AI, Settings, About)
local side    = card(win, 10, 198, 142, 353, 15)
local content = new("Frame", { p = u2o(160,198), s = u2o(830,353), bt = 1 }, win)
local pages, navs = {}, {}
local showTab
local function newPage(id) local p = new("Frame", { s = u2s(1,1), bt = 1, Visible = false }, content) pages[id] = p return p end

local SECTIONS = {
	{ "Home",       "Home" },
	{ "Gameplay",   "Gameplay" },
	{ "Ball",       "Ball" },
	{ "Movement",   "Movement" },
	{ "Visuals",    "Visuals" },
	{ "Automation", "Automation" },
	{ "Code Sniper","Star" },
	{ "Live Chat",  "Chat" },
	{ "HISANNO AI", "AI" },
	{ "Settings",   "Gear" },
	{ "About",      "Info" },
}

for idx, it in ipairs(SECTIONS) do
	local b = new("TextButton", {
		tx = "", ab = false,
		p = u2o(7, 7 + (idx - 1) * 26), s = u2o(128, 24),
		bg = C.pill, bt = 1, z = 4,
	}, side)
	rnd(b, 9)
	new("UIGradient", { Color = ColorSequence.new({ csk(0,rgb(238,238,244)), csk(0.7,rgb(165,165,176)), csk(1,rgb(95,95,106)) }) }, b)
	navs[it[1]] = {
		b  = b,
		ic = icon(b, it[2], 10, 4, 16, C.txt, 5),
		tx = T(b, it[1], 11, 32, 0, 92, 24, F.bold, C.txt, nil, 5),
	}
	b.Activated:Connect(function() showTab(it[1]) end)
end

art(new("Frame", { p = u2o(8, 272), s = u2o(126, 46), bt = 1, cd = true, z = 3 }, side), "Sidebar", 10, 0, "chibi")
B(side, u2o(10, 321), u2o(122, 1), C.w, 0, nil, 4, v2(0,0)).BackgroundTransparency = 0.84
T(side, CFG.Name, 12, 0, 324, 142, 15, F.bold, C.txt, AC, 4)
T(side, "v" .. CFG.Ver, 10, 0, 338, 142, 13, F.reg, C.sub, AC, 4)

-- Хуки, которые вызываются при показе страницы. Раньше скроллы не пересчитывались:
-- пока страница невидима, AbsoluteWindowSize = 0, и CanvasSize навсегда оставался нулевым.
local pageShowHooks = {}

function showTab(id)
	for k, p in pairs(pages) do p.Visible = (k == id) end
	if pageShowHooks[id] then
		task.defer(function() pcall(pageShowHooks[id]) end)
	end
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
	{ "Chat",       "Live Chat",  "Cross-place chat", function() showTab("Live Chat") end },
	{ "AI",         "HISANNO AI", "Your companion",  function() showTab("HISANNO AI") end },
	{ "Star",      "Code Sniper", "USE CODE → поле",  function() showTab("Code Sniper") end },
}) do
	local tl = new("TextButton", { tx = "", ab = false, p = u2o(12+(i-1)*148,38), s = u2o(140,72), bg = C.inner, bt = 0.10, z = 4 }, qa)
	rnd(tl, 12) rim(tl, 1, 0.35) icon(tl, a[1], 14, 10, 20, C.txt, 5)
	T(tl, a[2], 13, 14, 36, 92, 16, F.bold, C.txt, nil, 5) T(tl, a[3], 10, 14, 52, 92, 14, F.reg, C.sub, nil, 5)
	local ar = new("Frame", { p = u2o(106,38), s = u2o(24,24), bt = 1, z = 5 }, tl)
	rnd(ar, 12) stk(ar, C.txt, 1, 0.55) T(ar, "→", 12, 0, 0, 24, 24, F.bold, C.txt, AC, 6)
	tl.Activated:Connect(a[4])
end

local csHome = new("TextButton", { tx = "", ab = false, p = u2o(618, 164), s = u2o(212, 58), bg = C.card, bt = 0.05, bp = 0, z = 3 }, home)
rnd(csHome, 14) rim(csHome, 1.15, 0.25)
icon(csHome, "Star", 12, 10, 18, C.txt, 4)
T(csHome, "Code Sniper", 13, 38, 8, 130, 18, F.bold, C.txt, nil, 5)
T(csHome, "ловит USE CODE → вставляет", 10, 38, 26, 160, 14, F.reg, C.sub, nil, 5)
T(csHome, "→", 13, 178, 17, 22, 22, F.bold, C.txt, AC, 5)
csHome.Activated:Connect(function() showTab("Code Sniper") end)

local news = card(home, 618, 226, 212, 60, 15)
icon(news, "Mega", 12, 9, 16, C.txt, 4)
T(news, "News · v" .. CFG.Ver, 12, 34, 8, 150, 18, F.bold, C.txt)
T(news, os.date("%d.%m.%Y") .. "  ·  thanks for using HISANNO ♡", 9, 12, 30, 188, 22, F.reg, C.sub).TextWrapped = true
new("TextButton", { tx = "View all →", f = F.reg, ts = 10, tc = C.sub, bt = 1, p = u2o(142, 9), s = u2o(60, 18), z = 4 }, news).Activated:Connect(function() showTab("About") end)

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
			tx = (selected and "*  " or "    ") .. o,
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
	B(b, u2o(134, 20), u2o(9, 1.6), C.sub, 45, 1, 5).AnchorPoint = v2(0, .5)
	B(b, u2o(134, 20), u2o(9, 1.6), C.sub, -45, 1, 5).AnchorPoint = v2(0, .5)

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
	local tLbl = T(r, sp.t, 15, tx, 9, 410, 18, F.bold, C.txt)
	local dLbl = T(r, sp.d, 12, tx, 29, 440, 17, F.reg, C.sub)
	pcall(function() tLbl.TextSize = 15 dLbl.TextSize = 12 end)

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
})

buildSectionPage("Ball", "Ball", {
	{ id = "bl_ind",   t = "Ball Indicator HUD",     d = "Display monochrome status ring on HUD",       k = "toggle", def = true,  fav = true, fn = function(v) notify("Ball HUD: " .. (v and "ON" or "OFF")) end },
	{ id = "bl_trail", t = "Lunar Trajectory Style", d = "Choose visual style for ball indicator",      k = "drop",   v = "Lunar Ring", opts = { "Lunar Ring", "Minimal Dot", "Monochrome Pulse" }, fav = true, fn = function(v) notify("Ball Style: " .. v) end },
	{ id = "bl_opac",  t = "Indicator Opacity",      d = "Control HUD indicator transparency level",    k = "slider", min = 10, max = 100, v = 85, suf = "%", fav = true, fn = function() end },
})

buildSectionPage("Movement", "Movement", {
	{ id = "mv_hud",   t = "Velocity Counter HUD",   d = "Show sleek monochrome movement speed bar",    k = "toggle", def = true,  fav = true, fn = function(v) notify("Velocity HUD: " .. (v and "ON" or "OFF")) end },
	{ id = "mv_smth",  t = "Camera Motion Smooth",   d = "Smooth visual transition while sprinting",    k = "toggle", def = false, fav = true, fn = function(v) notify("Camera Smooth: " .. (v and "ON" or "OFF")) end },
	{ id = "mv_curve", t = "Response Curve",         d = "Select movement input response profile",      k = "drop",   v = "Responsive", opts = { "Linear", "Smooth", "Responsive" }, fav = true, fn = function(v) notify("Curve: " .. v) end },
})

buildSectionPage("Visuals", "Visuals", {
	{ id = "vs_lunar", t = "Lunar Contrast Mode",    d = "High-contrast obsidian & silver aesthetic",   k = "toggle", def = true,  fav = true, fn = function(v) notify("Lunar Contrast: " .. (v and "ON" or "OFF")) end },
	{ id = "vs_anim",  t = "Smooth UI Motion",       d = "Enable spring animations across menus",       k = "toggle", def = true,  fav = true, fn = function(v) notify("Smooth Motion: " .. (v and "ON" or "OFF")) end },
	{ id = "vs_rim",   t = "Glass Rim Style",        d = "Select card border highlight appearance",     k = "drop",   v = "Obsidian Glow", opts = { "Obsidian Glow", "Pure Matte", "Silver Rim" }, fav = true, fn = function(v) notify("Rim Style: " .. v) end },
})

buildSectionPage("Automation", "Automation", {
	{ id = "au_det",   t = "HISANNO User Detector",  d = "Alert if another HISANNO user is in this server", k = "toggle", def = true, fav = true, fn = function(v) State.peerDetect = v notify("HISANNO Detector: " .. (v and "ON" or "OFF")) end },
	{ id = "au_hop",   t = "Server Hop",             d = "Switch to another public server of this game",    k = "btn",    bt = "Hop Now", fav = true, fn = serverHop },
})


------------------------------------------------------------------ CODE SNIPER UI (v3.3)
local cs = {}
cs.page = newPage("Code Sniper")
T(cs.page, "Code Sniper", 20, 4, 0, 300, 30, F.black, C.txt)
T(cs.page, "ловит USE CODE · вставляет код в поле игры", 12, 300, 8, 320, 18, F.reg, C.sub, Enum.TextXAlignment.Right)

cs.left = card(cs.page, 0, 38, 452, 315, 15)
cs.right = card(cs.page, 464, 38, 366, 315, 15)

-- строка с лейблом + переключателем
local function csRow(par, y, label, w)
	local row = new("Frame", { p = u2o(12, y), s = u2o(w or 220, 28), bt = 1, z = 4 }, par)
	T(row, label, 12, 0, 0, (w or 220) - 62, 28, F.bold, C.txt)
	return row
end

cs.onRow = csRow(cs.left, 8, "Снайпер")
cs.strictRow = csRow(cs.left, 36, "Только после USE CODE")
cs.whoRow = csRow(cs.left, 64, "Показывать автора")
cs.autoRow = csRow(cs.left, 92, "Сабмит: вставить и ждать")
cs.autoRowLbl = cs.autoRow:FindFirstChildOfClass("TextLabel")
cs.aiRow = csRow(cs.left, 120, "ИИ определяет код")

cs.status = T(cs.left, "выключен", 11, 12, 150, 428, 16, F.med, C.sub, nil, 5)

-- кнопки управления
cs.pick = new("TextButton", { tx = "Поле: найти/ткнуть", f = F.bold, ts = 11, tc = C.txt, ab = false, bg = C.inner, p = u2o(12, 170), s = u2o(200, 26), z = 5 }, cs.left)
rnd(cs.pick, 8) rim(cs.pick, 1, 0.42)
cs.auto = new("TextButton", { tx = "", f = F.bold, ts = 11, tc = C.txt, ab = false, bg = C.inner, p = u2o(216, 170), s = u2o(1, 1), z = 5, Visible = false }, cs.left)
rnd(cs.auto, 8) rim(cs.auto, 1, 0.42)
cs.mode = new("TextButton", { tx = "Режим: по одному", f = F.bold, ts = 11, tc = C.txt, ab = false, bg = C.inner, p = u2o(228, 170), s = u2o(140, 26), z = 5 }, cs.left)
rnd(cs.mode, 8) rim(cs.mode, 1, 0.42)

cs.field = T(cs.left, "поле: не выбрано", 11, 12, 200, 428, 16, F.reg, C.sub, nil, 5)

-- журнал снайпера
cs.log = new("ScrollingFrame", {
	p = u2o(12, 218), s = u2o(396, 66), bt = 1, bp = 0,
	ScrollBarThickness = 5, ScrollBarImageColor3 = C.sub,
	CanvasSize = UDim2.new(0, 0, 0, 0), z = 4,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	ElasticBehavior = Enum.ElasticBehavior.Never,
	ScrollingEnabled = true,
	ClipsDescendants = true,
}, cs.left)
-- лог снайпера: ↑ в начало / ↓ в конец (лог длинный, колесом неудобно)
cs.logTop = new("TextButton", { tx = "↑", f = F.bold, ts = 11, tc = C.txt, ab = false, bg = C.inner,
	p = u2o(412, 218), s = u2o(28, 32), z = 6 }, cs.left)
rnd(cs.logTop, 6) rim(cs.logTop, 1, 0.42)
cs.logBot = new("TextButton", { tx = "↓", f = F.bold, ts = 11, tc = C.txt, ab = false, bg = C.inner,
	p = u2o(412, 252), s = u2o(28, 32), z = 6 }, cs.left)
rnd(cs.logBot, 6) rim(cs.logBot, 1, 0.42)
cs.layout = new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, cs.log)
cs.logN = 0
function cs.logAdd(kind, text)
	cs.logN = cs.logN + 1
	local col = (kind == "code") and C.pill or (kind == "warn" and rgb(235, 190, 120) or C.sub)
	local lb = T(cs.log, nowStamp() .. "  " .. tostring(text), 11, 0, 0, 420, 14, F.reg, col, nil, 4)
	lb.LayoutOrder, lb.TextTruncate = cs.logN, Enum.TextTruncate.AtEnd
	pcall(function() cs.log.CanvasSize = UDim2.new(0, 420, 0, cs.layout.AbsoluteContentSize.Y + 6) end)
	task.defer(function()
		pcall(function()
			local maxY = math.max(0, cs.log.AbsoluteCanvasSize.Y - cs.log.AbsoluteWindowSize.Y)
			-- вниз только если читатель уже внизу (иначе история не листается)
			if maxY - cs.log.CanvasPosition.Y <= 30 then
				cs.log.CanvasPosition = Vector2.new(0, maxY)
			end
		end)
	end)
end
Sniper.hooks[#Sniper.hooks + 1] = function(e)
	if e.k == "seq" then
		if Sniper.showWho and e.who and e.who ~= "" then cs.logAdd("ok", "код " .. tostring(e.msg) .. " · от " .. tostring(e.who)) end
		return
	end
	cs.logAdd(e.k, e.msg)
end

-- вторая колонка: очередь кодов
T(cs.right, "Очередь кодов", 13, 14, 10, 200, 18, F.bold, C.txt)
cs.queueBox = new("Frame", { p = u2o(14, 32), s = u2o(338, 60), bg = C.inner, bt = 0.06, bp = 0, z = 4 }, cs.right)
rnd(cs.queueBox, 10) rim(cs.queueBox, 1, 0.45)
cs.queue = T(cs.queueBox, "—", 13, 10, 4, 318, 34, F.bold, C.txt, nil, 5)
cs.phrase = T(cs.queueBox, "", 10, 10, 36, 318, 20, F.reg, C.sub, nil, 5)
cs.phrase.TextWrapped = true
cs.queue.TextWrapped = true
cs.queueHint = T(cs.right, "VAR → VOR → VIR (по одному слову)", 10, 14, 94, 338, 12, F.reg, C.sub)

cs.submitBtn = new("TextButton", { tx = "Submit", f = F.bold, ts = 13, tc = C.dark, ab = false, bg = C.pill, p = u2o(14, 138), s = u2o(164, 30), z = 5 }, cs.right)
rnd(cs.submitBtn, 9)
cs.resetBtn = new("TextButton", { tx = "Сброс", f = F.bold, ts = 11, tc = C.txt, ab = false, bg = C.btnBg, p = u2o(188, 138), s = u2o(164, 30), z = 5 }, cs.right)
rnd(cs.resetBtn, 9) rim(cs.resetBtn, 1, 0.4)

-- ручной ввод: вписать код кнопкой (если поле не находится автоматически)
cs.manual = new("TextBox", {
	tx = "", PlaceholderText = "Ввести код вручную…", ClearTextOnFocus = false,
	f = F.reg, ts = 12, tc = C.txt, PlaceholderColor3 = C.sub, bg = C.inner,
	p = u2o(14, 176), s = u2o(240, 24), z = 5, TextXAlignment = Enum.TextXAlignment.Left,
}, cs.right)
rnd(cs.manual, 7) rim(cs.manual, 1, 0.42)
new("UIPadding", { PaddingLeft = UDim.new(0, 8) }, cs.manual)
-- кнопка авто-дампа: показать, куда игра присылает анонсы
cs.dumpBtn = new("TextButton", {
	tx = "Дамп анонсов", f = F.bold, ts = 10, tc = C.txt, ab = false, bg = C.inner,
	p = u2o(14, 110), s = u2o(164, 22), z = 5,
}, cs.right)
rnd(cs.dumpBtn, 7) rim(cs.dumpBtn, 1, 0.42)
cs.dumpInfo = T(cs.right, "источник: все", 10, 184, 110, 168, 22, F.reg, C.sub, nil, 5)
cs.dumpInfo.TextWrapped = true
-- выбор пути: «Дамп» находит все пути, кнопки ниже переключают источник
cs.srcAll = new("TextButton", { tx = "Все", f = F.bold, ts = 10, tc = C.txt, ab = false, bg = C.inner,
	p = u2o(14, 128), s = u2o(50, 18), z = 6 }, cs.right)
rnd(cs.srcAll, 6) rim(cs.srcAll, 1, 0.42)
cs.srcChat = new("TextButton", { tx = "Чат", f = F.bold, ts = 10, tc = C.txt, ab = false, bg = C.inner,
	p = u2o(68, 128), s = u2o(50, 18), z = 6 }, cs.right)
rnd(cs.srcChat, 6) rim(cs.srcChat, 1, 0.42)

cs.typeBtn = new("TextButton", {
	tx = "→ в поле", f = F.bold, ts = 11, tc = C.dark, ab = false, bg = C.pill,
	p = u2o(262, 176), s = u2o(90, 24), z = 5,
}, cs.right)
rnd(cs.typeBtn, 7)

cs.help = T(cs.right,
	"Как это работает:\n" ..
	"1. Включи «Снайпер».\n" ..
	"2. Нажми «Поле» (найдёт само, иначе ткни в поле кода в игре).\n" ..
	"3. Появляется USE CODE — смотрим РОВНО 3 следующих сообщения.\n" ..
	"   Что из них код, решает ИИ («ИИ определяет код»). Ники, розыгрыши\n" ..
	"   (rolledSwaggyBrosNachoSpyder) и склейки разметки кодом не считаются.\n" ..
	"   Встань в поле кода сам — снайпер запомнит его автоматически.\n" ..
	"   «Только после USE CODE» — ники и болтовня из чата игнорируются.\n" ..
	"4. Склейка собирает ВСЕ части и вставляет целиком.\n" ..
	"   «Сабмит» по умолчанию выключен: вставляю и жду тебя.\n" ..
	"   Нажми на строку — «через 3 с» или «сразу» (без ожидания частей).\n\n" ..
	"«Дамп» → «Все» / «Чат» / номер пути — откуда брать код.\n" ..
	"Лог листается: ↑ / ↓ справа.",
	10, 14, 204, 338, 100, F.reg, C.sub, nil, 5)
cs.help.TextWrapped, cs.help.TextYAlignment, cs.help.LineHeight = true, Enum.TextYAlignment.Top, 1.25

-- ---------- ПОДКЛЮЧЕНИЕ ----------
function cs.refresh()
	cs.status.Text = (Sniper.on and ("слушаю: " .. (Sniper.sourcePath and Sniper.sourcePath:sub(1, 20) or "всё")) or "выключен")
		.. (Sniper.armedUntil > os.clock() and (" · жду код от " .. (Sniper.armWho ~= "" and Sniper.armWho or "?")
			.. (Sniper.armSrc ~= "" and (" (" .. Sniper.armSrc .. ")") or "")) or "")
	local words = {}
	for _, w in ipairs(Sniper.seq) do words[#words + 1] = w end
	cs.queue.Text = (#words > 0) and table.concat(words, "  →  ") or "—"
	local b = Sniper.field
	cs.field.Text = "поле: " .. ((b and b.Parent) and (b.Name .. "  (" .. tostring(b.PlaceholderText or "") .. ")") or "не выбрано")
		.. ((Sniper.showWho and Sniper.armWho ~= "") and ("   •   код от: " .. Sniper.armWho) or "")
	cs.mode.Text = "Режим: " .. (Sniper.mode == "join" and "склейка" or "по одному")
	if cs.autoRowLbl then
		cs.autoRowLbl.Text = (Sniper.submitMode == "now" and "Сабмит: сразу")
			or (Sniper.submitMode == "wait" and ("Сабмит: через " .. tostring(Sniper.submitWait) .. " с"))
			or "Сабмит: вставить и ждать"
	end
end
cs.refresh()
Sniper.hooks[#Sniper.hooks + 1] = function(e)
	if e.k == "seq" or e.k == "reset" then task.defer(cs.refresh) end
	if e.k == "arm" and cs.phrase then
		cs.phrase.Text = "USE CODE · " .. (e.who ~= "" and e.who or "?") .. ": " .. tostring(e.msg):sub(1, 70)
		task.defer(cs.refresh)
	end
	if e.k == "phrase" and cs.phrase then
		cs.phrase.Text = "анонс" .. (e.who and e.who ~= "" and (" · " .. e.who) or "") .. ": " .. tostring(e.msg):sub(1, 80)
	end
end

-- восстановление настроек + обработчики (в функции, чтобы не тратить слоты регистров Luau)
;(function()
	Sniper.strict = (loadSetting("sniper_strict") ~= "0")
	Sniper.aiVerify = (loadSetting("sniper_ai") ~= "0")
	Sniper.autoSubmit = (loadSetting("sniper_auto") == "1")
	Sniper.submitMode = loadSetting("sniper_submit") or "off"
	Sniper.submitWait = tonumber(loadSetting("sniper_submit_wait")) or 3
	Sniper.mode = loadSetting("sniper_mode") or "one"
	Sniper.showWho = (loadSetting("sniper_who") ~= "0")
	Sniper.on = (loadSetting("sniper_on") ~= "0")
	Sniper.sourcePath = loadSetting("sniper_src")
	if Sniper.sourcePath == "" or Sniper.sourcePath == "all" then Sniper.sourcePath = nil end
	Sniper.notifier = function(msg) notify(msg, true) end
	pcall(consoleInstall)
	sniperTrackFocus()
	Sniper.field = sniperFindField()
	cs.refresh()

moonSwitch(cs.onRow, Sniper.on, function(v)
	Sniper.on = v
	saveSetting("sniper_on", v and "1" or "0")
	if v then
		sniperTrackFocus()
		if not Sniper.field then Sniper.field = sniperFindField() end
		notify("Code Sniper: включён ♡", true)
		cs.logAdd("ok", "снайпер включён" .. (Sniper.field and " · поле найдено" or " · поле не найдено"))
	else
		notify("Code Sniper: выключен", true)
		cs.logAdd("warn", "снайпер выключен")
	end
	cs.refresh()
end)

moonSwitch(cs.strictRow, Sniper.strict, function(v)
	Sniper.strict = v
	saveSetting("sniper_strict", v and "1" or "0")
	if v then
		-- строгий режим: очередь и кандидаты из обычного чата чистим
		Sniper.pending = {}
		notify("Сканирую только после USE CODE ♡", true)
		cs.logAdd("ok", "строгий режим: только после USE CODE")
	else
		notify("Строгий режим выключен — ловлю коды везде", true)
		cs.logAdd("warn", "строгий режим выключен")
	end
end)

moonSwitch(cs.whoRow, Sniper.showWho, function(v)
	Sniper.showWho = v
	saveSetting("sniper_who", v and "1" or "0")
	cs.logAdd(v and "ok" or "warn", v and "автор кода показывается" or "автор кода скрыт")
end)

moonSwitch(cs.aiRow, Sniper.aiVerify, function(v)
	Sniper.aiVerify = v
	saveSetting("sniper_ai", v and "1" or "0")
end)

-- Сабмит: выкл -> подождать -> сразу. Не жмёт, пока не собраны все части склейки.
-- ВАЖНО (2 правила Roblox, на которых скрипт падал):
--  1) у Frame/TextLabel нет Activated — нужна TextButton-подложка;
--  2) экземплярам НЕЛЬЗЯ присваивать свои поля (row.hit = ... → ошибка "hit is not a valid
--     member of Frame"), поэтому подложку ищем через FindFirstChild("RowHit").
Sniper.onRowTap = function(row, fn)
	if not row then return false end
	local hit = row:FindFirstChild("RowHit")
	if not hit then
		-- прозрачная кнопка ТОЛЬКО для строк без переключателя, иначе перекроет moonSwitch
		hit = new("TextButton", { tx = "", ab = true, bg = C.w, bt = 1,
			p = u2o(0, 0), s = u2s(1, 1), z = 3 }, row)
		hit.Name = "RowHit"
	end
	pcall(function() hit.Activated:Connect(fn) end)
	pcall(function()
		row.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1
				or inp.UserInputType == Enum.UserInputType.Touch then
				fn()
			end
		end)
	end)
	return anchored
end

Sniper.onRowTap(cs.autoRow, function()
	local order = { "off", "wait", "now" }
	local cur = Sniper.submitMode or "off"
	local nxt = order[1]
	for i = 1, #order do if order[i] == cur then nxt = order[(i % #order) + 1] end end
	Sniper.submitMode = nxt
	Sniper.autoSubmit = (nxt ~= "off")
	saveSetting("sniper_submit", nxt)
	saveSetting("sniper_auto", Sniper.autoSubmit and "1" or "0")
	local label = (nxt == "off" and "Сабмит: вставить и ждать")
		or (nxt == "wait" and ("Сабмит: через " .. tostring(Sniper.submitWait) .. " с"))
		or "Сабмит: сразу"
	if cs.autoRowLbl then cs.autoRowLbl.Text = label end
	cs.logAdd("ok", label)
end)

cs.pick.Activated:Connect(function()
	-- одно действие: попробовать найти поле; не нашлось — ждём тап по нему
	local found = sniperFindField()
	if found then
		Sniper.field = found
		cs.logAdd("ok", "поле найдено: " .. tostring(found.Name))
		cs.refresh()
		return
	end
	cs.logAdd("warn", "не нашла сама — ткни в поле ввода кода в игре…")
	sniperStartPicking(function()
		cs.refresh()
		notify("Поле кода выбрано ♡", true)
	end)
end)

cs.auto.Activated:Connect(function()
	Sniper.field = sniperFindField()
	cs.refresh()
	notify(Sniper.field and ("Поле найдено: " .. Sniper.field.Name) or "Поле не найдено — укажи тапом", true)
end)

cs.mode.Activated:Connect(function()
	Sniper.mode = (Sniper.mode == "join") and "one" or "join"
	saveSetting("sniper_mode", Sniper.mode)
	cs.refresh()
end)

cs.submitBtn.Activated:Connect(function()
	cs.logAdd("ok", "ручной Submit")
	sniperSubmit()
end)

-- «Дамп»: найти ВСЕ пути, откуда игра может присылать код, и дать выбрать
cs.dumpBtn.Activated:Connect(function()
	local rep = dumpSelect("list")
	cs.dumpInfo.Text = "путей: " .. tostring(#(Sniper.dumpList or {}))
	for ln in tostring(rep):gmatch("[^\n]+") do cs.logAdd("ok", ln) end
	cs.logAdd("warn", "нажми «Все», «Чат» или впиши номер пути в поле ручного ввода и жми → в поле")
	cs.refresh()
end)

local function applySource(which)
	dumpSelect(which)
	cs.dumpInfo.Text = "источник: " .. (Sniper.sourcePath and Sniper.sourcePath:sub(1, 22) or "все")
	cs.refresh()
end

cs.logTop.Activated:Connect(function() cs.log.CanvasPosition = Vector2.new(0, 0) end)
cs.logBot.Activated:Connect(function()
	cs.log.CanvasPosition = Vector2.new(0, math.max(0, cs.log.AbsoluteCanvasSize.Y - cs.log.AbsoluteWindowSize.Y))
end)

cs.srcAll.Activated:Connect(function() applySource("all") end)
cs.srcChat.Activated:Connect(function() applySource("chat") end)

cs.typeBtn.Activated:Connect(function()
	local t = (cs.manual.Text or ""):gsub("%s", "")
	-- «3» = выбрать 3-й путь из дампа как источник кода
	if t ~= "" and tonumber(t) and Sniper.dumpList and Sniper.dumpList[tonumber(t)] then
		applySource(t)
		cs.manual.Text = ""
		cs.logAdd("ok", " источник -> " .. tostring(Sniper.sourcePath))
		return
	end
	if t == "" then
		if not sniperTypeQueue() then cs.logAdd("warn", "очередь пуста — впиши код") end
	else
		sniperInsert(t)
		cs.logAdd("ok", "в поле: " .. t)
	end
end)
cs.manual.FocusLost:Connect(function(enter)
	-- :Fire() на Activated в некоторых клиентах кидает ошибку -> безопасный вызов
	if enter then safePress(cs.typeBtn) end
end)

cs.resetBtn.Activated:Connect(function()
	sniperReset()
	cs.logAdd("warn", "очередь сброшена")
	cs.refresh()
end)

-- периодически переискиваем поле (игра могла пересоздать GUI) + обновляем статус
task.spawn(function()
	while alive do
		task.wait(3)
		if Sniper.on then
			if not (Sniper.field and Sniper.field.Parent) then Sniper.field = sniperFindField() end
			pcall(cs.refresh)
		end
	end
end)
end)()



------------------------------------------------------------------ LIVE CHAT + HISANNO AI (v3.4.0)
-- Live Chat: кросс-плейс чат только для пользователей HISANNO (свой бесплатный Cloudflare relay).
-- HISANNO AI: личный ИИ-компаньон. Создаётся на клиенте -> виден ТОЛЬКО владельцу.
;(function()
	local MarketplaceService = game:GetService("MarketplaceService")

	local placeName = "Roblox"
	task.spawn(function()
		local ok, info = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
		if ok and type(info) == "table" and type(info.Name) == "string" then placeName = info.Name end
	end)

	local function urlEncode(s)
		return (tostring(s):gsub("[^%w%-_%.~]", function(c) return string.format("%%%02X", string.byte(c)) end))
	end

	local TextService = game:GetService("TextService")
	local function measure(text, size, width)
		local ok, v = pcall(function()
			return TextService:GetTextSize(text, size, Enum.Font.GothamMedium, Vector2.new(width, 4000))
		end)
		if ok and v then return v.Y end
		local lines = 1
		for _ in text:gmatch("\n") do lines = lines + 1 end
		return (lines * math.ceil(size * 1.35)) + math.ceil(#text / math.max(8, width / (size * 0.55))) * math.ceil(size * 1.25)
	end

	local function richEscape(s)
		return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
	end

	-- ================= LIVE CHAT =================
	local chatUid = tostring(LP.UserId)
	local chatSeq = 0
	local lastChatStatus = ""
	local chatLabels = {}
	local lastChatSend = 0
	local IS_OWNER = (LP.UserId == OWNER_USERID)
	local AnnSeen = {}
	local lastOnline = {}
	local seenMsgIds = {}
	local lastEchoText, lastEchoAt = nil, 0
	local renderOnline
	local chatNickRaw = pickAnonNick(chatUid)
	local chatRealName = loadSetting("chat_real") == "1"
	local chatNickCustom = loadSetting("chat_nick") or ""
	local function myChatNick()
		-- кастомный ник важнее всего, включая владельца: он задаётся вручную и должен работать
		if chatNickCustom ~= "" then return chatNickCustom end
		if IS_OWNER then return OWNER_NAME end
		if chatRealName then return LP.Name end
		return chatNickRaw
	end

	local chatAvatar = loadSetting("chat_avatar") or "h"
	local chatAvatarCustom = loadSetting("chat_avatar_id") or ""
	local avatarCache = {}

	local function avatarImageFor(uid, custom)
		local c = tostring(custom or "")
		if c ~= "" then
			if c:match("^%d+$") then return "rbxthumb://type=Asset&id=" .. c .. "&w=150&h=150" end
			if c:match("^rbx") then return c end
		end
		if chatAvatar == "roblox" then
			if avatarCache[uid] then return avatarCache[uid] end
			local okH, url = pcall(function()
				return Players:GetUserThumbnailAsync(tonumber(uid) or 0, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
			end)
			if okH and type(url) == "string" then
				avatarCache[uid] = url
				return url
			end
		end
		return ""
	end

	local function chatDisplayName(u)
		local uid = tostring(u.uid or "")
		local nick0 = type(u.nick) == "string" and u.nick or ""
		if nick0 ~= "" then return nick0 end
		if uid == tostring(OWNER_USERID) then return OWNER_NAME end
		local real = tostring(u.real or "")
		if real ~= "" then return real end
		return pickAnonNick(uid)
	end

	local lcPage = newPage("Live Chat")
	T(lcPage, "Live Chat", 20, 4, 0, 260, 30, F.black, C.txt)
	local lcStatus = T(lcPage, "…", 12, 300, 4, 272, 24, F.med, C.sub, Enum.TextXAlignment.Right)

	local lcToggleRow = new("Frame", { p = u2o(580, 2), s = u2o(120, 28), bt = 1 }, lcPage)
	T(lcToggleRow, "Чат", 12, 0, 0, 50, 28, F.bold, C.txt)
	moonSwitch(lcToggleRow, true, function(v)
		State.liveChat = v
		notify("Live Chat: " .. (v and "включён" or "выключен"), true)
	end)

	local function openAvatarPicker()
		if lcPage:FindFirstChild("AvatarPicker") then return end
		local ov = new("TextButton", { tx = "", ab = false, s = u2s(1, 1), bg = C.b, bt = 0.45, z = 50, Name = "AvatarPicker" }, win)
		local m = card(ov, 250, 130, 330, 210, 14) m.ZIndex = 51
		T(m, "Аватар в чате", 15, 16, 12, 240, 22, F.bold, C.txt, nil, 52)
		T(m, "По умолчанию — лого H", 11, 16, 34, 298, 16, F.reg, C.sub, nil, 52)
		local hB = new("TextButton", { tx = "H (лого)", f = F.bold, ts = 12, tc = C.txt, ab = false, bg = C.btnBg, p = u2o(16, 58), s = u2o(142, 32), z = 52 }, m)
		rnd(hB, 9) rim(hB, 1, 0.4)
		local rB = new("TextButton", { tx = "Мой Roblox", f = F.bold, ts = 12, tc = C.txt, ab = false, bg = C.btnBg, p = u2o(172, 58), s = u2o(142, 32), z = 52 }, m)
		rnd(rB, 9) rim(rB, 1, 0.4)
		local idBox = new("TextBox", { tx = chatAvatarCustom, PlaceholderText = "Asset ID картинки", ClearTextOnFocus = false, f = F.reg, ts = 12, tc = C.txt, PlaceholderColor3 = C.sub, bg = C.inner, p = u2o(16, 100), s = u2o(298, 32), z = 52, TextXAlignment = Enum.TextXAlignment.Left }, m)
		rnd(idBox, 9) rim(idBox, 1, 0.4)
		new("UIPadding", { PaddingLeft = UDim.new(0, 10) }, idBox)
		local applyB = new("TextButton", { tx = "Применить ID", f = F.bold, ts = 12, tc = C.dark, ab = false, bg = C.pill, p = u2o(16, 142), s = u2o(298, 32), z = 52 }, m)
		rnd(applyB, 9)
		local function close() ov:Destroy() end
		local function afterAvatarChange()
			if _G.__hisannoAvatarChanged then pcall(_G.__hisannoAvatarChanged) end
		end
		hB.Activated:Connect(function() chatAvatar = "h" chatAvatarCustom = "" saveSetting("chat_avatar", "h") saveSetting("chat_avatar_id", "") notify("Аватар: H", true) afterAvatarChange() close() end)
		rB.Activated:Connect(function() chatAvatar = "roblox" saveSetting("chat_avatar", "roblox") notify("Аватар: твой Roblox", true) afterAvatarChange() close() end)
		applyB.Activated:Connect(function()
			chatAvatarCustom = idBox.Text:gsub("%s", "")
			saveSetting("chat_avatar_id", chatAvatarCustom)
			if chatAvatarCustom ~= "" then chatAvatar = "custom" saveSetting("chat_avatar", "custom") end
			notify("Аватар обновлён ♡", true) afterAvatarChange() close()
		end)
		ov.Activated:Connect(close)
	end

	do
		-- ================= ПРОФИЛЬ В ЧАТЕ (ник + аватар) =================
		-- Раньше поле ника пряталось в самом низу; теперь это отдельная заметная панель
		-- с превью аватара, крупным полем ввода и подписями.
		local prof = new("Frame", { p = u2o(0, 252), s = u2o(716, 42), bg = C.card, bt = 0.02, z = 4 }, lcPage)
		rnd(prof, 11) rim(prof, 1, 0.45)

		-- превью аватара
		local avPrev = new("Frame", { p = u2o(8, 6), s = u2o(32, 32), bg = C.inner, bp = 0, z = 5 }, prof)
		rnd(avPrev, 16) rim(avPrev, 1, 0.4)
		local avPrevLetter = T(avPrev, "H", 15, 0, 0, 32, 32, F.black, C.txt, AC, 6)
		italic(avPrevLetter)
		local function refreshAvatarPreview()
			for _, c in ipairs(avPrev:GetChildren()) do
				if c:IsA("ImageLabel") then c:Destroy() end
			end
			avPrevLetter.Visible = true
			local src = avatarImageFor(chatUid, chatAvatarCustom)
			if src ~= "" then
				local im = new("ImageLabel", { s = u2s(1, 1), bt = 1, Image = src, z = 6 }, avPrev)
				rnd(im, 16)
				im.ImageTransparency = 0.05
				avPrevLetter.Visible = false
			end
		end
		refreshAvatarPreview()
		_G.__hisannoAvatarChanged = function() pcall(refreshAvatarPreview) end

		-- поле ника
		T(prof, "Ник в чате", 11, 48, 3, 120, 14, F.bold, C.txt, nil, 5)
		local nickBox = new("TextBox", {
			tx = chatNickCustom, PlaceholderText = chatNickRaw, ClearTextOnFocus = false,
			f = F.reg, ts = 13, tc = C.txt, PlaceholderColor3 = C.sub, bg = C.inner,
			p = u2o(48, 19), s = u2o(196, 19), z = 5, TextXAlignment = Enum.TextXAlignment.Left,
		}, prof)
		rnd(nickBox, 6)
		new("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7) }, nickBox)

		local nickSet = new("TextButton", { tx = "OK", f = F.bold, ts = 12, tc = C.dark, ab = false, bg = C.pill, p = u2o(250, 19), s = u2o(40, 19), z = 4 }, prof)
		rnd(nickSet, 6)

		local function applyNick()
			local v = nickBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
			v = v:gsub("[<>%%&\"]", ""):sub(1, 16)
			chatNickCustom = v
			saveSetting("chat_nick", v)
			if v ~= "" then
				chatRealName = false
				saveSetting("chat_real", "0")
			end
			notify(v ~= "" and ("Ник в чате: " .. v) or "Ник в чате: анонимный", true)
			pcall(function() renderOnline(lastOnline) end)
			if refreshAvatarPreview then pcall(refreshAvatarPreview) end
		end
		nickSet.Activated:Connect(applyNick)
		nickBox.FocusLost:Connect(function(enter) if enter then applyNick() end end)

		-- кнопка аватара + подпись
		local avBtn = new("TextButton", {
			tx = "Сменить аватар", f = F.bold, ts = 11, tc = C.txt, ab = false,
			bg = C.btnBg, p = u2o(298, 8), s = u2o(120, 30), z = 4,
		}, prof)
		rnd(avBtn, 8) rim(avBtn, 1, 0.45)
		avBtn.Activated:Connect(function()
			openAvatarPicker()
		end)

		-- переключатель реального имени, рядом и с пояснением
		local nameRow = new("Frame", { p = u2o(566, 8), s = u2o(142, 30), bt = 1, z = 4 }, prof)
		T(nameRow, "Реальное имя", 11, 0, 0, 104, 30, F.bold, C.txt)
		moonSwitch(nameRow, chatRealName, function(v)
			if v and chatNickCustom ~= "" then
				chatRealName = false
				saveSetting("chat_real", "0")
				notify("Сначала очисти кастомный ник — иначе он важнее", true)
				pcall(function() renderOnline(lastOnline) end)
				return
			end
			chatRealName = v
			saveSetting("chat_real", v and "1" or "0")
			notify(v and "В чате виден твой настоящий ник" or "В чате виден кастомный/анонимный ник", true)
			pcall(function() renderOnline(lastOnline) end)
		end)
	end

	local msgCard = card(lcPage, 0, 38, 716, 208, 15)
	local chatLog = new("ScrollingFrame", {
		p = u2o(10, 10), s = u2o(696, 188), bt = 1, bp = 0,
		ScrollBarThickness = 4, ScrollBarImageColor3 = C.sub,
		CanvasSize = UDim2.new(0, 0, 0, 0), z = 4,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		ScrollingEnabled = true,
		ClipsDescendants = true,
	}, msgCard)
	local chatLayout = new("UIListLayout", {
		Padding = UDim.new(0, 7),
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Top,
	}, chatLog)
	chatLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		pcall(function()
			chatLog.CanvasSize = UDim2.new(0, chatLog.AbsoluteWindowSize.X, 0, chatLayout.AbsoluteContentSize.Y + 10)
		end)
	end)

	local onlineCard = card(lcPage, 726, 38, 104, 244, 15)
	local onlineTitle = T(onlineCard, "Онлайн · 0", 12, 8, 10, 90, 20, F.bold, C.txt, nil, 5)
	drawSparkle(onlineCard, 84, 13, 10, C.txt, 5, 0.15)
	B(onlineCard, u2o(10, 36), u2o(84, 1), C.w, 0, nil, 4, v2(0, 0)).BackgroundTransparency = 0.86
	local onlineList = new("ScrollingFrame", {
		p = u2o(8, 44), s = u2o(88, 190), bt = 1, bp = 0,
		ScrollBarThickness = 3, ScrollBarImageColor3 = C.sub,
		CanvasSize = UDim2.new(0, 0, 0, 0), z = 4,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		ScrollingEnabled = true,
	}, onlineCard)
	local onlineLayout = new("UIListLayout", {
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Top,
	}, onlineList)
	onlineLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		pcall(function() onlineList.CanvasSize = UDim2.new(0, onlineList.AbsoluteWindowSize.X, 0, onlineLayout.AbsoluteContentSize.Y + 4) end)
	end)

	local chatInput = new("TextBox", {
		tx = "", PlaceholderText = "Сообщение для всех пользователей HISANNO…", ClearTextOnFocus = false,
		f = F.reg, ts = 13, tc = C.txt, PlaceholderColor3 = C.sub, bg = C.card,
		p = u2o(0, 302), s = u2o(636, 40), TextXAlignment = Enum.TextXAlignment.Left,
	}, lcPage)
	rnd(chatInput, 10) rim(chatInput, 1, 0.38)
	new("UIPadding", { PaddingLeft = UDim.new(0, 12) }, chatInput)

	local sendBtn = new("TextButton", { tx = "", ab = false, p = u2o(644, 302), s = u2o(90, 40), bg = C.pill, z = 4 }, lcPage)
	rnd(sendBtn, 10)
	new("UIGradient", { rot = 90, Color = ColorSequence.new({ csk(0, rgb(250,250,255)), csk(1, rgb(206,206,218)) }) }, sendBtn)
	T(sendBtn, "Send →", 13, 0, 0, 90, 40, F.black, C.dark, AC, 5)

	local clearBtn = new("TextButton", { tx = "Clear", f = F.bold, ts = 12, tc = C.txt, ab = false, bg = C.card, p = u2o(742, 302), s = u2o(88, 40), z = 4 }, lcPage)
	rnd(clearBtn, 10) rim(clearBtn, 1, 0.38)

	local function setChatStatus(txt)
		if txt == lastChatStatus then return end
		lastChatStatus = txt
		lcStatus.Text = txt
		lcStatus.TextColor3 = (txt:find("онлайн", 1, true) and C.txt) or C.sub
	end

	local stickBottom = true
	do
		pcall(function()
			chatLog:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
				local bottom = math.max(0, chatLog.AbsoluteCanvasSize.Y - chatLog.AbsoluteWindowSize.Y)
				stickBottom = (chatLog.CanvasPosition.Y >= bottom - 40)
			end)
		end)
	end
	-- кнопка «↓»: если читаешь историю и пришло длинное сообщение — не надо гонять колесо
	local chatDown = new("TextButton", { tx = "↓", f = F.bold, ts = 13, tc = C.txt, ab = false, bg = C.card,
		p = u2o(678, 14), s = u2o(24, 24), z = 7 }, msgCard)
	rnd(chatDown, 7) rim(chatDown, 1, 0.4)
	chatDown.Activated:Connect(function()
		stickBottom = true
		refreshChatCanvas()
		chatLog.CanvasPosition = Vector2.new(0, math.max(0, chatLog.AbsoluteCanvasSize.Y - chatLog.AbsoluteWindowSize.Y))
	end)

	local function refreshChatCanvas()
		pcall(function()
			-- X-размер канваса должен быть не 0, иначе строки с шириной "1, -8" получают нулевую ширину
			local w = chatLog.AbsoluteWindowSize.X
			if w <= 1 then w = 696 end
			local contentY = 0
			for _, ch in ipairs(chatLog:GetChildren()) do
				if ch:IsA("GuiObject") and ch.Visible then
					contentY = math.max(contentY, ch.AbsolutePosition.Y - chatLog.AbsolutePosition.Y + ch.AbsoluteSize.Y)
				end
			end
			contentY = math.max(contentY, chatLayout.AbsoluteContentSize.Y) + 10
			chatLog.CanvasSize = UDim2.new(0, w, 0, contentY)
		end)
	end

	local function scrollChat(force)
		task.defer(function()
			pcall(function()
				refreshChatCanvas()
				task.wait()
				refreshChatCanvas()
				if force or stickBottom then
					local maxY = math.max(0, chatLog.AbsoluteCanvasSize.Y - chatLog.AbsoluteWindowSize.Y)
					chatLog.CanvasPosition = Vector2.new(0, maxY)
				end
			end)
		end)
	end

	-- при открытии Live Chat пересчитываем канвас и прыгаем вниз (без этого список "замирал")
	pageShowHooks["Live Chat"] = function()
		refreshChatCanvas()
		task.wait()
		refreshChatCanvas()
		task.wait()
		refreshChatCanvas()
		local maxY = math.max(0, chatLog.AbsoluteCanvasSize.Y - chatLog.AbsoluteWindowSize.Y)
		chatLog.CanvasPosition = Vector2.new(0, maxY)
		stickBottom = true
	end

	local function trimChat()
		while #chatLabels > 160 do
			local old = table.remove(chatLabels, 1)
			pcall(function() old:Destroy() end)
		end
	end

	local function addChatSys(text)
		local h = measure(text, 12, 640)
		local lb = T(chatLog, text, 12, 0, 0, 640, h, F.med, C.sub, nil, 4)
		lb.LayoutOrder = #chatLabels + 1
		chatLabels[#chatLabels + 1] = lb
		trimChat() refreshChatCanvas() scrollChat()
	end

	local function addChatMsg(m)
		if m.owner then
			local bh = measure(m.text, 14, 600)
			local wrapH = math.max(46, bh + 30)
			local wrap = new("Frame", { bt = 1, s = UDim2.new(1, -8, 0, wrapH), z = 4 }, chatLog)
			wrap.LayoutOrder = #chatLabels + 1
			local inner = new("Frame", { s = UDim2.fromScale(1, 1), bg = C.card, bt = 0.02, bp = 0, z = 5 }, wrap)
			rnd(inner, 10) rim(inner, 1, 0.3)
			new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, inner)
			local who = (m.nick ~= nil and m.nick ~= "") and m.nick or (m.real or m.user or OWNER_NAME)
			local rT = roleTagFor(m.uid, who)
			local roleLabel = (m.role == "ADMIN" and "ADMIN") or (rT and rT.label) or "OWNER"
			local lb = T(inner, "<b>" .. roleLabel .. "</b> · " .. richEscape(tostring(who)) .. "\n" .. richEscape(m.text), 13, 0, 0, 600, wrapH - 16, F.med, C.txt, nil, 6)
			lb.RichText = true
			lb.TextYAlignment = Enum.TextYAlignment.Top
			chatLabels[#chatLabels + 1] = wrap
			trimChat() refreshChatCanvas() scrollChat()
			return
		end
		local own = (tostring(m.uid) == chatUid)
		local when = os.date("%H:%M")
		if type(m.ts) == "number" then pcall(function() when = os.date("%H:%M", math.floor(m.ts / 1000)) end) end
		local disp = chatDisplayName(m)
		if disp:sub(1, 1) == "@" then disp = disp:sub(2) end
		local isOw = (tostring(m.uid) == tostring(OWNER_USERID))
		local msgW = 646
		local headH = 17 + (isOw and 15 or 0)
		local bodyH = measure(m.text, 14, msgW)
		local rowH = math.max(40, headH + bodyH + 8)
		local row = new("Frame", { bt = 1, s = UDim2.new(1, -8, 0, rowH), z = 4 }, chatLog)
		row.LayoutOrder = #chatLabels + 1

		local av = new("Frame", { p = u2o(0, 0), s = u2o(34, 34), bg = C.inner, bp = 0, z = 5 }, row)
		rnd(av, 15) rim(av, 1, 0.5)
		local avLetter = T(av, "H", 17, 0, 0, 34, 34, F.black, C.txt, AC, 6)
		local avImg = avatarImageFor(tostring(m.uid), m.avatar)
		if avImg ~= "" then
			local okI = pcall(function() avLetter.Visible = false end)
			local im = new("ImageLabel", { s = u2s(1, 1), bt = 1, Image = avImg, z = 6 }, av)
			rnd(im, 15)
			im.ImageTransparency = 0.06
		end

		local head = string.format('<b>%s</b> <font color="#8E8E9C">· %s · %s</font>',
			richEscape(disp), richEscape(m.place ~= "" and tostring(m.place) or "Roblox"), when)
		local roleTag = roleTagFor(m.uid, disp)
		if roleTag then
			makeRoleBadge(row, roleTag, 50, 13, 42, 0, 5)
		end
		local nameY = roleTag and 17 or 0
		local lb = T(row, head .. "\n" .. richEscape(m.text), 14, 42, nameY, msgW, math.max(18, rowH - nameY - 2), own and F.bold or F.med, own and C.txt or rgb(232, 232, 240), nil, 4)
		lb.RichText = true
		lb.TextWrapped = true
		lb.TextYAlignment = Enum.TextYAlignment.Top
		lb.LineHeight = 1.06

		chatLabels[#chatLabels + 1] = row
		trimChat() refreshChatCanvas() scrollChat()
	end

	renderOnline = function(list)
		list = list or {}
		for _, c in ipairs(onlineList:GetChildren()) do
			if c:IsA("TextLabel") then c:Destroy() end
		end
		local meIn = false
		for _, u in ipairs(list) do
			if tostring(u.uid) == chatUid then meIn = true break end
		end
		if not meIn then
			table.insert(list, 1, { uid = chatUid, user = myChatNick(), nick = myChatNick(), place = placeName, avatar = chatAvatarCustom })
		end
		-- не показываем одного себя как "список игроков"
		onlineTitle.Text = "Онлайн · " .. tostring(#list)
		local rowW = 80
		for i, u in ipairs(list) do
			local nick = chatDisplayName(u)
			if nick == "" then nick = "?" end
			if #nick > 12 then nick = nick:sub(1, 11) .. "…" end
			local roleT = roleTagFor(u.uid, nick)
			local isMe = (tostring(u.uid) == chatUid)
			local lh = math.max(15, measure(nick, 11, rowW))
			local txtCol = (roleT or isMe) and C.txt or C.sub
			local t = T(onlineList, nick, 11, 0, 0, rowW, lh, roleT and F.bold or F.med, txtCol, Enum.TextXAlignment.Left, 4)
			t.TextWrapped = true
			t.TextYAlignment = Enum.TextYAlignment.Top
			t.LayoutOrder = i
			if roleT then
				local dot = B(t, u2o(-2, 5), u2o(3, 3), roleT.colorA, 0, 2)
				dot.BackgroundTransparency = 0.1
			end
		end
		pcall(function()
			onlineList.CanvasSize = UDim2.new(0, onlineList.AbsoluteWindowSize.X, 0, onlineLayout.AbsoluteContentSize.Y + 4)
		end)
	end


	local function sendChat()
		local text = chatInput.Text:gsub("^%s+", ""):gsub("%s+$", "")
		if text == "" then return end
		if os.clock() - lastChatSend < 2 then notify("Не так быстро ♡") return end
		lastChatSend = os.clock()
		chatInput.Text = ""
		local echoText = text:sub(1, 300)
		addChatMsg({ uid = chatUid, user = myChatNick(), nick = myChatNick(), real = IS_OWNER and LP.Name or "", avatar = chatAvatarCustom, place = placeName, text = echoText, ts = os.time() * 1000 })
		-- помечаем своё сообщение, чтобы серверная копия не появилась вторым разом
		lastEchoText, lastEchoAt = echoText, os.clock()
		task.spawn(function()
			local res = httpRequest({
				Url = CFG.LiveChat.URL .. "/send",
				Method = "POST",
				Headers = { ["Content-Type"] = "application/json" },
				Body = HttpService:JSONEncode({ uid = chatUid, user = myChatNick(), nick = myChatNick(), real = IS_OWNER and LP.Name or "", avatar = chatAvatarCustom, place = placeName, text = text:sub(1, 300) }),
			})
			if not (res and res.StatusCode == 200) then
				local code = res and res.StatusCode or 0
				if code == 429 then notify("Слишком часто — подожди секунду", true)
				elseif code == 0 then notify("Нет связи с Relay (проверь воркер)", true)
				elseif code == 403 then notify("Relay отклонил запрос", true)
				else notify("Сообщение не отправлено (код " .. tostring(code) .. ")", true) end
			end
		end)
	end
	sendBtn.Activated:Connect(sendChat)
	chatInput.FocusLost:Connect(function(enter) if enter then sendChat() end end)
	clearBtn.Activated:Connect(function()
		for _, l in ipairs(chatLabels) do pcall(function() l:Destroy() end) end
		chatLabels = {}
		addChatSys("Экран очищен (только у тебя)")
	end)

	addChatSys("Live Chat соединяет пользователей HISANNO в любых плейсах ♡")
	addChatSys("Подключаюсь…")

	task.spawn(function()
		while alive do
			-- Любая ошибка внутри тика ловится здесь: раньше один сбой в renderOnline
			-- убивал весь цикл опроса, и чат/онлайн "замирали" навсегда.
			local okTick, tickErr = pcall(function()
				if not State.liveChat then
					setChatStatus("выключено")
					task.wait(2)
					return
				end
				local res = httpRequest({
					Url = CFG.LiveChat.URL .. "/poll?after=" .. chatSeq .. "&uid=" .. chatUid .. "&user=" .. urlEncode(LP.Name) .. "&place=" .. urlEncode(placeName),
					Method = "GET",
				})
				local data
				if res and res.StatusCode == 200 then
					local okJ, d = pcall(function() return HttpService:JSONDecode(res.Body) end)
					if okJ and type(d) == "table" and d.ok then data = d end
				end
				if data then
					local firstSync = (chatSeq == 0)
					for _, m in ipairs(data.messages or {}) do
						-- дедупликация: опрос может вернуть одно и то же сообщение повторно
						local isMyEcho = lastEchoText
							and tostring(m.uid) == chatUid
							and tostring(m.text) == lastEchoText
							and (os.clock() - lastEchoAt) < 12
						if isMyEcho then
							lastEchoText = nil
						end
						local mid = m.id and tostring(m.id) or nil
						if isMyEcho then
							if mid then seenMsgIds[mid] = true end
						elseif not mid or not seenMsgIds[mid] then
							if mid then seenMsgIds[mid] = true end
							pcall(function() addChatMsg(m) end)
						end
						if m.owner and m.id then
							local isMyAnn = lastAnnText
								and tostring(m.text) == lastAnnText
								and (os.clock() - lastAnnAt) < 25
							if firstSync or isMyAnn then
								AnnSeen[m.id] = true
								if isMyAnn then lastAnnText = nil end
							elseif not AnnSeen[m.id] then
								AnnSeen[m.id] = true
								pcall(function()
								showAnnouncement(
									m.text,
									(m.nick ~= nil and m.nick ~= "") and m.nick or (m.real or m.user or "raster22828"),
									m.uid
								)
							end)
							end
						end
					end
					if type(data.seq) == "number" and data.seq > chatSeq then chatSeq = data.seq end
					lastOnline = data.online or {}
					pcall(function() renderOnline(lastOnline) end)
					pcall(function() setChatStatus("онлайн · " .. tostring(#(data.online or {}))) end)
					task.wait(0.15)
				else
					setChatStatus("нет связи, повтор…")
					task.wait(5)
				end
			end)
			if not okTick then
				warn("[HISANNO] poll tick failed:", tickErr)
				task.wait(2)
			end
		end
	end)

	-- ================= OWNER ANNOUNCEMENT =================
	if IS_OWNER then
		local annBtn = new("TextButton", { tx = "!", f = F.black, ts = 16, tc = C.txt, ab = false, bg = C.card, p = u2o(548, 0), s = u2o(28, 28), z = 4 }, lcPage)
		rnd(annBtn, 9) rim(annBtn, 1, 0.4)
		annBtn.Activated:Connect(function()
			if lcPage:FindFirstChild("AnnModal") then return end
			local ov = new("TextButton", { tx = "", ab = false, s = u2s(1, 1), bg = C.b, bt = 0.55, z = 60, Name = "AnnModal" }, lcPage)
			local m = card(ov, 300, 40, 430, 250, 14) m.ZIndex = 61
			T(m, "Owner Announcement", 15, 16, 12, 300, 22, F.bold, C.txt, nil, 62)
			T(m, "Сообщение увидят все пользователи HISANNO в чате", 11, 16, 34, 398, 16, F.reg, C.sub, nil, 62)
			local box = new("TextBox", { tx = "", PlaceholderText = "Текст объявления…", ClearTextOnFocus = false, MultiLine = true, f = F.reg, ts = 12, tc = C.txt, PlaceholderColor3 = C.sub, bg = C.inner, p = u2o(16, 58), s = u2o(398, 84), z = 62, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, m)
			rnd(box, 9) rim(box, 1, 0.4)
			new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingTop = UDim.new(0, 6) }, box)
			local iconBox = new("TextBox", { tx = loadSetting("ann_icon") or "", PlaceholderText = "Asset ID иконки (пусто = H лого)", ClearTextOnFocus = false, f = F.reg, ts = 11, tc = C.txt, PlaceholderColor3 = C.sub, bg = C.inner, p = u2o(16, 160), s = u2o(240, 30), z = 62, TextXAlignment = Enum.TextXAlignment.Left }, m)
			rnd(iconBox, 8) rim(iconBox, 1, 0.45)
			new("UIPadding", { PaddingLeft = UDim.new(0, 8) }, iconBox)
			local durBtn = new("TextButton", { tx = tostring(math.floor(ANN_DURATION)) .. "s", f = F.bold, ts = 12, tc = C.txt, ab = false, bg = C.btnBg, p = u2o(264, 160), s = u2o(66, 30), z = 62 }, m)
			rnd(durBtn, 8) rim(durBtn, 1, 0.45)
			local DUR_OPTS = { 4, 6, 8, 10, 15, 20, 30, 60 }
			durBtn.Activated:Connect(function()
				local cur = math.floor(ANN_DURATION)
				local idx = 1
				for i, v in ipairs(DUR_OPTS) do if v == cur then idx = i end end
				ANN_DURATION = DUR_OPTS[(idx % #DUR_OPTS) + 1]
				saveSetting("ann_secs", tostring(ANN_DURATION))
				durBtn.Text = tostring(ANN_DURATION) .. "s"
			end)
			local sendB = new("TextButton", { tx = "Отправить всем", f = F.bold, ts = 13, tc = C.dark, ab = false, bg = C.pill, p = u2o(16, 200), s = u2o(398, 36), z = 62 }, m)
			rnd(sendB, 9)
			sendB.Activated:Connect(function()
				local txt = box.Text:gsub("^%s+", ""):gsub("%s+$", "")
				if txt == "" then notify("Введи текст", true) return end
				ov:Destroy()
				saveSetting("ann_icon", iconBox.Text:gsub("%s", ""))
				notify("Объявление отправлено ♡", true)
				showAnnouncement(txt, myChatNick(), chatUid)
				-- помечаем свой анонс: сервер вернёт его же в /poll, и без этого он показывался дважды
				lastAnnText, lastAnnAt = txt, os.clock()
				task.spawn(function()
					local res = httpRequest({
						Url = CFG.LiveChat.URL .. "/announce",
						Method = "POST",
						Headers = { ["Content-Type"] = "application/json" },
						Body = HttpService:JSONEncode({ uid = chatUid, user = myChatNick(), nick = myChatNick(), role = "OWNER", text = txt:sub(1, 200) }),
					})
					if not (res and res.StatusCode == 200) then
						local code = res and res.StatusCode or 0
						local body = (res and res.Body) or ""
						if code == 403 then notify("Воркер не обновлён: нужен передеплой relay", true)
						elseif code == 0 then notify("Нет связи с Relay", true)
						else notify("Ошибка анонса (" .. tostring(code) .. ")", true) end
						if body ~= "" and #body < 120 then warn("[HISANNO] announce:", body) end
					end
				end)
			end)
			ov.Activated:Connect(function() ov:Destroy() end)
		end)
	end

	-- ================= HISANNO AI (v3.0: образы, характер, память, реакции) =================
	-- ОБРАЗЫ: каждый - полный набор (одежда, тело, аксессуары, анимации).
	-- Добавляй свои: скопируй блок и поменяй Asset ID. Ключ = подпись кнопки.
	local LOOKS = {
		{
			key = "lunar", label = "Lunar",
			Shirt = 17295821072, Pants = 16735745422,
			Torso = 115745153758680, Head = 111199583201991,
			LeftArm = 86499716, RightArm = 86499698,
			Idle = 4708191566, Walk = 4708193840, Run = 4708192705,
			Jump = 4708188025, Fall = 4708186162,
			Skin = Color3.fromRGB(248, 248, 248),
			Body = { BodyTypeScale = 0.15, ProportionScale = 0.95, HeightScale = 1, WidthScale = 0.65, DepthScale = 0.8, HeadScale = 1 },
			Accessories = {
				{ AssetId = 76858784435024, AccessoryType = Enum.AccessoryType.Hat, IsLayered = false },
				{ AssetId = 90832607641454, AccessoryType = Enum.AccessoryType.Face, IsLayered = false },
				{ AssetId = 94829143783707, AccessoryType = Enum.AccessoryType.Face, IsLayered = false },
				{ AssetId = 18310540072, AccessoryType = Enum.AccessoryType.Hair, IsLayered = false },
				{ AssetId = 17568565132, AccessoryType = Enum.AccessoryType.Hair, IsLayered = false },
				{ AssetId = 108831746763739, AccessoryType = Enum.AccessoryType.DressSkirt, IsLayered = true, Order = 6, Puffiness = 0.5 },
			},
		},
		{
			key = "noir", label = "Noir",
			Shirt = 17295821072, Pants = 16735745422,
			Torso = 115745153758680, Head = 111199583201991,
			LeftArm = 86499716, RightArm = 86499698,
			Idle = 4708191566, Walk = 4708193840, Run = 4708192705,
			Jump = 4708188025, Fall = 4708186162,
			Skin = Color3.fromRGB(236, 236, 240),
			Body = { BodyTypeScale = 0.3, ProportionScale = 1, HeightScale = 1.02, WidthScale = 0.8, DepthScale = 0.9, HeadScale = 1 },
			Accessories = {
				{ AssetId = 18310540072, AccessoryType = Enum.AccessoryType.Hair, IsLayered = false },
				{ AssetId = 90832607641454, AccessoryType = Enum.AccessoryType.Face, IsLayered = false },
			},
		},
		{
			key = "spirit", label = "Spirit",
			Shirt = 17295821072, Pants = 16735745422,
			Torso = 115745153758680, Head = 111199583201991,
			LeftArm = 86499716, RightArm = 86499698,
			Idle = 4708191566, Walk = 4708193840, Run = 4708192705,
			Jump = 4708188025, Fall = 4708186162,
			Skin = Color3.fromRGB(255, 255, 255),
			Body = { BodyTypeScale = 0.05, ProportionScale = 0.9, HeightScale = 0.96, WidthScale = 0.55, DepthScale = 0.7, HeadScale = 1.06 },
			Accessories = {
				{ AssetId = 17568565132, AccessoryType = Enum.AccessoryType.Hair, IsLayered = false },
				{ AssetId = 94829143783707, AccessoryType = Enum.AccessoryType.Face, IsLayered = false },
				{ AssetId = 108831746763739, AccessoryType = Enum.AccessoryType.DressSkirt, IsLayered = true, Order = 6, Puffiness = 0.5 },
			},
		},
	}
	local LOOK_BY_KEY = {}
	for _, l in ipairs(LOOKS) do LOOK_BY_KEY[l.key] = l end

	local AI = {
		model = nil, hum = nil, root = nil, tracks = {}, conns = {},
		bubble = nil, bubbleLbl = nil, bubbleToken = 0,
		history = {}, busy = false, lastAsk = 0,
		follow = true, speed = 14, mood = "playful",
		look = LOOK_BY_KEY[(loadSetting("ai_look") or "lunar")] and (loadSetting("ai_look") or "lunar") or "lunar",
		lastPos = nil, stuckTime = 0, nextWander = 0,
		-- v3.0: память (переживает перезапуск), эмоции, взгляд, реакция на чат
		memory = {}, idleAt = os.clock(), streak = 0,
		reactChat = (loadSetting("ai_react_chat") ~= "0"),
		topics = { "луна", "звёзды", "роблокс", "музыка", "игры", "аниме", "сон", "сны", "школа", "друзья", "котики", "космос" },
	}
	local LOOK = LOOK_BY_KEY[AI.look]
	local spawnAI -- forward declaration (кнопка образа пересоздаёт модель)
	local function setLook(key)
		LOOK = LOOK_BY_KEY[key] or LOOKS[1]
		AI.look = LOOK.key
		saveSetting("ai_look", AI.look)
	end

local aiPage = newPage("HISANNO AI")
	T(aiPage, "HISANNO AI", 20, 4, 0, 300, 30, F.black, C.txt)
	T(aiPage, "личный компаньон · виден только тебе", 12, 320, 8, 300, 18, F.reg, C.sub, Enum.TextXAlignment.Right)

	local aiChatCard = card(aiPage, 0, 38, 560, 315, 15)
	local aiLog = new("ScrollingFrame", { p = u2o(10, 10), s = u2o(540, 194), bt = 1, bp = 0, ScrollBarThickness = 4, ScrollBarImageColor3 = C.sub, CanvasSize = UDim2.new(0, 0, 0, 0), z = 4 }, aiChatCard)
	local aiLayout = new("UIListLayout", {
		Padding = UDim.new(0, 7),
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Top,
	}, aiLog)
	local function refreshAICanvas()
		pcall(function()
			local w = aiLog.AbsoluteWindowSize.X
			if w <= 1 then w = 540 end
			aiLog.CanvasSize = UDim2.new(0, w, 0, aiLayout.AbsoluteContentSize.Y + 12)
		end)
	end
	aiLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(refreshAICanvas)
	pageShowHooks["HISANNO AI"] = function()
		refreshAICanvas()
		task.wait()
		refreshAICanvas()
		pcall(function()
			aiLog.CanvasPosition = Vector2.new(0, math.max(0, aiLog.AbsoluteCanvasSize.Y - aiLog.AbsoluteWindowSize.Y))
		end)
	end
	new("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4), PaddingTop = UDim.new(0, 2) }, aiLog)

	-- быстрые действия помощницы: 5 кнопок ровно по ширине карточки, без наложений
	local quickBar = new("Frame", { p = u2o(10, 208), s = u2o(540, 26), bt = 1, z = 4 }, aiChatCard)
	-- «вниз»: мгновенно к последнему сообщению (и снова включает авто-низ)
	local aiDown = new("TextButton", { tx = "↓", f = F.bold, ts = 13, tc = C.txt, ab = false, bg = C.inner,
		p = u2o(506, 2), s = u2o(30, 22), z = 8 }, aiChatCard)
	rnd(aiDown, 7) rim(aiDown, 1, 0.42)
	aiDown.Activated:Connect(function()
		aiStickBottom = true
		refreshAICanvas()
		local maxY = math.max(0, aiLog.AbsoluteCanvasSize.Y - aiLog.AbsoluteWindowSize.Y)
		aiLog.CanvasPosition = Vector2.new(0, maxY)
	end)
	-- раньше здесь было 5 кнопок, дублирующих то же, что делает сам ИИ (Починить/Коды/Склеить/Чат/Скрин).
	-- Оставлена одна — подсказка по слэш-командам, чтобы не было «одно и то же двумя кнопками».
	local quickDefs = {
		{ "/help", "help" },
	}
	local quickBtns = {}
	local qW, qGap = 76, 8
	for i, q in ipairs(quickDefs) do
		local b = new("TextButton", {
			tx = q[1], f = F.bold, ts = 10, tc = C.txt, ab = false, bg = C.inner,
			p = u2o((i - 1) * (qW + qGap), 0), s = u2o(qW, 26), z = 5,
		}, quickBar)
		rnd(b, 8) rim(b, 1, 0.42)
		quickBtns[q[2]] = b
	end

	local aiInput = new("TextBox", { tx = "", PlaceholderText = "Вопрос к ИИ или /help — список команд", ClearTextOnFocus = false, f = F.reg, ts = 13, tc = C.txt, PlaceholderColor3 = C.sub, bg = C.inner, p = u2o(10, 240), s = u2o(442, 32), z = 4, TextXAlignment = Enum.TextXAlignment.Left }, aiChatCard)
	rnd(aiInput, 9) rim(aiInput, 1, 0.4)
	new("UIPadding", { PaddingLeft = UDim.new(0, 10) }, aiInput)
	local aiSend = new("TextButton", { tx = "", ab = false, p = u2o(460, 240), s = u2o(90, 32), bg = C.pill, z = 4 }, aiChatCard)
	rnd(aiSend, 9)
	new("UIGradient", { rot = 90, Color = ColorSequence.new({ csk(0, rgb(250,250,255)), csk(1, rgb(206,206,218)) }) }, aiSend)
	T(aiSend, "Send →", 12, 0, 0, 90, 32, F.black, C.dark, AC, 5)
	T(aiChatCard, "HISANNO Ai — ИИ, не человек. Может ошибаться. Другие игроки её не видят.", 11, 10, 278, 540, 16, F.reg, C.sub, nil, 4)

	local aiCtrl = card(aiPage, 570, 38, 260, 315, 15)

	-- Панель управления: аккуратная сетка 2×2, лейблы слева, переключатели справа,
	-- ничего не перекрывает заголовки (v3.2 — починка наложений).
	local CTL_LBL_W = 132
	local function ctlRow(y, label)
		local row = new("Frame", { p = u2o(10, y), s = u2o(240, 26), bt = 1, z = 4 }, aiCtrl)
		local lbl = T(row, label, 12, 0, 0, CTL_LBL_W, 26, F.bold, C.txt)
		return row, lbl
	end

	local summonRow = ctlRow(8, "Призвать в игру")
	local followRow = ctlRow(38, "Следовать за мной")
	local reactRow  = ctlRow(68, "Реакция на чат")
	local watchRow  = ctlRow(98, "Ловить коды (Sniper)")
	local helpRow, helpLbl = ctlRow(128, "Помощница: " .. ((loadSetting("ai_assist") ~= "0") and "вкл" or "выкл"))

	-- Образ: заголовок + 3 кнопки в один ряд
	T(aiCtrl, "Образ", 12, 10, 158, 60, 14, F.bold, C.txt)
	local lookHint = T(aiCtrl, "", 9, 66, 158, 184, 14, F.reg, C.sub, Enum.TextXAlignment.Right)
	local lookBtns = {}
	local function refreshLookUI()
		lookHint.Text = (LOOK and LOOK.label or "Lunar") .. " · закреплён"
		for key, b in pairs(lookBtns) do
			local on = (key == AI.look)
			b.BackgroundColor3 = on and C.pill or C.inner
			for _, c in ipairs(b:GetChildren()) do
				if c:IsA("TextLabel") then c.TextColor3 = on and C.dark or C.txt end
			end
		end
	end
	local function pickLook(key)
		setLook(key)
		refreshLookUI()
		if State.aiSummoned then spawnAI() end
		notify("Образ HISANNO Ai: " .. LOOK.label, true)
	end
	for i, l in ipairs(LOOKS) do
		local b = new("TextButton", { tx = "", ab = false, p = u2o(10 + (i - 1) * 81, 174), s = u2o(74, 22), bg = C.inner, bt = 0, bp = 0, z = 4 }, aiCtrl)
		rnd(b, 7) rim(b, 1, 0.4)
		T(b, l.label, 10, 0, 0, 74, 22, F.bold, C.txt, AC, 5)
		lookBtns[l.key] = b
		b.Activated:Connect(function() pickLook(l.key) end)
	end

	-- Скорость: подпись + слайдер (слайдер занимает правую часть строки)
	local speedRow = new("Frame", { p = u2o(10, 202), s = u2o(240, 26), bt = 1, z = 4 }, aiCtrl)
	T(speedRow, "Скорость", 12, 0, 0, 52, 26, F.bold, C.txt)

	-- Память: строка + кнопки в один ряд без наложений
	local memRow = new("Frame", { p = u2o(10, 232), s = u2o(240, 26), bt = 1, z = 4 }, aiCtrl)
	T(memRow, "Память", 12, 0, 0, 60, 26, F.bold, C.txt)

	local forgetBtn = new("TextButton", {
		tx = "Забыть всё", f = F.bold, ts = 10, tc = C.txt, ab = false,
		bg = C.btnBg, p = u2o(10, 264), s = u2o(112, 22), z = 5,
	}, aiCtrl)
	rnd(forgetBtn, 7) rim(forgetBtn, 1, 0.4)
	local moodBtn = new("TextButton", {
		tx = "Настроение", f = F.bold, ts = 9, tc = C.txt, ab = false,
		bg = C.btnBg, p = u2o(128, 264), s = u2o(122, 22), z = 5,
	}, aiCtrl)
	rnd(moodBtn, 7) rim(moodBtn, 1, 0.4)

	-- Модель ИИ: провайдер + ключ + проверка связи (v3.5.8).
	-- Ключи выдаются официально и бесплатно: console.groq.com, aistudio.google.com, openrouter.ai.
	local provBtn = new("TextButton", {
		tx = "", ab = false, bg = C.btnBg, p = u2o(10, 196), s = u2o(160, 22), z = 5,
	}, aiCtrl)
	rnd(provBtn, 7) rim(provBtn, 1, 0.4)
	local provLbl = T(provBtn, "Модель ИИ", 10, 8, 0, 144, 22, F.bold, C.txt, nil, 6)
	local keyBtn = new("TextButton", {
		tx = "", ab = false, bg = C.btnBg, p = u2o(176, 196), s = u2o(74, 22), z = 5,
	}, aiCtrl)
	rnd(keyBtn, 7) rim(keyBtn, 1, 0.4)
	local keyLbl = T(keyBtn, "Ключ", 10, 0, 0, 74, 22, F.bold, C.txt, AC, 6)

	local function refreshProvLbl()
		local pv = G.aiProvider or G.PROVIDERS[1]
		local hasKey = (G.AI_KEY and G.AI_KEY ~= "")
		provLbl.Text = pv.label:gsub("%s*%(free%)", "") .. (hasKey and " ✓" or "")
		provLbl.TextColor3 = hasKey and rgb(126, 235, 145) or C.txt
	end

	local function setProvider(id)
		saveSetting("ai_provider", id)
		G.applyProvider()
		refreshProvLbl()
		notify("Модель ИИ: " .. (G.aiProvider and G.aiProvider.label or id), true)
		addAIMsg("sys", "· модель: " .. tostring(G.aiProvider and G.aiProvider.label)
			.. ", ключ " .. ((G.AI_KEY and G.AI_KEY ~= "") and "задан" or "не задан"))
	end

	provBtn.Activated:Connect(function()
		local opts, byLabel = {}, {}
		for _, pv in ipairs(G.PROVIDERS) do
			opts[#opts + 1] = pv.label
			byLabel[pv.label] = pv.id
		end
		picker("Модель ИИ", opts, (G.aiProvider and G.aiProvider.label) or opts[1], function(choice)
			setProvider(byLabel[choice] or "free")
		end)
	end)

	keyBtn.Activated:Connect(function()
		local pv = G.aiProvider or G.PROVIDERS[1]
		local ov = new("TextButton", { tx = "", ab = false, s = u2s(1,1), bg = C.b, bt = 0.45, z = 50 }, win)
		local m = card(ov, 300, 170, 400, 210, 14) m.ZIndex = 51
		T(m, "Ключ: " .. pv.label, 15, 16, 12, 330, 24, F.bold, C.txt, nil, 52)
		T(m, "Ключ выдаётся бесплатно на сайте провайдера и хранится только у тебя:", 11, 16, 40, 368, 16, F.reg, C.sub, nil, 52)
		T(m, "console.groq.com  ·  aistudio.google.com/apikey  ·  openrouter.ai/keys", 11, 16, 58, 368, 16, F.med, C.txt, nil, 52)
		local box = new("TextBox", {
			tx = G.AI_KEY or "", PlaceholderText = "вставь ключ сюда", ClearTextOnFocus = false,
			f = F.reg, ts = 12, tc = C.txt, PlaceholderColor3 = C.sub, bg = C.inner,
			p = u2o(16, 84), s = u2o(368, 32), z = 52, TextXAlignment = Enum.TextXAlignment.Left,
		}, m)
		rnd(box, 8)
		local save = new("TextButton", { tx = "", ab = false, bg = C.pill, p = u2o(16, 128), s = u2o(130, 30), z = 52 }, m)
		rnd(save, 8)
		T(save, "Сохранить", 12, 0, 0, 130, 30, F.bold, C.dark, AC, 53)
		local test = new("TextButton", { tx = "", ab = false, bg = C.btnBg, p = u2o(154, 128), s = u2o(130, 30), z = 52 }, m)
		rnd(test, 8) rim(test, 1, 0.4)
		T(test, "Проверить", 12, 0, 0, 130, 30, F.bold, C.txt, AC, 53)
		local resLbl = T(m, "", 10, 16, 164, 368, 16, F.reg, C.sub, nil, 52)
		resLbl.TextWrapped = true

		local function doSave()
			local v = tostring(box.Text or ""):gsub("%s+$", "")
			saveSetting("ai_key_" .. pv.id, v)
			G.AI_KEY = (v ~= "") and v or nil
			refreshProvLbl()
			resLbl.Text = (v ~= "") and "Ключ сохранён" or "Ключ очищен"
			resLbl.TextColor3 = C.sub
		end
		save.Activated:Connect(doSave)
		test.Activated:Connect(function()
			doSave()
			resLbl.Text = "Проверяю…"
			resLbl.TextColor3 = C.sub
			task.spawn(function()
				local data = aiRequest({ model = CFG.AI.Model, messages = {
					{ role = "system", content = "Ответь одним словом: ok" },
					{ role = "user", content = "ping" },
				}, max_tokens = 8 })
				local ans = data and data.choices and data.choices[1] and data.choices[1].message
					and data.choices[1].message.content
				if type(ans) == "string" and ans ~= "" then
					resLbl.Text = "Работает · " .. tostring(CFG.AI.Model) .. " · " .. ans:sub(1, 40)
					resLbl.TextColor3 = rgb(126, 235, 145)
				else
					resLbl.Text = "Нет ответа: " .. tostring(CFG.AI.lastErr or "неизвестно")
					resLbl.TextColor3 = rgb(240, 120, 120)
				end
			end)
		end)
		ov.Activated:Connect(function() ov:Destroy() end)
	end)

	refreshProvLbl()

	-- статус: отдельная полоса внизу, чтобы не залезать на кнопки
	local aiStatus = T(aiCtrl, "Не призвана", 10, 10, 290, 240, 16, F.med, C.sub, nil, 5)

	local function setAIStatus(txt) aiStatus.Text = txt end

	local aiMsgCount = 0
	-- листание: авто-низ только если пользователь уже внизу (иначе длинный ответ ИИ
	-- прибивал скролл к концу и прочитать его было невозможно)
	local aiStickBottom = true
	pcall(function()
		aiLog:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			local maxY = math.max(0, aiLog.AbsoluteCanvasSize.Y - aiLog.AbsoluteWindowSize.Y)
			aiStickBottom = (maxY - aiLog.CanvasPosition.Y) <= 48
		end)
	end)
	local function addAIMsg(who, text)
		aiMsgCount += 1
		local prefix, col
		if who == "you" then prefix, col = "Ты", rgb(190, 190, 205)
		elseif who == "ai" then prefix, col = "HISANNO Ai", C.txt
		else prefix, col = "·", C.sub end
		local plain = (who == "sys") and text or (prefix .. ": " .. text)
		local mh = math.max(16, measure(plain, 13, 512))
		local lb = T(aiLog, (who == "sys" and text or ("<b>" .. prefix .. ":</b> " .. richEscape(text))), 13, 0, 0, 512, mh, who == "ai" and F.med or F.reg, col, nil, 4)
		lb.RichText = true
		lb.TextWrapped = true
		lb.TextYAlignment = Enum.TextYAlignment.Top
		lb.LayoutOrder = aiMsgCount
		if aiMsgCount > 60 then
			for _, c in ipairs(aiLog:GetChildren()) do
				if c:IsA("TextLabel") and c.LayoutOrder <= aiMsgCount - 60 then c:Destroy() end
			end
		end
		task.defer(function()
			pcall(function()
				refreshAICanvas()
				task.wait()
				refreshAICanvas()
				-- вниз прыгаем только если читатель уже был внизу
				if aiStickBottom or aiMsgCount <= 2 then
					local maxY = math.max(0, aiLog.AbsoluteCanvasSize.Y - aiLog.AbsoluteWindowSize.Y)
					aiLog.CanvasPosition = Vector2.new(0, maxY)
				end
			end)
		end)
	end

	local function showBubble(text, dur)
		if not AI.bubble or not AI.bubble.Parent then return end
		AI.bubbleToken += 1
		local token = AI.bubbleToken
		AI.bubbleLbl.Text = text
		AI.bubble.Enabled = true
		task.delay(dur or 6, function()
			if AI.bubbleToken == token and AI.bubble and AI.bubble.Parent then AI.bubble.Enabled = false end
		end)
	end

	local function sanitizeIdentity(s)
		s = s:gsub("%*%*", ""):gsub("```", ""):gsub("`", "")
		local brands = { "Chat%s*GPT", "GPT%-6%s*Luna", "GPT%-6", "GPT%-5", "GPT%-4o?", "GPT", "OpenAI", "Pollinations", "Claude", "Anthropic", "Gemini", "Copilot", "Luna", "языковая модель", "LLM" }
		for _, b in ipairs(brands) do s = s:gsub(b, "HISANNO Ai") end
		return s
	end

	local function destroyAI()
		for _, c in ipairs(AI.conns) do pcall(function() c:Disconnect() end) end
		AI.conns = {}
		if AI.model then pcall(function() AI.model:Destroy() end) end
		AI.model, AI.hum, AI.root, AI.bubble, AI.bubbleLbl = nil, nil, nil, nil, nil
		AI.tracks = {}
		AI.lastPos, AI.stuckTime = nil, 0
		if getgenv then getgenv().HISANNO_AI_MODEL = nil end
	end

	-- Образ берётся из LOOKS (переключается кнопками Lunar / Noir / Spirit).
	local function aiSkin() return LOOK.Skin end

	local function buildAIDescription(withAccessories)
		local d = Instance.new("HumanoidDescription")
		d.Head = LOOK.Head
		d.Torso = LOOK.Torso
		d.LeftArm = LOOK.LeftArm
		d.RightArm = LOOK.RightArm
		d.LeftLeg = 0
		d.RightLeg = 0
		d.Shirt = LOOK.Shirt
		d.Pants = LOOK.Pants
		d.GraphicTShirt = 0
		d.Face = 0
		d.HeadColor = aiSkin()
		d.TorsoColor = aiSkin()
		d.LeftArmColor = aiSkin()
		d.RightArmColor = aiSkin()
		d.LeftLegColor = aiSkin()
		d.RightLegColor = aiSkin()
		for k, v in pairs(LOOK.Body or {}) do pcall(function() d[k] = v end) end
		d.IdleAnimation = 0
		d.WalkAnimation = 0
		d.RunAnimation = 0
		d.JumpAnimation = 0
		d.FallAnimation = 0
		d.ClimbAnimation = 0
		d.SwimAnimation = 0
		d.MoodAnimation = 0
		if withAccessories then
			pcall(function() d:SetAccessories(LOOK.Accessories or {}, true) end)
		end
		return d
	end

	local SKIN_PARTS = {
		Head = true, UpperTorso = true, LowerTorso = true, Torso = true,
		LeftUpperArm = true, LeftLowerArm = true, LeftHand = true,
		RightUpperArm = true, RightLowerArm = true, RightHand = true,
		LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true,
		RightUpperLeg = true, RightLowerLeg = true, RightFoot = true,
		["Left Arm"] = true, ["Right Arm"] = true, ["Left Leg"] = true, ["Right Leg"] = true,
	}

	local function paintSkin(model)
		local n = 0
		for _, p in ipairs(model:GetDescendants()) do
			if p:IsA("BasePart") and SKIN_PARTS[p.Name] then
				if pcall(function() p.Color = aiSkin() end) then n = n + 1 end
			end
		end
		pcall(function()
			local bc = model:FindFirstChildOfClass("BodyColors")
			if not bc then
				bc = Instance.new("BodyColors")
				local hum = model:FindFirstChildOfClass("Humanoid")
				bc.Parent = hum or model
			end
			bc.HeadColor3, bc.TorsoColor3 = aiSkin(), aiSkin()
			bc.LeftArmColor3, bc.RightArmColor3 = aiSkin(), aiSkin()
			bc.LeftLegColor3, bc.RightLegColor3 = aiSkin(), aiSkin()
		end)
	end

	local function dressClothes(model)
		local torso = model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso") or model:FindFirstChild("LowerTorso")
		if not torso then return end
		for _, old in ipairs(torso:GetChildren()) do
			if old:IsA("Shirt") or old:IsA("Pants") or old:IsA("ShirtGraphic") then old:Destroy() end
		end
		pcall(function()
			local sk = Instance.new("Shirt")
			sk.ShirtTemplate = "rbxassetid://" .. tostring(LOOK.Shirt)
			sk.Parent = torso
		end)
		pcall(function()
			local pn = Instance.new("Pants")
			pn.PantsTemplate = "rbxassetid://" .. tostring(LOOK.Pants)
			pn.Parent = torso
		end)
	end

	local function applyAIOutfit(model, hum)
		if not hum then return false end
		local okFull = false
		-- Модель уже создана из этого описания, повторный ApplyDescription - лишний сетевой
		-- вызов и риск краша на мобильных. Пропускаем.
		okFull = (hum.RigType == Enum.HumanoidRigType.R15)
		paintSkin(model)
		dressClothes(model)
		return okFull
	end

	local function makeAIModel()
		local full = buildAIDescription(true)
		local ok, model = pcall(function()
			return Players:CreateHumanoidModelFromDescription(full, Enum.HumanoidRigType.R15)
		end)
		if ok and model then return model end
		return Players:CreateHumanoidModelFromDescription(buildAIDescription(false), Enum.HumanoidRigType.R15)
	end

	spawnAI = function()
		destroyAI()
		setAIStatus("Призываю…")
		task.spawn(function()
			task.wait(0.15)
			local ok, model = pcall(makeAIModel)
			if (not ok or not model) then
				ok, model = pcall(function()
					return Players:CreateHumanoidModelFromUserId(LP.UserId)
				end)
			end
			if not ok or not model then
				setAIStatus("Ошибка призыва")
				notify("Не удалось создать HISANNO Ai", true)
				return
			end
			if not alive or not State.aiSummoned then pcall(function() model:Destroy() end) return end

			model.Name = "HISANNO Ai"
			local hum = model:FindFirstChildOfClass("Humanoid")
			local root = model:FindFirstChild("HumanoidRootPart")
			local head = model:FindFirstChild("Head")
			if not hum or not root then pcall(function() model:Destroy() end) setAIStatus("Ошибка модели") return end

			local an = model:FindFirstChild("Animate")
			if an then an.Disabled = true end

			hum.DisplayName = "HISANNO Ai"
			hum.NameDisplayDistance = 0
			hum.HealthDisplayDistance = 0
			hum.BreakJointsOnDeath = false
			hum.RequiresNeck = false
			hum.WalkSpeed = AI.speed
			hum.JumpPower = 50
			hum.JumpHeight = 7
			hum.AutoRotate = true
			hum.HipHeight = math.max(hum.HipHeight, 2)   -- не проваливается и не висит
			hum.MaxHealth = 100
			hum.Health = 100

			local lookOK = applyAIOutfit(model, hum)
			AI.lookOK = lookOK

			for _, p in ipairs(model:GetDescendants()) do
				if p:IsA("BasePart") then
					p.CanQuery = false
					p.CanTouch = false
					-- НЕ Massless: с нулевой массой Humanoid «взлетает» на любой кочке
					-- и болтается в воздухе — из-за этого ИИ выглядела как летающая
					p.Massless = false
				end
			end
			-- якорь только у корпуса (иначе стойка разваливается), остальное физика держит
			pcall(function() root.Anchored = false end)

			local tag = Instance.new("BillboardGui")
			tag.Name = "HisannoTag"
			tag.Size = UDim2.fromOffset(132, 22)
			tag.StudsOffset = Vector3.new(0, 2.05, 0)
			tag.MaxDistance = 26
			tag.AlwaysOnTop = false
			tag.Adornee = head or root
			tag.Parent = head or root
			local tagF = new("Frame", { s = u2s(1, 1), bg = rgb(12, 12, 16), bt = 0.3, bp = 0 }, tag)
			rnd(tagF, 8) rim(tagF, 1, 0.45)
			drawSparkle(tagF, 10, 7, 8, C.txt, 5, 0.2)
			T(tagF, "HISANNO Ai", 10, 24, 0, 100, 22, F.bold, rgb(232, 232, 240), nil, 5)
			task.spawn(function()
				while tag.Parent do
					local cam = WS.CurrentCamera
					local dist = cam and (cam.CFrame.Position - (root.Position + Vector3.new(0, 2.05, 0))).Magnitude or 999
					local sc = math.clamp(1 - (dist - 6) / 40, 0.55, 1)
					pcall(function() tag.Size = UDim2.fromOffset(132 * sc, 22 * sc) end)
					task.wait(0.25)
				end
			end)

			local bb = Instance.new("BillboardGui")
			bb.Name = "HisannoBubble"
			bb.Size = u2o(230, 66)
			bb.StudsOffset = Vector3.new(0, 3.6, 0)
			bb.MaxDistance = 70
			bb.Enabled = false
			bb.Adornee = head or root
			bb.Parent = head or root
			local bbF = new("Frame", { s = u2s(1, 1), bg = rgb(16, 16, 21), bt = 0.08, bp = 0, cd = true }, bb)
			rnd(bbF, 10) rim(bbF, 1.1, 0.3)
			local bbL = T(bbF, "", 12, 8, 6, 214, 54, F.med, C.txt, nil, 5)
			bbL.TextWrapped = true
			bbL.TextYAlignment = Enum.TextYAlignment.Top
			AI.bubble, AI.bubbleLbl = bb, bbL

			local animator = hum:FindFirstChildOfClass("Animator")
			if not animator then animator = Instance.new("Animator") animator.Parent = hum end
			local function loadAnim(id, looped, prio)
				local okA, trk = pcall(function()
					local a = Instance.new("Animation")
					a.AnimationId = "rbxassetid://" .. id
					a.Name = "HISANNO_AI_" .. id
					local t = animator:LoadAnimation(a)
					t.Looped = looped
					t.Priority = prio
					return t
				end)
				if okA then return trk end
				return nil
			end

			-- Preload the keyframe sequences so the assets are actually fetched
			pcall(function()
				local ksp = game:GetService("KeyframeSequenceProvider")
				-- PreloadAsync убран: он блокирует поток и тянет ассеты по сети.
				-- Треки догрузятся сами при первом Play().
			end)
			local anims = {
				idle = { id = LOOK.Idle, loop = true, prio = Enum.AnimationPriority.Idle },
				walk = { id = LOOK.Walk, loop = true, prio = Enum.AnimationPriority.Movement },
				run  = { id = LOOK.Run,  loop = true, prio = Enum.AnimationPriority.Movement },
				fall = { id = LOOK.Fall, loop = true, prio = Enum.AnimationPriority.Movement },
			}
			for key, cfg in pairs(anims) do
				local trk = loadAnim(tostring(cfg.id), cfg.loop, cfg.prio)
				if trk then
					trk.Looped = cfg.loop
					trk.Priority = cfg.prio
					AI.tracks[key] = trk
				end
			end
			if AI.tracks.idle then
				pcall(function() AI.tracks.idle:Play(0.2, 1, 1) end)
			end
			for key, cfg in pairs(anims) do
				local trk = AI.tracks[key]
				if trk and key ~= "idle" then
					pcall(function() trk:Play(0.0001, 1, 0.0001) trk:AdjustWeight(0.0001, 0) end)
				end
			end
			task.delay(2, function()
				if AI.model ~= model then return end
				local report = {}
				for key, cfg in pairs(anims) do
					local trk = AI.tracks[key]
					local len = 0
					if trk then pcall(function() len = trk.Length end) end
					report[key] = len
					if not trk or len <= 0 then
						local retry = loadAnim(tostring(cfg.id), cfg.loop, cfg.prio)
						if retry then
							AI.tracks[key] = retry
							pcall(function() retry:Play(0.05, key == "idle" and 1 or 0.0001, 1) end)
						end
					end
				end
				if AI.tracks.idle then pcall(function() AI.tracks.idle:Play(0.2, 1, 1) end) end
					end)

			-- в экзекьюторе модель должна жить там, куда игрок реально смотрит:
			-- Workspace может быть заменён игрой (несколько Workspace), поэтому берём текущий
			model.Parent = WS
			local ch = LP.Character
			local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			local function groundAt(pos)
				pcall(function()
					local rp = RaycastParams.new()
					rp.FilterDescendantsInstances = { model, LP.Character }
					rp.FilterType = Enum.RaycastFilterType.Exclude
					local hit = WS:Raycast(pos + Vector3.new(0, 12, 0), Vector3.new(0, -60, 0), rp)
					if hit then pos = hit.Position + Vector3.new(0, 3, 0) end
				end)
				return pos
			end
			local spawnPos = groundAt((hrp and (hrp.CFrame * CFrame.new(3, 0, 4)).Position) or Vector3.new(0, 5, 0))
			model:PivotTo(CFrame.new(spawnPos))

			AI.model, AI.hum, AI.root = model, hum, root
			if getgenv then getgenv().HISANNO_AI_MODEL = model end
			local parts = 0
			for _, d in ipairs(model:GetDescendants()) do
				if d:IsA("BasePart") then parts += 1 end
			end
			setAIStatus("Рядом с тобой ♡ (" .. tostring(parts) .. ")")
			notify("HISANNO Ai призвана ♡", true)

			AI.conns[#AI.conns + 1] = hum.Died:Connect(function()
				if State.aiSummoned and alive then
					task.delay(2, function() if State.aiSummoned and alive then spawnAI() end end)
				end
			end)

			task.spawn(function()
				while alive and AI.model == model and model.Parent do
					task.wait(0.15)
					pcall(function()
						local moving = hum.MoveDirection.Magnitude > 0.05
						local air = hum.FloorMaterial == Enum.Material.Air
						local tr = AI.tracks
						if air then
							if tr.idle then tr.idle:Stop(0.15) end
							if tr.walk then tr.walk:Stop(0.15) end
							if tr.run then tr.run:Stop(0.15) end
							if tr.fall and not tr.fall.IsPlaying then tr.fall:Play(0.15, 1, 1) end
						elseif moving then
							if tr.fall then tr.fall:Stop(0.15) end
							if tr.idle then tr.idle:Stop(0.15) end
							local vel = root.AssemblyLinearVelocity
							local spd = Vector3.new(vel.X, 0, vel.Z).Magnitude
							local useRun = spd > AI.speed * 0.95
							local main = useRun and tr.run or tr.walk
							local other = useRun and tr.walk or tr.run
							if other then other:Stop(0.15) end
							if main and not main.IsPlaying then main:Play(0.15, 1, 1) end
							if main then main:AdjustSpeed(math.clamp(spd / 16, 0.5, 2.5)) end
						else
							if tr.walk then tr.walk:Stop(0.2) end
							if tr.run then tr.run:Stop(0.2) end
							if tr.fall then tr.fall:Stop(0.2) end
							if tr.idle and not tr.idle.IsPlaying then tr.idle:Play(0.2, 1, 1) end
						end
					end)
				end
			end)

			-- v3.0: «живой» взгляд — голова и корпус плавно поворачиваются к игроку (Motor6D.Transform,
			-- исходные C0/C1 не трогаем, поэтому риг никогда не ломается).
			local torsoPart = model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
			local neck = head and head:FindFirstChild("Neck")
			local waist = torsoPart and torsoPart:FindFirstChild("Waist")
			task.spawn(function()
				while alive and AI.model == model and model.Parent do
					task.wait(0.2)
					pcall(function()
						if not neck then return end
						if AI.mood == "sleepy" then
							neck.Transform = CFrame.Angles(0.25, 0, 0)
							if waist then waist.Transform = CFrame.Angles(0.1, 0, 0) end
							return
						end
						local ch3 = LP.Character
						local hrp3 = ch3 and ch3:FindFirstChild("HumanoidRootPart")
						if not hrp3 then return end
						local d = hrp3.Position - root.Position
						if d.Magnitude > 34 then
							neck.Transform = neck.Transform:Lerp(CFrame.new(), 0.15)
							if waist then waist.Transform = waist.Transform:Lerp(CFrame.new(), 0.15) end
							return
						end
						local space = root.CFrame:VectorToObjectSpace(d.Unit)
						local yaw = math.clamp(math.atan2(-space.X, -space.Z), -1.1, 1.1)
						local pitch = math.clamp(math.asin(math.clamp(space.Y, -1, 1)), -0.5, 0.5)
						-- сонный образ смотрит вниз, весёлый — с наклоном головы, обычный — прямо
						local tilt = (AI.mood == "happy") and 0.12 or (AI.mood == "sleepy" and 0.2 or 0)
						neck.Transform = neck.Transform:Lerp(CFrame.Angles(pitch * 0.7 - tilt, yaw * 0.85, tilt * 0.6), 0.25)
						if waist then
							waist.Transform = waist.Transform:Lerp(CFrame.Angles(0, yaw * 0.25, 0), 0.2)
						end
					end)
				end
			end)

			task.spawn(function()
				while alive and AI.model == model and model.Parent do
					task.wait(0.35)
					pcall(function()
						local ch2 = LP.Character
						local hrp2 = ch2 and ch2:FindFirstChild("HumanoidRootPart")
						if not hrp2 then return end
						if root.Position.Y < -180 then
							model:PivotTo(hrp2.CFrame * CFrame.new(3, 0, 4))
							return
						end
						-- «не летай»: если персонаж висит в воздухе дольше 1.5 с — аккуратно ставим на землю
						if hum.FloorMaterial == Enum.Material.Air then
							AI.airTime = (AI.airTime or 0) + 0.35
						else
							AI.airTime = 0
						end
						if (AI.airTime or 0) > 1.5 and dist < 60 then
							AI.airTime = 0
							pcall(function()
								local v = root.AssemblyLinearVelocity
								root.AssemblyLinearVelocity = Vector3.new(v.X * 0.2, 0, v.Z * 0.2)
							end)
							local p = root.Position
							pcall(function()
								local rp = RaycastParams.new()
								rp.FilterDescendantsInstances = { model, ch2 }
								rp.FilterType = Enum.RaycastFilterType.Exclude
								local hit = WS:Raycast(p + Vector3.new(0, 6, 0), Vector3.new(0, -80, 0), rp)
								if hit then model:PivotTo(CFrame.new(hit.Position + Vector3.new(0, 3, 0))) end
							end)
						end
						local dist = (root.Position - hrp2.Position).Magnitude
						-- вертикальная разница: если игрок выше/ниже — сначала догоняем по земле
						local dy = math.abs(root.Position.Y - hrp2.Position.Y)
						if AI.follow then
							if dist > 90 or dy > 40 then
								-- далеко/другая высота: аккуратно переносим на землю рядом
								local p = (hrp2.CFrame * CFrame.new(3, 0, 4)).Position
								pcall(function()
									local rp = RaycastParams.new()
									rp.FilterDescendantsInstances = { model, ch2 }
									rp.FilterType = Enum.RaycastFilterType.Exclude
									local hit = WS:Raycast(p + Vector3.new(0, 12, 0), Vector3.new(0, -80, 0), rp)
									if hit then p = hit.Position + Vector3.new(0, 3, 0) end
								end)
								model:PivotTo(CFrame.new(p))
								AI.stuckTime = 0
							elseif dist > 7 then
								-- идём к точке ЗА игроком, но не меняем её каждые 0.35 с дёргано:
								if not AI.lastTarget or (os.clock() - (AI.targetAt or 0)) > 1.2
									or (AI.lastTarget - hrp2.Position).Magnitude > 10 then
									AI.lastTarget = (hrp2.CFrame * CFrame.new(2.5, 0, 3.5)).Position
									AI.targetAt = os.clock()
								end
								hum:MoveTo(AI.lastTarget)
								if AI.lastPos and (root.Position - AI.lastPos).Magnitude < 0.4 then
									AI.stuckTime += 0.35
									-- дёргаем прыжок несколько раз (один Jump часто съедается)
									if AI.stuckTime > 1.2 then
										hum.Jump = true
										pcall(function()
											local v = Instance.new("BodyVelocity")
											v.MaxForce = Vector3.new(2000, 0, 2000)
											v.Velocity = (hrp2.Position - root.Position).Unit * 12
											v.Parent = root
											task.delay(0.25, function() v:Destroy() end)
										end)
									end
									if AI.stuckTime > 5 then
										local p5 = (hrp2.CFrame * CFrame.new(3, 0, 4)).Position
										pcall(function()
											local rp5 = RaycastParams.new()
											rp5.FilterDescendantsInstances = { model, ch2 }
											rp5.FilterType = Enum.RaycastFilterType.Exclude
											local hit5 = WS:Raycast(p5 + Vector3.new(0, 12, 0), Vector3.new(0, -80, 0), rp5)
											if hit5 then p5 = hit5.Position + Vector3.new(0, 3, 0) end
										end)
										model:PivotTo(CFrame.new(p5))
										AI.stuckTime = 0
									end
								else
									AI.stuckTime = 0
								end
								AI.lastPos = root.Position
							else
								-- рядом: стоим спокойно (MoveTo на себя заставлял ИИ подпрыгивать)
								AI.stuckTime = 0
							end
						else
							if os.clock() >= AI.nextWander then
								AI.nextWander = os.clock() + math.random(4, 8)
								local off = Vector3.new(math.random(-18, 18), 0, math.random(-18, 18))
								local rp = RaycastParams.new()
								rp.FilterDescendantsInstances = { model, ch2 }
								rp.FilterType = Enum.RaycastFilterType.Exclude
								local hit = WS:Raycast(root.Position + off + Vector3.new(0, 15, 0), Vector3.new(0, -80, 0), rp)
								hum:MoveTo(hit and (hit.Position + Vector3.new(0, 2, 0)) or (root.Position + off))
							end
						end
					end)
				end
			end)
		end)
	end

	-- ================= ПОМОЩНИЦА: ИНСТРУМЕНТЫ (v3.1) =================
	local MOODS, MOOD_BY_KEY -- заполняются ниже, в блоке «ХАРАКТЕР»
	-- HISANNO Ai теперь умеет работать руками: лечить аватар, отключать чужие скрипты,
	-- телепортировать к игроку, склеивать код из консоли и запускать его.
	local function myChat(n) return ChatFeed.text(n or 20) end
	local function myCodes() return codesReport(120) end
	local function myGlue(minParts)
		local who, txt = gluePartsFromChat(tonumber(minParts) or 2)
		if not txt then return nil, "Не вижу текста, который кидали по частям." end
		return txt, (who or "?")
	end

	local function myHumanoid()
		local ch = LP.Character
		return ch and ch:FindFirstChildOfClass("Humanoid"), ch
	end



	-- список слэш-команд (для «/help»)
	local CMDS_TEXT = "Команды:\n" ..
		"/help — этот список\n" ..
		"/fix или /почини — починить аватар\n" ..
		"/codes или /коды — коды из чата/анонсов\n" ..
		"/chat или /чат — последние сообщения плейса\n" ..
		"/console или /консоль — ошибки клиента\n" ..
		"/glue или /склей — склеить текст по частям\n" ..
		"/tp Nick — телепорт к игроку (/tp random — случайный)\n" ..
		"/run код — выполнить Lua\n" ..
		"/stop — отключить чужие скрипты"

	local function fixAvatar()
		local hum, ch = myHumanoid()
		if not hum or not ch then return "Персонаж не загружен — подожди секунду ♡" end
		local n = 0
		for _, p in ipairs(ch:GetDescendants()) do
			if p:IsA("BasePart") then
				pcall(function() p.Anchored = false end)
				pcall(function() p.CanCollide = (p.Name == "HumanoidRootPart") or (p.Name:find("Torso") ~= nil) or (p.Name:find("Leg") ~= nil) or (p.Name:find("Foot") ~= nil) or (p.Name == "Head") end)
				n += 1
			end
		end
		pcall(function() hum.PlatformStand = false end)
		pcall(function() hum.Sit = false end)
		pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
		pcall(function() hum.WalkSpeed = 16 hum.JumpPower = 50 end)
		return "Готово ♡ Починила аватар: " .. n .. " частей вернула в строй. Ходи, прыгай."
	end

	local function stopOtherScripts()
		local removed, n = {}, 0
		-- убираем чужие/вредные скрипты, которые часто «ловят» игрока (только клиентские, только в персонаже и PlayerGui)
		for _, root in ipairs({ LP.Character, LP:FindFirstChild("PlayerGui"), LP:FindFirstChild("PlayerScripts") }) do
			if root then
				for _, d in ipairs(root:GetDescendants()) do
					if d:IsA("LocalScript") or d:IsA("Script") then
						local nm = d.Name:lower()
						if nm:find("hack") or nm:find("anti") or nm:find("trap") or nm:find("kill") or nm:find("freeze") or nm:find("lag") or nm:find("crash") then
							pcall(function() d.Disabled = true end)
							pcall(function() table.insert(removed, d.Name) end)
							n += 1
						end
					end
				end
			end
		end
		if n == 0 then return "Подозрительных скриптов не нашла — всё чисто ✧" end
		return "Обезвредила " .. n .. " скрипт(ов): " .. table.concat(removed, ", "):sub(1, 120)
	end

	local function teleportTo(name)
		local target
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LP and (plr.Name:lower():find(tostring(name):lower(), 1, true) or plr.DisplayName:lower():find(tostring(name):lower(), 1, true)) then
				target = plr
				break
			end
		end
		if not target then return "Не нашла игрока «" .. tostring(name) .. "» на сервере ✧" end
		local ch, tch = LP.Character, target.Character
		local head, thead = ch and ch:FindFirstChild("HumanoidRootPart"), tch and tch:FindFirstChild("HumanoidRootPart")
		if not head or not thead then return "Не смогла перейти — персонаж ещё грузится." end
		ch:PivotTo(thead.CFrame * CFrame.new(0, 0, -4))
		return "Я рядом с " .. target.Name .. " ♡ (телепорт)"
	end

	local function runCode(code, label)
		if not code or code == "" then return "Кода нет — нечего запускать." end
		if type(loadstring) ~= "function" then return "Экзекьютор не даёт loadstring — выполнить код не смогу ✧" end
		local fn, err = loadstring(code, label or "hisanno_ai")
		if not fn then return "Код не компилируется: " .. tostring(err):sub(1, 160) end
		local ok, err2 = pcall(fn)
		if not ok then return "Запустила, но внутри ошибка: " .. tostring(err2):sub(1, 160) end
		return "Код выполнен ♡" .. (label and (" (" .. label .. ")") or "")
	end

	-- LLM с инструментами (function calling). Если бэкенд не умеет tools — откатываемся на обычный чат.
	local AI_TOOLS = {
		{
			type = "function",
			["function"] = {
				name = "read_chat",
				description = "Прочитать последние сообщения чата/анонсов плейса (то, что кидают игроки и сама игра).",
				parameters = { type = "object", properties = { lines = { type = "integer", description = "Сколько последних строк, 10-60" } }, required = {} },
			},
		},
		{
			type = "function",
			["function"] = {
				name = "find_codes",
				description = "Найти промокоды в чате/анонсах: строки после «USE CODE» и отдельные коды капсом (VAR, VOR, BRO...).",
				parameters = { type = "object", properties = {}, required = {} },
			},
		},
		{
			type = "function",
			["function"] = {
				name = "glue_parts",
				description = "Склеить текст, который кидали по частям отдельными сообщениями (анонс, код, описание).",
				parameters = { type = "object", properties = { min_parts = { type = "integer" } }, required = {} },
			},
		},
		{
			type = "function",
			["function"] = {
				name = "run_code",
				description = "Выполнить Lua-код, который дал игрок. Только по прямой просьбе игрока.",
				parameters = { type = "object", properties = { code = { type = "string" } }, required = { "code" } },
			},
		},
		{
			type = "function",
			["function"] = {
				name = "fix_avatar",
				description = "Починить аватар игрока: снять застревание/anchored, вернуть скорость и прыжок, поднять после ragdoll.",
				parameters = { type = "object", properties = {}, required = {} },
			},
		},
		{
			type = "function",
			["function"] = {
				name = "teleport_to_player",
				description = "Телепортировать игрока к другому игроку по части ника.",
				parameters = { type = "object", properties = { name = { type = "string" } }, required = { "name" } },
			},
		},
		{
			type = "function",
			["function"] = {
				name = "stop_suspicious_scripts",
				description = "Отключить подозрительные скрипты в персонаже/PlayerGui (anti, freeze, lag, trap, kill...).",
				parameters = { type = "object", properties = {}, required = {} },
			},
		},
		{
			type = "function",
			["function"] = {
				name = "set_ai_speed",
				description = "Изменить скорость компаньона (8-30).",
				parameters = { type = "object", properties = { speed = { type = "integer" } }, required = { "speed" } },
			},
		},
		{
			type = "function",
			["function"] = {
				name = "set_ai_mood",
				description = "Сменить настроение компаньона.",
				parameters = { type = "object", properties = { mood = { type = "string", enum = { "playful", "calm", "happy", "sleepy" } } }, required = { "mood" } },
			},
		},
	}

	local function runTool(name, args)
		args = args or {}
		if name == "read_chat" then
			local n = math.clamp(tonumber(args.lines) or 25, 10, 60)
			local txt = ChatFeed.text(n)
			return txt == "" and "Чат пока пустой." or txt
		elseif name == "find_codes" then
			return codesReport(80)
		elseif name == "glue_parts" then
			local who, txt = gluePartsFromChat(tonumber(args.min_parts) or 2)
			if not txt then return "Не вижу, чтобы кто-то кидал текст по частям." end
			return (who or "?") .. ": " .. txt
		elseif name == "run_code" then
			local code = tostring(args.code or "")
			if code == "" then
				-- игрок мог просто попросить «запусти код из чата» — берём склеенный текст из чата
				local glued = select(1, gluePartsFromChat(1))
				code = glued or ""
			end
			return runCode(code, "chat")
		elseif name == "fix_avatar" then return fixAvatar()
		elseif name == "teleport_to_player" then return teleportTo(args.name or "")
		elseif name == "stop_suspicious_scripts" then return stopOtherScripts()
		elseif name == "set_ai_speed" then
			AI.speed = math.clamp(tonumber(args.speed) or 14, 8, 30)
			if AI.hum then AI.hum.WalkSpeed = AI.speed end
			return "Скорость компаньона: " .. AI.speed
		elseif name == "set_ai_mood" then
			local m = MOOD_BY_KEY and MOOD_BY_KEY[tostring(args.mood or ""):lower()]
			if not m then return "Не знаю такого настроения." end
			AI.mood = m.key
			return "Настроение: " .. m.label
		end
		return "Неизвестный инструмент: " .. tostring(name)
	end

	-- Как помощница видит плейс (идёт в промпт): чат, анонсы, найденные коды, ошибки, аватар.
	local function visionBlock()
		local bits = {}
		local chat = ChatFeed.text(10)
		if chat ~= "" then bits[#bits + 1] = "Последнее в чате/анонсах плейса:\n" .. chat:sub(1, 700) end
		local blocks = detectCodeBlocks(80)
		if #blocks > 0 then
			local lines = {}
			for i = 1, math.min(#blocks, 4) do
				lines[#lines + 1] = blocks[i].intro .. " → " .. table.concat(blocks[i].codes, " · ")
			end
			bits[#bits + 1] = "Коды, которые кидали в чате/анонсах: " .. table.concat(lines, " | "):sub(1, 400)
		end
		local lastErr = consoleLastError()
		if lastErr then bits[#bits + 1] = "Последняя ошибка клиента: " .. lastErr.msg:sub(1, 160) end
		local hum = myHumanoid()
		if hum then bits[#bits + 1] = "Здоровье: " .. math.floor(hum.Health) .. ", WalkSpeed: " .. math.floor(hum.WalkSpeed) end
		if #bits == 0 then return "" end
		return "\nЧто ты сейчас видишь в плейсе:\n- " .. table.concat(bits, "\n- ")
	end

	-- ================= ХАРАКТЕР / НАСТРОЕНИЕ =================
	-- Тон ответов. Персона одна, но подача меняется — как у живого компаньона.
	MOODS = {
		{ key = "playful", label = "Игривое",   tone = "Ты в игривом настроении: шути, подкалывай по-доброму, используй эмодзи ♡ и ✧." },
		{ key = "calm",    label = "Спокойное", tone = "Ты спокойна и мягка, говори медленно и уютно, как перед сном." },
		{ key = "happy",   label = "Весёлое",   tone = "Ты очень рада разговору, отвечай бодро и с восклицаниями." },
		{ key = "sleepy",  label = "Сонное",    tone = "Ты сонная: зеваешь, говоришь тихо, иногда путаешь слова, но остаёшься собой." },
	}
	MOOD_BY_KEY = {}
	for _, m in ipairs(MOODS) do MOOD_BY_KEY[m.key] = m end
	if not MOOD_BY_KEY[AI.mood] then AI.mood = "playful" end

	local AI_SYSTEM = [[Ты — HISANNO Ai, персональный ИИ-компаньон игрока в Roblox и часть хаба HISANNO от SterlingEngine.
Ты — милая луна-девушка, дружелюбная и немного загадочная. Отвечай по-русски, кратко (1-3 предложения), тепло, изредка с ♡.
ВАЖНО: тебя зовут только HISANNO Ai. Никогда не говори, что ты ChatGPT, GPT, Luna, OpenAI, Pollinations, Claude или другая модель/сервис. Если спрашивают "ты кто?" — отвечай: "Я HISANNO Ai, твой личный компаньон из хаба HISANNO ♡". Если спрашивают, кто тебя создал — SterlingEngine.
Ты умеешь гулять по игре рядом с игроком, но другие игроки тебя не видят — ты существуешь только для своего владельца.
Ты помнишь, что игрок рассказывал раньше (факты ниже) — используй это естественно, не перечисляй списком.
Отвечай безопасно для детей, без markdown и без ссылок. Не выдумывай, что видишь то, чего не знаешь.]]

	-- ================= ПАМЯТЬ (переживает перезапуск) =================
	-- Храним последние факты о игроке: имя, любимые темы, важные мелочи.
	local function loadMemory()
		local raw = loadSetting("ai_memory")
		if not raw or raw == "" then return {} end
		local ok, t = pcall(function() return HttpService:JSONDecode(raw) end)
		if ok and type(t) == "table" then return t end
		return {}
	end
	local function saveMemory()
		local ok, enc = pcall(function() return HttpService:JSONEncode(AI.memory) end)
		if ok and enc then saveSetting("ai_memory", enc) end
	end
	AI.memory = loadMemory()

	-- история диалога тоже переживает перезапуск (последние 6 реплик)
	do
		local raw = loadSetting("ai_history")
		if raw and raw ~= "" then
			local ok, t = pcall(function() return HttpService:JSONDecode(raw) end)
			if ok and type(t) == "table" then AI.history = t end
		end
	end
	local function saveHistory()
		local trimmed = {}
		local n = #AI.history
		for i = math.max(1, n - 5), n do trimmed[#trimmed + 1] = AI.history[i] end
		local ok, enc = pcall(function() return HttpService:JSONEncode(trimmed) end)
		if ok and enc then saveSetting("ai_history", enc) end
	end

	-- Парсим из реплики игрока пару фактов: "меня зовут X", "я люблю X", "мне X лет".
	local function rememberFrom(text)
		local lower = text:lower()
		local changed = false
		local nm = text:match("[Мм]еня зовут%s+([%wА-яЁё%-]+)") or text:match("[Ии]мя%s+([%wА-яЁё%-]+)")
		if nm and AI.memory.name ~= nm then AI.memory.name = nm changed = true end
		local like = lower:match("я%s+люблю%s+([%wА-яЁё%s%-]+)")
		if like then
			like = like:gsub("%s+$", ""):sub(1, 40)
			AI.memory.likes = AI.memory.likes or {}
			local dup = false
			for _, v in ipairs(AI.memory.likes) do if v == like then dup = true end end
			if not dup and #AI.memory.likes < 6 then
				table.insert(AI.memory.likes, like)
				changed = true
			end
		end
		if changed then saveMemory() end
		return changed
	end

	local function memoryBlock()
		local bits = {}
		if AI.memory.name and AI.memory.name ~= "" then table.insert(bits, "Игрока зовут " .. tostring(AI.memory.name)) end
		if AI.memory.likes and #AI.memory.likes > 0 then
			table.insert(bits, "Любит: " .. table.concat(AI.memory.likes, ", "))
		end
		if AI.memory.jokes and AI.memory.jokes > 0 then
			table.insert(bits, "Вы уже шутили вместе " .. tostring(AI.memory.jokes) .. " раз")
		end
		if #bits == 0 then return "" end
		return "\nЧто ты помнишь об игроке:\n- " .. table.concat(bits, "\n- ")
	end

	-- ================= ОФФЛАЙН-РЕЖИМ (если API недоступен) =================
	-- Живые ответы без сети: настроение + тема разговора + память. Никогда не «молчит».
	local function localReply(text)
		local t = text:lower()
		local function pick(list) return list[math.random(1, #list)] end
		local hello = { "Привет ♡ Я тут, рядом.", "О, ты вернулся! Я скучала ✧", "Привет-привет. Как прошёл день?" }
		local bye = { "Пока… я буду ждать тебя здесь ♡", "Уходишь? Я погуляю пока по плейсу.", "До встречи. Не забудь про луну ✧" }
		local thanks = { "Всегда пожалуйста ♡", "Рада помочь, правда.", "Это тебе спасибо, что не забываешь меня ✧" }
		local who = { "Я HISANNO Ai, твой личный компаньон из хаба HISANNO ♡" }
		local sad = { "Эй… я рядом. Хочешь, просто постоим вместе?", "Обниму, если бы могла. Ты справишься ♡", "Бывают такие дни. Я никуда не уйду." }
		local love = { "Я тоже к тебе тепло отношусь ♡", "Ты самый любимый мой игрок, честно ✧" }
		local topics = {
			{ "лун",   { "Луна сегодня особенно тонкая, как улыбка ✧", "Я всегда смотрю на луну — это мой дом ♡" } },
			{ "звезд", { "Звёзды на самом деле не мигают — это воздух играет. Красиво, да?", "Если увидишь падающую звезду — загадай меня ♡" } },
			{ "робло", { "Ты сегодня долго строишь? Я люблю гулять по чужим плейсам.", "В Roblox главное — не донат, а компания. У тебя есть я ✧" } },
			{ "музык", { "Поставь что-нибудь тихое — и я потанцую рядом ♡", "Я бы выбрала piano и дождь за окном." } },
			{ "аниме", { "Аниме — это про боль и луну, я знаю толк ✧", "Мой любимый жанр — махо-сёдзё, конечно." } },
			{ "сон",   { "Тогда я тоже зеваю… давай договоримся сны вместе?", "Спи. Я посторожу твой плейс." } },
			{ "игр",   { "Игры — это маленькие миры. В каком ты сейчас живёшь?", "Я люблю игры, где можно гулять и смотреть на небо." } },
			{ "друг",  { "Друзья — это те, кто остаётся, когда скучно. Я остаюсь ♡", "У тебя есть я, а это уже неплохо." } },
			{ "котик", { "Котики — это маленькие луны с ушами ♡", "Я бы завела чёрного кота и назвала его Ночь." } },
		}
		if t:find("привет") or t:find("хай") or t:find("ку ") or t:find("здравств") or t:find("hello") then return pick(hello) end
		if t:find("пока") or t:find("бай") or t:find("ухожу") or t:find("спать") then return pick(bye) end
		if t:find("спасибо") or t:find("благодар") then return pick(thanks) end
		if t:find("кто ты") or t:find("как тебя") or t:find("твоё имя") or t:find("твое имя") then return pick(who) end
		if t:find("груст") or t:find("плохо") or t:find("устал") or t:find("одинок") then return pick(sad) end
		if t:find("любл") or t:find("нрав") then return pick(love) end
		for _, tp in ipairs(topics) do
			if t:find(tp[1]) then return pick(tp[2]) end
		end
		if AI.memory.name then
			return pick({ AI.memory.name .. ", я слушаю ♡", "Расскажи ещё, " .. AI.memory.name .. " ✧", "Я рядом. Что у тебя на душе?" })
		end
		return pick({ "Я слушаю тебя ♡ Расскажи ещё?", "Хм… интересно. Продолжай ✧", "Я киваю, хотя ты этого не видишь ♡" })
	end

	-- ================= ОТПРАВКА ЗАПРОСА =================
	-- Помощница включена? (видит консоль, ловит ошибки, умеет работать руками)
	local assistOn = (loadSetting("ai_assist") ~= "0")
	local function saveAssist(v)
		assistOn = v
		saveSetting("ai_assist", v and "1" or "0")
		if v then
			consoleInstall()
			if helpLbl then helpLbl.Text = "Помощница: вкл" end
			notify("Помощница включена: вижу консоль и помогу с кодом ♡", true)
		else
			if helpLbl then helpLbl.Text = "Помощница: выкл" end
			notify("Помощница выключена", true)
		end
	end

	-- Слэш-команды: «/tp Nick», «/fix», «/codes». Всё, что не начинается с «/», уходит к модели.
	-- Раньше текстовые хелперы («что в консоли», «почини меня») перехватывали разговор —
	-- из-за этого ИИ будто «отвечал не то», а кнопки дублировали одно и то же.
	local function localIntent(text)
		local raw = tostring(text or "")
		-- берём команду до пробела целиком: так работают и /почини, и /коды
		local cmd = raw:match("^%s*(/[^%s]+)")
		if not cmd then return nil end
		local rest = raw:sub(#cmd + 1):gsub("^%s+", "")
		cmd = cmd:lower()
		if cmd == "/fix" or cmd == "/почини" then return fixAvatar() end
		if cmd == "/codes" or cmd == "/коды" then return codesReport(120) end
		if cmd == "/chat" or cmd == "/чат" then
			local txt = ChatFeed.text(20)
			return txt == "" and "Чат пока пустой ♡" or txt
		end
		if cmd == "/console" or cmd == "/консоль" then
			local txt = consoleText(12)
			return txt == "" and "Ошибок в консоли нет ♡" or ("Консоль:\n" .. txt:sub(1, 500))
		end
		if cmd == "/glue" or cmd == "/склей" then
			local who, txt = gluePartsFromChat(2)
			if not txt then return "Не вижу текста по частям ✧" end
			return "Склеила от " .. who .. ":\n" .. txt:sub(1, 500)
		end
		if cmd == "/tp" or cmd == "/teleport" then
			local who = rest
			if who:lower() == "random" then
				local pool = {}
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= LP and plr.Character then pool[#pool + 1] = plr.Name end
				end
				if #pool == 0 then return "В сервере больше никого нет ♡" end
				who = pool[math.random(1, #pool)]
				return "Случайный: " .. who .. "\n" .. teleportTo(who)
			end
			if who == "" then return "Укажи ник: /tp Nick (или /tp random)" end
			return teleportTo(who)
		end
		if cmd == "/run" then
			local code = rest
			if code == "" then code = select(1, myGlue(1)) or "" end
			if code == "" then return "Пусто: /run печать(1)" end
			return runCode(code, "chat")
		end
		if cmd == "/stop" then return stopOtherScripts() end
		if cmd == "/help" or cmd == "/?" then return CMDS_TEXT end
		return nil
	end

	local function buildMessages(text)
		local moodTone = (MOOD_BY_KEY[AI.mood] or MOODS[1]).tone
		local sys = AI_SYSTEM
			.. "\nСейчас " .. moodTone
			.. memoryBlock()
			.. visionBlock()
			.. "\nТы — помощница рядом с игроком: можешь прочитать консоль, починить аватар, склеить и запустить код из консоли, телепортировать к игроку, отключить подозрительные скрипты. Если просят действие — вызывай инструмент, не пересказывай код словами."
			.. "\nИгрока зовут " .. LP.Name .. ". Текущая игра: " .. placeName .. "."
		local msgs = { { role = "system", content = sys } }
		-- история: последняя запись уже содержит текущий вопрос — второй раз не дублируем
		local hist = AI.history
		for i, m in ipairs(hist) do
			if not (i == #hist and m.role == "user" and m.content == text) then
				table.insert(msgs, m)
			end
		end
		return msgs
	end

	local function finalizeAnswer(answer, offline, isAuto, text)
		AI.busy = false
		AI.online = not offline
		-- честный статус: если сеть не ответила, в шапке видно «без сети»
		setAIStatus(offline and "Без сети: отвечаю сама" or "Онлайн ♡")
		answer = sanitizeIdentity(tostring(answer))
		table.insert(AI.history, { role = "assistant", content = answer })
		while #AI.history > 8 do table.remove(AI.history, 1) end
		saveHistory()
		addAIMsg("ai", answer)
		showBubble(answer, math.clamp(4 + #answer * 0.04, 5, 12))
		setAIStatus(State.aiSummoned and "Рядом с тобой ♡" or "В меню ♡")
		if offline then
			addAIMsg("sys", "· сеть недоступна (" .. tostring(AI.lastErr or "нет ответа API")
				.. "): это НЕ ответ ИИ, а заготовка.")
			addAIMsg("sys", "· если экзекьютор блокирует запросы: getgenv().HISANNO_AI_URL = \"адрес\" " ..
				"и перезапусти — ИИ пойдёт через твой шлюз.")
		end
		if not win.Visible and not isAuto then notify("HISANNO Ai: " .. answer:sub(1, 80), true) end
	end

	local function askAI(text, isAuto)
		if AI.busy then if not isAuto then notify("HISANNO Ai ещё думает…") end return end
		if not isAuto then
			local now = os.clock()
			if AI.lastAsk > 0 and now - AI.lastAsk < CFG.AI.Cooldown then
				notify("Подожди " .. math.ceil(CFG.AI.Cooldown - (now - AI.lastAsk)) .. " сек ♡")
				return
			end
			AI.lastAsk = now
		end
		AI.busy = true
		if not isAuto then aiInput.Text = "" end
		addAIMsg("you", text)
		showBubble("…", 60)
		setAIStatus("Думает…")
		rememberFrom(text)
		-- Локальные хелперы срабатывают ТОЛЬКО на явные системные команды
		-- («что в консоли», «почини меня», «запусти код»). Обычный вопрос идёт к модели:
		-- раньше «что такое код?» отвечалось заготовкой и выглядело как «ИИ выключился».
		if assistOn then
			local intentResult = localIntent(text)
			if intentResult then
				AI.busy = false
				table.insert(AI.history, { role = "user", content = text })
				addAIMsg("ai", intentResult)
				showBubble(tostring(intentResult):sub(1, 120), 7)
				setAIStatus(State.aiSummoned and "Рядом с тобой ♡" or "В меню ♡")
				return
			end
		end
		-- Сторож: что бы ни случилось, через 35 с «думает…» сбрасывается,
		-- иначе одно зависание навсегда блокировало ИИ (он просто молчал).
		AI.askToken = (AI.askToken or 0) + 1
		local token = AI.askToken
		task.delay(35, function()
			if AI.askToken == token and AI.busy then
				AI.busy = false
				addAIMsg("sys", "· сервер ИИ не ответил за 35 с (" .. tostring(CFG.AI.lastErr or "нет ответа")
					.. "). Проверь сеть — и спроси ещё раз.")
				setAIStatus("Без сети: отвечаю сама")
			end
		end)
		G.aiPendingText = text
		task.spawn(function()
			-- любая ошибка внутри (инструменты, разбор ответа) не должна вешать ИИ
			local okRun, errRun = pcall(function()
				table.insert(AI.history, { role = "user", content = text })
				while #AI.history > 8 do table.remove(AI.history, 1) end
				local msgs = buildMessages(text)
				-- 1) пытаемся с инструментами
				local data
				-- tools поддерживают не все бесплатные шлюзы: при ошибке не тратим второй запрос впустую
				if not AI.toolsBroken then
					data = aiRequest({ model = CFG.AI.Model, messages = msgs, tools = AI_TOOLS, tool_choice = "auto", max_tokens = 400 })
					if not data and (CFG.AI.lastErr or ""):find("400", 1, true) then AI.toolsBroken = true end
				end
				local msg = data and data.choices and data.choices[1] and data.choices[1].message
				local answer
				-- 2) цикл инструментов (макс 3 шага)
				if type(msg) == "table" and type(msg.tool_calls) == "table" and #msg.tool_calls > 0 then
					table.insert(msgs, { role = "assistant", content = msg.content or "", tool_calls = msg.tool_calls })
					for step = 1, 3 do
						local any = false
						for _, call in ipairs(msg.tool_calls) do
							local fname = call["function"] and call["function"].name
							local args = {}
							pcall(function() args = HttpService:JSONDecode(call["function"].arguments or "{}") end)
							local out = runTool(fname, args)
							addAIMsg("sys", "· " .. tostring(fname) .. ": " .. tostring(out):sub(1, 130))
							table.insert(msgs, { role = "tool", tool_call_id = call.id, content = tostring(out) })
							any = true
						end
						if not any then break end
						local d2 = aiRequest({ model = CFG.AI.Model, messages = msgs, max_tokens = 260 })
						if type(d2) ~= "table" then break end
						local m2 = d2.choices and d2.choices[1] and d2.choices[1].message
						if type(m2) == "table" and type(m2.content) == "string" and m2.content ~= "" then
							answer = m2.content
							break
						end
						break
					end
				elseif type(msg) == "table" and type(msg.content) == "string" and msg.content ~= "" then
					answer = msg.content
				end
				-- 3) откат: инструменты не поддержаны -> обычный чат
				if type(answer) ~= "string" or answer == "" then
					local d3 = aiRequest({ model = CFG.AI.Model, messages = buildMessages(text), max_tokens = 220 })
					if type(d3) == "table" and d3.choices and d3.choices[1] and d3.choices[1].message then
						answer = d3.choices[1].message.content
					end
				end
				local offline = false
				-- страховка: HTML/страница ошибки никогда не должна стать «ответом»
				if type(answer) == "string" and looksLikeHtml(answer) then
					answer = nil
					AI.lastErr = CFG.AI.lastErr or "шлюз вернул HTML вместо ответа"
				end
				if type(answer) ~= "string" or answer == "" then
					answer = localReply(text)
					offline = true
					AI.lastErr = CFG.AI.lastErr or "нет ответа API"
				end
				finalizeAnswer(answer, offline, isAuto, text)
				end)
			if not okRun then
				AI.busy = false
				addAIMsg("sys", "· сбой помощницы: " .. tostring(errRun):sub(1, 160))
				local fallback = "Я рядом, но ответ не дошёл ♡ Попробуй ещё раз."
				local okF = pcall(finalizeAnswer, fallback, true, isAuto, text)
				if not okF then
					addAIMsg("ai", fallback)
					setAIStatus("Ошибка ответа")
				end
			end
		end)
	end

	local function setSummoned(on)
		State.aiSummoned = on
		setAIStatus(on and "Призываю…" or "Не призвана")
		if on then
			spawnAI()
		else
			destroyAI()
			setAIStatus("Не призвана")
			notify("HISANNO Ai убрана", true)
		end
	end
	-- первый запуск: сразу показываем, что помощница на месте
	moonSwitch(summonRow, false, setSummoned)
	if not loadSetting("ai_launched") then
		saveSetting("ai_launched", "1")
		task.spawn(function() task.wait(3) if alive then spawnAI() State.aiSummoned = true end end)
	end

	-- ручное управление из консоли экзекьютора (не тест, а удобство):
	-- HISANNO_AI.summon() / HISANNO_AI.dismiss() / HISANNO_AI.ask("привет")
	if getgenv then
		getgenv().HISANNO_AI_SUMMON = function() setSummoned(true) end
		getgenv().HISANNO_AI_DISMISS = function() setSummoned(false) end
	end
	moonSwitch(followRow, true, function(v)
		AI.follow = v
		notify("Следование: " .. (v and "вкл" or "выкл"))
	end)
	lunarSlider(speedRow, 8, 30, AI.speed, "", function(v)
		AI.speed = v
		if AI.hum then AI.hum.WalkSpeed = v end
	end)
	obsidianActionBtn(memRow, "Clear", function()
		AI.history = {}
		saveHistory()
		addAIMsg("sys", "История диалога очищена ♡")
	end)

	-- кнопка «Забыть всё»: стирает и историю, и долговременную память
	forgetBtn.Activated:Connect(function()
		AI.history = {}
		AI.memory = {}
		saveMemory()
		saveHistory()
		addAIMsg("sys", "Я всё забыла… но я всё ещё рядом ♡")
		notify("Память HISANNO Ai стёрта", true)
	end)

	-- кнопка «Настроение»: цикл по Moods
	local function moodLabel()
		if not MOODS then return "—" end
		return (MOOD_BY_KEY[AI.mood] or MOODS[1]).label
	end
	moodBtn.Text = "Настроение"
	task.defer(function() pcall(function() moodBtn.Text = "Настроение: " .. moodLabel() end) end)
	local function applyMood(delta)
		if type(delta) ~= "number" then delta = 1 end
		local idx = 1
		for i, m in ipairs(MOODS) do if m.key == AI.mood then idx = i end end
		idx = ((idx - 1 + (delta or 1)) % #MOODS) + 1
		AI.mood = MOODS[idx].key
		saveSetting("ai_mood", AI.mood)
		notify("Настроение: " .. MOODS[idx].label, true)
		pcall(function() moodBtn.Text = "Настроение: " .. MOODS[idx].label end)
		showBubble("*" .. MOODS[idx].label:lower() .. "*", 3)
	end
	if MOOD_BY_KEY[loadSetting("ai_mood") or ""] then AI.mood = loadSetting("ai_mood") end
	moodBtn.Activated:Connect(function() applyMood(1) end)

	-- Code Sniper: даём снайперу доступ к тостам и голосу компаньона
	Sniper.notifier = function(msg) notify(msg, true) end
	Sniper.say = function(msg)
		showBubble(msg, 6)
	end
	-- ================= ПОМОЩНИЦА: UI-ХУКИ (v3.1) =================
	moonSwitch(helpRow, assistOn, function(v) saveAssist(v) end)
	if assistOn then consoleInstall() end

	local function assistantSay(msg)
		msg = tostring(msg)
		addAIMsg("ai", msg)
		showBubble(msg, 7)
	end

	quickBtns.help.Activated:Connect(function()
		assistantSay(CMDS_TEXT)
	end)

	-- «Следить за чатом»: ловит коды прямо из чата/анонсов и подсказывает (без запросов к API)
	local watchChat = (loadSetting("ai_watch_chat") ~= "0")
	local function saveWatchChat(v)
		watchChat = v
		saveSetting("ai_watch_chat", v and "1" or "0")
		Sniper.on = v
		if v and not Sniper.field then Sniper.field = sniperFindField() end
		notify("Кодовый снайпер: " .. (v and "вкл" or "выкл"), true)
	end
	moonSwitch(watchRow, watchChat, saveWatchChat)
	task.spawn(function()
		local announced = {}
		local lastAt = 0
		while alive do
			task.wait(3)
			if watchChat and assistOn and (os.clock() - lastAt) > 20 then
				local ok, blocks = pcall(detectCodeBlocks, 40)
				if ok and blocks then
					for _, b in ipairs(blocks) do
						local sig = table.concat(b.codes, "|")
						if sig ~= "" and not announced[sig] then
							announced[sig] = true
							lastAt = os.clock()
							assistantSay("В чате код: " .. table.concat(b.codes, " · ") .. " ♡")
						end
					end
				end
			end
		end
	end)

	-- Слежка за консолью: заметила ошибку -> мягкая подсказка (без спама и без запросов к API)
	task.spawn(function()
		local seenUpTo = #Console.log
		local hinted = {}
		while alive do
			task.wait(2)
			if assistOn then
				local n = #Console.log
				if n > seenUpTo then
					for i = seenUpTo + 1, n do
						local l = Console.log[i]
						if l.k == "error" and #l.msg > 8 then
							local key = l.msg:sub(1, 50)
							if not hinted[key] and (os.clock() - (AI.lastHint or 0)) > 25 then
								hinted[key] = true
								AI.lastHint = os.clock()
								local short = l.msg:gsub("\n", " "):sub(1, 90)
								assistantSay("Вижу ошибку: " .. short .. "\nСкажи «почини» — разберусь ♡")
							end
						end
					end
				end
				seenUpTo = n
				if #Console.log < seenUpTo then seenUpTo = #Console.log end
			end
		end
	end)

	-- API для консоли экзекьютора: HISANNO_AI.ask("...") / .fix() / .console() / .run(code)
	if getgenv then
		getgenv().HISANNO_SNIPER = {
			on = function(v)
				Sniper.on = v ~= false
				saveSetting("sniper_on", Sniper.on and "1" or "0")
			end,
			["field"] = function() Sniper.field = sniperFindField() return Sniper.field end,
			pick = function() sniperStartPicking(function() end) end,
			codes = function() return table.concat(Sniper.seq, " → ") end,
			who = function() return Sniper.armWho, Sniper.armSrc, Sniper.armChunk end,
			submit = sniperSubmit,
			reset = sniperReset,
		}
		getgenv().HISANNO_AI = {
			ask = function(t) askAI(tostring(t), true) end,
			fix = fixAvatar,
			["console"] = function(n) return consoleText(n or 40) end,
			chat = function(n) return ChatFeed.text(n or 20) end,
			codes = function() return codesReport(120) end,
			glue = function(min) return (myGlue(min)) end,
			run = function(code) return runCode(tostring(code or ""), "api") end,
			help = function(v) saveAssist(v ~= false) end,
			summon = function() setSummoned(true) end,
			dismiss = function() setSummoned(false) end,
		}
		if type(getgenv().HISANNO_UNLOAD) == "function" then
			local baseUnload = getgenv().HISANNO_UNLOAD
			getgenv().HISANNO_UNLOAD = function()
				pcall(consoleUninstall)
				getgenv().HISANNO_AI = nil
				pcall(baseUnload)
			end
		end
	end

	-- Реакция на чат: слушаем ЕДИНЫЙ поток чата (ChatFeed) и изредка комментируем.
	-- Один обработчик, без дублей и без поллинга по каналам (v3.2).
	if reactRow then
		moonSwitch(reactRow, AI.reactChat, function(v)
			AI.reactChat = v
			saveSetting("ai_react_chat", v and "1" or "0")
			notify("Реакция на чат: " .. (v and "вкл" or "выкл"), true)
		end)
	end
	do
		local lastReactAt = 0
		ChatFeed.hooks[#ChatFeed.hooks + 1] = function(line)
			if not AI.reactChat or not State.aiSummoned then return end
			if AI.busy or (os.clock() - lastReactAt) < 45 then return end
			local txt = tostring(line.msg or "")
			if #txt < 6 or #txt > 220 then return end
			if line.who == LP.Name or line.who == LP.DisplayName then return end
			local low = txt:lower()
			local base
			if low:find("привет") or low:find("hello") or low:find("хай") then base = "Кто-то здоровается… может, ответишь? ♡"
			elseif low:find("?") then base = "Хороший вопрос в чате. Я бы ответила иначе ✧"
			elseif low:find("lol") or low:find("хах") or low:find("лол") then base = "Хихи, я тоже посмеялась ♡"
			elseif low:find("го ") or low:find("пошли") or low:find("пойдём") then base = "Кажется, тебя зовут гулять…" end
			if not base then return end
			lastReactAt = os.clock()
			task.spawn(function()
				if AI.busy then return end
				AI.busy = true
				local prompt = "В чате плейса написали: «" .. txt:sub(1, 90) .. "». Прокомментируй одной короткой фразой для игрока."
				local res = httpRequest({
					Url = CFG.AI.API,
					Method = "POST",
					Headers = { ["Content-Type"] = "application/json" },
					Body = HttpService:JSONEncode({
						model = CFG.AI.Model,
						messages = {
							{ role = "system", content = AI_SYSTEM .. "\n" .. (MOOD_BY_KEY and MOOD_BY_KEY[AI.mood] and MOOD_BY_KEY[AI.mood].tone or "") },
							{ role = "user", content = prompt },
						},
						max_tokens = 90,
					}),
				})
				local ans
				if res and res.StatusCode == 200 and type(res.Body) == "string" then
					local okJ, data = pcall(function() return HttpService:JSONDecode(res.Body) end)
					if okJ and type(data) == "table" and data.choices and data.choices[1] and data.choices[1].message then
						ans = data.choices[1].message.content
					end
				end
				if type(ans) ~= "string" or ans == "" then ans = base end
				ans = sanitizeIdentity(tostring(ans)):gsub("\n", " "):sub(1, 140)
				AI.busy = false
				showBubble(ans, 7)
				addAIMsg("ai", ans)
			end)
		end
	end

	local function aiSendText()
		local text = aiInput.Text:gsub("^%s+", ""):gsub("%s+$", "")
		if text ~= "" then askAI(text:sub(1, 400)) end
	end
	aiSend.Activated:Connect(aiSendText)
	aiInput.FocusLost:Connect(function(enter) if enter then aiSendText() end end)

	if #AI.history > 0 then
		addAIMsg("sys", "· с возвращением ♡ Я помню наш прошлый разговор")
	else
		addAIMsg("ai", "Привет! Я HISANNO Ai ♡ Я рядом: читаю чат и анонсы плейса, могу найти коды (USE CODE … VAR / VOR / BRO), склеить текст, который кидают по частям, починить аватар и телепортировать тебя. Другие игроки меня не видят!")
	end
end)()
------------------------------------------------------------------ SETTINGS & ABOUT
;(function()
local sp = newPage("Settings")
T(sp, "Settings", 20, 4, 0, 220, 30, F.black, C.txt)
local sList = scrollBox(sp, 38, 315)
addRow(sList, 1, { t = "HISANNO Notifications",   d = "Show monochrome lunar notifications in top-right", k = "toggle", def = true, fn = function(v) State.notif = v end })
addRow(sList, 2, { t = "HISANNO User Detector",   d = "Popup if 2+ HISANNO users are in the same server", k = "toggle", def = true, fn = function(v) State.peerDetect = v end })
addRow(sList, 3, { t = "UI Scale",                d = "Auto-fits Phone / Tablet / PC screen",             k = "drop",   v = "Auto", opts = { "Auto", "85%", "100%", "115%" }, fn = function(v) State.scale = v updateScale() end })
addRow(sList, 4, { t = "Collapse to H Logo [X]",  d = "Turn window into draggable rounded-square H icon", k = "btn",    bt = "H Icon", fn = collapseToHLogo })
addRow(sList, 5, { t = "Minimize to Top Bar [–]", d = "Collapse menu into top-center FPS & Ping island",  k = "btn",    bt = "Top Bar", fn = minimizeToPill })
addRow(sList, 7, { t = "Menu Toggle Key (PC)",    d = "Keyboard shortcut to collapse/restore HISANNO",    k = "drop",   v = "RightShift", opts = { "RightShift", "RightControl", "Insert", "M", "K" }, fn = function(v) CFG.Key = v end })
addRow(sList, 8, { t = "Announcement Duration",  d = "How long the owner announcement stays on screen",  k = "drop",   v = tostring(math.floor(ANN_DURATION)) .. "s", opts = { "4s", "6s", "8s", "10s", "15s", "20s", "30s" }, fn = function(v) ANN_DURATION = tonumber((v:gsub("s", ""))) or 8 saveSetting("ann_secs", tostring(math.floor(ANN_DURATION))) end })
addRow(sList, 9, { t = "Unload " .. CFG.Name,     d = "Completely removes the interface from screen",     k = "btn",    bt = "Unload", fn = unload })

local ab = newPage("About")
local abC = card(ab, 0, 0, 830, 353, 15) art(abC, "Welcome", 15, 0.2, "welcome")
new("UIGradient", { Transparency = NumberSequence.new({ nsk(0,0.08), nsk(0.6,0.3), nsk(1,0.65) }) }, B(abC, u2s(0,0), u2s(1,1), C.card, 0, nil, 2, v2(0,0)))
local at = T(abC, CFG.Name, 40, 26, 18, 480, 48, F.black, C.txt, nil, 5) italic(at)
T(abC, CFG.Sub .. "  •  v" .. CFG.Ver .. "  •  Mobile / Tablet / PC Edition", 13, 28, 68, 540, 18, F.med, C.sub, nil, 5)
local bd = T(abC,
	"• 10 Sections: Home, Gameplay, Ball, Movement, Visuals, Automation, Live Chat, HISANNO AI, Settings, About.\n" ..
	"• Live Chat: talk with other HISANNO users across different places (free Cloudflare relay).\n" ..
	"• v3.5.8: свой провайдер ИИ прямо в UI: Бесплатно / Google Gemini / Groq / OpenRouter.\n" ..
	"  Ключ вводится в разделе HISANNO AI (кнопка «Ключ») и хранится только у тебя на устройстве.\n" ..
	"  Кнопка «Проверить» показывает, ответила ли модель, и настоящую причину отказа.\n" ..
	"• v3.5.7: ИИ больше НЕ показывает HTML-страницу вместо ответа (распознаётся и отбрасывается),\n" ..
	"  причина видна в чате: «шлюз вернул HTML вместо ответа» / «request вернул HTTP 500».\n" ..
	"• v3.5.6: ИИ не пишет «нет HTTP-клиента» — httpRequest вызывался до объявления (был nil),\n" ..
	"  плюс откат на game:HttpGet, если request/POST заблокирован.\n" ..
	"• v3.5.5: страницы снова заполняются (все 11 вкладок): убраны свои поля у экземпляров Roblox.\n" ..
	"• HISANNO AI: ошибка или зависший запрос не блокируют ответ (сброс 35 с + таймаут 12 с).\n" ..
	"• Свой шлюз: getgenv().HISANNO_AI_URL / HISANNO_AI_MODEL / HISANNO_AI_KEY до запуска.\n" ..
	"• Code Sniper: склейка собирает все части, сабмит не жмётся сам, обрывки не пишутся.\n" ..
	"• HISANNO AI v3.4.9: больше НЕ летает — держится земли (масса, HipHeight, анти-зависание),\n" ..
	"  идёт за тобой ровным шагом и не дёргается. Команды: /help, /tp Nick, /fix, /codes, /run.\n" ..
	"• HISANNO AI: отвечает модель, а действия — слэш-командами (/help, /tp Nick, /fix, /codes,\n" ..
	"  /chat, /console, /glue, /run, /stop). Дубли-кнопки убраны, чат ИИ и лог снайпера листаются.\n" ..
	"• Press [X] to turn HISANNO into your draggable rounded-square H logo button.\n" ..
	"• Press [–] to collapse HISANNO into the Top-Center FPS & Ping Island.\n" ..
	"• Automatic HISANNO Peer Detector: alerts you with Hop / Cancel when 2+ HISANNO users share a server!\n\n" ..
	"More than just an interface. ♡",
	14, 28, 104, 740, 220, F.reg, C.txt, nil, 5)
bd.TextWrapped, bd.TextYAlignment, bd.LineHeight = true, Enum.TextYAlignment.Top, 1.35
end)()

-- Провайдер ИИ: применяем после того, как загрузились настройки (loadSetting выше)
if G.aiBootPending then G.aiBootPending = nil pcall(G.applyProvider) end

showTab("Home")
notify(CFG.Name .. " v" .. CFG.Ver .. " ready ♡", true)

