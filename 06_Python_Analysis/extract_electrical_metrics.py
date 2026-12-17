"""
Extract and verify electrical device metrics from Synopsys Sentaurus DF-ISE (.plt) files
for the Stacked Poly-Si GAA Nanosheet p-JLFET simulation suite.
"""

from __future__ import annotations

import math
import re
from pathlib import Path
from typing import Dict, List, Tuple


def parse_dfise_plt(plt_path: Path) -> Tuple[List[str], Dict[str, List[float]]]:
    """Parse a DF-ISE text .plt file and return dataset names and column vectors."""
    text = plt_path.read_text(encoding="utf-8", errors="ignore")
    m_ds = re.search(r"datasets\s*=\s*\[(.*?)\]", text, re.S)
    m_data = re.search(r"Data\s*\{(.*?)\}", text, re.S)
    if not m_ds or not m_data:
        raise ValueError(f"Invalid DF-ISE .plt format: {plt_path}")

    datasets = re.findall(r'"([^"]+)"', m_ds.group(1))
    values = [float(tok) for tok in m_data.group(1).split()]
    ncols = len(datasets)
    if ncols == 0:
        return [], {}

    cols: Dict[str, List[float]] = {name: [] for name in datasets}
    for row_idx in range(0, len(values), ncols):
        row = values[row_idx : row_idx + ncols]
        if len(row) == ncols:
            for col_idx, name in enumerate(datasets):
                cols[name].append(row[col_idx])
    return datasets, cols


def interp_vg_at_current(pts_sorted: List[Tuple[float, float]], target_i: float) -> float:
    """Log-linearly interpolate gate voltage at a constant current threshold."""
    for idx in range(len(pts_sorted) - 1):
        v1, i1 = pts_sorted[idx]
        v2, i2 = pts_sorted[idx + 1]
        if i1 <= 0.0 or i2 <= 0.0:
            continue
        if (i1 >= target_i >= i2) or (i1 <= target_i <= i2):
            li1 = math.log10(i1)
            li2 = math.log10(i2)
            lt = math.log10(target_i)
            if abs(li2 - li1) < 1e-12:
                return 0.5 * (v1 + v2)
            frac = (lt - li1) / (li2 - li1)
            return v1 + frac * (v2 - v1)
    return float("nan")


def extract_idvg_metrics(plt_path: Path, ith: float = 1e-8) -> Dict[str, float]:
    """Extract Vth, 2-dec/3-dec SS, Ion, Imin, and Ion/Imin from a transfer .plt."""
    _, cols = parse_dfise_plt(plt_path)
    vg = cols["gate OuterVoltage"]
    id_abs = [abs(x) for x in cols["source TotalCurrent"]]
    pts = sorted(zip(vg, id_abs), key=lambda p: p[0])

    imin_vg, imin = min(pts, key=lambda p: p[1])
    ion_m5 = min(pts, key=lambda p: abs(p[0] - (-5.0)))[1]
    i_at_0v = min(pts, key=lambda p: abs(p[0] - 0.0))[1]

    # Restrict interpolation to Vg <= Vg_at_Imin so GIDL upturn does not affect Vth/SS.
    sub = [p for p in pts if p[0] <= imin_vg + 1e-12]
    vth = interp_vg_at_current(sub, ith)
    v1e8 = interp_vg_at_current(sub, 1e-8)
    v1e10 = interp_vg_at_current(sub, 1e-10)
    v1e11 = interp_vg_at_current(sub, 1e-11)

    ss2 = abs(v1e8 - v1e10) / 2.0 * 1000.0 if not (math.isnan(v1e8) or math.isnan(v1e10)) else float("nan")
    ss3 = abs(v1e8 - v1e11) / 3.0 * 1000.0 if not (math.isnan(v1e8) or math.isnan(v1e11)) else float("nan")

    return {
        "points": len(pts),
        "vth_V": vth,
        "ss_2dec_mV_dec": ss2,
        "ss_3dec_mV_dec": ss3,
        "ion_m5V_A": ion_m5,
        "imin_A": imin,
        "vg_at_imin_V": imin_vg,
        "i_at_0V_A": i_at_0v,
        "ion_imin_ratio": ion_m5 / imin if imin > 0 else float("nan"),
    }


def extract_gm_and_rtotal(plt_path: Path, vth_01: float, vd_abs: float = 0.1, weff_um: float = 4.604) -> Dict[str, float]:
    """Compute peak transconductance and total resistance linear fit."""
    _, cols = parse_dfise_plt(plt_path)
    pts = sorted(zip(cols["gate OuterVoltage"], [abs(x) for x in cols["source TotalCurrent"]]), key=lambda p: p[0])

    gms: List[Tuple[float, float]] = []
    for k in range(len(pts) - 1):
        dv = pts[k + 1][0] - pts[k][0]
        if abs(dv) > 1e-9:
            gms.append((0.5 * (pts[k][0] + pts[k + 1][0]), abs((pts[k + 1][1] - pts[k][1]) / dv)))
    vg_gm_max, gm_max = max(gms, key=lambda p: p[1])

    fit_pts: List[Tuple[float, float]] = []
    for vg, id_val in pts:
        if vg < (vth_01 - 0.5) and id_val > 1e-9:
            x_inv = 1.0 / (weff_um * abs(vg - vth_01))
            r_mohm = (vd_abs / id_val) / 1e6
            if x_inv <= 0.10:
                fit_pts.append((x_inv, r_mohm))

    n = len(fit_pts)
    sx = sum(x for x, _ in fit_pts)
    sy = sum(y for _, y in fit_pts)
    sxx = sum(x * x for x, _ in fit_pts)
    sxy = sum(x * y for x, y in fit_pts)
    slope = (n * sxy - sx * sy) / (n * sxx - sx * sx)
    intercept_mohm = (sy - slope * sx) / n
    rtot_m5_kohm = (vd_abs / min(pts, key=lambda p: abs(p[0] - (-5.0)))[1]) / 1e3

    return {
        "gm_max_nS": gm_max * 1e9,
        "vg_at_gm_max_V": vg_gm_max,
        "r_intercept_kOhm": intercept_mohm * 1000.0,
        "rtotal_slope_MOhm_V_um": slope,
        "rtot_at_vg_m5V_kOhm": rtot_m5_kohm,
    }


