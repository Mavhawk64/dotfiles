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

if command -v juliaup >/dev/null 2>&1; then
  juliaup self update
  juliaup update
else
  curl --proto '=https' --tlsv1.2 --fail --silent --show-error \
    https://install.julialang.org | sh -s -- --yes
fi

for command_name in uv node go; do
  command -v "$command_name" >/dev/null 2>&1 || {
    echo "$command_name was not installed by Homebrew." >&2
    exit 1
  }
done

if [[ "${INSTALL_CARGO_TOOLS:-0}" == 1 ]]; then
  # shellcheck disable=SC1091
  [[ -r "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"
  cargo install --locked cargo-watch bacon cargo-nextest cargo-update
fi
