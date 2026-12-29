# Notices

## AI authorship

This repository was 100% written by AI using OpenAI ChatGPT GPT-5.6 Sol on
Medium through OpenCode.

The implementation was generated and tested on an NVIDIA Jetson running
Jetson Linux 39.2.1 and kernel `6.8.12-1021-tegra`. Support for
`6.8.12-1029-tegra` (Jetson Linux 39.2.2) was verified by building the module
on a matching host.

## NVIDIA public source

The build selects the archive matching the running kernel.

### Jetson Linux 39.2.1 (`6.8.12-1021-tegra`)

Archive URL:

`https://developer.download.nvidia.com/embedded/L4T/r39_Release_v2.1/sources/public_sources.tbz2`

Expected archive SHA-256:

`8346f0371649a92c42293b2d4a7bf3d69e4dd1de23009e1463ea910994a81371`

### Jetson Linux 39.2.2 (`6.8.12-1029-tegra`)

Archive URL:

`https://developer.download.nvidia.com/embedded/L4T/r39_Release_v2.2/sources/public_sources.tbz2`

Expected archive SHA-256:

`5cab0eff33610f0605ebda3e7d9c5deb950a538556cb4cdf198021d48f9897ef`

### Extracted files

Both archives contain the same two files, byte for byte. Expected SHA-256
values:

```text
a426ace8f25052d3f7c9f0f61270f12bd21d0405f2553ecab50a3ef8a0d8b5a2  uinput.c
9cdafd83fcc42d3ea22402558a1b3b3e9092d28292fc0271f162ad92fcb44c0f  input-compat.h
```

Linux kernel source files are authored by their respective Linux kernel
contributors and retain the SPDX license identifiers supplied in NVIDIA's
archive. NVIDIA and Jetson are trademarks of NVIDIA Corporation. This project
is not affiliated with or endorsed by NVIDIA.
