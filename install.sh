#!/bin/bash
# install.sh - install the lorachat terminal on Linux Mint / Ubuntu / Debian.
#   sudo ./install.sh
# Installs:
#   /usr/local/bin/lorachat                    the terminal program
#   /usr/share/applications/lorachat.desktop   menu entry (opens a terminal)
#   /usr/share/pixmaps/lorachat.png            its icon
#   /etc/udev/rules.d/99-lorachat.rules        keeps ModemManager off the radios
# and also:
#   adds you to group dialout (needed to open the radio's serial port)
#   removes brltty (it grabs the Heltec's CP2102 serial port), only if nothing
#   else would be removed with it
set -eu
cd "$(dirname "$0")"
if [ "$(id -u)" != 0 ]; then echo "Run with sudo:  sudo ./install.sh"; exit 1; fi
U="${SUDO_USER:-}"

command -v python3 >/dev/null || { apt-get update -q; apt-get install -y -q python3; }

install -m 755 lorachat /usr/local/bin/lorachat
install -m 644 lorachat.desktop /usr/share/applications/lorachat.desktop
install -m 644 lorachat.png /usr/share/pixmaps/lorachat.png
install -m 644 99-lorachat.rules /etc/udev/rules.d/99-lorachat.rules
udevadm control --reload-rules
udevadm trigger --subsystem-match=tty || true
command -v update-desktop-database >/dev/null && update-desktop-database -q /usr/share/applications || true
echo "Installed lorachat, its menu entry and the ModemManager rule."

# brltty (Braille displays) claims CP2102 adapters: the Heltec's /dev/ttyUSB0
# would appear and vanish again.
if dpkg -s brltty >/dev/null 2>&1 && dpkg -s brltty | grep -q '^Status: install ok installed'; then
    other=$(apt-get -s remove brltty | awk '/^Remv /{print $2}' | grep -vx brltty || true)
    if [ -z "$other" ]; then
        apt-get remove -y -q brltty
        echo "Removed brltty (reinstall with: sudo apt install brltty)."
    else
        echo "NOT removing brltty: apt would also remove: $other"
        echo "If the Heltec's /dev/ttyUSB0 keeps disappearing, remove brltty by hand."
    fi
fi

if [ -n "$U" ] && [ "$U" != root ]; then
    if id -nG "$U" | tr ' ' '\n' | grep -qx dialout; then
        echo "$U is already in group dialout."
    else
        usermod -aG dialout "$U"
        echo
        echo ">>> Added $U to group dialout. LOG OUT AND LOG IN AGAIN before using lorachat. <<<"
    fi
else
    echo "Run this with sudo from your own account, so it can add you to group dialout."
fi

echo
echo "Start it from the menu (lorachat) or type:  lorachat"
