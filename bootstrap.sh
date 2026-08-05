#!/usr/bin/env bash
set -Eeuo pipefail

if [[ ${EUID:-$(id -u)} -eq 0 ]]; then
  echo "Run as your normal user, not root." >&2
  exit 1
fi

SUDO=()
if command -v sudo >/dev/null 2>&1; then
  SUDO=(sudo)
fi

if [[ ! -r /etc/os-release ]]; then
  echo "Cannot detect Linux distribution: /etc/os-release is missing." >&2
  exit 1
fi

. /etc/os-release

case "${ID:-}" in
  debian|ubuntu|kali)
    "${SUDO[@]}" apt-get update
    "${SUDO[@]}" apt-get install -y \
      zsh \
      git \
      curl \
      ca-certificates \
      neovim \
      ripgrep \
      fd-find \
      fzf \
      jq \
      unzip
    ;;

  arch)
    "${SUDO[@]}" pacman -Syu --needed --noconfirm \
      zsh \
      git \
      curl \
      ca-certificates \
      neovim \
      ripgrep \
      fd \
      fzf \
      jq \
      unzip
    ;;

 fedora)
  "${SUDO[@]}" dnf install -y \
    zsh \
    git \
    curl \
    ca-certificates \
    neovim \
    ripgrep \
    fd-find \
    fzf \
    jq \
    unzip
  ;;

  almalinux|rhel|centos)
    "${SUDO[@]}" dnf install -y \
      zsh \
      git \
      curl \
      ca-certificates \
      neovim \
      ripgrep \
      fd-find \
      fzf \
      jq \
      unzip
    ;;

  opensuse*|sles)
    "${SUDO[@]}" zypper --non-interactive install \
      zsh \
      git \
      curl \
      ca-certificates \
      neovim \
      ripgrep \
      fd \
      fzf \
      jq \
      unzip
    ;;

  *)
    echo "Unsupported distro: ${ID:-unknown}" >&2
    exit 1
    ;;
esac

clone_or_update() {
  local repository_url="$1"
  local destination="$2"

  if [[ -d "$destination/.git" ]]; then
    git -C "$destination" pull --ff-only
  else
    git clone --depth=1 "$repository_url" "$destination"
  fi
}

backup_link() {
  local source_path="$1"
  local target_path="$2"

  mkdir -p "$(dirname "$target_path")"

  if [[ -e "$target_path" && ! -L "$target_path" ]]; then
    mv "$target_path" \
      "$target_path.backup.$(date +%Y%m%d-%H%M%S)"
  else
    rm -f "$target_path"
  fi

  ln -s "$source_path" "$target_path"
}

clone_or_update \
  https://github.com/ohmyzsh/ohmyzsh.git \
  "$HOME/.oh-my-zsh"

clone_or_update \
  https://github.com/romkatv/powerlevel10k.git \
  "$HOME/.oh-my-zsh/custom/themes/powerlevel10k"

clone_or_update \
  https://github.com/zsh-users/zsh-autosuggestions \
  "$HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions"

clone_or_update \
  https://github.com/zsh-users/zsh-syntax-highlighting.git \
  "$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting"

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

mkdir -p "$HOME/.config/zsh"

backup_link \
  "$repo_dir/git/.gitconfig" \
  "$HOME/.gitconfig"

backup_link \
  "$repo_dir/zsh/.zshrc" \
  "$HOME/.zshrc"

backup_link \
  "$repo_dir/zsh/.p10k.zsh" \
  "$HOME/.p10k.zsh"

backup_link \
  "$repo_dir/zsh/distro.zsh" \
  "$HOME/.config/zsh/distro.zsh"

backup_link \
  "$repo_dir/zsh/aliases.zsh" \
  "$HOME/.config/zsh/aliases.zsh"

if [[ ! -e "$HOME/.config/zsh/local.zsh" ]]; then
  cp \
    "$repo_dir/zsh/local.zsh.example" \
    "$HOME/.config/zsh/local.zsh"
fi

zsh_path="$(command -v zsh)"
current_login_shell="$(
  getent passwd "$USER" | cut -d: -f7
)"

if [[ "$current_login_shell" != "$zsh_path" ]]; then
  chsh -s "$zsh_path" || true
fi

echo "Installed."
echo "Run: exec zsh"
echo "If the login shell changed, terminate and reopen the WSL distro."
