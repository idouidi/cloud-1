#!/usr/bin/env bash
set -euo pipefail

prefix_length="${1:-32}"

ip_address="$(curl -fsS4 --max-time 10 https://checkip.amazonaws.com | tr -d '[:space:]')"

if [[ -z "${ip_address}" ]]; then
  echo "Failed to detect public IP" >&2
  exit 1
fi

echo "${ip_address}/${prefix_length}"
