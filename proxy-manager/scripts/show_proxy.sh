#!/bin/bash

echo "=========================================="
echo "       Current Proxy Status"
echo "=========================================="
echo ""

echo "--- System Environment Variables ---"
echo "http_proxy:  ${http_proxy:-<not set>}"
echo "https_proxy: ${https_proxy:-<not set>}"
echo "HTTP_PROXY:  ${HTTP_PROXY:-<not set>}"
echo "HTTPS_PROXY: ${HTTPS_PROXY:-<not set>}"
echo "all_proxy:  ${all_proxy:-<not set>}"
echo "ALL_PROXY:  ${ALL_PROXY:-<not set>}"
echo ""

echo "--- Shell RC Files ---"
for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
    if [ -f "$rc" ]; then
        if grep -q "export.*proxy" "$rc" 2>/dev/null; then
            echo "$rc:"
            grep "export.*proxy" "$rc" | sed 's/^/  /'
            echo ""
        fi
    fi
done

echo "--- /etc/environment ---"
if [ -f "/etc/environment" ]; then
    if grep -q "proxy" "/etc/environment" 2>/dev/null; then
        grep "proxy" /etc/environment | sed 's/^/  /'
    else
        echo "  <no proxy settings>"
    fi
fi
echo ""

echo "--- Docker Configuration ---"
local config_file="$HOME/.docker/config.json"
if [ -f "$config_file" ]; then
    if grep -q '"proxies"' "$config_file" 2>/dev/null; then
        echo "$config_file:"
        cat "$config_file" | jq '.proxies // {}' 2>/dev/null || cat "$config_file" | sed 's/^/  /'
    else
        echo "  <no proxy configuration>"
    fi
else
    echo "  <no Docker config file>"
fi
echo ""

echo "=========================================="
