#!/usr/bin/env bash
set -euo pipefail
echo "Enrolling face for $USER (look at camera)..."
sudo howdy -U "$USER" add
echo "Done."
