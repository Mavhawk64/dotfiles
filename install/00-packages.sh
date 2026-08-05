#!/usr/bin/env bash
set -Eeuo pipefail

repo_dir="${DOTFILES_DIR:-$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)}"
# shellcheck source=../scripts/detect-distro.sh
source "$repo_dir/scripts/detect-distro.sh"

if ! command -v sudo >/dev/null 2>&1; then
  echo "sudo is required to install native packages." >&2
  exit 1
fi

common=(git curl wget zsh ca-certificates unzip zip tar gzip bzip2 make cmake pkg-config)

case "$DOTFILES_DISTRO" in
  debian|ubuntu|kali)
    sudo apt-get update
    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
      "${common[@]}" openssh-client xz-utils gcc g++ build-essential
    ;;
  arch)
    sudo pacman -Syu --needed --noconfirm \
      "${common[@]}" openssh xz gcc
    ;;
  fedora)
    sudo dnf install -y \
      "${common[@]}" openssh-clients xz gcc gcc-c++
    ;;
  almalinux)
    sudo dnf install -y epel-release
    sudo dnf makecache --refresh
    sudo dnf install -y \
      "${common[@]}" openssh-clients xz gcc gcc-c++
    ;;
  opensuse-tumbleweed)
    sudo zypper --non-interactive refresh
    sudo zypper --non-interactive install \
      "${common[@]}" openssh xz gcc gcc-c++
    ;;
esac
