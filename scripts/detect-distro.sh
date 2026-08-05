#!/usr/bin/env bash
set -Eeuo pipefail

if [[ ! -r /etc/os-release ]]; then
  echo "Cannot detect Linux distribution: /etc/os-release is missing." >&2
  return 1 2>/dev/null || exit 1
fi

# shellcheck disable=SC1091
source /etc/os-release

case "${ID:-}" in
  debian|ubuntu|kali|arch|fedora|almalinux) DOTFILES_DISTRO="$ID" ;;
  opensuse-tumbleweed|opensuse*) DOTFILES_DISTRO="opensuse-tumbleweed" ;;
  *)
    echo "Unsupported distro: ${ID:-unknown}" >&2
    return 1 2>/dev/null || exit 1
    ;;
esac

export DOTFILES_DISTRO

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  printf '%s\n' "$DOTFILES_DISTRO"
fi
