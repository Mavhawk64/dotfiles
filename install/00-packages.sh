#!/usr/bin/env bash
set -Eeuo pipefail

repo_dir="${DOTFILES_DIR:-$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)}"
# shellcheck source=../scripts/detect-distro.sh
source "$repo_dir/scripts/detect-distro.sh"

if [[ "$DOTFILES_OS" == macos ]]; then
  echo "Native package setup is not needed on macOS; packages are managed by Homebrew."
  exit 0
fi

if ! command -v sudo >/dev/null 2>&1; then
  echo "sudo is required to install native packages." >&2
  exit 1
fi

common=(git curl wget zsh ca-certificates unzip zip tar gzip bzip2 gawk make cmake pkg-config)

case "$DOTFILES_DISTRO" in
  debian|ubuntu|kali)
    sudo apt-get update
    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
      "${common[@]}" openssh-client xz-utils gcc g++ build-essential libssl-dev
    ;;
  arch)
    sudo pacman -Syu --needed --noconfirm \
      "${common[@]}" base-devel openssh xz gcc openssl
    if ! locale -a 2>/dev/null | grep -qi '^en_US\.utf8$'; then
      sudo sed -i \
        's/^#[[:space:]]*\(en_US\.UTF-8[[:space:]]\+UTF-8\)/\1/' \
        /etc/locale.gen
      sudo locale-gen
    fi
    ;;
  fedora)
    sudo dnf install -y \
      "${common[@]}" openssh-clients xz gcc gcc-c++ openssl-devel
    ;;
  almalinux)
    sudo dnf install -y epel-release
    sudo dnf makecache --refresh
    sudo dnf install -y \
      "${common[@]}" openssh-clients xz gcc gcc-c++ openssl-devel
    ;;
  opensuse-tumbleweed)
    opensuse_packages=()
    for package in "${common[@]}"; do
      # Tumbleweed may provide this command through busybox-gzip, which
      # conflicts with the separate GNU gzip package.
      if [[ "$package" != gzip ]] || ! command -v gzip >/dev/null 2>&1; then
        opensuse_packages+=("$package")
      fi
    done
    sudo zypper --non-interactive refresh
    sudo zypper --non-interactive install \
      "${opensuse_packages[@]}" openssh xz gcc gcc-c++ libopenssl-devel
    ;;
esac
