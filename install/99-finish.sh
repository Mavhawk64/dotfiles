#!/usr/bin/env bash
set -Eeuo pipefail

select_registered_zsh() {
  local detected_path shell_path
  detected_path="$(command -v zsh)"

  if [[ -r /etc/shells ]] && grep -Fxq "$detected_path" /etc/shells; then
    printf '%s\n' "$detected_path"
    return
  fi

  if [[ -r /etc/shells ]]; then
    while IFS= read -r shell_path; do
      if [[ "$shell_path" == */zsh && -x "$shell_path" ]]; then
        printf '%s\n' "$shell_path"
        return
      fi
    done < /etc/shells
  fi

  printf '%s\n' "$detected_path"
}

current_user="${USER:-$(id -un)}"
zsh_path="$(select_registered_zsh)"
if [[ "$(uname -s)" == Darwin ]]; then
  current_login_shell="$(dscl . -read "/Users/$current_user" UserShell 2>/dev/null | awk '{print $2}')"
else
  current_login_shell="$(getent passwd "$current_user" | cut -d: -f7)"
fi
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
if [[ "$login_shell_changed" == true && "$(uname -s)" == Linux ]]; then
  echo "The login shell changed. Terminate this WSL distro and reopen it."
fi
