#!/usr/bin/env bash
set -Eeuo pipefail

repo_dir="${DOTFILES_DIR:-$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)}"

usage() {
  echo "Usage: install/70-dotfiles.sh [--preserve-zsh]"
}

preserve_zsh=false
while (( $# > 0 )); do
  case "$1" in
    --preserve-zsh) preserve_zsh=true ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
  shift
done

clone_or_update() {
  local repository_url="$1" destination="$2"
  if [[ -d "$destination/.git" ]]; then
    git -C "$destination" pull --ff-only
  else
    git clone --depth=1 "$repository_url" "$destination"
  fi
}

backup_link() {
  local source_path="$1" target_path="$2"
  mkdir -p "$(dirname "$target_path")"
  if [[ -L "$target_path" && "$target_path" -ef "$source_path" ]]; then
    return
  fi
  if [[ -e "$target_path" || -L "$target_path" ]]; then
    mv "$target_path" "$target_path.backup.$(date +%Y%m%d-%H%M%S)"
  fi
  ln -s "$source_path" "$target_path"
}

if [[ "${DOTFILES_GIT_IDENTITY_CONFIGURED:-0}" != 1 ]]; then
  # shellcheck source=../scripts/configure-git-identity.sh
  source "$repo_dir/scripts/configure-git-identity.sh"
  configure_git_identity "$repo_dir"
fi
backup_link "$repo_dir/git/.gitconfig" "$HOME/.gitconfig"

if [[ "$preserve_zsh" == true ]]; then
  echo "Preserving the existing Zsh and Oh My Zsh configuration."
else
  clone_or_update https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
  clone_or_update https://github.com/romkatv/powerlevel10k.git "$HOME/.oh-my-zsh/custom/themes/powerlevel10k"
  clone_or_update https://github.com/zsh-users/zsh-autosuggestions "$HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions"
  clone_or_update https://github.com/zsh-users/zsh-syntax-highlighting.git "$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting"

  backup_link "$repo_dir/zsh/.zshrc" "$HOME/.zshrc"
  backup_link "$repo_dir/zsh/.p10k.zsh" "$HOME/.p10k.zsh"
  backup_link "$repo_dir/zsh/distro.zsh" "$HOME/.config/zsh/distro.zsh"
  backup_link "$repo_dir/zsh/aliases.zsh" "$HOME/.config/zsh/aliases.zsh"

  if [[ ! -e "$HOME/.config/zsh/local.zsh" ]]; then
    cp "$repo_dir/zsh/local.zsh.example" "$HOME/.config/zsh/local.zsh"
  fi
fi
