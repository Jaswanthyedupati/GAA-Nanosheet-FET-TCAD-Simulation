#!/usr/bin/env bash
# Reproduce all clean 2D/3D plots from TCAD outputs via Sentaurus Visual batch mode.
set -euo pipefail

SVISUAL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPO_ROOT="$(cd "$SVISUAL_DIR/.." && pwd)"

if [ -n "${SENTAURUS_BASHRC:-}" ] && [ -f "$SENTAURUS_BASHRC" ]; then
    # shellcheck disable=SC1090
    source "$SENTAURUS_BASHRC"
fi

# Run svisual from /tmp so SVisualTcl.log never clutters project folders.
TMP_DIR="/tmp/svisual_batch_$$"
mkdir -p "$TMP_DIR"
trap 'rm -rf "$TMP_DIR"' EXIT

(
    cd "$TMP_DIR"
    svisual -bx "$SVISUAL_DIR/plot_all_svisual.tcl"
)

echo "Exported figures in $REPO_ROOT/07_Images/svisual_exports"
ls -1 "$REPO_ROOT/07_Images/svisual_exports"
