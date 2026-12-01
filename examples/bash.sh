#!/usr/bin/env bash
# Requires curl and jq
set -euo pipefail

info=$(curl -fsS --max-time 10 https://ip.audvy.me/api/json)

echo "IP:       $(jq -r '"\(.ip) (IPv\(.ipVersion))"' <<<"$info")"
echo "Location: $(jq -r '"\(.location.city // "unknown"), \(.location.country // "unknown")"' <<<"$info")"
echo "ISP:      $(jq -r '.network.isp // "unknown"' <<<"$info")"
