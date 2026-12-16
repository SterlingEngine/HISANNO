-- HISANNO loader v2 — таймауты на каждом зеркале, живой вывод, без зависаний.
-- Старая версия молчала, если сеть висела на первом URL — теперь видно каждый шаг.
local sources = {
  -- новый репозиторий (когда появится) + актуальная сборка по SHA
  "https://cdn.jsdelivr.net/gh/SterlingEngine/HISANNOXYZ@119075c8eb2f5418d2c642e8de72b73f9e2aa2ad/HISANNO_UI.lua",
  "https://raw.githubusercontent.com/SterlingEngine/HISANNOXYZ/arena/d3cb358e-hisanno/HISANNO_UI.lua?v=12",
  -- старый репозиторий, та же сборка
  "https://cdn.jsdelivr.net/gh/SterlingEngine/HISANNO@119075c8eb2f5418d2c642e8de72b73f9e2aa2ad/HISANNO_UI.lua",
  "https://raw.githubusercontent.com/SterlingEngine/HISANNO/arena/d3cb358e-hisanno/HISANNO_UI.lua?v=12",
  "https://raw.githack.com/SterlingEngine/HISANNO/arena/d3cb358e-hisanno/HISANNO_UI.lua",
  "https://cdn.jsdelivr.net/gh/SterlingEngine/HISANNO@de5b8e8a7bbf98d9541719b717eeff4792c95e80/HISANNO_UI.lua",
}
local WAIT_ = (task and task.wait) or wait
local SPAWN_ = (task and task.spawn) or spawn

local function fetch(u)
  local body, done, err = nil, false, nil
  SPAWN_(function()
    local ok, r = pcall(function() return game:HttpGet(u) end)
    if ok and type(r) == "string" and #r > 1000 then body = r
    else err = ok and "пустой/короткий ответ" or tostring(r) end
    done = true
  end)
  local w = 0
  while not done and w < 10 do WAIT_(0.25) w = w + 0.25 end
  if not done then return nil, "ЗАВИСЛО (сеть блокирует домен)" end
  if body then return body end
  return nil, err or "ошибка"
end

local src, used
for i, u in ipairs(sources) do
  print("[HISANNO] пробую зеркало " .. i .. "/" .. #sources .. " ...")
  local body, why = fetch(u)
  if body then src, used = body, i
  else print("[HISANNO]   зеркало " .. i .. ": " .. tostring(why)) end
end

if not src then
  local fn = rawget(_G, "request") or rawget(_G, "http_request")
  if type(fn) == "function" then
    print("[HISANNO] пробую нативный request ...")
    local ok, r = pcall(fn, {Url = sources[4], Method = "GET"})
    if ok and type(r) == "table" and type(r.Body or r.body) == "string" and #(r.Body or r.body) > 1000 then
      src = r.Body or r.body
      print("[HISANNO]   request: ок")
    else
      print("[HISANNO]   request: " .. (ok and "пусто" or tostring(r)))
    end
  end
end

if not src then
  print("[HISANNO] ИТОГ: ни одно зеркало не открылось. Скорее всего сеть/экзекутор блокирует внешние запросы.")
  print("[HISANNO] Дальше: открой в браузере https://raw.githubusercontent.com/SterlingEngine/HISANNO/arena/d3cb358e-hisanno/HISANNO_UI.lua — если открылся, качай через браузер+readfile; если нет — пришли скриншот этого вывода.")
  return false
end

local fn, cerr = loadstring(src, "@HISANNO_UI.lua")
if not fn then
  print("[HISANNO] ИТОГ: скачалось (зеркало " .. tostring(used) .. "), но ОШИБКА КОМПИЛЯЦИИ: " .. tostring(cerr))
  return false
end
print("[HISANNO] скачано с зеркала " .. tostring(used) .. ", запускаю ...")
local ok, rerr = pcall(fn)
if ok then
  print("[HISANNO] ГОТОВО. Меню должно открыться само (ключ-переключатель: RightShift).")
  return true
end
print("[HISANNO] ИТОГ: скрипт СКАЧАЛСЯ, но упал внутри: " .. tostring(rerr))
print("[HISANNO] Пришли этот вывод целиком — по нему видно, на чём упало.")
return false
