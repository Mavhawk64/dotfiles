#!/usr/bin/env bash
set -Eeuo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
export DOTFILES_DIR="$repo_dir"
export PATH="$HOME/.local/bin:$HOME/bin:$PATH"

if [[ ${EUID:-$(id -u)} -eq 0 ]]; then
  echo "Run as your normal user, not root." >&2
  exit 1
fi

run_ssh=false
preserve_zsh=false
ssh_args=()
while (( $# > 0 )); do
  case "$1" in
    --with-ssh) run_ssh=true ;;
    --preserve-zsh) preserve_zsh=true ;;
    --ssh-key)
      [[ $# -ge 2 ]] || { echo "--ssh-key requires a path" >&2; exit 2; }
      run_ssh=true
      ssh_args=(--github-key "$2")
      shift
      ;;
    -h|--help)
      echo "Usage: ./bootstrap.sh [--preserve-zsh] [--with-ssh] [--ssh-key PATH]"
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      echo "Usage: ./bootstrap.sh [--preserve-zsh] [--with-ssh] [--ssh-key PATH]" >&2
      exit 2
      ;;
  esac
  shift
done

source "$repo_dir/scripts/detect-distro.sh"
# shellcheck source=scripts/configure-git-identity.sh
source "$repo_dir/scripts/configure-git-identity.sh"
configure_git_identity "$repo_dir"
export DOTFILES_GIT_IDENTITY_CONFIGURED=1

steps=(
  00-packages.sh
  10-brew.sh
  30-languages.sh
  20-ai.sh
  40-kubernetes.sh
  50-devtools.sh
  70-dotfiles.sh
)

for step in "${steps[@]}"; do
  printf '\n==> Running %s\n' "$step"
  if [[ "$step" == 70-dotfiles.sh && "$preserve_zsh" == true ]]; then
    "$repo_dir/install/$step" --preserve-zsh
  else
    "$repo_dir/install/$step"
  fi
  if [[ "$step" == 10-brew.sh ]] && ! command -v brew >/dev/null 2>&1; then
    for brew_path in \
      /opt/homebrew/bin/brew \
      /usr/local/bin/brew \
      /home/linuxbrew/.linuxbrew/bin/brew \
      "$HOME/.linuxbrew/bin/brew"; do
      if [[ -x "$brew_path" ]]; then
        eval "$("$brew_path" shellenv)"
        break
      fi
    done
  fi
done

if [[ "$run_ssh" == true ]]; then
  printf '\n==> Running optional SSH setup\n'
  "$repo_dir/install/60-ssh.sh" "${ssh_args[@]}"
fi

printf '\n==> Running 99-finish.sh\n'
"$repo_dir/install/99-finish.sh"
