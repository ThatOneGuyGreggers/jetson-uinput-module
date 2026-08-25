# Sunshine

Sunshine uses `/dev/uinput` to provide remote mouse, keyboard, and gamepad
input to Moonlight clients.

Restart Sunshine after installing the module:

```bash
systemctl --user restart app-dev.lizardbyte.app.Sunshine.service
systemctl --user status app-dev.lizardbyte.app.Sunshine.service
```

Check the virtual devices:

```bash
for name in /sys/devices/virtual/input/input*/name; do
  printf '%s: ' "$name"
  cat "$name"
done
```

Typical devices include:

```text
Mouse passthrough
Mouse passthrough (absolute)
Keyboard passthrough
```

Check recent logs:

```bash
journalctl --user-unit app-dev.lizardbyte.app.Sunshine.service -n 100 --no-pager
```

The module fixes virtual input only. It does not provide NVENC support. On
Jetson configurations where desktop NVENC libraries are unavailable,
Sunshine may still fall back to software H.264 encoding.
