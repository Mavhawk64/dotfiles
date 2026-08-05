#!/usr/bin/env bash
set -Eeuo pipefail

usage() {
  echo "Usage: install/60-ssh.sh [--github-key PATH]"
}

github_key=""
while (( $# > 0 )); do
  case "$1" in
    --github-key)
      [[ $# -ge 2 ]] || { usage >&2; exit 2; }
      github_key="$2"
      shift
      ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
  shift
done

install -d -m 0700 "$HOME/.ssh"

if [[ -n "$github_key" ]]; then
  [[ -f "$github_key" ]] || { echo "SSH key not found: $github_key" >&2; exit 1; }
  install -m 0600 "$github_key" "$HOME/.ssh/id_ed25519"
  if [[ -f "$github_key.pub" ]]; then
    install -m 0644 "$github_key.pub" "$HOME/.ssh/id_ed25519.pub"
  fi
fi

config="$HOME/.ssh/config"
if [[ ! -e "$config" ]]; then
  install -m 0600 /dev/null "$config"
fi
if ! grep -q '^Host github\.com$' "$config"; then
  printf '\nHost github.com\n  HostName github.com\n  User git\n  IdentityFile ~/.ssh/id_ed25519\n  IdentitiesOnly yes\n' >> "$config"
fi
chmod 0600 "$config"
echo "SSH configuration is ready."
