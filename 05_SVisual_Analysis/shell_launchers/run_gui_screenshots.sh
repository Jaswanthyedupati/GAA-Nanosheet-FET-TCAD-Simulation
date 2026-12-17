#!/usr/bin/env bash
# Capture 1440x900 full-window Sentaurus Visual GUI screenshots into 07_Images/svisual_gui/.
set -euo pipefail

SVISUAL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPO_ROOT="$(cd "$SVISUAL_DIR/.." && pwd)"
OUT_GUI="$REPO_ROOT/07_Images/svisual_gui"
mkdir -p "$OUT_GUI"

DISP="${XVFB_DISPLAY:-:97}"
WORKDIR="/tmp/svisual_gui_cap_$$"
mkdir -p "$WORKDIR"

XPID=""
WPID=""
cleanup() {
    pkill -f "svisual_exec.*$WORKDIR" 2>/dev/null || true
    [ -n "$WPID" ] && kill "$WPID" 2>/dev/null || true
    [ -n "$XPID" ] && kill "$XPID" 2>/dev/null || true
    rm -rf "$WORKDIR"
}
trap cleanup EXIT

cat << 'PY' > "$WORKDIR/grab_x11.py"
import ctypes, struct, zlib, sys, os, time
from ctypes import c_void_p, c_ulong, c_int, c_uint, c_long, POINTER, byref

class XWindowAttributes(ctypes.Structure):
    _fields_ = [
        ("x", c_int), ("y", c_int), ("width", c_int), ("height", c_int),
        ("border_width", c_int), ("depth", c_int), ("visual", c_void_p), ("root", c_ulong),
        ("c_class", c_int), ("bit_gravity", c_int), ("win_gravity", c_int), ("backing_store", c_int),
        ("backing_planes", c_ulong), ("backing_pixel", c_ulong), ("save_under", c_int), ("colormap", c_ulong),
        ("map_installed", c_int), ("map_state", c_int), ("all_event_masks", c_long), ("your_event_mask", c_long),
        ("do_not_propagate_mask", c_long), ("override_redirect", c_int), ("screen", c_void_p),
    ]

class XImage(ctypes.Structure):
    _fields_ = [
        ("width", c_int), ("height", c_int), ("xoffset", c_int), ("format", c_int),
        ("data", ctypes.POINTER(ctypes.c_ubyte)), ("byte_order", c_int), ("bitmap_unit", c_int),
        ("bitmap_bit_order", c_int), ("bitmap_pad", c_int), ("depth", c_int), ("bytes_per_line", c_int),
        ("bits_per_pixel", c_int), ("red_mask", c_ulong), ("green_mask", c_ulong), ("blue_mask", c_ulong),
        ("obdata", c_void_p),
    ]

libx11 = ctypes.CDLL("libX11.so.6")
libx11.XOpenDisplay.argtypes = [ctypes.c_char_p]
libx11.XOpenDisplay.restype = c_void_p
libx11.XDefaultRootWindow.argtypes = [c_void_p]
libx11.XDefaultRootWindow.restype = c_ulong
libx11.XQueryTree.argtypes = [c_void_p, c_ulong, POINTER(c_ulong), POINTER(c_ulong), POINTER(POINTER(c_ulong)), POINTER(c_uint)]
libx11.XQueryTree.restype = c_int
libx11.XGetWindowAttributes.argtypes = [c_void_p, c_ulong, POINTER(XWindowAttributes)]
libx11.XGetWindowAttributes.restype = c_int
libx11.XMoveResizeWindow.argtypes = [c_void_p, c_ulong, c_int, c_int, c_uint, c_uint]
libx11.XMoveResizeWindow.restype = c_int
libx11.XRaiseWindow.argtypes = [c_void_p, c_ulong]
libx11.XRaiseWindow.restype = c_int
libx11.XSync.argtypes = [c_void_p, c_int]
libx11.XGetImage.argtypes = [c_void_p, c_ulong, c_int, c_int, c_uint, c_uint, c_ulong, c_int]
libx11.XGetImage.restype = POINTER(XImage)
libx11.XFree.argtypes = [c_void_p]
libx11.XCloseDisplay.argtypes = [c_void_p]

dpy = libx11.XOpenDisplay(os.environ.get("DISPLAY", ":97").encode())
assert dpy, "XOpenDisplay failed"
root = libx11.XDefaultRootWindow(dpy)
attr = XWindowAttributes()
libx11.XGetWindowAttributes(dpy, root, byref(attr))
rw, rh = attr.width, attr.height

def walk_resize(win):
    rr, pr = c_ulong(), c_ulong()
    ch = POINTER(c_ulong)()
    nc = c_uint()
    if not libx11.XQueryTree(dpy, win, byref(rr), byref(pr), byref(ch), byref(nc)):
        return
    for i in range(nc.value):
        w = ch[i]
        wa = XWindowAttributes()
        if libx11.XGetWindowAttributes(dpy, w, byref(wa)) and wa.map_state == 2 and wa.width > 500:
            libx11.XMoveResizeWindow(dpy, w, 0, 0, rw, rh)
            libx11.XRaiseWindow(dpy, w)
        walk_resize(w)
    if ch:
        libx11.XFree(ch)

walk_resize(root)
libx11.XSync(dpy, 0)
time.sleep(1.5)

img_p = libx11.XGetImage(dpy, root, 0, 0, rw, rh, 0xFFFFFFFF, 2)
assert img_p, "XGetImage failed"
img = img_p.contents
raw = ctypes.string_at(img.data, img.bytes_per_line * img.height)

