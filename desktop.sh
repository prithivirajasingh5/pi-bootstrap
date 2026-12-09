#!/usr/bin/env bash
# desktop — turn the home server's desktop (GNOME: the TV over HDMI, and remote desktop from the
# laptop) on or off. Installed as /usr/local/bin/desktop by bootstrap.sh on machines with a desktop
# (Ubuntu Desktop); a Raspberry Pi OS Lite install has none.
#
#   desktop            same as `desktop status`
#   desktop on         start it now: the TV shows the login screen, remote desktop (RDP) answers
#   desktop off        stop it now (logs out whoever is using it; frees its ~1 GB of RAM)
#   desktop boot-on    start it at every boot from now on
#   desktop boot-off   boot to text mode (a login prompt on the TV), the server default
#
# Why: the server runs everything in Docker and is driven from the phone, so the desktop is only
# needed now and then. Off, it uses no RAM or CPU; `desktop on` brings it back in a few seconds.
set -euo pipefail

# gnome-remote-desktop (remote login over RDP) needs the login screen (gdm) running, and is only
# pulled in at boot when the desktop is, so it is started and stopped with it here.
grd_enabled() { systemctl is-enabled --quiet gnome-remote-desktop.service 2>/dev/null; }

case "${1:-status}" in
  on)
    sudo systemctl start display-manager.service
    if grd_enabled; then sudo systemctl start gnome-remote-desktop.service; fi
    echo "desktop on: the TV shows the login screen$(grd_enabled && echo "; laptop: Remmina -> RDP -> $(hostname)")"
    ;;
  off)
    if grd_enabled; then sudo systemctl stop gnome-remote-desktop.service; fi
    sudo systemctl stop display-manager.service
    echo "desktop off (the TV shows a text login)"
    ;;
  boot-on)  sudo systemctl set-default graphical.target >/dev/null; echo "desktop starts at boot" ;;
  boot-off) sudo systemctl set-default multi-user.target >/dev/null; echo "text mode at boot (desktop on starts it when needed)" ;;
  status)
    now=off; systemctl is-active --quiet display-manager.service && now=on
    boot=off; [ "$(systemctl get-default)" = graphical.target ] && boot=on
    rdp=off; grd_enabled && rdp=on
    echo "desktop: $now now, $boot at boot; remote desktop (RDP): $rdp"
    ;;
  *) sed -n '2,12p' "$0"; exit 2 ;;
esac
