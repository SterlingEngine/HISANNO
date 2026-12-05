# HISANNO — Monochrome Lunar UI Hub

![HISANNO Top Banner](./top_banner_hd.png)

Pure monochrome dark anime UI hub for **Mobile / Tablet / PC**:
- **Top-Center Dynamic Island (`FPS · ms`)** on minimize (`–`)
- **Crescent Moon** animated switches & monochrome vector icons (zero missing `[]` glyphs on Android)
- **Automatic HD Asset Sync** (`top_banner_hd.png`, `welcome_banner_hd.png`, `sidebar_chibi_hd.png`, `news_thumb_hd.png`, `footer_banner_hd.png`, and monochrome icons)

## Quick Launch

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/SterlingEngine/HISANNO/main/HISANNO_UI.lua"))()
```

---

## 🆕 v2.6.0 — Live Chat + HISANNO AI

### 💬 Live Chat (кросс-плейс чат)

Общий чат **только для пользователей HISANNO**: один игрок в Adopt Me, другой в
Brookhaven — сообщения видят все, у кого запущено меню. Обычные игроки чат не видят.

- Раздел **Live Chat**: лента сообщений, список «В сети» (ник + плейс), ввод + Send
- Каждый видит ник и текущую игру собеседника
- Анти-спам, история 100 сообщений, мгновенная доставка (long-poll)
- Работает через **твой бесплатный Cloudflare Worker** — деплой за 5 минут:
  **инструкция в папке [`relay/`](./relay/README.md)**
- Адрес вставляется прямо в меню: **Live Chat → Relay → Сохранить** (запоминается)

### 🌙 HISANNO AI (личный ИИ-компаньон)

- Девушка-компаньон с ником **HISANNO Ai** и луной над головой
- **Видна только тебе** — создаётся на клиенте, другие игроки её не видят
- **Ходит по плейсу**: следует за тобой (прыгает через препятствия, телепортируется
  если отстала), либо гуляет сама — переключатель «Следовать за мной»
- **С ней можно переписываться** в разделе меню; ответы появляются и в пузыре над головой
- На «ты кто?» отвечает **«Я HISANNO Ai, твой личный компаньон из хаба HISANNO ♡»**
  и никогда не называет себя ChatGPT / Luna / другой моделью (проверено живым тестом)
- **Свой лук**: одень любой аккаунт Roblox и впиши его **UserId** в поле «Лук» → Apply
  (0 = твой текущий аватар). Настройка запоминается
- Слайдер скорости, очистка памяти диалога, луна-переключатель призыва
- Мозги: бесплатный API без ключа; кулдаун 20 сек между вопросами (лимит бесплатного тарифа)

### ⚠️ Ограничения

- Бесплатный ИИ-бэкенд: ~100 сообщений/день на IP, иногда очередь — при перегрузке
  подожди ~30 сек. Live Chat лимит Cloudflare: 100k запросов/день (сотни игроков).
- ИИ может ошибаться — это ИИ, не человек (в меню есть пометка).
- Экзекьюторы нарушают Terms of Use Roblox — используй на свой риск.

## v2.5.0

8 Sections, Lunar Notifications, Obsidian Buttons & Multi-User System Message (Hop/Cancel).
Детектор пользователей HISANNO на сервере (сигнатурные анимации) + Server Hop сохранены в v2.6.0.
