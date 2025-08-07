# Docker Compose WSL Fix

🐳 **Automatic fix for “docker-compose command not found” error in WSL 2.**<br>
Installs Docker Engine with the Docker Compose v2 plugin, **without** requiring Docker Desktop or its WSL integration.

---

## Problem

```text
The command 'docker-compose' could not be found in this WSL 2 distro.
We recommend to activate the WSL integration in Docker Desktop settings.
```

---

## Solution

This script installs Docker Engine directly inside WSL 2, giving you:

| ✅  | Feature                                                    |
| -- | ---------------------------------------------------------- |
| ✔️ | Native Docker Engine (no Desktop dependency)               |
| ✔️ | Docker Compose **v2** plugin—use `docker compose …` syntax |
| ✔️ | Proper systemd integration in WSL 2                        |
| ✔️ | Automatic user‑group setup (`docker` group)                |

> **Note:** Docker Compose v1 is end‑of‑life (EOL) and is **not** installed.

---

## Quick Start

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

| Flag           | Purpose                                                                        |
| -------------- | ------------------------------------------------------------------------------ |
| `--no-usermod` | **Skip** adding the current user to the `docker` group (you will need `sudo`). |

---

## What Gets Installed

### Docker components

* **Docker Engine** — container runtime
* **Docker CLI** — command‑line interface
* **containerd** — container daemon
* **Docker Buildx** — build extensions
* **Docker Compose v2** — multi‑container orchestration plugin (integrated as `docker compose`)

---

## Migration Guide: v1 → v2 commands

Docker Compose v2 lives under the Docker CLI. Replace the hyphenated command with a space:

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

### VS Code Tasks example

```jsonc
{
  "tasks": [
    {
      "label": "Docker Compose Up",
      "type": "shell",
      "command": "docker compose -f docker-compose.yml up -d --build"
    }
  ]
}
```

---

## Post‑installation checklist

1. **Restart WSL:** `wsl --shutdown` from Windows, then reopen your distro.
2. **Test Docker:** `docker run hello-world`
3. **Test Compose:** `docker compose version`
4. **No sudo needed:** Verify commands run without `sudo` (unless you used `--no-usermod`).

---

## Supported systems

* Ubuntu 20.04+ (WSL 2)
* Debian 11+  (WSL 2)

Other distros *may* work but are untested.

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

## Advantages over Docker Desktop

* 🚀 Faster startup (no GUI overhead)
* 💾 Lower memory usage (native Linux containers)
* 🔧 Better integration (systemd control)
* 📦 Lighter footprint (no Windows app)
* ⚡ Native performance (no virtualization layer)
* 🔒 More control over the daemon

---

## License

[MIT](LICENSE) — feel free to use and modify.
