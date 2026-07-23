#!/usr/bin/env bash
# Install fprintd + libfprint; build 1.94.10 if 06cb:0169 not seen
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=../lib/common.sh
source "$ROOT/lib/common.sh"

echo "=== Fingerprint setup ==="
sudo_run apt-get update -qq
sudo_run apt-get install -y fprintd libpam-fprintd libfprint-2-2 \
  build-essential meson ninja-build pkg-config git \
  libglib2.0-dev libgusb-dev libnss3-dev libpixman-1-dev \
  libgirepository1.0-dev libgudev-1.0-dev || true

# Enable fingwit login if present
if command -v gsettings >/dev/null && gsettings list-schemas 2>/dev/null | grep -q org.x.fingwit; then
  gsettings set org.x.fingwit login-enabled true || true
fi

NEED_BUILD=0
if lsusb | grep -qi '06cb:0169'; then
  if ! fprintd-list "$USER" 2>&1 | grep -qi 'Synaptics\|found 1\|Device at'; then
    # No device from fprintd
    if ! /usr/bin/fprint-list-supported-devices 2>/dev/null | grep -q '06cb:0169'; then
      NEED_BUILD=1
    fi
    # If fprintd still says no devices, build
    if fprintd-list "$USER" 2>&1 | grep -qi 'No devices'; then
      NEED_BUILD=1
    fi
  fi
fi

if [[ "$NEED_BUILD" -eq 1 ]]; then
  echo "Building libfprint v1.94.10 for Synaptics 06cb:0169..."
  BUILD="$HOME/.cache/linux-hello/libfprint"
  mkdir -p "$HOME/.cache/linux-hello"
  if [[ ! -d "$BUILD/.git" ]]; then
    git clone --depth 1 --branch v1.94.10 \
      https://gitlab.freedesktop.org/libfprint/libfprint.git "$BUILD"
  fi
  rm -rf "$BUILD/build"
  meson setup "$BUILD/build" --prefix=/usr -Ddoc=false -Dgtk-examples=false
  ninja -C "$BUILD/build"
  sudo_run ninja -C "$BUILD/build" install
  sudo_run ldconfig
  sudo_run apt-mark hold libfprint-2-2 libfprint-2-tod1 2>/dev/null || true
  sudo_run systemctl restart fprintd || true
fi

echo "fprintd status:"
fprintd-list "$USER" 2>&1 | head -15 || true
echo "=== Fingerprint setup done ==="
