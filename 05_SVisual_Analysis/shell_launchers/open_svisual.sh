#!/usr/bin/env bash
# Interactive Sentaurus Visual launcher
# Usage:
#   ./open_svisual.sh           # Opens all 14 plots in one interactive svisual GUI window
#   ./open_svisual.sh fig9      # Opens Fig. 9(a)-(d) only
#   ./open_svisual.sh fig10     # Opens Fig. 10(a)-(b) only
#   ./open_svisual.sh fig11     # Opens Fig. 11(a)-(c) only
#   ./open_svisual.sh fig12     # Opens Fig. 12(a)-(c) 3D & A-A' plots only

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GROUP="${1:-all}"
TMP_DIR="/tmp/svisual_gui_${USER:-user}_$$"
mkdir -p "$TMP_DIR"

cat << TCL > "$TMP_DIR/launch_gui.tcl"
set ::sv_group "$GROUP"
source "$SCRIPT_DIR/open_all_svisual_gui.tcl"
TCL

echo "Launching Sentaurus Visual GUI ($GROUP plots)..."
(
    cd "$TMP_DIR"
    svisual -t -s "$TMP_DIR/launch_gui.tcl"
    rm -rf "$TMP_DIR"
) >/dev/null 2>&1 &
