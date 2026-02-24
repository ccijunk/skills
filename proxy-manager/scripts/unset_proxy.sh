#!/bin/bash
set -e

unset_system_proxy() {
    local env_file="/etc/environment"
    local shell_rc=""

    if [ -n "$ZSH_VERSION" ]; then
        shell_rc="$HOME/.zshrc"
    else
        shell_rc="$HOME/.bashrc"
    fi

    if [ -w "$env_file" ]; then
        local temp_env
        temp_env=$(mktemp)
        grep -v "proxy" "$env_file" | grep -v "PROXY" > "$temp_env" || true
        mv "$temp_env" "$env_file"
        echo "Removed proxy from $env_file"
    fi

    if [ -f "$shell_rc" ]; then
        local temp_rc
        temp_rc=$(mktemp)
        sed -i '/^# Proxy settings$/d' "$shell_rc"
        sed -i '/^export.*proxy/d' "$shell_rc"
        echo "Removed proxy from $shell_rc"
    fi

    unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY all_proxy ALL_PROXY 2>/dev/null || true
    echo "Unset proxy environment variables for current session"
}

unset_docker_proxy() {
    local config_file="$HOME/.docker/config.json"

    if [ -f "$config_file" ]; then
        if grep -q '"proxies"' "$config_file" 2>/dev/null; then
            local temp_file
            temp_file=$(mktemp)
            jq 'del(.proxies)' "$config_file" > "$temp_file" 2>/dev/null && mv "$temp_file" "$config_file" || {
                echo "{}" > "$config_file"
            }
            echo "Removed proxy from $config_file"
            echo "Note: Restart Docker daemon to apply changes: sudo systemctl restart docker"
        else
            echo "No Docker proxy configuration found"
        fi
    else
        echo "No Docker config file found"
    fi
}

echo "Removing proxy configurations..."

unset_system_proxy
unset_docker_proxy

echo ""
echo "Proxy removal complete!"
echo "Please restart your terminal or run: source ~/.bashrc (or ~/.zshrc)"
echo "For Docker, restart the docker service: sudo systemctl restart docker"
