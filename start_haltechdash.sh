#!/bin/bash
# launcher for the Haltech dash (Raspberry Pi)

set -e

# Run from the folder this script lives in
cd "$(dirname "$0")"

# Kivy / SDL tweaks that help on Pi
export KIVY_NO_ARGS=1
export KIVY_GL_BACKEND=gl
export KIVY_WINDOW=sdl2
export SDL_AUDIODRIVER=dummy

# Optional CAN bring-up (best effort). You can override in env:
#   HALTECH_CAN_IFACE=can0
#   HALTECH_CAN_BITRATE=1000000
CAN_IFACE="${HALTECH_CAN_IFACE:-can0}"
CAN_BITRATE="${HALTECH_CAN_BITRATE:-1000000}"

if command -v ip >/dev/null 2>&1; then
  if ip link show "$CAN_IFACE" >/dev/null 2>&1; then
    if ! ip link show "$CAN_IFACE" | grep -q "state UP"; then
      # Might require sudo/root. If it fails, main.py will fall back to demo mode.
      ip link set "$CAN_IFACE" down >/dev/null 2>&1 || true
      ip link set "$CAN_IFACE" type can bitrate "$CAN_BITRATE" >/dev/null 2>&1 || true
      ip link set "$CAN_IFACE" up >/dev/null 2>&1 || true
    fi
  fi
fi

/usr/bin/python3 main.py
