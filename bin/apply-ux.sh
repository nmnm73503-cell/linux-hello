#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=../lib/common.sh
source "$ROOT/lib/common.sh"

echo "=== Apply login UX ==="

# Howdy notices (overlap Login button on slick-greeter)
if [[ -f /etc/howdy/config.ini ]]; then
  sudo_run sed -i 's/^timeout_notice = .*/timeout_notice = false/' /etc/howdy/config.ini
  sudo_run sed -i 's/^detection_notice = .*/detection_notice = false/' /etc/howdy/config.ini
  sudo_run sed -i 's/^dark_threshold = .*/dark_threshold = 70/' /etc/howdy/config.ini
  sudo_run sed -i 's/^no_confirmation = .*/no_confirmation = true/' /etc/howdy/config.ini
fi

# Short fprintd timeouts in live PAM + pam-configs
if [[ -f /etc/pam.d/common-auth ]]; then
  sudo_run sed -i 's/pam_fprintd.so max-tries=1 timeout=[0-9]*/pam_fprintd.so max-tries=1 timeout=3/' /etc/pam.d/common-auth
fi
for f in /usr/share/pam-configs/fprintd /usr/share/pam-configs/fingwit; do
  [[ -f "$f" ]] && sudo_run sed -i 's/timeout=[0-9]*/timeout=3/' "$f" || true
done

if command -v gsettings >/dev/null && gsettings list-schemas 2>/dev/null | grep -q org.x.fingwit; then
  gsettings set org.x.fingwit login-enabled true || true
fi

echo "=== UX applied ==="
