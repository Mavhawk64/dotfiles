# Maverick's cross-distro WSL dotfiles

Portable Oh My Zsh + Powerlevel10k configuration for Debian, Ubuntu, Kali, Arch, Fedora, AlmaLinux, and openSUSE Tumbleweed.

## Current Arch setup
Run `scripts/setup-arch-user.sh maverick` as root. Then exit and run `wsl --terminate archlinux` in PowerShell.

## Install
Place the repository at `~/dotfiles`, then run:

```bash
cd ~/dotfiles
./bootstrap.sh
exec zsh
```

Machine-specific paths belong in `~/.config/zsh/local.zsh`. The prompt uses a custom Powerlevel10k distro segment. Configure Windows Terminal with a Nerd Font such as MesloLGS NF.
