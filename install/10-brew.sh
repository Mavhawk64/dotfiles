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
  if [[ "$(uname -s)" == Linux ]]; then
    if ! command -v sudo >/dev/null 2>&1; then
      echo "sudo is required to prepare the standard Linuxbrew prefix." >&2
      exit 1
    fi
    [[ -d /home/linuxbrew ]] || sudo install -d -m 0755 /home/linuxbrew
    sudo install -d -m 0755 -o "$(id -un)" -g "$(id -gn)" \
      /home/linuxbrew/.linuxbrew
  fi
  NONINTERACTIVE=1 /bin/bash -c \
    "$(curl --fail --silent --show-error --location https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  load_brew
fi

if ! command -v brew >/dev/null 2>&1; then
  echo "Homebrew installed but is not available in this shell." >&2
  exit 1
fi

# Terraform is distributed through HashiCorp's official external tap. Recent
# Homebrew releases require explicit trust before loading its formula.
brew tap hashicorp/tap
if brew help trust >/dev/null 2>&1; then
  brew trust --formula hashicorp/tap/terraform
fi
brew bundle --file="$repo_dir/Brewfile"
