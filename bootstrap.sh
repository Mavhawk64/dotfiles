#!/usr/bin/env bash
set -Eeuo pipefail
if [[ ${EUID:-$(id -u)} -eq 0 ]]; then echo "Run as your normal user, not root." >&2; exit 1; fi
SUDO=(); command -v sudo >/dev/null 2>&1 && SUDO=(sudo)
. /etc/os-release
case "${ID:-}" in
  debian|ubuntu|kali) "${SUDO[@]}" apt-get update; "${SUDO[@]}" apt-get install -y zsh git curl ca-certificates neovim ripgrep fd-find fzf jq unzip ;;
  arch) "${SUDO[@]}" pacman -Syu --needed --noconfirm zsh git curl ca-certificates neovim ripgrep fd fzf jq unzip ;;
  fedora|almalinux|rhel|centos) "${SUDO[@]}" dnf install -y zsh git curl ca-certificates neovim ripgrep fd-find fzf jq unzip ;;
  opensuse*|sles) "${SUDO[@]}" zypper --non-interactive install zsh git curl ca-certificates neovim ripgrep fd fzf jq unzip ;;
  *) echo "Unsupported distro: ${ID:-unknown}" >&2; exit 1 ;;
esac
clone_or_update(){ if [[ -d "$2/.git" ]]; then git -C "$2" pull --ff-only; else git clone --depth=1 "$1" "$2"; fi; }
backup_link(){ if [[ -e "$2" && ! -L "$2" ]]; then mv "$2" "$2.backup.$(date +%Y%m%d-%H%M%S)"; else rm -f "$2"; fi; ln -s "$1" "$2"; }
clone_or_update https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
clone_or_update https://github.com/romkatv/powerlevel10k.git "$HOME/.oh-my-zsh/custom/themes/powerlevel10k"
clone_or_update https://github.com/zsh-users/zsh-autosuggestions "$HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions"
clone_or_update https://github.com/zsh-users/zsh-syntax-highlighting.git "$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting"
repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
mkdir -p "$HOME/.config/zsh"
backup_link "$repo_dir/git/.gitconfig" "$HOME/.gitconfig"
backup_link "$repo_dir/zsh/.zshrc" "$HOME/.zshrc"
backup_link "$repo_dir/zsh/.p10k.zsh" "$HOME/.p10k.zsh"
backup_link "$repo_dir/zsh/distro.zsh" "$HOME/.config/zsh/distro.zsh"
backup_link "$repo_dir/zsh/aliases.zsh" "$HOME/.config/zsh/aliases.zsh"
[[ -e "$HOME/.config/zsh/local.zsh" ]] || cp "$repo_dir/zsh/local.zsh.example" "$HOME/.config/zsh/local.zsh"
zsh_path=$(command -v zsh)
[[ "${SHELL:-}" == "$zsh_path" ]] || chsh -s "$zsh_path" || true
echo "Installed. Run: exec zsh"
