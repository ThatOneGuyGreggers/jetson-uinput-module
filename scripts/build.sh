#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail

die() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
kernel_release="$(uname -r)"

case "${kernel_release}" in
  6.8.12-1021-tegra)
    readonly release_label="39.2.1"
    readonly source_url="https://developer.download.nvidia.com/embedded/L4T/r39_Release_v2.1/sources/public_sources.tbz2"
    readonly archive_sha256="8346f0371649a92c42293b2d4a7bf3d69e4dd1de23009e1463ea910994a81371"
    readonly uinput_sha256="a426ace8f25052d3f7c9f0f61270f12bd21d0405f2553ecab50a3ef8a0d8b5a2"
    readonly compat_sha256="9cdafd83fcc42d3ea22402558a1b3b3e9092d28292fc0271f162ad92fcb44c0f"
    readonly archive_name="public_sources_r39.2.1.tbz2"
    ;;
  6.8.12-1029-tegra)
    readonly release_label="39.2.2"
    readonly source_url="https://developer.download.nvidia.com/embedded/L4T/r39_Release_v2.2/sources/public_sources.tbz2"
    readonly archive_sha256="5cab0eff33610f0605ebda3e7d9c5deb950a538556cb4cdf198021d48f9897ef"
    readonly uinput_sha256="a426ace8f25052d3f7c9f0f61270f12bd21d0405f2553ecab50a3ef8a0d8b5a2"
    readonly compat_sha256="9cdafd83fcc42d3ea22402558a1b3b3e9092d28292fc0271f162ad92fcb44c0f"
    readonly archive_name="public_sources_r39.2.2.tbz2"
    ;;
  *)
    die "unsupported kernel ${kernel_release}; expected 6.8.12-1021-tegra or 6.8.12-1029-tegra"
    ;;
esac

headers="${KERNEL_HEADERS:-/lib/modules/${kernel_release}/build}"
archive="${NVIDIA_SOURCE_ARCHIVE:-${repo_root}/.cache/${archive_name}}"
build_root="${BUILD_DIR:-${repo_root}/build/${kernel_release}}"
source_root="${build_root}/source"
module_dir="${source_root}/kernel/kernel-noble/drivers/input/misc"
kernel_archive="${build_root}/kernel_src.tbz2"
output_dir="${repo_root}/dist/${kernel_release}"

for command in curl make sha256sum tar; do
  command -v "${command}" >/dev/null || die "required command not found: ${command}"
done

[[ "$(uname -m)" == "aarch64" ]] || die "this module must be built natively on AArch64"
[[ -d "${headers}" ]] || die "kernel headers not found at ${headers}"
[[ -f "${headers}/Module.symvers" ]] || die "Module.symvers not found in kernel headers"

mkdir -p -- "$(dirname -- "${archive}")" "${build_root}" "${output_dir}"

if [[ ! -f "${archive}" ]]; then
  printf 'Downloading NVIDIA Jetson Linux %s public sources...\n' "${release_label}"
  curl -L --fail --progress-bar "${source_url}" -o "${archive}.part"
  mv -- "${archive}.part" "${archive}"
fi

printf '%s  %s\n' "${archive_sha256}" "${archive}" | sha256sum --check --status || \
  die "NVIDIA source archive checksum mismatch"

printf 'Extracting uinput sources...\n'
tar -xOf "${archive}" "Linux_for_Tegra/source/kernel_src.tbz2" > "${kernel_archive}"
mkdir -p -- "${source_root}"
tar -xjf "${kernel_archive}" -C "${source_root}" \
  "kernel/kernel-noble/drivers/input/misc/uinput.c" \
  "kernel/kernel-noble/drivers/input/input-compat.h"

printf '%s  %s\n' "${uinput_sha256}" "${module_dir}/uinput.c" | sha256sum --check --status || \
  die "uinput.c checksum mismatch"
printf '%s  %s\n' "${compat_sha256}" "${module_dir}/../input-compat.h" | sha256sum --check --status || \
  die "input-compat.h checksum mismatch"

printf 'obj-m += uinput.o\n' > "${module_dir}/Makefile"

printf 'Building uinput for %s...\n' "${kernel_release}"
make -C "${headers}" M="${module_dir}" clean
make -C "${headers}" M="${module_dir}" modules
install -m 0644 "${module_dir}/uinput.ko" "${output_dir}/uinput.ko"

actual_vermagic="$(modinfo -F vermagic "${output_dir}/uinput.ko")"
[[ "${actual_vermagic}" == "${kernel_release} "* ]] || \
  die "module vermagic does not match ${kernel_release}: ${actual_vermagic}"

printf 'Built %s\n' "${output_dir}/uinput.ko"
