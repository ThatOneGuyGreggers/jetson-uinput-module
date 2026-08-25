#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
kernel_release="$(uname -r)"
module="${repo_root}/dist/${kernel_release}/uinput.ko"
target_user="${UINPUT_USER:-$(id -un)}"

die() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

[[ "${EUID}" -ne 0 ]] || die "run this script as your normal user; it invokes sudo when needed"
id "${target_user}" >/dev/null 2>&1 || die "user does not exist: ${target_user}"
command -v sudo >/dev/null || die "sudo is required"

"${repo_root}/scripts/build.sh"

sudo -v
sudo groupadd --force input
sudo install -m 0644 "${module}" "/lib/modules/${kernel_release}/updates/uinput.ko"
sudo install -m 0644 "${repo_root}/config/uinput.conf" "/etc/modules-load.d/uinput.conf"
sudo install -m 0644 "${repo_root}/config/70-uinput-access.rules" "/etc/udev/rules.d/70-uinput-access.rules"
sudo usermod -aG input "${target_user}"
sudo depmod -a "${kernel_release}"
sudo udevadm control --reload-rules
sudo modprobe uinput
sudo udevadm trigger --action=add "/sys/class/misc/uinput"

"${repo_root}/scripts/verify.sh"

printf '\nInstallation complete. Log out and back in to refresh input-group membership.\n'
