#!/usr/bin/env bash
set -Eeuo pipefail

missing=()
for tool in kubectl helm k9s; do
  command -v "$tool" >/dev/null 2>&1 || missing+=("$tool")
done

if (( ${#missing[@]} > 0 )); then
  command -v brew >/dev/null 2>&1 || {
    echo "Homebrew is required to install: ${missing[*]}" >&2
    exit 1
  }
  brew install "${missing[@]}"
else
  echo "Kubernetes tools are installed."
fi
