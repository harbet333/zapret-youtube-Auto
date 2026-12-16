<div align="center">

# 🚀 zapret-youtube-Auto

**Автоматическая проверка обхода блокировок и автофикс стратегий для zapret-discord-youtube**

[![Windows](https://img.shields.io/badge/Windows-10%2F11-0078D6?logo=windows&logoColor=white)](https://www.microsoft.com/windows)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?logo=powershell&logoColor=white)](https://learn.microsoft.com/powershell/)
[![Zapret](https://img.shields.io/badge/zapret-1.10.2%20%7C%202.0.0-2EA043)](https://github.com/Flowseal/zapret-discord-youtube/)

Проверяет доступность Discord, YouTube, Google и Cloudflare при старте Windows или вручную, а при ошибках сама перебирает стратегии, выбирает лучшую и устанавливает её как службу.

</div>

> [!IMPORTANT]
> Это **не сам zapret**. Для работы нужна установленная сборка **zapret-discord-youtube от Flowseal**:
> https://github.com/Flowseal/zapret-discord-youtube/

---

## ✨ Возможности

- 🔍 Проверка текущего состояния интернета и работы установленной стратегии.
- 🧪 Автоматический перебор всех стратегий `general*.bat` из папки zapret.
- 🏆 Выбор лучшей стратегии по HTTP/TLS и ping-показателям.
- ⚡ Быстрый фикс: установка первой полностью рабочей стратегии.
- 🛠️ Автоматическая установка выбранной стратегии службой Windows (`zapret`).
- 💾 Сохранение подробных отчётов о тестировании в `test results/`.
- 🔄 Автозапуск проверки при входе в Windows.
- 🧩 Поддержка **zapret 1.10.2** (`winws.exe`) и **zapret 2.0.0** (`winws2.exe`, Lua-стратегии, YouTube WS).
- 🎮 Учёт пользовательского фильтра игр и режима YouTube WS из настроек zapret.

---

## 🧩 Поддерживаемые версии zapret

| Версия zapret | Исполняемый файл | Особенности |
|---|---|---|
| **2.0.0** | `bin\winws2.exe` | Lua-стратегии, `--lua-init`, `--lua-desync`, шаблоны, YouTube WS, новый формат фильтра игр |
| **1.10.2** | `bin\winws.exe` | Классические стратегии `--dpi-desync`, старый формат `game_filter.enabled` |

Автоматизация сама определяет формат стратегии и собирает аргументы службы так же, как это делает `service.bat` соответствующей версии.

---

## 📦 Установка

1. Скачайте и установите zapret от Flowseal:
   https://github.com/Flowseal/zapret-discord-youtube/releases

2. Скачайте нужный релиз автотеста:
   https://github.com/harbet333/zapret-youtube-Auto/releases

3. Поместите папку `harbetAutotest` в корень папки с zapret. Должно получиться так:

<img width="250" height="175" alt="image" src="https://github.com/user-attachments/assets/db88be21-4e9f-4c15-8e6e-0452e4a2c657" />

```text
zapret-discord-youtube/
├─ bin/
│  └─ winws.exe / winws2.exe
├─ lists/
├─ utils/
│  ├─ targets.txt
│  ├─ game_filter.enabled      (необязательно)
│  └─ youtube_ws.enabled       (в zapret 2.0.0)
├─ lua/                        (в zapret 2.0.0)
├─ general.bat
├─ general (ALT).bat
├─ ... другие стратегии ...
├─ service.bat
└─ harbetAutotest/
   ├─ test current.bat
   ├─ test current.ps1
   ├─ test current best.bat
   ├─ test configs.ps1
   ├─ test quick fix.bat
   ├─ test quick fix.ps1
   ├─ quick fix.ps1
   ├─ setup autostart.bat
   ├─ setup autostart quick fix.bat
   ├─ DeleteAutoStart.bat
   └─ test results/
```

> [!TIP]
> Папка `harbetAutotest` должна лежать именно рядом с `service.bat` и папками `bin`, `lists`, `utils`. Не переименовывайте её.

---

## 🚀 Быстрый старт

| Задача | Что запустить | Что произойдёт |
|---|---|---|
| Проверить текущее состояние | `test current.bat` | Проверит интернет как есть. Если всё работает — покажет **OK**. Если есть ошибки — автоматически запустит полный поиск и установит лучшую стратегию |
| Быстро починить | `test quick fix.bat` | Проверит текущее состояние, а при ошибках остановится на **первой полностью рабочей** стратегии и установит её |
| Найти лучшую стратегию | `test current best.bat` | Протестирует **все** стратегии и выберет лучшую, даже если сейчас интернет работает |
| Включить автозапуск | `setup autostart.bat` | Создаст задачу `Zapret Autotest`: запуск `test current.bat` при входе в Windows с правами администратора |
| Включить быстрый автозапуск | `setup autostart quick fix.bat` | Создаст задачу `Zapret Quick Fix`: запуск `test quick fix.bat` при входе в Windows |
| Удалить автозапуск | `DeleteAutoStart.bat` | Удалит обе задачи автозапуска |

Запускайте `.bat`-файлы **от имени администратора** (скрипты сами запрашивают повышение прав, но так надёжнее).

---

## 🛠️ Как работает автоматизация

1. **Проверка текущего состояния**
   - Проверяются адреса из `utils/targets.txt` через `curl.exe`: HTTP, TLS 1.2 и TLS 1.3.
   - Дополнительно проверяется ping до хостов и DNS-серверов.
   - Результаты сохраняются в `harbetAutotest/test results/test_current_*.txt`.

2. **Поиск лучшей стратегии**
   - Находит все стратегии `*.bat` в корне zapret (кроме `service*`, `test*`, `setup*`).
   - Перед каждым запуском останавливает службу `zapret` и процессы `winws`/`winws2`, чтобы стратегии не конфликтовали.
   - Запускает стратегию, ждёт 5 секунд и проверяет цели.
   - Выбирает конфиг с максимальным количеством успешных проверок и минимальным числом ошибок.
   - Сохраняет отчёт в `test results/test_configs_*.txt`.

3. **Быстрый фикс**
   - Работает так же, но останавливается на первом конфиге без ошибок.
   - Сохраняет отчёт в `test results/quick_fix_*.txt`.

4. **Установка лучшей стратегии**
   - Разбирает аргументы `winws.exe` или `winws2.exe` из выбранного `.bat`-файла.
   - Учитывает `%BIN%`, `%LISTS%`, `%LUA%`, `%GameFilter%`, `%YoutubeWSOptions%`, `%YoutubeWSProfile%`.
   - Создаёт службу Windows `zapret` с автозапуском.
   - Если установить службу не удалось — восстанавливает ранее запущенные процессы `winws`/`winws2`.

---

## 📁 Состав папки `harbetAutotest`

| Файл | Описание |
|---|---|
| `test current.bat` | Проверка текущего состояния системы. При ошибках передаёт управление `test configs.ps1` |
| `test current.ps1` | Основной скрипт проверки текущего состояния: HTTP/TLS/ping, вывод результатов, сохранение отчёта, запуск полного поиска при ошибках. Поддерживает параметр `-FakeError` |
| `test current best.bat` | Принудительный полный поиск лучшей стратегии (запускает `test configs.ps1` без предварительной проверки) |
| `test configs.ps1` | Полный перебор всех стратегий, выбор лучшей и установка её как службы `zapret` |
| `test quick fix.bat` | Проверка текущего состояния с быстрым исправлением при ошибках |
| `test quick fix.ps1` | Скрипт проверки текущего состояния для быстрого фикса. При ошибках вызывает `quick fix.ps1`. Поддерживает параметр `-FakeError` |
| `quick fix.ps1` | Быстрый перебор стратегий до первого полностью рабочего конфига, установка его службой и сохранение отчёта |
| `setup autostart.bat` | Создаёт задачу планировщика `Zapret Autotest` для запуска `test current.bat` при входе в Windows |
| `setup autostart quick fix.bat` | Создаёт задачу `Zapret Quick Fix` для запуска `test quick fix.bat` и удаляет задачу `Zapret Autotest`, чтобы они не запускались одновременно |
| `DeleteAutoStart.bat` | Удаляет задачи автозапуска `Zapret Autotest` и `Zapret Quick Fix` |
| `test results/` | Папка с отчётами: `test_current_*.txt`, `test_configs_*.txt`, `quick_fix_*.txt` |

---

## ⚙️ Файлы zapret, которые использует автоматизация

| Файл | Назначение |
|---|---|
| `utils/targets.txt` | Список проверяемых адресов. Формат: `Имя = "https://..."` или `Имя = "PING:1.2.3.4"`. Можно редактировать под себя |
| `utils/game_filter.enabled` | Настройка фильтра игр (если включён в `service.bat`). Поддерживаются новый формат `mode=all/tcp/udp` + `tcp=...` + `udp=...` и старый формат из одной строки `all`/`tcp`/`udp` |
| `utils/youtube_ws.enabled` | Режим YouTube WS в zapret 2.0.0. Автоматизация учитывает его при установке службы: `disabled`, `ws-fake`, `ws-disorder`, `ws-disorder2` |
| `utils/check_updates.enabled` | Флаг автопроверки обновлений zapret. Во время тестов автоматизация выставляет `NO_UPDATE_CHECK=1`, чтобы проверка обновлений не мешала |
| `bin/winws.exe` или `bin/winws2.exe` | Исполняемый файл zapret, который запускается выбранной стратегией |
| `lists/` | Списки доменов и IP-адресов, используемые стратегиями |
| `lua/` | Lua-скрипты zapret 2.0.0, подключаемые стратегиями |
| `general*.bat` | Стратегии zapret, среди которых автоматизация ищет лучшую |
| `service.bat` | Менеджер службы и настроек zapret. Автоматизация не вызывает его диалоги, а повторяет его логику установки службы при выборе лучшей стратегии |

---

## 🧪 Тестовый режим ошибок

Чтобы проверить отображение ошибок и сценарий автопоиска без реальной блокировки, можно запустить:

```bat
test current.bat -FakeError
```

или

```bat
test quick fix.bat -FakeError
```

В этом режиме проверки искусственно помечаются как проблемные, после чего запускается поиск стратегии. Для реальной работы параметр не нужен.

---

## 📊 Отчёты

Все результаты сохраняются в `harbetAutotest/test results/`:

- `test_current_ГГГГ-ММ-ДД_ЧЧ-ММ-СС.txt` — проверка текущего состояния;
- `test_configs_ГГГГ-ММ-ДД_ЧЧ-ММ-СС.txt` — результаты полного перебора стратегий;
- `quick_fix_ГГГГ-ММ-ДД_ЧЧ-ММ-СС.txt` — результаты быстрого фикса.

В отчётах по каждому адресу указаны результаты `HTTP`, `TLS1.2`, `TLS1.3`, ping и итоговая аналитика.

---

## ❓ Примечания и решение проблем

- **Нужны права администратора.** Установка службы, остановка процессов и создание задач автозапуска требуют прав администратора.
- **Нужен `curl.exe`.** Стандартный `curl.exe` входит в Windows 10/11; если его нет — добавьте его в `PATH`.
- **Не запускайте `service.bat` и автотест одновременно.** Автоматизация сама останавливает службу `zapret` на время тестирования и затем переустанавливает её.
- **После переноса папки zapret** заново запустите `setup autostart.bat` или `setup autostart quick fix.bat`, чтобы задача автозапуска указывала на новый путь.
- **Если стратегия не запускается**, проверьте, что в `bin` есть нужный файл (`winws.exe` для 1.10.2 или `winws2.exe` для 2.0.0), а папки `lists`, `lua` и `utils` находятся рядом с `service.bat`.
- **Если антивирус/SmartScreen ругается на `.ps1`**, запускайте `.bat`-файлы: они запускают PowerShell с `-ExecutionPolicy Bypass`.

---

<div align="center">

Сделано для удобной работы с [zapret-discord-youtube](https://github.com/Flowseal/zapret-discord-youtube/)

</div>
