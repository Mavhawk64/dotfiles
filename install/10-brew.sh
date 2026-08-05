#!/usr/bin/env bash
set -Eeuo pipefail

repo_dir="${DOTFILES_DIR:-$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)}"

load_brew() {
  if command -v brew >/dev/null 2>&1; then
    return
  fi
  local candidate
  for candidate in /home/linuxbrew/.linuxbrew/bin/brew "$HOME/.linuxbrew/bin/brew"; do
    if [[ -x "$candidate" ]]; then
      eval "$("$candidate" shellenv)"
      return
    fi
  done
}

load_brew
if command -v brew >/dev/null 2>&1; then
  brew update
else
  NONINTERACTIVE=1 /bin/bash -c \
    "$(curl --fail --silent --show-error --location https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  load_brew
fi

if ! command -v brew >/dev/null 2>&1; then
  echo "Homebrew installed but is not available in this shell." >&2
  exit 1
fi

brew bundle --file="$repo_dir/Brewfile"
