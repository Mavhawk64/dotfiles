#!/usr/bin/env bash
set -Eeuo pipefail

grok_installer=""
claude_installer=""
antigravity_installer=""
devin_installer=""
devin_installer_without_setup=""
cleanup() {
  [[ -z "$grok_installer" ]] || rm -f "$grok_installer"
  [[ -z "$claude_installer" ]] || rm -f "$claude_installer"
  [[ -z "$antigravity_installer" ]] || rm -f "$antigravity_installer"
  [[ -z "$devin_installer" ]] || rm -f "$devin_installer"
  [[ -z "$devin_installer_without_setup" ]] || rm -f "$devin_installer_without_setup"
}
trap cleanup EXIT

repo_dir="${DOTFILES_DIR:-$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)}"
# shellcheck source=../scripts/configure-node-ca.sh
source "$repo_dir/scripts/configure-node-ca.sh"

install_or_update_npm_cli() {
  local command_name="$1" package_name="$2"
  if ! command -v npm >/dev/null 2>&1; then
    echo "npm is required to install $command_name." >&2
    return 1
  fi
  if command -v "$command_name" >/dev/null 2>&1; then
    echo "Updating $command_name..."
  else
    echo "Installing $command_name..."
  fi
  npm install --global "${package_name}@latest"
}

if command -v brew >/dev/null 2>&1 && brew list --cask codex >/dev/null 2>&1; then
  echo "Updating Homebrew-managed codex..."
  brew upgrade --cask codex
else
  install_or_update_npm_cli codex @openai/codex
fi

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
# shellcheck disable=SC2016 # This must match the installer's literal shell expression.
devin_setup_line='"$VERSION_DIR/bin/$COMPILED_BIN_NAME" setup'
if [[ "$(tail -n 1 "$devin_installer")" != "$devin_setup_line" ]]; then
  echo "Devin installer format changed; refusing to remove an unverified command." >&2
  exit 1
fi
devin_installer_without_setup="$(mktemp)"
sed '$d' "$devin_installer" > "$devin_installer_without_setup"
mv "$devin_installer_without_setup" "$devin_installer"
devin_installer_without_setup=""
bash "$devin_installer"

# Grok Build and Cursor now share the unified CLI installer.
if command -v grok >/dev/null 2>&1; then
  echo "Updating Grok Build..."
  grok update --channel unified
elif command -v cursor-agent >/dev/null 2>&1; then
  echo "Updating Cursor to unified Grok Build..."
  cursor-agent update --channel grok
else
  echo "Installing unified Grok Build / Cursor CLI..."
  grok_installer="$(mktemp)"
  curl --fail --silent --show-error --location \
    https://x.ai/cli/unified/install.sh --output "$grok_installer"
  bash "$grok_installer"
fi

# OpenCode 2 provides the CLI used with OpenCode Go; login remains manual.
install_or_update_npm_cli opencode2 @opencode/cli
