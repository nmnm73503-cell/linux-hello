#!/usr/bin/env bash
# Remove Howdy face models and optionally disable / uninstall Howdy
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=../lib/common.sh
source "$ROOT/lib/common.sh"

TARGET_USER="${SUDO_USER:-$USER}"
MODE="${1:-enroll}" # enroll | pam | packages | all

echo "=== Remove face / Howdy ($MODE) for $TARGET_USER ==="

remove_enroll() {
  if command -v howdy >/dev/null; then
    sudo_run howdy -U "$TARGET_USER" clear 2>/dev/null || sudo_run howdy clear 2>/dev/null || true
    echo "Cleared face models for $TARGET_USER (if any)."
  else
    echo "howdy not found — nothing to clear."
  fi
  # Also drop model files if present
  if [[ -d /usr/share/howdy/models ]]; then
    sudo_run rm -f "/usr/share/howdy/models/${TARGET_USER}.dat" 2>/dev/null || true
  fi
  if [[ -d /var/lib/howdy/models ]]; then
    sudo_run rm -f "/var/lib/howdy/models/${TARGET_USER}.dat" 2>/dev/null || true
  fi
}

disable_pam() {
  if [[ -f /etc/howdy/config.ini ]]; then
    sudo_run sed -i 's/^disabled = .*/disabled = true/' /etc/howdy/config.ini || true
    sudo_run sed -i 's/^disabled-login = .*/disabled-login = true/' /etc/howdy/config.ini || true
  fi
  if command -v howdy >/dev/null; then
    sudo_run howdy disable 2>/dev/null || true
  fi
  if [[ -f /usr/share/pam-configs/howdy ]]; then
    sudo_run pam-auth-update --remove howdy --force 2>/dev/null || true
  fi
  if [[ -f /etc/pam.d/common-auth ]]; then
    sudo_run sed -i -E 's|^auth([[:space:]].*)pam_howdy\.so|# auth\1pam_howdy.so (disabled by Linux Hello)|' /etc/pam.d/common-auth || true
    sudo_run sed -i -E 's|^auth([[:space:]].*)/usr/lib/security/howdy/pam_howdy\.so|# auth\1/usr/lib/security/howdy/pam_howdy.so (disabled by Linux Hello)|' /etc/pam.d/common-auth || true
  fi
  echo "Face / Howdy PAM disabled (best-effort)."
}

remove_packages() {
  sudo_run apt-get remove -y howdy 2>/dev/null || true
  echo "Howdy package removed (best-effort)."
}

case "$MODE" in
  enroll) remove_enroll ;;
  pam) remove_enroll; disable_pam ;;
  packages|all) remove_enroll; disable_pam; remove_packages ;;
  *) echo "Usage: $0 [enroll|pam|packages|all]"; exit 1 ;;
esac

echo "=== Face remove done ==="
