#!/usr/bin/env bash
set -euo pipefail
echo "Enrolling fingerprint for $USER (follow prompts)..."
fprintd-enroll -f right-index-finger "$USER" || fprintd-enroll "$USER"
echo "Done."
