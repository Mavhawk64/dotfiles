#!/usr/bin/env bash
# Source this helper before replacing the user's global Git configuration.
configure_git_identity() {
  local repo_dir="$1" identity_file="$HOME/.gitconfig.local"
  local name="" email="" answer=""
  if ! command -v git >/dev/null 2>&1; then
    echo "Git is required to configure your commit identity." >&2
    return 1
  fi
  if [[ -f "$identity_file" ]]; then
    name="$(git config --file "$identity_file" --get user.name || true)"
    email="$(git config --file "$identity_file" --get user.email || true)"
  fi
  # Never use the old shared identity as a default on an already-managed machine.
  if [[ ! "$HOME/.gitconfig" -ef "$repo_dir/git/.gitconfig" ]]; then
    [[ -n "$name" ]] || name="$(git config --global --get user.name || true)"
    [[ -n "$email" ]] || email="$(git config --global --get user.email || true)"
  fi

  printf '\n==> Git commit identity\n'
  if [[ -t 0 ]]; then
    if [[ -n "$name" && -n "$email" ]]; then
      printf 'Existing identity: %s <%s>\n' "$name" "$email"
      read -r -p 'Keep this identity? [Y/n] ' answer || return 1
      case "$answer" in
        ""|y|Y|yes|Yes|YES) ;;
        *) name=""; email="" ;;
      esac
    fi
    while [[ -z "${name//[[:space:]]/}" ]]; do
      read -r -p 'Git full name: ' name || return 1
    done
    while [[ ! "$email" =~ ^[^[:space:]@]+@[^[:space:]@]+$ ]]; do
      read -r -p 'Git email address (GitHub noreply is OK): ' email || return 1
    done
  else
    name="${DOTFILES_GIT_NAME:-$name}"
    email="${DOTFILES_GIT_EMAIL:-$email}"
    if [[ -z "${name//[[:space:]]/}" || ! "$email" =~ ^[^[:space:]@]+@[^[:space:]@]+$ ]]; then
      echo "Set DOTFILES_GIT_NAME and DOTFILES_GIT_EMAIL for non-interactive installation." >&2
      return 1
    fi
  fi

  # Keep personal data outside the repository. Refuse symlinks that might
  # redirect identity writes into tracked files.
  if [[ -L "$identity_file" ]]; then
    echo "Refusing to write Git identity through symlink: $identity_file" >&2
    return 1
  fi
  (umask 077; touch "$identity_file")
  git config --file "$identity_file" --replace-all user.name "$name"
  git config --file "$identity_file" --replace-all user.email "$email"
  echo "Git identity saved to $identity_file"
}
