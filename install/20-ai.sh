#!/usr/bin/env bash
set -Eeuo pipefail

claude_installer=""
antigravity_installer=""
devin_installer=""
cleanup() {
  [[ -z "$claude_installer" ]] || rm -f "$claude_installer"
  [[ -z "$antigravity_installer" ]] || rm -f "$antigravity_installer"
  [[ -z "$devin_installer" ]] || rm -f "$devin_installer"
}
trap cleanup EXIT

repo_dir="${DOTFILES_DIR:-$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)}"
# shellcheck source=../scripts/configure-node-ca.sh
source "$repo_dir/scripts/configure-node-ca.sh"

if ! command -v npm >/dev/null 2>&1; then
  echo "npm is required for the Codex CLI." >&2
  exit 1
fi

install_or_update_npm_cli() {
  local command_name="$1" package_name="$2"
  if command -v "$command_name" >/dev/null 2>&1; then
    echo "Updating $command_name..."
  else
    echo "Installing $command_name..."
  fi
  npm install --global "${package_name}@latest"
}

install_or_update_npm_cli codex @openai/codex

agy_command="$(command -v agy || true)"
if [[ -z "$agy_command" && -x "$HOME/.local/bin/agy" ]]; then
  agy_command="$HOME/.local/bin/agy"
fi
if [[ -n "$agy_command" ]]; then
  echo "Updating Antigravity CLI..."
  "$agy_command" update
else
  echo "Installing Antigravity CLI..."
  antigravity_installer="$(mktemp)"
  curl --fail --silent --show-error --location \
    https://antigravity.google/cli/install.sh --output "$antigravity_installer"
  bash "$antigravity_installer"
fi

if command -v claude >/dev/null 2>&1; then
  echo "Updating claude..."
  claude update
else
  echo "Installing claude..."
  claude_installer="$(mktemp)"
  curl --fail --silent --show-error --location https://claude.ai/install.sh --output "$claude_installer"
  bash "$claude_installer"
fi

if command -v devin >/dev/null 2>&1; then
  echo "Updating devin..."
else
  echo "Installing devin..."
fi
devin_installer="$(mktemp)"
curl --fail --silent --show-error --location https://cli.devin.ai/install.sh --output "$devin_installer"
# Devin's official installer ends by launching interactive setup. Bootstrap
# installs the binary only; authentication is deferred until `devin` is run.
devin_setup_line='"$VERSION_DIR/bin/$COMPILED_BIN_NAME" setup'
if [[ "$(tail -n 1 "$devin_installer")" != "$devin_setup_line" ]]; then
  echo "Devin installer format changed; refusing to remove an unverified command." >&2
  exit 1
fi
sed -i '$d' "$devin_installer"
bash "$devin_installer"
