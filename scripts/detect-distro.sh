#!/usr/bin/env bash
set -Eeuo pipefail

case "$(uname -s)" in
  Darwin)
    DOTFILES_OS="macos"
    DOTFILES_DISTRO="macos"
    export DOTFILES_OS DOTFILES_DISTRO
    if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
      printf '%s\n' "$DOTFILES_DISTRO"
    fi
    if [[ "${BASH_SOURCE[0]}" != "$0" ]]; then return 0; else exit 0; fi
    ;;
  Linux) DOTFILES_OS="linux" ;;
  *)
    echo "Unsupported operating system: $(uname -s)" >&2
    if [[ "${BASH_SOURCE[0]}" != "$0" ]]; then return 1; else exit 1; fi
    ;;
esac

if [[ ! -r /etc/os-release ]]; then
  echo "Cannot detect Linux distribution: /etc/os-release is missing." >&2
  if [[ "${BASH_SOURCE[0]}" != "$0" ]]; then return 1; else exit 1; fi
fi

# shellcheck disable=SC1091
source /etc/os-release

case "${ID:-}" in
  debian|ubuntu|kali|arch|fedora|almalinux) DOTFILES_DISTRO="$ID" ;;
  opensuse-tumbleweed|opensuse*) DOTFILES_DISTRO="opensuse-tumbleweed" ;;
  *)
    echo "Unsupported distro: ${ID:-unknown}" >&2
    if [[ "${BASH_SOURCE[0]}" != "$0" ]]; then return 1; else exit 1; fi
    ;;
esac

export DOTFILES_OS DOTFILES_DISTRO

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  printf '%s\n' "$DOTFILES_DISTRO"
fi
