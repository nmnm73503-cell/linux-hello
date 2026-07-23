#!/usr/bin/env bash
set -euo pipefail
echo "=== Hardware detection ==="
echo "User: $USER"
if command -v lsusb >/dev/null; then
  FP="$(lsusb | grep -i '06cb:' || true)"
  if [[ -n "$FP" ]]; then
    echo "Fingerprint USB: $FP"
  else
    echo "Fingerprint USB: not found (no Synaptics 06cb:* )"
  fi
else
  echo "lsusb missing"
fi
if [[ -e /dev/video0 ]]; then
  echo "Webcam: /dev/video0 present"
  if command -v v4l2-ctl >/dev/null 2>&1; then
    v4l2-ctl --list-devices 2>/dev/null | head -8 || true
  fi
  IR="$(lsusb 2>/dev/null | grep -iE 'infrared|IR Camera' || true)"
  if [[ -z "$IR" ]]; then
    echo "IR Windows Hello camera: not detected (RGB Howdy is OK)"
  fi
else
  echo "Webcam: no /dev/video0"
fi
if command -v fprintd-list >/dev/null 2>&1; then
  echo "--- fprintd ---"
  fprintd-list "$USER" 2>&1 | head -12 || true
fi
if command -v howdy >/dev/null 2>&1; then
  echo "Howdy: installed"
else
  echo "Howdy: not installed"
fi
echo "=== end ==="
