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
        echo "Added $U to group dialout."
    fi
else
    echo "Run this with sudo from your own account, so it can add you to group dialout."
fi

# ---- check list ----
echo
echo "Check:"
ok()  { echo "  OK    $1"; }
bad() { echo "  TODO  $1"; }
[ -x /usr/local/bin/lorachat ] && ok "program /usr/local/bin/lorachat" || bad "program missing"
[ -f /usr/share/applications/lorachat.desktop ] && ok "menu entry" || bad "menu entry missing"
[ -f /etc/udev/rules.d/99-lorachat.rules ] && ok "ModemManager rule" || bad "ModemManager rule missing"
if dpkg -s brltty 2>/dev/null | grep -q '^Status: install ok installed'; then
    bad "brltty still installed (Heltec port may vanish): sudo apt remove brltty"
else
    ok "brltty not installed"
fi
if [ -n "$U" ] && [ "$U" != root ]; then
    if getent group dialout | cut -d: -f4 | tr ',' '\n' | grep -qx "$U"; then
        ok "$U is in group dialout"
    else
        bad "$U is not in group dialout"
    fi
fi
found=
for p in /dev/ttyACM* /dev/ttyUSB*; do
    [ -e "$p" ] || continue
    found=1
    g=$(stat -c %G "$p"); m=$(stat -c %a "$p")
    [ "$g" = dialout ] && ok "radio port $p (group $g, mode $m)" || bad "$p belongs to group $g, not dialout"
done
[ -n "$found" ] || echo "  --    no radio plugged in now (fine)"
# Is dialout already active in the shell that ran sudo? Walk up to the first
# process that is not root's.
pp=$PPID
while [ "$pp" -gt 1 ] && [ "$(ps -o uid= -p "$pp" | tr -d ' ')" = 0 ]; do
    pp=$(ps -o ppid= -p "$pp" | tr -d ' ')
done
if [ -n "$U" ] && [ "$U" != root ] && [ "$pp" -gt 1 ] && ! ps -o supgrp= -p "$pp" | grep -qw dialout; then
    echo
    echo ">>> LOG OUT AND LOG IN AGAIN so that group dialout is active, then start lorachat. <<<"
fi

echo
echo "Start it from the menu (lorachat) or type:  lorachat"
