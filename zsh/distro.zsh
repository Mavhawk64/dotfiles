if [[ -r /etc/os-release ]]; then
  distro_id="$(. /etc/os-release; print -r -- "${ID:-linux}")"
  distro_name="$(. /etc/os-release; print -r -- "${NAME:-Linux}")"
else
  distro_id="linux"
  distro_name="Linux"
fi

case "$distro_id" in
  debian)
    DISTRO_LABEL=''
    DISTRO_ICON=''
    DISTRO_P10K_BG=''
    DISTRO_P10K_FG=''
    ;;

  arch)
    DISTRO_LABEL=''
    DISTRO_ICON='󰣇'
    DISTRO_P10K_BG=4
    DISTRO_P10K_FG=15
    ;;

  ubuntu)
    DISTRO_LABEL=''
    DISTRO_ICON=''
    DISTRO_P10K_BG=166
    DISTRO_P10K_FG=15
    ;;

  fedora)
    DISTRO_LABEL=''
    DISTRO_ICON=''
    DISTRO_P10K_BG=4
    DISTRO_P10K_FG=15
    ;;

  kali)
    DISTRO_LABEL=''
    DISTRO_ICON=''
    DISTRO_P10K_BG=4
    DISTRO_P10K_FG=15
    ;;

  almalinux)
    DISTRO_LABEL=''
    DISTRO_ICON=''
    DISTRO_P10K_BG=2
    DISTRO_P10K_FG=15
    ;;

  opensuse-tumbleweed|opensuse*)
    DISTRO_LABEL=''
    DISTRO_ICON=''
    DISTRO_P10K_BG=2
    DISTRO_P10K_FG=15
    ;;

  *)
    DISTRO_LABEL=''
    DISTRO_ICON=''
    DISTRO_P10K_BG=8
    DISTRO_P10K_FG=15
    ;;
esac

export DISTRO_LABEL DISTRO_ICON DISTRO_P10K_BG DISTRO_P10K_FG
