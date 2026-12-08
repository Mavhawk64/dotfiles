# Maverick Dotfiles 2.0

A repeatable workstation bootstrap for Linux/WSL and macOS. It installs native build dependencies where needed, Homebrew packages, language tooling, AI CLIs, Kubernetes tools, Git configuration, and the existing Oh My Zsh + Powerlevel10k environment.

## Supported distributions

- Debian (primary)
- Ubuntu
- Kali Linux
- Arch Linux
- Fedora
- AlmaLinux 10
- openSUSE Tumbleweed
- macOS

## Installation

Run the bootstrap as your normal user, not root:

```bash
git clone git@github.com:Mavhawk64/dotfiles.git ~/dotfiles
cd ~/dotfiles
./bootstrap.sh
exec zsh
```

The scripts are safe to rerun. Existing managed files are backed up before the first symlink is created, and already-correct symlinks are left alone. If `chsh` changes the login shell, terminate the WSL distribution from PowerShell and reopen it.

For a new Arch WSL instance that does not yet have a normal sudo-enabled user, run `scripts/setup-arch-user.sh maverick` as root first.

### macOS

Install Apple's Command Line Tools first if they are not already present, then run the bootstrap as your normal user:

```bash
xcode-select --install
git clone git@github.com:Mavhawk64/dotfiles.git ~/dotfiles
cd ~/dotfiles
./bootstrap.sh
exec zsh
```

On macOS, bootstrap skips the Linux native-package stage. It installs Homebrew when needed (using the standard `/opt/homebrew` or `/usr/local` location) and installs packages from the existing [`Brewfile`](Brewfile). The scripts are safe to rerun; Homebrew Bundle reconciles the declared packages without maintaining a second macOS package list.

## What gets installed

Native package managers install the compiler toolchain and baseline utilities needed to bootstrap the machine. Most user-facing tools live in the [`Brewfile`](Brewfile), including:

- Utilities: bat, eza, fd, ripgrep, fzf, zoxide, tree, jq, and yq
- Git: GitHub CLI, lazygit, Git LFS, delta, and tig
- Development: just, uv, Ninja, direnv, hyperfine, tokei, shellcheck, yamllint, Terraform, and Ansible
- Languages: Go, Node.js, Python 3.14, Python 3.12, Tkinter for both Python versions, and Juliaup with the current Julia release
- Kubernetes: kubectl, Helm, and k9s
- Terminal and system tools: atuin, dust, duf, procs, sd, rlwrap, btop, fastfetch, tmux, and bbrew
- Networking: nmap
- Media and OCR: FFmpeg, ImageMagick, yt-dlp, and Tesseract

The language installer adds rustup, configures Homebrew-managed Juliaup with the current Julia release, then installs cargo-watch, bacon, cargo-nextest, and cargo-update for every workstation.

The AI module installs or updates Codex CLI, Claude Code, Google's Antigravity CLI (`agy`), Devin CLI, unified Grok Build / Cursor CLI (`grok`), and OpenCode 2 (`opencode` / `opencode2`, supporting OpenCode Go). Each tool still requires its own authentication after installation. Devin authentication is deliberately deferred until you run `devin`. Antigravity is installed with Google's official `https://antigravity.google/cli/install.sh` bootstrapper.

## Zsh and local overrides

The existing prompt behavior is preserved: Debian has no distro badge, while Arch, Ubuntu, Fedora, Kali, AlmaLinux, and openSUSE show an icon-only Nerd Font badge. Configure Windows Terminal with a Nerd Font such as MesloLGS NF.

Machine-specific shell settings belong in `~/.config/zsh/local.zsh`. Bootstrap creates it from `zsh/local.zsh.example` once and never overwrites it.

The repository manages `~/.gitconfig` but contains no personal commit identity. Bootstrap asks for your Git name and email before installing packages and saves them in `~/.gitconfig.local`; the managed config includes that file automatically. On reruns, you can keep or replace an existing identity. If you previously inherited the repository author's identity through the old managed configuration, enter your own details when prompted. Existing per-machine Git settings are preserved in the local file.

For non-interactive installations, provide `DOTFILES_GIT_NAME` and `DOTFILES_GIT_EMAIL` as environment variables if no valid local identity exists. GitHub's noreply email is supported. These settings control commit authorship, not GitHub authentication.

To keep a machine's existing Zsh and Oh My Zsh setup completely untouched while still running the rest of the bootstrap, use:

```bash
./bootstrap.sh --preserve-zsh
```

This still installs packages and manages `~/.gitconfig`, but it does not clone or update Oh My Zsh and does not create, replace, or back up any Zsh configuration files.

## Optional SSH setup

SSH setup never runs unless explicitly requested. To create `~/.ssh/config` with a GitHub host entry:

```bash
./bootstrap.sh --with-ssh
```

To also copy a private key and its adjacent `.pub` file:

```bash
./bootstrap.sh --ssh-key /mnt/c/path/to/id_ed25519
```

The source key is copied to `~/.ssh/id_ed25519` with restrictive permissions. Review the source path carefully before running this command.

## Updating one distribution

Run:

```bash
~/dotfiles/scripts/update-all.sh
```

The updater detects the distribution and only invokes update mechanisms that are installed. It covers native packages, Homebrew, rustup, supported Cargo updates, uv, global npm packages, GitHub CLI extensions, juliaup, and Grok Build. A missing optional tool is skipped; an actual update failure is reported after the remaining update mechanisms run.

## Updating every WSL distribution

From PowerShell:

```powershell
& "$HOME\dotfiles\scripts\bootstrap-all.ps1"
```

The PowerShell script enumerates WSL distributions, runs `~/dotfiles/scripts/update-all.sh` inside each, and prints success or failure per distribution. The repository must be cloned at `~/dotfiles` inside each distribution.

## Repository structure

`bootstrap.sh` is intentionally a small orchestrator. Distribution detection lives in `scripts/detect-distro.sh`; installation stages live in `install/`; cross-machine updates live in `scripts/`; and tracked Git and Zsh configuration remain in their respective directories.
