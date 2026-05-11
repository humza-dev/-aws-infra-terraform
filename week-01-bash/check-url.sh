#!/usr/bin/env bash
set -euo pipefail
url="${1:?Usage: $0 <url>}"

status=$(curl -s -o /dev/null -w "%{http_code}" "$url")

if [ "$status" -eq 200 ]; then
    echo "UP: $url ($status)"
    exit 0
else
    echo "DOwn $url {$status}" >&2
    exit 1
fi    