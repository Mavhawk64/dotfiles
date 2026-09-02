#!/usr/bin/env bash
set -Eeuo pipefail

missing=()
for tool in kubectl helm k9s; do
  command -v "$tool" >/dev/null 2>&1 || missing+=("$tool")
done

if (( ${#missing[@]} > 0 )); then
  echo "Missing Kubernetes tools after Homebrew Bundle: ${missing[*]}" >&2
  echo "Check the Brewfile installation output and rerun install/10-brew.sh." >&2
  exit 1
else
  echo "Kubernetes tools are installed."
fi
