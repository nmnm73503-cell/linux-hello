#!/usr/bin/env bash
# Remove fingerprint enrollments and optionally disable fingerprint PAM / packages
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=../lib/common.sh
source "$ROOT/lib/common.sh"

TARGET_USER="${SUDO_USER:-$USER}"
MODE="${1:-enroll}" # enroll | pam | packages | all

echo "=== Remove fingerprint ($MODE) for $TARGET_USER ==="

remove_enroll() {
  if command -v fprintd-delete >/dev/null; then
    fprintd-delete "$TARGET_USER" 2>/dev/null || sudo_run fprintd-delete "$TARGET_USER" || true
    echo "Cleared enrolled fingerprints for $TARGET_USER (if any)."
  else
    echo "fprintd-delete not found — nothing to clear."
  fi
}

disable_pam() {
  if [[ -f /usr/share/pam-configs/fprintd ]]; then
    sudo_run pam-auth-update --remove fprintd --force 2>/dev/null || true
  fi
  if [[ -f /usr/share/pam-configs/fingwit ]]; then
    sudo_run pam-auth-update --remove fingwit --force 2>/dev/null || true
  fi
  if command -v gsettings >/dev/null && gsettings list-schemas 2>/dev/null | grep -q org.x.fingwit; then
    gsettings set org.x.fingwit login-enabled false || true
  fi
  if [[ -f /etc/pam.d/common-auth ]]; then
    sudo_run sed -i -E 's|^auth([[:space:]].*)pam_fprintd\.so|# auth\1pam_fprintd.so (disabled by Linux Hello)|' /etc/pam.d/common-auth || true
    sudo_run sed -i -E 's|^auth([[:space:]].*)pam_fingwit\.so|# auth\1pam_fingwit.so (disabled by Linux Hello)|' /etc/pam.d/common-auth || true
  fi
  echo "Fingerprint PAM disabled (best-effort)."
}

remove_packages() {
  sudo_run apt-mark unhold libfprint-2-2 libfprint-2-tod1 2>/dev/null || true
  sudo_run apt-get remove -y libpam-fprintd fingwit 2>/dev/null || true
  sudo_run apt-get remove -y fprintd 2>/dev/null || true
  echo "Fingerprint packages removed (best-effort)."
}

case "$MODE" in
  enroll) remove_enroll ;;
  pam) remove_enroll; disable_pam ;;
  packages|all) remove_enroll; disable_pam; remove_packages ;;
  *) echo "Usage: $0 [enroll|pam|packages|all]"; exit 1 ;;
esac

echo "=== Fingerprint remove done ==="
