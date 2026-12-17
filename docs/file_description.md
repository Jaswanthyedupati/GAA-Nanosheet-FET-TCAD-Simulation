# File Description and Simulation Provenance

## 1. Repository File Inventory

### Root Configuration & Documentation
| Path | Purpose |
|---|---|
| `README.md` | Complete project report, device architecture, extracted metrics, figures, and reproduction guide |
| `LICENSE` | MIT License for user-authored scripts and docs (with third-party Synopsys disclaimer) |
| `.gitignore` | Excludes proprietary Synopsys library `.par` files, SWB job logs, `.sav` checkpoints, and caches |
| `.gitattributes` | Configures Git LFS (`*.tdr`) for binary structure, mesh, and 3D field snapshot files |

### `docs/` — Technical Documentation
| Path | Purpose |
|---|---|
| `docs/project_overview.md` | Device architecture, exact 3D coordinate stack, dimensions, and junctionless physics |
| `docs/simulation_methodology.md` | End-to-end execution order across SDE, snmesh, SDevice, and SVisual |
| `docs/file_description.md` | File-by-file inventory, SWB node status audit, and exclusion policy |

### `01_SDE_Geometry/` — Structure Editor Scripts
| Path | Original SWB Source | Purpose |
|---|---|---|
| `sde_dvs.cmd` | `gaa_swb/sde_dvs.cmd` (identical across all 3 projects) | Parameterized 3D Scheme script building substrate, BOX, GAA metal, oxides, 2 stacked nanosheets, contacts, Boron doping, and refinement windows |
| `sde_dvs.prf` | `gaa_swb/sde_dvs.prf` | SWB SDE batch preference configuration |
| `preprocessed_examples/pp11_dvs_Lg100nm.cmd` | `gaa_general/pp11_dvs.cmd` | Preprocessed SDE script (`Lg = 0.1 µm`) |
| `preprocessed_examples/pp11_dvs_Lg1000nm.cmd` | `gaa_swb/pp11_dvs.cmd` | Preprocessed SDE script (`Lg = 1.0 µm`) |

### `02_Meshing/` — Boundary & 3D Mesh Structures (Git LFS)
| Path | Original SWB Source | Size | Purpose |
|---|---|---:|---|
| `n11_bnd_Lg1000nm.tdr` | `gaa_swb/n11_bnd.tdr` | 72 KB | 3D boundary-representation model (`Lg = 1000 nm`) |
| `n11_msh_Lg1000nm.tdr` | `gaa_swb/n11_msh.tdr` | 1.37 MB | Baseline 3D tetrahedral mesh (`32,955` vertices, `182,463` tetrahedra) |
| `lg_scaling_meshes/n11_bnd_Lg100nm.tdr` | `gaa_general/n11_bnd.tdr` | 72 KB | Boundary geometry for `Lg = 100 nm` |
| `lg_scaling_meshes/n11_msh_Lg100nm.tdr` | `gaa_general/n11_msh.tdr` | 1.09 MB | 3D mesh for `Lg = 100 nm` |
| `lg_scaling_meshes/n33_bnd_Lg300nm.tdr` | `gaa_general/n33_bnd.tdr` | 72 KB | Boundary geometry for `Lg = 300 nm` |
| `lg_scaling_meshes/n33_msh_Lg300nm.tdr` | `gaa_general/n33_msh.tdr` | 1.30 MB | 3D mesh for `Lg = 300 nm` |
| `lg_scaling_meshes/n55_bnd_Lg600nm.tdr` | `gaa_general/n55_bnd.tdr` | 72 KB | Boundary geometry for `Lg = 600 nm` |
| `lg_scaling_meshes/n55_msh_Lg600nm.tdr` | `gaa_general/n55_msh.tdr` | 1.54 MB | 3D mesh for `Lg = 600 nm` |
| `lg_scaling_meshes/n77_bnd_Lg800nm.tdr` | `gaa_general/n77_bnd.tdr` | 72 KB | Boundary geometry for `Lg = 800 nm` |
| `lg_scaling_meshes/n77_msh_Lg800nm.tdr` | `gaa_general/n77_msh.tdr` | 1.53 MB | 3D mesh for `Lg = 800 nm` |

### `03_SDevice_Simulation/` — Sentaurus Device & SWB Configuration
Three subdirectories correspond to the three SWB projects (`gaa_swb`, `gaa_idvd`, `gaa_general`), each containing `sdevice_des.cmd`, `sdevice_des.prf`, `sdevice.par` (user parameter overrides), `gtree.dat`, `gscens.dat`, and representative preprocessed `pp*_des.cmd` files.

