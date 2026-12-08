#!/usr/bin/env bash
set -Eeuo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
export PATH="$HOME/.local/bin:$HOME/bin:$HOME/.cargo/bin:$HOME/.juliaup/bin:$PATH"
# shellcheck source=detect-distro.sh
source "$repo_dir/scripts/detect-distro.sh"
# shellcheck source=configure-node-ca.sh
source "$repo_dir/scripts/configure-node-ca.sh"

failures=()
run_update() {
  local label="$1"
  shift
  printf '\n==> Updating %s\n' "$label"
  if ! "$@"; then
    echo "Warning: $label update failed; continuing." >&2
    failures+=("$label")
  fi
}

if command -v sudo >/dev/null 2>&1; then
  case "$DOTFILES_DISTRO" in
    debian|ubuntu|kali)
      run_update "APT metadata" sudo apt-get update
      run_update "APT packages" sudo env DEBIAN_FRONTEND=noninteractive apt-get upgrade -y
      ;;
    arch) run_update "pacman packages" sudo pacman -Syu --noconfirm ;;
    fedora|almalinux) run_update "DNF packages" sudo dnf upgrade -y ;;
    opensuse-tumbleweed) run_update "openSUSE packages" sudo zypper --non-interactive dup ;;
  esac
else
  echo "Skipping native packages because sudo is unavailable." >&2
fi

if ! command -v brew >/dev/null 2>&1; then
  for brew_path in \
    /opt/homebrew/bin/brew \
    /usr/local/bin/brew \
    /home/linuxbrew/.linuxbrew/bin/brew \
    "$HOME/.linuxbrew/bin/brew"; do
    if [[ -x "$brew_path" ]]; then
      eval "$("$brew_path" shellenv)"
      break
    fi
  done
fi

if command -v brew >/dev/null 2>&1; then
  run_update Homebrew brew update
  run_update "Homebrew packages" brew upgrade
  run_update "Homebrew cleanup" brew cleanup
fi

command -v rustup >/dev/null 2>&1 && run_update Rust rustup update

if command -v cargo-install-update >/dev/null 2>&1; then
  run_update "Cargo tools" cargo install-update --all
fi

if command -v uv >/dev/null 2>&1; then
  if ! command -v brew >/dev/null 2>&1 || ! brew list --formula uv >/dev/null 2>&1; then
    run_update uv uv self update
  fi
fi
command -v npm >/dev/null 2>&1 && run_update "global npm packages" npm update --global
command -v agy >/dev/null 2>&1 && run_update "Antigravity CLI" agy update
command -v claude >/dev/null 2>&1 && run_update "Claude Code" claude update
if command -v grok >/dev/null 2>&1; then
  run_update "Grok Build" grok update
elif command -v cursor-agent >/dev/null 2>&1; then
  run_update "Cursor CLI migration" cursor-agent update --channel grok
fi
command -v gh >/dev/null 2>&1 && run_update "GitHub CLI extensions" gh extension upgrade --all
command -v juliaup >/dev/null 2>&1 && run_update Julia juliaup update

if (( ${#failures[@]} > 0 )); then
  printf '\nUpdates completed with warnings: %s\n' "${failures[*]}" >&2
  exit 1
fi

printf '\nAll available update mechanisms completed successfully.\n'
