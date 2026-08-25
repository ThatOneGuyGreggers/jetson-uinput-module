#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail

failures=0

check() {
  local description="$1"
  shift
  if "$@"; then
    printf '[ok] %s\n' "${description}"
  else
    printf '[failed] %s\n' "${description}" >&2
    failures=$((failures + 1))
  fi
}

check "uinput resolves through modprobe" modinfo uinput
check "uinput module is loaded" bash -c "lsmod | grep -q '^uinput '"
check "/dev/uinput is a character device" test -c /dev/uinput
check "/dev/uinput is readable" test -r /dev/uinput
check "/dev/uinput is writable" test -w /dev/uinput

if [[ -e /dev/uinput ]]; then
  ls -l /dev/uinput
fi

(( failures == 0 )) || exit 1
