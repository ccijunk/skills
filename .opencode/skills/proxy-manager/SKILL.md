---
name: proxy-manager
description: "Manage system and Docker proxy settings. Use when user wants to: (1) Set or enable HTTP/HTTPS proxy for system and Docker, (2) Remove or disable proxy configuration, (3) View current proxy status for system environment variables, shell RC files, and Docker config."
---

# Proxy Manager

## Overview

Manage HTTP/HTTPS proxy settings for both system environment and Docker daemon. Supports enabling, disabling, and viewing proxy configurations.

## Available Actions

### 1. Enable Proxy

Set proxy for system and Docker:

```
Usage: set_proxy.sh <proxy_address>

Example: set_proxy.sh 127.0.0.1:7890
```

**What it does:**
- Adds proxy variables to `/etc/environment` (if writable)
- Adds export statements to `~/.bashrc` or `~/.zshrc`
- Exports proxy for current session
- Creates `~/.docker/config.json` with proxy settings

**Proxy format:** `host:port` (e.g., `127.0.0.1:7890`)

### 2. Disable Proxy

Remove proxy configuration:

```
Usage: unset_proxy.sh
```

**What it does:**
- Removes proxy lines from `/etc/environment`
- Removes export statements from shell RC files
- Unsets proxy environment variables for current session
- Removes proxy section from Docker config

### 3. Show Status

Display current proxy settings:

```
Usage: show_proxy.sh
```

**What it shows:**
- Current environment variables (`http_proxy`, `https_proxy`, etc.)
- Proxy settings in shell RC files (`~/.bashrc`, `~/.zshrc`)
- Proxy settings in `/etc/environment`
- Docker proxy configuration in `~/.docker/config.json`

## Scripts

| Script | Purpose |
|--------|---------|
| `set_proxy.sh` | Enable proxy configuration |
| `unset_proxy.sh` | Disable proxy configuration |
| `show_proxy.sh` | Display current proxy status |

## Important

After running any proxy script, ALWAYS verify the current session has the correct proxy state:

- After `set_proxy.sh`: Run `source ~/.bashrc` or manually export proxy vars
- After `unset_proxy.sh`: Run `unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY all_proxy ALL_PROXY`

Verify with: `echo "http_proxy=$http_proxy https_proxy=$https_proxy"`

## Notes

- Docker requires service restart after config change: `sudo systemctl restart docker`
- Shell RC changes require terminal restart or `source ~/.bashrc` to take effect
- This skill currently supports no-auth proxies. For authenticated proxies, modify the scripts to include username/password format: `http://user:pass@host:port`
