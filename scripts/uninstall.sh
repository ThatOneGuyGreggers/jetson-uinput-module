#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail

kernel_release="$(uname -r)"

printf 'Removing the Jetson uinput module for %s...\n' "${kernel_release}"
sudo -v

if lsmod | grep -q '^uinput '; then
  sudo modprobe --remove uinput || {
    printf 'error: uinput is in use; stop Sunshine and other users, then retry\n' >&2
    exit 1
  }
fi

sudo rm -f "/lib/modules/${kernel_release}/updates/uinput.ko"
sudo rm -f "/etc/modules-load.d/uinput.conf"
sudo rm -f "/etc/udev/rules.d/70-uinput-access.rules"
sudo depmod -a "${kernel_release}"
sudo udevadm control --reload-rules

printf 'Module removed. Existing input-group membership was left unchanged.\n'
