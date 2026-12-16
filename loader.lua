-- HISANNO loader (v11) — пробует зеркала по очереди, пока одно не отдаст скрипт.
-- Одна строка для друзей (через jsDelivr, не зависит от raw.githubusercontent):
--   loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/SterlingEngine/HISANNO@<SHA>/loader.lua"))()
local sources = {
  -- актуальная сборка, закреплённая по SHA (CDN, обходит блокировки raw)
  "https://cdn.jsdelivr.net/gh/SterlingEngine/HISANNO@7b5075d0d329f38907d29ba257ff5f5680c4f7b3/HISANNO_UI.lua",
  -- ветка репозитория по имени + сброс кэша экзекутора (?v= пробивает старую закэшированную сборку)
  "https://raw.githubusercontent.com/SterlingEngine/HISANNO/arena/d3cb358e-hisanno/HISANNO_UI.lua?v=11",
  -- дополнительные зеркала GitHub raw
  "https://raw.githack.com/SterlingEngine/HISANNO/arena/d3cb358e-hisanno/HISANNO_UI.lua",
  "https://cdn.jsdelivr.net/gh/SterlingEngine/HISANNO@de5b8e8a7bbf98d9541719b717eeff4792c95e80/HISANNO_UI.lua",
  -- та же ветка без ?v (на случай, если кэш-бастер не зайдёт)
  "https://raw.githubusercontent.com/SterlingEngine/HISANNO/arena/d3cb358e-hisanno/HISANNO_UI.lua",
  -- живая ссылка на дефолтную ветку (после переключения default = наша ветка)
  "https://raw.githubusercontent.com/SterlingEngine/HISANNO/HEAD/HISANNO_UI.lua?v=11",
}

local function fetch(url)
  local ok, body = pcall(function() return game:HttpGet(url) end)
  if ok and type(body) == "string" and #body > 1000 then return body end
  -- экзекуторы без рабочего HttpGet: пробуем нативный request/http_request
  local fn = rawget(_G, "request") or rawget(_G, "http_request")
  if type(fn) == "function" then
    local ok2, res = pcall(fn, {Url = url, Method = "GET"})
    if ok2 and type(res) == "table" then
      local b = res.Body or res.body
      if type(b) == "string" and #b > 1000 then return b end
    end
  end
  return nil
end

local errs = {}
for i, url in ipairs(sources) do
  local src = fetch(url)
  if src and src:find("HISANNO | loading", 1, true) then
    local fn, cerr = loadstring(src, "@HISANNO_UI.lua")
    if fn then
      local ok2, rerr = pcall(fn)
      if ok2 then
        print("[HISANNO] загружено с зеркала #" .. i)
        return true
      end
      errs[#errs + 1] = "#" .. i .. " выполнение: " .. tostring(rerr)
    else
      errs[#errs + 1] = "#" .. i .. " компиляция: " .. tostring(cerr)
    end
  else
    errs[#errs + 1] = "#" .. i .. " не скачалось"
  end
end
print("[HISANNO] ни одно зеркало не ответило: " .. table.concat(errs, " | "))
return false
