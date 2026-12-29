# Jetson uinput module

Build and install Linux `uinput` as a loadable module on NVIDIA Jetson Linux
39.2.1 and 39.2.2 when the stock `6.8.12-1021-tegra` or `6.8.12-1029-tegra`
kernel was shipped with `CONFIG_INPUT_UINPUT` disabled.

This restores `/dev/uinput` for applications such as Sunshine without
replacing the stock kernel image or flashing the device.

> **AI authorship notice:** This repository was 100% written by AI using
> OpenAI ChatGPT GPT-5.6 Sol on Medium through OpenCode.

## Supported system

- NVIDIA Jetson Linux 39.2.1 or 39.2.2
- NVIDIA JetPack `7.2.1-b49` or `7.2.2`
- Kernel `6.8.12-1021-tegra` or `6.8.12-1029-tegra`
- AArch64
- Matching `nvidia-l4t-kernel-headers` package installed

The scripts intentionally stop on other kernels. Kernel modules are tied to a
specific kernel ABI; bypassing that check can make a system unstable.

## Tested hardware

This project was built and tested on the
[Seeed Studio NVIDIA Jetson AGX Orin 32GB H01](https://wiki.seeedstudio.com/Jetson_AGX_Orin_32GB_H01_Flash_Jetpack/)
running JetPack `7.2.1-b49`, Jetson Linux 39.2.1, and kernel
`6.8.12-1021-tegra`.

`uinput.ko` has also been built successfully on a Jetson host running kernel
`6.8.12-1029-tegra` (Jetson Linux 39.2.2), but that build has not been
exercised on other hardware.

Other Jetson modules, carrier boards, JetPack releases, and kernel versions
have not been tested.

## Quick start

```bash
sudo apt update
sudo apt install build-essential curl
./scripts/install.sh
```

The first build downloads NVIDIA's 296 MB public source archive and verifies
its SHA-256 checksum. To reuse an existing archive:

```bash
NVIDIA_SOURCE_ARCHIVE=/path/to/public_sources.tbz2 ./scripts/install.sh
```

Log out and back in after installation so membership in the `input` group is
present in all sessions.

## Verify

```bash
./scripts/verify.sh
```

A successful installation reports the loaded module, `/dev/uinput`, and
read/write access. Sunshine can then be restarted:

```bash
systemctl --user restart app-dev.lizardbyte.app.Sunshine.service
```

## What gets changed

- Installs `uinput.ko` under `/lib/modules/$(uname -r)/updates/`.
- Adds `/etc/modules-load.d/uinput.conf` for boot-time loading.
- Adds `/etc/udev/rules.d/70-uinput-access.rules` for `input` group access.
- Adds the invoking user to the `input` group.
- Runs `depmod`, loads the module, and refreshes udev.

`/boot/Image`, the initramfs, device trees, and bootloader configuration are
not modified.

## Security and maintenance

The locally built module is unsigned. On the supported kernel, signature
enforcement is disabled, so it loads while recording an expected kernel-taint
warning. Do not use this method when module signature enforcement is enabled.

Every kernel update requires a module built from matching source and headers.
This repository supports only the exact releases listed above. Remove or
rebuild the module before booting a different kernel.

See the [GitHub Wiki](https://github.com/ThatOneGuyGreggers/jetson-uinput-module/wiki) for the complete installation,
troubleshooting, and removal guide.

## Source provenance

The build downloads NVIDIA's Jetson Linux 39.2.1 or 39.2.2 public source
archive, depending on the running kernel, and extracts:

- `kernel/kernel-noble/drivers/input/misc/uinput.c`
- `kernel/kernel-noble/drivers/input/input-compat.h`

The extracted Linux kernel files retain their upstream SPDX declarations and
are not committed to this repository. See `NOTICE.md` for checksums and
attribution.

## License

Repository scripts and documentation are available under the MIT License.
Downloaded Linux kernel source files remain under their stated GPL licenses.
