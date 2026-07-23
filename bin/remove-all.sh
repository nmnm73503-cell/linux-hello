#!/usr/bin/env bash
# Remove fingerprint + face (enrollments, PAM, packages)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MODE="${1:-all}" # enroll | pam | all

"$ROOT/bin/remove-face.sh" "$MODE"
"$ROOT/bin/remove-fingerprint.sh" "$MODE"
echo "=== Removed all Linux Hello features ($MODE) ==="
