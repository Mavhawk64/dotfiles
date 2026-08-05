#!/usr/bin/env bash
set -Eeuo pipefail

tools=(shellcheck yamllint terraform ansible)
missing=()
for tool in "${tools[@]}"; do
  command -v "$tool" >/dev/null 2>&1 || missing+=("$tool")
done

if (( ${#missing[@]} > 0 )); then
  command -v brew >/dev/null 2>&1 || {
    echo "Homebrew is required to install: ${missing[*]}" >&2
    exit 1
  }
  brew install "${missing[@]}"
else
  echo "Developer tools are installed."
fi
