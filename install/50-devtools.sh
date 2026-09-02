#!/usr/bin/env bash
set -Eeuo pipefail

tools=(shellcheck yamllint terraform ansible)
missing=()
for tool in "${tools[@]}"; do
  command -v "$tool" >/dev/null 2>&1 || missing+=("$tool")
done

if (( ${#missing[@]} > 0 )); then
  echo "Missing developer tools after Homebrew Bundle: ${missing[*]}" >&2
  echo "Check the Brewfile installation output and rerun install/10-brew.sh." >&2
  exit 1
else
  echo "Developer tools are installed."
fi
