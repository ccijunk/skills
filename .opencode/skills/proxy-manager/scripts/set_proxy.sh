#!/bin/bash

PROXY_ADDR="${1}"

if [ -z "$PROXY_ADDR" ]; then
    echo "Usage: set_proxy.sh <proxy_address>"
    echo "Example: set_proxy.sh 127.0.0.1:7890"
    exit 1
fi

echo "Setting proxy to: $PROXY_ADDR"

setup_system_proxy() {
    local proxy_addr="$1"
    local env_file="/etc/environment"
    local shell_rc=""

    if [ -n "$ZSH_VERSION" ]; then
        shell_rc="$HOME/.zshrc"
    else
        shell_rc="$HOME/.bashrc"
    fi

    if [ -w "$env_file" ]; then
        if ! grep -q "http_proxy" "$env_file" 2>/dev/null; then
            echo "http_proxy=\"http://$proxy_addr\"" >> "$env_file"
            echo "https_proxy=\"http://$proxy_addr\"" >> "$env_file"
            echo "HTTP_PROXY=\"http://$proxy_addr\"" >> "$env_file"
            echo "HTTPS_PROXY=\"http://$proxy_addr\"" >> "$env_file"
            echo "all_proxy=\"socks5://$proxy_addr\"" >> "$env_file"
            echo "ALL_PROXY=\"socks5://$proxy_addr\"" >> "$env_file"
            echo "Added proxy to $env_file"
        else
            echo "Proxy already exists in $env_file"
        fi
    else
        echo "Cannot write to $env_file, adding to shell RC only"
    fi

    if ! grep -q "export.*http_proxy" "$shell_rc" 2>/dev/null; then
        echo "" >> "$shell_rc"
        echo "# Proxy settings" >> "$shell_rc"
        echo "export http_proxy=\"http://$proxy_addr\"" >> "$shell_rc"
        echo "export https_proxy=\"http://$proxy_addr\"" >> "$shell_rc"
        echo "export HTTP_PROXY=\"http://$proxy_addr\"" >> "$shell_rc"
        echo "export HTTPS_PROXY=\"http://$proxy_addr\"" >> "$shell_rc"
        echo "export all_proxy=\"socks5://$proxy_addr\"" >> "$shell_rc"
        echo "export ALL_PROXY=\"socks5://$proxy_addr\"" >> "$shell_rc"
        echo "Added proxy to $shell_rc"
    else
        echo "Proxy already exists in $shell_rc"
    fi

    export http_proxy="http://$proxy_addr"
    export https_proxy="http://$proxy_addr"
    export HTTP_PROXY="http://$proxy_addr"
    export HTTPS_PROXY="http://$proxy_addr"
    export all_proxy="socks5://$proxy_addr"
    export ALL_PROXY="socks5://$proxy_addr"
    echo "Proxy variables exported for current session"
}

setup_docker_proxy() {
    local proxy_addr="$1"
    local docker_dir="$HOME/.docker"
    local config_file="$docker_dir/config.json"

    mkdir -p "$docker_dir"

    if [ -f "$config_file" ]; then
        if grep -q '"proxies"' "$config_file" 2>/dev/null; then
            echo "Docker proxy already configured in $config_file"
            return
        fi
    fi

    local json=$(cat <<EOF
{
  "proxies": {
    "default": {
      "httpProxy": "http://$proxy_addr",
      "httpsProxy": "http://$proxy_addr",
      "noProxy": "localhost,127.0.0.1"
    }
  }
}
EOF
)

    if [ -f "$config_file" ]; then
        local existing_content
        existing_content=$(cat "$config_file")
        if [ "$existing_content" = "{}" ] || [ -z "$(echo "$existing_content" | tr -d '[:space:]')" ]; then
            echo "$json" > "$config_file"
        else
            local temp_file
            temp_file=$(mktemp)
            echo "$existing_content" | jq -s '.[0] * {"proxies": {"default": {"httpProxy": "http://$proxy_addr", "httpsProxy": "http://$proxy_addr", "noProxy": "localhost,127.0.0.1"}}}' > "$temp_file" 2>/dev/null || {
                echo "Warning: jq not available, overwriting config"
                echo "$json" > "$config_file"
            }
            rm -f "$temp_file"
        fi
    else
        echo "$json" > "$config_file"
    fi

    echo "Docker proxy configured in $config_file"
    echo "Note: Restart Docker daemon to apply changes: sudo systemctl restart docker"
}

setup_system_proxy "$PROXY_ADDR"
setup_docker_proxy "$PROXY_ADDR"

echo ""
echo "Proxy setup complete!"
echo "IMPORTANT: Run this command to update current shell:"
echo "export http_proxy=\"http://$PROXY_ADDR\" https_proxy=\"http://$PROXY_ADDR\" HTTP_PROXY=\"http://$PROXY_ADDR\" HTTPS_PROXY=\"http://$PROXY_ADDR\""