rows = []
stride = img.bytes_per_line
for y in range(img.height):
    off = y * stride
    line = raw[off : off + img.width * 4]
    rgb = bytearray(img.width * 3)
    rgb[0::3] = line[2::4]
    rgb[1::3] = line[1::4]
    rgb[2::3] = line[0::4]
    rows.append(b"\x00" + bytes(rgb))

def chunk(tag, data):
    return struct.pack("!I", len(data)) + tag + data + struct.pack("!I", zlib.crc32(tag + data) & 0xFFFFFFFF)

ihdr = struct.pack("!IIBBBBB", img.width, img.height, 8, 2, 0, 0, 0)
idat = zlib.compress(b"".join(rows), 6)
png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", idat) + chunk(b"IEND", b"")
with open(sys.argv[1], "wb") as f:
    f.write(png)
libx11.XCloseDisplay(dpy)
PY

Xvfb "$DISP" -screen 0 1440x900x24 -ac >/dev/null 2>&1 &
XPID=$!
sleep 2
DISPLAY="$DISP" metacity --sm-disable >/dev/null 2>&1 &
WPID=$!
sleep 1

capture_fig() {
    local png_name="$1"
    local tcl_file="$2"
    local keep_plot="$3"
    local keep_ds="$4"

    local tag="${png_name%.png}"
    local wrap="$WORKDIR/cap_${tag}.tcl"
    local flag="$WORKDIR/ready_${tag}"
    rm -f "$flag"

    cat << TCL > "$wrap"
set ::sv_only_plot "$keep_plot"
set ::sv_skip_export 1
source "$SVISUAL_DIR/$tcl_file"
foreach p [list_plots] {
    if {\$p ne "$keep_plot"} {
        catch {remove_plots [list \$p]}
    }
}
set _keep [list $keep_ds]
foreach d [list_datasets] {
    if {[lsearch -exact \$_keep \$d] < 0} {
        catch {remove_datasets [list \$d]}
    }
}
select_plots [list "$keep_plot"]
set f [open "$flag" w]; puts \$f "ok"; close \$f
TCL

    (cd "$WORKDIR" && DISPLAY="$DISP" svisual -m -t "$wrap" >/dev/null 2>&1) &
    local spid=$!
    for _ in $(seq 1 120); do
        [ -f "$flag" ] && break
        sleep 0.5
    done
    if [ ! -f "$flag" ]; then
        echo "ERROR: Timeout waiting for $png_name" >&2
        exit 1
    fi
    sleep 2.2
    DISPLAY="$DISP" python3 "$WORKDIR/grab_x11.py" "$OUT_GUI/$png_name"
    kill "$spid" 2>/dev/null || true
    pkill -f "svisual_exec -t $wrap" 2>/dev/null || true
    sleep 0.4
    echo "Captured $OUT_GUI/$png_name"
}

capture_fig "fig09a_idvg_vd_m0p1.png"     "plot_fig09ab_transfer.tcl"     "Fig9a_ID_VG"          "ds_m0p1"
capture_fig "fig09b_idvg_multi_vd.png"    "plot_fig09ab_transfer.tcl"     "Fig9b_Multi_VD"       "ds_m1p0 ds_m0p5 ds_m3p0"
capture_fig "fig09c_ss_vs_lg.png"         "plot_fig09cd_lg_scaling.tcl"   "Fig9c_SS_vs_Lg"       "ds_lg_metrics"
capture_fig "fig09d_dibl_vs_lg.png"       "plot_fig09cd_lg_scaling.tcl"   "Fig9d_DIBL_vs_Lg"     "ds_lg_metrics"
capture_fig "fig10a_idvg_gm.png"          "plot_fig10_idvd_gm_rtot.tcl"   "Fig10a_IDVG_Gm"       "ds_swb_m0p1"
capture_fig "fig10b_rtotal_vs_inv_vov.png" "plot_fig10_idvd_gm_rtot.tcl"  "Fig10b_Rtotal"        "ds_rtot ds_rfit"
capture_fig "fig11a_temp_idvg.png"        "plot_fig11abc_temperature.tcl" "Fig11a_Temp_ID_VG"    "t_50 t_75 t_100 t_125 t_150 t_175 t_200"
capture_fig "fig11b_ss_vs_temp.png"       "plot_fig11abc_temperature.tcl" "Fig11b_SS_vs_Temp"    "ds_temp_metrics"
capture_fig "fig11c_vth_vs_temp.png"      "plot_fig11abc_temperature.tcl" "Fig11c_Vth_vs_Temp"   "ds_temp_metrics"
capture_fig "fig12a_structure_3d.png"     "plot_fig12abc_hdensity.tcl"    "Plot_fig12_struct"    "fig12_struct"
capture_fig "fig12b_on_3d_hdensity.png"   "plot_fig12abc_hdensity.tcl"    "Plot_fig12_on"        "fig12_on"
capture_fig "fig12b_on_cut_hdensity.png"  "plot_fig12abc_hdensity.tcl"    "Plot_cut_fig12_on_y"  "fig12_on cut_fig12_on_y"
capture_fig "fig12c_off_3d_hdensity.png"  "plot_fig12abc_hdensity.tcl"    "Plot_fig12_off"       "fig12_off"
capture_fig "fig12c_off_cut_hdensity.png" "plot_fig12abc_hdensity.tcl"    "Plot_cut_fig12_off_y" "fig12_off cut_fig12_off_y"

rm -f /tmp/SVisualTcl.log*
echo "Exported all 14 GUI screenshots to $OUT_GUI"
