#!/usr/bin/env bash
# Shared helpers — Linux Hello (mohamad443)
need_zenity() {
  if ! command -v zenity >/dev/null 2>&1; then
    echo "zenity is required. Install: sudo apt install zenity"
    exit 1
  fi
}

sudo_run() {
  # Prefer already-authenticated sudo; otherwise prompt
  if sudo -n true 2>/dev/null; then
    sudo "$@"
  else
    echo ">>> sudo required for: $*"
    sudo "$@"
  fi
}

ubuntu_codename() {
  # Mint 22 -> noble
  if [[ -f /etc/os-release ]]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    case "${VERSION_CODENAME:-}" in
      zara|wilma|xia|virginia) echo noble ;;
      noble|jammy|focal) echo "${VERSION_CODENAME}" ;;
      *) echo "${UBUNTU_CODENAME:-noble}" ;;
    esac
  else
    echo noble
  fi
}
