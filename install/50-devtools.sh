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
  brew_packages=()
  for tool in "${missing[@]}"; do
    if [[ "$tool" == terraform ]]; then
      brew tap hashicorp/tap
      if brew commands | grep -Fxq trust; then
        brew trust --formula hashicorp/tap/terraform
      fi
      brew install hashicorp/tap/terraform
    else
      brew_packages+=("$tool")
    fi
  done
  (( ${#brew_packages[@]} == 0 )) || brew install "${brew_packages[@]}"
else
  echo "Developer tools are installed."
fi
