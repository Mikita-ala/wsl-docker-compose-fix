# Docker Compose WSL Fix (Русская версия)

🐳 **Автоматическое решение ошибки «docker-compose command not found» в WSL 2.**
Скрипт устанавливает Docker Engine и плагин Docker Compose v2 напрямую в WSL — без Docker Desktop.

---

## Проблема

```text
The command 'docker-compose' could not be found in this WSL 2 distro.
We recommend to activate the WSL integration in Docker Desktop settings.
```

---

## Решение

Скрипт устанавливает внутрь WSL 2:

| ✅ | Что получаем |
|----|--------------|
| ✔️ | Нативный Docker Engine (без зависимости от Desktop) |
| ✔️ | Плагин Docker Compose **v2** — используем синтаксис `docker compose …` |
| ✔️ | Интеграция с systemd внутри WSL 2 |
| ✔️ | Автоматическое добавление пользователя в группу `docker` |

> **Важно:** Docker Compose v1 снят с поддержки и **не устанавливается**.

---

## Быстрый старт

```bash
# Скачиваем и запускаем одной командой
curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/wsl-docker-compose-fix/main/fix-docker-compose-wsl.sh | bash

# Или клонируем репозиторий
git clone https://github.com/YOUR_USERNAME/wsl-docker-compose-fix.git
cd wsl-docker-compose-fix
chmod +x fix-docker-compose-wsl.sh
bash fix-docker-compose-wsl.sh
```

### Параметры скрипта

| Флаг | Назначение |
|------|------------|
| `--no-usermod` | *Не* добавлять текущего пользователя в группу `docker` (понадобится `sudo`). |

---

## Что устанавливается

### Компоненты Docker

* **Docker Engine** — рантайм контейнеров
* **Docker CLI** — командная строка
* **containerd** — демон контейнеров
* **Docker Buildx** — расширения сборки
* **Docker Compose v2** — оркестрация (плагин `docker compose`)

---

## Миграция команд: v1 → v2

Compose v2 встроен в CLI Docker. Замените дефис на пробел:

```bash
# Старый синтаксис (v1)
docker-compose up -d
docker-compose down
docker-compose build
docker-compose logs

# Новый синтаксис (v2)
docker compose up -d
docker compose down
docker compose build
docker compose logs
```

### Пример задачи VS Code

```jsonc
{
  "tasks": [
    {
      "label": "Docker Compose Up",
      "type": "shell",
      "command": "docker compose -f docker-compose.yml up -d --build"
    }
  ]
}
```

---

## Чек-лист после установки

1. **Перезапустите WSL:** `wsl --shutdown` в PowerShell, затем откройте терминал снова.
2. **Проверьте Docker:** `docker run hello-world`
3. **Проверьте Compose:** `docker compose version`
4. **Без sudo:** Убедитесь, что команды работают без `sudo` (если не использовали `--no-usermod`).

---

## Поддерживаемые системы

* Ubuntu 20.04+ (WSL 2)
* Debian 11+  (WSL 2)

---

## Устранение неполадок

### Ошибка «permission denied»

```bash
sudo usermod -aG docker $USER
wsl --shutdown  # затем снова открыть WSL
```

### Сервис Docker не запущен

```bash
sudo systemctl status docker
sudo systemctl start docker
```

---

## Преимущества перед Docker Desktop

* 🚀 Быстрый запуск (без GUI)
* 💾 Меньше памяти (нативные Linux-контейнеры)
* 🔧 Лучшая интеграция (systemd)
* 📦 Меньший объём (нет Windows-приложения)
* ⚡ Нативная производительность
* 🔒 Больше контроля над демоном

---

## Лицензия

[MIT](LICENSE) — используйте и дорабатывайте!

---

# Docker Compose WSL Fix (English original)

🐳 **Automatic fix for “docker-compose command not found” error in WSL 2.**
Installs Docker Engine with the Docker Compose v2 plugin **without** requiring Docker Desktop or its WSL integration.

---

## Problem

```text
The command 'docker-compose' could not be found in this WSL 2 distro.
We recommend to activate the WSL integration in Docker Desktop settings.
```

---

## Solution

This script installs Docker Engine directly inside WSL 2, giving you:

| ✅ | Feature |
|----|---------|
| ✔️ | Native Docker Engine (no Desktop dependency) |
| ✔️ | Docker Compose **v2** plugin — use `docker compose …` syntax |
| ✔️ | Proper systemd integration in WSL 2 |
| ✔️ | Automatic user-group setup (`docker` group) |

> **Note:** Docker Compose v1 is end-of-life (EOL) and is **not** installed.

---

## Quick Start

```bash
# Download and run in one step
curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/wsl-docker-compose-fix/main/fix-docker-compose-wsl.sh | bash

# Or clone and run
git clone https://github.com/YOUR_USERNAME/wsl-docker-compose-fix.git
cd wsl-docker-compose-fix
chmod +x fix-docker-compose-wsl.sh
bash fix-docker-compose-wsl.sh
```

### Script flags

| Flag | Purpose |
|------|---------|
| `--no-usermod` | **Skip** adding the current user to the `docker` group (you will need `sudo`). |

---

## What Gets Installed

### Docker components

* **Docker Engine** — container runtime
* **Docker CLI** — command-line interface
* **containerd** — container daemon
* **Docker Buildx** — build extensions
* **Docker Compose v2** — multi-container orchestration plugin (integrated as `docker compose`)

---

## Migration Guide: v1 → v2 commands

Replace the hyphenated command with a space:

```bash
# Old syntax (v1)
docker-compose up -d
docker-compose down
docker-compose build
docker-compose logs

# New syntax (v2)
docker compose up -d
docker compose down
docker compose build
docker compose logs
```

### VS Code Tasks example

```jsonc
{
  "tasks": [
    {
      "label": "Docker Compose Up",
      "type": "shell",
      "command": "docker compose -f docker-compose.yml up -d --build"
    }
  ]
}
```

---

## Post-installation checklist

1. **Restart WSL:** `wsl --shutdown` from Windows, then reopen your distro.
2. **Test Docker:** `docker run hello-world`
3. **Test Compose:** `docker compose version`
4. **No sudo needed:** Verify commands run without `sudo` (unless you used `--no-usermod`).

---

## Supported systems

* Ubuntu 20.04+ (WSL 2)
* Debian 11+  (WSL 2)

---

## Troubleshooting

### Permission denied errors

```bash
sudo usermod -aG docker $USER
wsl --shutdown  # then reopen WSL
```

### Docker service not running

```bash
sudo systemctl status docker
sudo systemctl start docker
```

---

## Advantages over Docker Desktop

* 🚀 Faster startup (no GUI overhead)
* 💾 Lower memory usage (native Linux containers)
* 🔧 Better integration (systemd control)
* 📦 Lighter footprint (no Windows app)
* ⚡ Native performance (no virtualization layer)
* 🔒 More control over the daemon