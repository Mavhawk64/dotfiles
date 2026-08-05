#!/usr/bin/env bash
set -Eeuo pipefail

if command -v rustup >/dev/null 2>&1; then
  rustup update
else
  rustup_installer="$(mktemp)"
  trap 'rm -f "$rustup_installer"' EXIT
  curl --proto '=https' --tlsv1.2 --fail --silent --show-error \
    https://sh.rustup.rs --output "$rustup_installer"
  sh "$rustup_installer" -y --no-modify-path
fi

for command_name in uv node go juliaup; do
  command -v "$command_name" >/dev/null 2>&1 || {
    echo "$command_name was not installed by Homebrew." >&2
    exit 1
  }
done

juliaup add release
juliaup default release
juliaup update

# shellcheck disable=SC1091
[[ -r "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"
cargo install --locked cargo-watch bacon cargo-nextest cargo-update
