#!/usr/bin/env bash
set -Eeuo pipefail

zsh_path="$(command -v zsh)"
current_login_shell="$(getent passwd "$USER" | cut -d: -f7)"
login_shell_changed=false

if [[ "$current_login_shell" != "$zsh_path" ]]; then
  if chsh -s "$zsh_path"; then
    login_shell_changed=true
  else
    echo "Could not change the login shell automatically; run: chsh -s $zsh_path" >&2
  fi
fi

printf '\nBootstrap complete.\n'
echo "Run: exec zsh"
if [[ "$login_shell_changed" == true ]]; then
  echo "The login shell changed. Terminate this WSL distro and reopen it."
fi