def main() -> None:
    repo_root = Path(__file__).resolve().parent.parent
    res_dir = repo_root / "04_Simulation_Results"

    print("=== 1. Baseline Multi-Vd (Lg = 1000 nm, T = 300.15 K) ===")
    vth01 = float("nan")
    for tag, vd in [("m0p1", -0.1), ("m0p5", -0.5), ("m1p0", -1.0), ("m3p0", -3.0)]:
        p = res_dir / "baseline_multi_vd" / f"VDS_{tag}_n22_des.plt"
        m = extract_idvg_metrics(p, ith=1e-8)
        if tag == "m0p1":
            vth01 = m["vth_V"]
        print(
            f"  Vd={vd:4.1f} V | pts={m['points']:3d} | Vth={m['vth_V']:.4f} V | "
            f"SS(3dec)={m['ss_3dec_mV_dec']:.2f} mV/dec | Ion(-5V)={m['ion_m5V_A']:.3e} A | "
            f"Imin={m['imin_A']:.3e} A @ Vg={m['vg_at_imin_V']:.3f} V | Ion/Imin={m['ion_imin_ratio']:.2e}"
        )

    gm_rtot = extract_gm_and_rtotal(res_dir / "baseline_multi_vd" / "VDS_m0p1_n22_des.plt", vth01)
    print(
        f"  Gm_max={gm_rtot['gm_max_nS']:.2f} nS @ Vg={gm_rtot['vg_at_gm_max_V']:.3f} V | "
        f"R_intercept={gm_rtot['r_intercept_kOhm']:.2f} kOhm | Rtot(-5V)={gm_rtot['rtot_at_vg_m5V_kOhm']:.2f} kOhm"
    )

    print("\n=== 2. Gate-Length Scaling (100..1000 nm, T = 300.15 K) ===")
    for lg_nm, nid in [(100, 23), (300, 45), (600, 67), (800, 89), (1000, 111)]:
        ith_scaled = 1e-10 * (1000.0 / lg_nm)
        m01 = extract_idvg_metrics(res_dir / "lg_scaling" / f"VDS_m0p1_n{nid}_des.plt", ith=ith_scaled)
        m10 = extract_idvg_metrics(res_dir / "lg_scaling" / f"VDS_m1p0_n{nid}_des.plt", ith=ith_scaled)
        dibl = abs(m01["vth_V"] - m10["vth_V"]) / 0.9 * 1000.0
        print(
            f"  Lg={lg_nm:4d} nm (n{nid:3d}) | Vth01={m01['vth_V']:.4f} V | Vth10={m10['vth_V']:.4f} V | "
            f"DIBL={dibl:.2f} mV/V | SS(3dec)={m10['ss_3dec_mV_dec']:.2f} mV/dec | "
            f"Ion={m10['ion_m5V_A']:.3e} A | Imin={m10['imin_A']:.3e} A | Ion/Imin={m10['ion_imin_ratio']:.2e}"
        )

    print("\n=== 3. Temperature Sweep (50..200 C, Vd = -1.0 V, Lg = 1000 nm) ===")
    for tc, nid in [(50, 123), (75, 135), (100, 147), (125, 159), (150, 171), (175, 183), (200, 195)]:
        m10 = extract_idvg_metrics(res_dir / "temp_sweep" / f"VDS_m1p0_n{nid}_des.plt", ith=1e-8)
        print(
            f"  T={tc:3d} C (n{nid}) | Vth={m10['vth_V']:.4f} V | SS(2dec)={m10['ss_2dec_mV_dec']:.2f} mV/dec | "
            f"Ion={m10['ion_m5V_A']:.3e} A | Imin={m10['imin_A']:.3e} A | Ion/Imin={m10['ion_imin_ratio']:.2e}"
        )

    print("\n=== 4. Output ID-VD Family (gaa_idvd, Lg = 1000 nm, T = 300.15 K) ===")
    for tag, vg_val in [("m2p0", -2.0), ("m2p5", -2.5), ("m3p0", -3.0), ("m5p0", -5.0)]:
        p = res_dir / "output_id_vd" / f"IDVD_vg_{tag}_n21_des.plt"
        _, cols = parse_dfise_plt(p)
        vds = cols["drain OuterVoltage"]
        ids = [abs(x) for x in cols["source TotalCurrent"]]
        id_sat = min(zip(vds, ids), key=lambda t: abs(t[0] - (-5.0)))[1]
        print(f"  Vg={vg_val:4.1f} V | pts={len(vds):2d} | |Id(Vd=-5.0 V)|={id_sat:.3e} A")


if __name__ == "__main__":
    main()
