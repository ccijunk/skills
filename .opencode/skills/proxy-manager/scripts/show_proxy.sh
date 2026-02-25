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
config_file="$HOME/.docker/config.json"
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
echo "           Verification"
echo "=========================================="

rc_has_proxy=false
if grep -q "export.*proxy" "$HOME/.bashrc" 2>/dev/null || grep -q "export.*proxy" "$HOME/.zshrc" 2>/dev/null; then
    rc_has_proxy=true
fi

env_has_proxy=false
if [ -n "$http_proxy" ] || [ -n "$https_proxy" ] || [ -n "$HTTP_PROXY" ] || [ -n "$HTTPS_PROXY" ]; then
    env_has_proxy=true
fi

if [ "$rc_has_proxy" = true ] && [ "$env_has_proxy" = true ]; then
    echo "Status: PROXY IS SET (OK)"
    echo ""
elif [ "$rc_has_proxy" = false ] && [ "$env_has_proxy" = false ]; then
    echo "Status: PROXY IS UNSET (OK)"
    echo ""
else
    echo "Status: MISMATCH - RC and environment differ!"
    echo "  RC file has proxy: $rc_has_proxy"
    echo "  Env var has proxy: $env_has_proxy"
    echo ""
    echo "Run to sync:"
    if [ "$rc_has_proxy" = true ]; then
        echo "  source ~/.bashrc"
    else
        echo "  unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY all_proxy ALL_PROXY"
    fi
fi

echo "=========================================="
