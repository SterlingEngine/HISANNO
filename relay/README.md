# HISANNO Live Chat Relay ☁️

Бесплатный сервер-посредник для **Live Chat**: соединяет пользователей HISANNO
в **любых плейсах** (один в Adopt Me, другой в Brookhaven — все видят общий чат).

Работает на **Cloudflare Workers + Durable Objects** — бесплатный тариф,
без банковской карты: **100 000 запросов в день** (хватит на сотни игроков).

---

## 🚀 Деплой за 5 минут (ПК)

1. **Аккаунт Cloudflare** — зарегистрируйся на https://dash.cloudflare.com/sign-up (бесплатно).
2. **Node.js** — установи LTS с https://nodejs.org (если ещё нет).
3. Открой терминал **в этой папке** (`relay/`) и выполни:

```bash
npm install -g wrangler
wrangler login          # откроется браузер — нажми Allow
wrangler deploy
```

4. В конце появится адрес вида:

```
https://hisanno-chat.ТВОЙ-САБДОМЕН.workers.dev
```

5. **Вставь этот адрес в меню**: раздел **Live Chat → кнопка Relay → Сохранить**.
   Адрес запоминается (файл `hisanno4_chat_url.txt` в папке экзекьютора).

   Либо задай его до запуска скрипта:

```lua
getgenv().HISANNO_CHAT_URL = "https://hisanno-chat.ТВОЙ-САБДОМЕН.workers.dev"
loadstring(game:HttpGet("https://raw.githubusercontent.com/SterlingEngine/HISANNO/main/HISANNO_UI.lua"))()
```

## 📱 Деплой с телефона (Termux, Android)

```bash
pkg update && pkg install nodejs -y
npm install -g wrangler
wrangler login    # откроется ссылка — войди в браузере
wrangler deploy
```

## ✅ Проверка

Открой в браузере `https://hisanno-chat.ТВОЙ-САБДОМЕН.workers.dev/` — должно быть:

```json
{"ok":true,"service":"HISANNO Live Chat","online":0,"seq":0}
```

## ⚙️ Что внутри

| Параметр | Значение |
|---|---|
| История | последние 100 сообщений (переживает перезапуск) |
| Длина сообщения | до 300 символов |
| Анти-спам | 1 сообщение / 1.5 сек на игрока |
| Онлайн-список | игрок «в сети», если опрашивал сервер < 45 сек назад |
| Доставка | long-poll: сообщение долетает мгновенно (запрос ждёт до 20 сек) |

Эндпоинты: `GET /` — статус, `POST /send` — отправить, `GET /poll?after=N` — получить новые.

## 🔒 Заметки

- Relay публичный: кто знает URL — может писать. URL знают только пользователи HISANNO.
- Хочешь несколько комнат? Меняй `idFromName("global")` в `worker.mjs`.
- Обновил воркер? Просто `wrangler deploy` ещё раз.
- Локальный тест без деплоя: `wrangler dev` → http://localhost:8787
