#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=../lib/common.sh
source "$ROOT/lib/common.sh"

echo "=== Face (Howdy) setup ==="
CODENAME="$(ubuntu_codename)"
echo "Using Ubuntu pocket: $CODENAME"

sudo_run apt-get install -y software-properties-common python3-numpy python3-opencv || true

if ! dpkg -l howdy 2>/dev/null | grep -q '^ii'; then
  if [[ "$CODENAME" == "noble" ]] || grep -qiE 'mint|zorin|pop' /etc/os-release; then
    sudo_run add-apt-repository -y ppa:ubuntuhandbook1/howdy || true
  else
    sudo_run add-apt-repository -y ppa:boltgolt/howdy || true
  fi
  sudo_run apt-get update -qq
  sudo_run apt-get install -y howdy || {
    echo "Howdy apt install failed — try PPA ubuntuhandbook1/howdy manually."
    exit 1
  }
fi

if [[ -f /etc/howdy/config.ini ]]; then
  DEV=/dev/video0
  [[ -e /dev/video2 ]] && DEV=/dev/video0
  sudo_run sed -i "s|^device_path = .*|device_path = $DEV|" /etc/howdy/config.ini
  sudo_run sed -i 's|^no_confirmation = .*|no_confirmation = true|' /etc/howdy/config.ini
  sudo_run sed -i 's|^timeout_notice = .*|timeout_notice = false|' /etc/howdy/config.ini
  sudo_run sed -i 's|^detection_notice = .*|detection_notice = false|' /etc/howdy/config.ini
  sudo_run sed -i 's|^dark_threshold = .*|dark_threshold = 70|' /etc/howdy/config.ini
  sudo_run sed -i 's|^timeout = .*|timeout = 3|' /etc/howdy/config.ini
  sudo_run sed -i 's|^disabled-login = .*|disabled-login = false|' /etc/howdy/config.ini
  sudo_run sed -i 's|^certainty = .*|certainty = 4.2|' /etc/howdy/config.ini
fi

echo "=== Face setup done ==="
