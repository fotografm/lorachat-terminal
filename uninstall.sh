#!/bin/bash
# uninstall.sh - remove what install.sh installed.
#   sudo ./uninstall.sh
# Leaves alone: your dialout group membership, and brltty stays removed
# (reinstall with: sudo apt install brltty).
set -eu
if [ "$(id -u)" != 0 ]; then echo "Run with sudo:  sudo ./uninstall.sh"; exit 1; fi
rm -f /usr/local/bin/lorachat /usr/share/applications/lorachat.desktop \
      /usr/share/pixmaps/lorachat.png /etc/udev/rules.d/99-lorachat.rules
udevadm control --reload-rules
command -v update-desktop-database >/dev/null && update-desktop-database -q /usr/share/applications || true
echo "lorachat removed."
