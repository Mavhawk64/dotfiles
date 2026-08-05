#!/usr/bin/env bash
set -Eeuo pipefail
[[ ${EUID:-$(id -u)} -eq 0 ]] || { echo 'Run as root.' >&2; exit 1; }
username=${1:-maverick}
pacman -Syu --needed --noconfirm sudo zsh git curl ca-certificates neovim
id "$username" >/dev/null 2>&1 || useradd -m -G wheel -s /bin/zsh "$username"
usermod -aG wheel "$username"
install -d -m 0750 /etc/sudoers.d
printf '%%wheel ALL=(ALL:ALL) ALL\n' > /etc/sudoers.d/wheel
chmod 0440 /etc/sudoers.d/wheel
visudo -cf /etc/sudoers
passwd "$username"
cat > /etc/wsl.conf <<CFG
[user]
default=$username

[boot]
systemd=true
CFG
echo "Exit, then run in PowerShell: wsl --terminate archlinux"