### `04_Simulation_Results/` — Verified Numerical & 3D Field Outputs
| Subfolder | Contents | Status & Notes |
|---|---|---|
| `baseline_multi_vd/` | `VDS_m0p1_n22_des.plt`, `m0p5`, `m1p0`, `m3p0` | All 4 sweeps from `gaa_swb` node `22` (`done`) |
| `output_id_vd/` | `IDVD_vg_m2p0_n21_des.plt`, `m2p5`, `m3p0`, `m5p0` | 51-pt output sweeps for $V_G = -2.0, -2.5, -3.0, -5.0\text{ V}$; `IDVD_vg_m4p0_n21_des.plt` omitted because Dec 8 re-run aborted with 0 points |
| `lg_scaling/` | `VDS_m0p1_n{23,45,67,89,111}_des.plt` & `VDS_m1p0_n*_des.plt` | All 5 gate-length pairs (`100–1000 nm`) from `gaa_general` (`done`) |
| `temp_sweep/` | `VDS_m0p1_n{123..195}_des.plt` & `VDS_m1p0_n*_des.plt` | All 7 temperature points (`50–200 °C`) from `gaa_general` (`done`) |
| `tdr_snapshots/` | `n111_fig12_0000_des.tdr` (OFF), `n111_fig12_0001_des.tdr` (ON) | 3D electrostatic/carrier snapshots (`4.29 MB` & `4.10 MB`, Git LFS) |

### `05_SVisual_Analysis/` — Sentaurus Visual Tcl & Shell Scripts
Portable versions of the Sentaurus Visual Tcl scripts (`svisual_helpers.tcl`, `plot_fig09ab_transfer.tcl`, `plot_fig09cd_lg_scaling.tcl`, `plot_fig10_idvd_gm_rtot.tcl`, `plot_fig11abc_temperature.tcl`, `plot_fig12abc_hdensity.tcl`, `plot_all_svisual.tcl`, `open_all_svisual_gui.tcl`), SWB interactive node scripts (`swb_node_scripts/`), and shell launchers (`shell_launchers/`), updated to use relative repository paths or `$STDB`.

### `06_Python_Analysis/` — Independent Verification Utility
- `extract_electrical_metrics.py`: Pure-Python DF-ISE `.plt` parser verifying $V_{TH}$, $SS$, $DIBL$, $I_{ON}/I_{\min}$, $g_{m,\max}$, and $R_{\text{total}}$ directly from `04_Simulation_Results/`.

### `07_Images/` — Simulation Plots & 3D/2D Visualizations
Contains all **14 original Sentaurus Visual GUI screenshots** (`fig09a_idvg_vd_m0p1.png` through `fig12c_off_cut_hdensity.png`) preserved directly from the project's `plots_gui/` output.

---

## 2. Log-Verified Simulation Status Audit

Inspection of the original `.sta`, `.err`, `.log`, and `gsummary.txt` files revealed the exact execution state:

| SWB Project | SDE Nodes | SDevice Nodes | SVisual Nodes | Verified Notes |
|---|---|---|---|---|
| `gaa_swb` | `n11` (`done`, 11 s) | `n22` (`done`, 802 s) | `n23` (`done`, 321 s) | Complete; all 4 `VDS_*` `.plt` files valid (`212`, `45`, `49`, `47` pts). |
| `gaa_general` | `n11,n33,n55,n77,n99` (`done`, 9–13 s each) | `n23..n195` (all 12 `done`, 298–646 s each) | `n196..199, n201..207` (`done`); `n200` (`failed`) | All device simulations succeeded; `n200_vis` failed only on X11 disconnect (`The X11 connection broke`) after printing metrics and loading all 8 plots in `n200_vis.out`. |
| `gaa_idvd` | `n11` (`done`, 12 s) | `n21` (`aborted` on Dec 8 re-run) | `n22` (`done`, 12 s) | First Dec 6 run exited `0` (`477 s`); Dec 8 re-run completed `VG = -5.0 V` (`51 pts`) and aborted during `VG = -4.0 V` at `t = 0.80 → 0.82` (`n21_des.log`), leaving `IDVD_vg_m4p0_n21_des.plt` empty (`0 pts`) while `m2p0`, `m2p5`, `m3p0` (`51 pts` each) remained from the completed Dec 6 run. |

---

## 3. Excluded Files (Licensing, Confidentiality & Hygiene)

1. **Synopsys Proprietary Parameter Libraries (Excluded):** `Metal.par`, `PolySi.par`, `SiO2.par`, `Silicon.par`, and preprocessed `pp*_des.par` files carry Synopsys proprietary copyright restrictions and are excluded via `.gitignore`. Only user-written `sdevice.par` override files are retained.
2. **Institutional Server Logs & SWB Caches (Excluded):** `*.log`, `*.out`, `*.job`, `*.err`, `*.sta`, `cmlog.txt`, `glog.txt`, `gsummary.txt`, `.database`, `.history`, `.status`, `gbookmarks_*`, `SWB_layout*`, `sv_report_crash_*.log`, `SVisualTcl.log*`, and `*.sav` binary checkpoints (`~5.3 MB`) were excluded to avoid exposing lab hostnames, internal IP addresses, account paths, and redundant intermediate files.
3. **Incomplete / Intermediate `.plt` Files (Excluded):** `Pre_bias_n21_des.plt`, `n21_des.plt`, and the empty `0`-row `IDVD_vg_m4p0_n21_des.plt` were excluded from `04_Simulation_Results/output_id_vd/`.
4. **Provenance Notice on Binary `.tdr` Files:** The binary HDF5 `.tdr` files in `02_Meshing/` and `04_Simulation_Results/tdr_snapshots/` retain Sentaurus Workbench internal `collection/tag_group_0` provenance tags from the simulation host. Because of those provenance tags, the repository is maintained as **private** unless those tags are stripped or regenerated.
