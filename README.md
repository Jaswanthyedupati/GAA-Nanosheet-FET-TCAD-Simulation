# 3D TCAD Investigation of Vertically Stacked Gate-All-Around Poly-Si Nanosheet p-Type Junctionless FETs

[![Tool](https://img.shields.io/badge/TCAD-Synopsys%20Sentaurus%20T--2022.03--SP2-blue)](docs/simulation_methodology.md)
[![Device](https://img.shields.io/badge/Architecture-Stacked%20GAA%20Poly--Si%20p--JLFET-teal)](docs/project_overview.md)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

## 1. Project Overview

This repository presents a **3D Technology Computer-Aided Design (TCAD)** simulation study of a **vertically double-stacked Gate-All-Around (GAA) polycrystalline silicon (Poly-Si) nanosheet p-type junctionless field-effect transistor (p-JLFET)** implemented in **Synopsys Sentaurus TCAD (`T-2022.03-SP2`)**.

The simulation framework is parameterized in **Sentaurus Workbench (SWB)** and investigates the GAA stacked nanosheet architecture, carrier transport, short-channel scaling, temperature dependence, and gate-induced drain leakage (GIDL) / band-to-band tunneling (BTBT) behavior reported by **M.-J. Tsai *et al.*** (*IEEE Journal of the Electron Devices Society*, vol. 7, pp. 1133–1139, 2019).

---

## 2. Objectives

- Construct a fully parameterized 3D dual-nanosheet GAA Poly-Si p-JLFET geometry and anisotropic/junction-edge-refined tetrahedral mesh using **Sentaurus Structure Editor (`sde`)** and **`snmesh`**.
- Model realistic Poly-Si p-JLFET electrostatics and transport in **Sentaurus Device (`sdevice`)**, incorporating Fermi statistics, calibrated doping-dependent and high-field-saturation mobility, SRH recombination, `Band2Band (Model = E2)` tunneling, and `PolySi/Oxide` fixed charge plus Gaussian interface donor traps.
- Characterize multi-$V_D$ transfer behavior ($I_D$–$V_G$), output behavior ($I_D$–$V_D$), threshold voltage ($V_{TH}$), subthreshold swing ($SS$), $I_{ON}/I_{\min}$ ratio, Drain-Induced Barrier Lowering ($DIBL$), transconductance ($g_m$), total series resistance ($R_{\text{total}}$), gate-length scaling ($L_G = 100\text{–}1000\text{ nm}$), and temperature dependence ($50\text{–}200\,^\circ\text{C}$).
- Analyze 3D and cross-sectional hole-density distributions (`hDensity`) in ON and OFF states using **Sentaurus Visual (`svisual`)** and verify all extracted electrical metrics independently with Python.

---

## 3. Device Architecture

The transistor consists of **two vertically stacked Poly-Si nanosheets (`NS1` bottom, `NS2` top)** connected in parallel between common source (`R.SourceMetal`) and drain (`R.DrainMetal`) pads, wrapped individually by $8.3\text{ nm}$ $\text{SiO}_2$ gate oxide and completely surrounded by a $20\text{ nm}$ metal gate (`R.GateMetal`) on a $400\text{ nm}$ buried oxide (`R.BOX`) and $200\text{ nm}$ silicon substrate (`R.Substrate`).

```text
Z (um)  [Y-Z / X-Z Cross-Section at Mid-Gate, Y = 0.55 um]
0.7119 ┌────────────────────────────────────────────┐  Gate contact (+Z)
       │               R.GateMetal (20 nm)          │
0.6919 │     ┌────────────────────────────────┐     │
       │     │     R.GateOxide_Top (8.3 nm)   │     │
0.6836 │     │   ┌────────────────────────┐   │     │
       │     │   │  NS2 (96.6 nm x 7.0 nm)│   │     │  Poly-Si (NA = 1e18 cm^-3)
0.6766 │     │   └────────────────────────┘   │     │
0.6683 │     └────────────────────────────────┘     │
       │        Inter-Sheet Gate Metal (23.4 nm)    │  (Poly-Si gap Tgap = 40 nm)
0.6449 │   ┌────────────────────────────────────┐   │
       │   │     R.GateOxide_Bottom (8.3 nm)    │   │
0.6366 │   │  ┌──────────────────────────────┐  │   │
       │   │  │   NS1 (126.6 nm x 8.3 nm)    │  │   │  Poly-Si (NA = 1e18 cm^-3)
0.6283 │   │  └──────────────────────────────┘  │   │
0.6200 │   └────────────────────────────────────┘   │
0.6000 └────────────────────────────────────────────┘
0.2000 ┌────────────────────────────────────────────┐  R.BOX (SiO2, 400 nm)
0.0000 └────────────────────────────────────────────┘  R.Substrate (Si, 200 nm)
```

---

## 4. GAA Nanosheet FET Working Principle

1. **Junctionless Architecture:** Unlike conventional inversion-mode MOSFETs with $p^+$/$n$ junctions, the entire source extension, channel, and drain extension of both nanosheets are uniformly doped $p$-type with Boron ($N_A = 1.0 \times 10^{18}\ \text{cm}^{-3}$).
2. **Full Volume Depletion (OFF State, $V_{GS} = 0\text{ V}$):** Because each Poly-Si nanosheet is only $7.0\text{–}8.3\text{ nm}$ thick and is gated from all four sides (`360°` GAA), the metal/Poly-Si work-function offset and interface fixed charge fully deplete holes across the entire cross-section (`hDensity` drops to $\sim 1.69 \times 10^5\text{–}10^9\ \text{cm}^{-3}$ in `n111_fig12_0000_des.tdr`).
3. **Bulk & Accumulation Conduction (ON State, $V_{GS} < V_{TH}$):** Applying negative gate bias pulls hole bands upward, first restoring neutral bulk conduction through the nanosheet centers and then forming high-density accumulation layers near the $\text{PolySi}/\text{SiO}_2$ interfaces (`hDensity` $\sim 10^{18}\text{–}1.31 \times 10^{20}\ \text{cm}^{-3}$ in `n111_fig12_0001_des.tdr`).
4. **High-Field BTBT / GIDL Leakage:** At high drain bias ($V_D = -3.0\text{ V}$) or positive $V_G$, peak electric fields up to $4.85 \times 10^6\ \text{V/cm}$ at the gate-drain overlap induce `Band2Band` tunneling (`Band2BandGeneration` up to $2.35 \times 10^{26}\ \text{cm}^{-3}\text{s}^{-1}$ in OFF state), creating a characteristic V-shaped minimum in $I_D$–$V_G$.

---

## 5. TCAD Simulation Workflow

```mermaid
flowchart LR
    A["SWB Tree & Scenarios<br/>(gtree.dat / gscens.dat)"] --> B["Preprocessor (spp)<br/>20 @...@ Parameters"]
    B --> C["SDE Geometry & snmesh<br/>(sde_dvs.cmd -> *_msh.tdr)"]
    C --> D["SDevice Physics & Solver<br/>(sdevice_des.cmd + sdevice.par)"]
    D --> E["Outputs<br/>(*.plt & n111_fig12_*.tdr)"]
    E --> F["SVisual Tcl Scripts<br/>(05_SVisual_Analysis/*.tcl)"]
    E --> G["Python Metric Extractor<br/>(06_Python_Analysis/)"]
```

Three SWB projects organize the simulation campaign:
1. **`baseline_multi_vd` (`gaa_swb`):** Baseline $L_G = 1000\text{ nm}$ at $T = 300.15\text{ K}$ across $V_D = -0.1, -0.5, -1.0, -3.0\text{ V}$ (`n11` $\to$ `n22` $\to$ `n23`, all `done`).
2. **`output_id_vd` (`gaa_idvd`):** Output family $I_D$–$V_D$ at $L_G = 1000\text{ nm}$, $T = 300.15\text{ K}$ (`n11` `done`; `n21` completed 4 sweeps at $V_G = -2.0, -2.5, -3.0, -5.0\text{ V}$, while a re-run aborted at $V_G = -4.0\text{ V}$).
3. **`parametric_general` (`gaa_general`):**
   - `lg_scaling`: $L_G \in \{100, 300, 600, 800, 1000\}\text{ nm}$ at $V_D = -0.1, -1.0\text{ V}$ (`n11..n111`, all `done`).
   - `temp_sweep`: $T \in \{50, 75, 100, 125, 150, 175, 200\}\,^\circ\text{C}$ ($323.15\text{–}473.15\text{ K}$) at $L_G = 1000\text{ nm}$, $V_G = +2.0 \to -5.0\text{ V}$ (`n123..n195`, all `done`).
   - `n111` TDR snapshots: OFF state (`n111_fig12_0000_des.tdr`) and ON state (`n111_fig12_0001_des.tdr`).

---

## 6. Software and Tools Used

| Tool | Role | Version / Notes |
|---|---|---|
| **Synopsys Sentaurus Workbench (SWB)** | Parameterized tree management, preprocessing (`spp`), job execution (`gsub`) | `T-2022.03-SP2` |
| **Sentaurus Structure Editor (`sde`) & `snmesh`** | 3D Scheme geometry construction, doping, hierarchical mesh (`boxmethod`) | `T-2022.03-SP2` |
| **Sentaurus Device (`sdevice`)** | 3D coupled Poisson / Electron / Hole drift-diffusion, traps, BTBT (`Pardiso`, 4 threads) | `T-2022.03-SP2` |
| **Sentaurus Visual (`svisual`)** | 1D curve extraction, $g_m$ & $R_{\text{total}}$ calculation, 3D & $A\text{–}A'$ cutplane plots | `T-2022.03-SP2` |
| **Python 3** | Independent DF-ISE `.plt` parsing & numerical metric verification | Standard library (`06_Python_Analysis/`) |

---

## 7. Device Geometry and Important Parameters

### 7.1 Geometry & Doping (`01_SDE_Geometry/sde_dvs.cmd`)
- **Gate length (`@Lg@`):** `1.0 µm` baseline (swept `0.1, 0.3, 0.6, 0.8, 1.0 µm`)
- **Source/drain extension (`@Lsd@`):** `0.05 µm` (`50 nm`)
- **Bottom nanosheet (`NS1`):** `W_NS1 = 0.1266 µm` (`126.6 nm`), `T_NS1 = 0.0083 µm` (`8.3 nm`)
- **Top nanosheet (`NS2`):** `W_NS2 = 0.0966 µm` (`96.6 nm`), `T_NS2 = 0.0070 µm` (`7.0 nm`)
- **Gate oxide (`@Tox@`, $\text{SiO}_2$):** `0.0083 µm` (`8.3 nm`)
- **Inter-sheet Poly-Si spacing (`@Tgap@`):** `0.0400 µm` (`40.0 nm`)
- **Gate metal thickness (`@Tgate@`):** `0.0200 µm` (`20.0 nm`)
- **BOX / Substrate:** `Tbox = 0.4000 µm`, `Tsub = 0.2000 µm`
- **Boron doping (`@NA_JL@`):** `1.0e18 cm^-3` (uniform across source, channel, drain)
- **Baseline Mesh (`n11_msh_Lg1000nm.tdr`):** `32,955` vertices, `182,463` 3D tetrahedral elements (`202,675` total elements with boundaries/interfaces).

### 7.2 Calibrated Physics & Interface Parameters (`03_SDevice_Simulation/`)
- **External S/D contact resistance (`@Rsd_contact@`):** `28500 Ω` per contact ($R_{SD} = 57\text{ k}\Omega$ total)
- **Poly-Si hole peak mobility (`@Mu_p_max@`):** `260.0 cm^2/(V·s)` with Masetti `DopingDependence` ($\mu_{\min,1}=40.0$, $\mu_1=22.0$) and Canali `HighFieldSaturation` ($v_{\text{sat},0,p}=1.95\times 10^7\text{ cm/s}$)
- **Recombination & Tunneling:** `SRH` (`Scharfetter` $\tau_{\max}=1.0\times 10^{-10}\text{ s}$) + `Band2Band (Model = E2)` (`@B2B_A2@ = 3.5e20`, `@B2B_B2@ = 1.13e7`, `dDist = 1.0e-7`)
- **`PolySi/Oxide` Fixed Charge & Traps:** `@Qfixed@ = 1.28e12 cm^-2`; mid-gap donor Gaussian traps `@Dit_mid@ = 1.25e12 cm^-2` (`EnergyMid = -0.25`, `EnergySig = 0.14`); band-edge donor Gaussian traps `@Dit_edge@ = 3.8e12 cm^-2` (`EnergyMid = -0.48`, `EnergySig = 0.10`).
- **Gate Metal Work Function:** Base material libraries (`Metal.par`, `PolySi.par`, `SiO2.par`, `Silicon.par`) are Synopsys-proprietary files excluded from this repository; `sdevice.par` inherits the tool defaults via `#includeext`. (In the original environment, `Metal.par` used default `WorkFunction = 4.25 eV`.)

---

## 8. Simulation Methodology

1. **Hierarchical Dynamic Meshing:** Five refinement levels (`Ref.Global`, `Ref.ActiveGate`, `Ref.Channel`, `Ref.Access`, `Ref.GateOxide`, and `Ref.JuncEdge`) scale automatically with `Lg`, `Lsd`, `T_NS1`, `T_NS2`, and `Tox`, enforcing `1.5–2.0 nm` refinement at the gate-source and gate-drain overlap junctions (`RW.SrcEdge`, `RW.DrnEdge`) to resolve BTBT electric fields.
2. **Staged Solver Initialization:** Coupled nonlinear solves use `NotDamped = 0` sequentially over `{ Poisson }` $\to$ `{ Poisson Hole }` $\to$ `{ Poisson Electron Hole }` before enabling `Pardiso` (`Digits = 5`, `NotDamped = 5` or `10`, `4` threads) to prevent RHS divergence caused by stiff interface traps and BTBT.
3. **Bias Checkpointing & Prefix Isolation:** Intermediate `Save`/`Load` checkpoints at each target $V_D$ avoid re-ramping from equilibrium, while `Pre_*_` current prefixes isolate pre-sweep settling points from `VDS_*_` and `IDVD_*_` sweeps.

See [docs/simulation_methodology.md](docs/simulation_methodology.md) for full implementation details.

---

## 9. Electrical Characteristics Investigated

- **Transfer Characteristics ($I_D$–$V_G$):** Linear ($V_D = -0.1\text{ V}$, 212 points) and multi-$V_D$ saturation/GIDL sweeps ($V_D = -0.5, -1.0, -3.0\text{ V}$).
- **Output Characteristics ($I_D$–$V_D$):** $V_D = 0 \to -5.0\text{ V}$ across $V_G = -2.0, -2.5, -3.0, -5.0\text{ V}$ (`51` points each; $V_G = -4.0\text{ V}$ omitted due to re-run abort).
- **Threshold Voltage ($V_{TH}$):** Constant-current extraction at $I_{\text{th}} = 10\text{ nA}$ (baseline & $T$-sweep) and length-scaled $I_{\text{th}} = 10^{-10}\cdot(1\,\mu\text{m}/L_G)\text{ A}$ ($L_G$-scaling DIBL).
- **Subthreshold Swing ($SS$):** Log-linear extraction over 3 decades ($10^{-11}\text{ to }10^{-8}\text{ A}$) for room-temperature sweeps and 2 decades ($10^{-10}\text{ to }10^{-8}\text{ A}$) for temperature sweeps, restricted strictly to $V_G \le V_{G,\min}$ (GIDL guard).
- **$I_{ON}/I_{\min}$ Current Ratio:** Computed between $V_G = -5.0\text{ V}$ and minimum off-state current $I_{\min}$.
- **DIBL:** $|V_{TH}(V_D=-0.1\text{ V}) - V_{TH}(V_D=-1.0\text{ V})| / 0.9\ [\text{V/V}]$.
- **Transconductance ($g_m$) & Total Resistance ($R_{\text{total}}$):** Extracted from $V_D = -0.1\text{ V}$ (`gaa_swb` `n22`), with $W_{\text{eff}} = 4.604\ \mu\text{m}$.

---

## 10. Results and Observations (Strictly Verified from `.plt` & `.tdr` Outputs)

### 10.1 Baseline Multi-$V_D$ Performance (`gaa_swb` Node `22`, $L_G = 1000\text{ nm}$, $T = 300.15\text{ K}$)

| $V_D$ (V) | Points | $V_{TH}$ @ $10\text{ nA}$ (V) | $SS$ (3-dec, mV/dec) | $I_{ON}$ @ $V_G=-5\text{ V}$ (A) | $I_{\min}$ (A) | $V_{G,\min}$ (V) | $I_{ON}/I_{\min}$ |
|---:|---:|---:|---:|---:|---:|---:|---:|
| `-0.1` | 212 | `-1.3231` | `105.31` | `9.734e-07` | `5.114e-17` | `-0.368` | `1.90e+10` |
| `-0.5` | 45 | `-1.3156` | `103.10` | `4.769e-06` | `6.520e-16` | `-0.587` | `7.31e+09` |
| `-1.0` | 49 | `-1.3154` | `103.11` | `9.254e-06` | `6.478e-14` | `-0.714` | `1.43e+08` |
| `-3.0` | 47 | `-1.3136` | *N/A* ($I_{\min} > 10^{-10}\text{ A}$) | `2.358e-05` | `5.060e-10` | `-1.069` | `4.66e+04` |

- **Peak Transconductance ($V_D = -0.1\text{ V}$):** $g_{m,\max} = 879.84\text{ nS}$ at $V_G = -1.656\text{ V}$.
- **Total Resistance ($V_D = -0.1\text{ V}$):** $R_{\text{total}}(V_G=-5\text{ V}) = 102.73\text{ k}\Omega$; linear extrapolation vs. $1/(W_{\text{eff}}|V_G - V_{TH}|)$ yields intercept $R_{\text{intercept}} = 85.43\text{ k}\Omega$.

### 10.2 Gate-Length Scaling (`gaa_general` `lg_scaling`, $T = 300.15\text{ K}$)

| $L_G$ (nm) | Node | $V_{TH}(V_D=-0.1\text{ V})$ (V) | $V_{TH}(V_D=-1.0\text{ V})$ (V) | $DIBL$ (mV/V) | $SS$ ($V_D=-1.0\text{ V}$, mV/dec) | $I_{ON}$ (A) | $I_{\min}$ (A) | $I_{ON}/I_{\min}$ |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `100` | `n23` | `-1.0867` | `-1.0748` | `13.25` | `93.51` | `1.061e-05` | `1.381e-13` | `7.68e+07` |
| `300` | `n45` | `-1.0971` | `-1.0915` | `6.22` | `96.74` | `1.028e-05` | `2.602e-14` | `3.95e+08` |
| `600` | `n67` | `-1.0993` | `-1.0947` | `5.02` | `99.95` | `9.801e-06` | `2.566e-14` | `3.82e+08` |
| `800` | `n89` | `-1.0997` | `-1.0955` | `4.67` | `101.57` | `9.518e-06` | `4.593e-14` | `2.07e+08` |
| `1000` | `n111` | `-1.1000` | `-1.0958` | `4.59` | `102.78` | `9.254e-06` | `3.852e-14` | `2.40e+08` |

### 10.3 Temperature Sweep (`gaa_general` `temp_sweep`, $L_G = 1000\text{ nm}$, $V_D = -1.0\text{ V}$)

| $T$ (°C / K) | Node | $V_{TH}$ @ $10\text{ nA}$ (V) | $SS$ (2-dec, mV/dec) | $I_{ON}$ @ $V_G=-5\text{ V}$ (A) | $I_{\min}$ (A) | $I_{ON}/I_{\min}$ |
|---:|---:|---:|---:|---:|---:|---:|
| `50` / `323.15` | `n123` | `-1.2850` | `114.77` | `8.842e-06` | `5.945e-14` | `1.49e+08` |
| `75` / `348.15` | `n135` | `-1.2457` | `115.95` | `8.454e-06` | `1.284e-13` | `6.59e+07` |
| `100` / `373.15` | `n147` | `-1.2123` | `119.46` | `8.120e-06` | `1.640e-13` | `4.95e+07` |
| `125` / `398.15` | `n159` | `-1.1766` | `122.16` | `7.833e-06` | `3.796e-13` | `2.06e+07` |
| `150` / `423.15` | `n171` | `-1.1458` | `127.61` | `7.586e-06` | `7.682e-13` | `9.87e+06` |
| `175` / `448.15` | `n183` | `-1.1139` | `132.87` | `7.372e-06` | `1.784e-12` | `4.13e+06` |
| `200` / `473.15` | `n195` | `-1.0803` | `138.48` | `7.187e-06` | `4.246e-12` | `1.69e+06` |

### 10.4 Output $I_D$–$V_D$ Characteristics (`gaa_idvd` Node `21`, $L_G = 1000\text{ nm}$, $T = 300.15\text{ K}$)

| $V_G$ (V) | Points | $|I_D|$ at $V_D = -5.0\text{ V}$ (A) | File / Status |
|---:|---:|---:|---|
| `-2.0` | 51 | `1.965e-06` | `IDVD_vg_m2p0_n21_des.plt` (valid) |
| `-2.5` | 51 | `5.636e-06` | `IDVD_vg_m2p5_n21_des.plt` (valid) |
| `-3.0` | 51 | `1.031e-05` | `IDVD_vg_m3p0_n21_des.plt` (valid) |
| `-4.0` | 0 | *Unavailable* | Dec 8 re-run aborted at $V_D = -4.0\text{ V}$ (`n21_des.sta`: `aborted`) |
| `-5.0` | 51 | `2.981e-05` | `IDVD_vg_m5p0_n21_des.plt` (valid) |

### 10.5 3D Electrostatic & Carrier Bounds (from `04_Simulation_Results/tdr_snapshots/`)
- **OFF State (`n111_fig12_0000_des.tdr`, $V_{GS} = 0\text{ V}, V_{DS} = -1.0\text{ V}$):**
  - `hDensity`: $1.6893 \times 10^5\text{ to }1.0000 \times 10^{18}\ \text{cm}^{-3}$ (full channel volume pinch-off).
  - `ElectrostaticPotential`: $-1.4744\text{ to }+0.3837\text{ V}$; `ElectricField` components: $[-4.85 \times 10^6, +4.29 \times 10^6]\ \text{V/cm}$.
  - `Band2BandGeneration`: up to $2.3483 \times 10^{26}\ \text{cm}^{-3}\text{s}^{-1}$ at the high-field drain edge.
- **ON State (`n111_fig12_0001_des.tdr`, $V_{GS} = -2.32\text{ V}, V_{DS} = -1.0\text{ V}$):**
  - `hDensity`: $1.0885 \times 10^{10}\text{ to }1.3076 \times 10^{20}\ \text{cm}^{-3}$ (bulk + interface accumulation conduction).
  - `ElectrostaticPotential`: $-1.9363\text{ to }+0.2707\text{ V}$; `Band2BandGeneration` $\le 1.05 \times 10^{-7}\ \text{cm}^{-3}\text{s}^{-1}$.

---

## 11. Simulation Images and Graphs

All images below are the original **Sentaurus Visual (`svisual`)** GUI captures saved in [`07_Images/`](07_Images/).

> **Data Availability Note for Unexported Image Views:** Pre-rendered PNG screenshots for **Mesh visualization**, **Electrostatic Potential**, **Electric-Field distribution**, and **$I_D$–$V_D$ output curves** are not included as standalone PNGs in the original `plots_gui/` archive. However, the underlying simulation files for all four are preserved in the repository (`02_Meshing/n11_msh_Lg1000nm.tdr`, `04_Simulation_Results/tdr_snapshots/n111_fig12_*_des.tdr` containing `ElectrostaticPotential` and `ElectricField`, and `04_Simulation_Results/output_id_vd/IDVD_vg_*_n21_des.plt`) and can be opened directly in Sentaurus Visual (`05_SVisual_Analysis/`).

### 11.1 3D Device Structure & Carrier Distribution (`Fig. 12`)

| 3D GAA Stacked Structure | ON-State 3D `hDensity` ($V_{ov} \approx -1\text{ V}$) | ON-State $A\text{–}A'$ Cutplane ($Y = 0.55\ \mu\text{m}$) |
| :---: | :---: | :---: |
| ![3D GAA Structure](07_Images/fig12a_structure_3d.png) | ![ON-State 3D hDensity](07_Images/fig12b_on_3d_hdensity.png) | ![ON-State Cross-Section](07_Images/fig12b_on_cut_hdensity.png) |

| OFF-State 3D `hDensity` ($V_{GS} = 0\text{ V}$) | OFF-State $A\text{–}A'$ Cutplane ($Y = 0.55\ \mu\text{m}$) |
| :---: | :---: |
| ![OFF-State 3D hDensity](07_Images/fig12c_off_3d_hdensity.png) | ![OFF-State Cross-Section](07_Images/fig12c_off_cut_hdensity.png) |

### 11.2 Transfer Characteristics, $SS$, & $DIBL$ Scaling (`Fig. 9`)

| $I_D$–$V_G$ at $V_D = -0.1\text{ V}$ | Multi-$V_D$ $I_D$–$V_G$ ($-0.5, -1.0, -3.0\text{ V}$) |
| :---: | :---: |
| ![Id-Vg at Vd=-0.1V](07_Images/fig09a_idvg_vd_m0p1.png) | ![Multi-Vd Id-Vg](07_Images/fig09b_idvg_multi_vd.png) |

| $SS$ vs. Gate Length ($100\text{–}1000\text{ nm}$) | $DIBL$ vs. Gate Length ($100\text{–}1000\text{ nm}$) |
| :---: | :---: |
| ![SS vs Lg](07_Images/fig09c_ss_vs_lg.png) | ![DIBL vs Lg](07_Images/fig09d_dibl_vs_lg.png) |

### 11.3 Transconductance ($g_m$) and Total Resistance ($R_{\text{total}}$) (`Fig. 10`)

| Log $|I_D|$ & $g_m$ vs. $V_G$ ($V_D = -0.1\text{ V}$) | $R_{\text{total}}$ vs. $1/(W_{\text{eff}}|V_G - V_{TH}|)$ |
| :---: | :---: |
| ![Id-Vg and gm](07_Images/fig10a_idvg_gm.png) | ![Rtotal extraction](07_Images/fig10b_rtotal_vs_inv_vov.png) |

### 11.4 Temperature Dependence ($50\text{–}200\,^\circ\text{C}$, `Fig. 11`)

| $I_D$–$V_G$ ($50\text{–}200\,^\circ\text{C}$) | $SS$ vs. Temperature | $V_{TH}$ vs. Temperature |
| :---: | :---: | :---: |
| ![Temp Id-Vg](07_Images/fig11a_temp_idvg.png) | ![SS vs Temp](07_Images/fig11b_ss_vs_temp.png) | ![Vth vs Temp](07_Images/fig11c_vth_vs_temp.png) |

---

## 12. Repository Structure

```text
GAA-Nanosheet-FET-TCAD-Simulation/
├── README.md
├── LICENSE
├── .gitignore
├── .gitattributes
├── docs/
│   ├── project_overview.md
│   ├── simulation_methodology.md
│   └── file_description.md
├── 01_SDE_Geometry/
│   ├── sde_dvs.cmd
│   ├── sde_dvs.prf
│   └── preprocessed_examples/
├── 02_Meshing/
│   ├── n11_bnd_Lg1000nm.tdr                  (Git LFS)
│   ├── n11_msh_Lg1000nm.tdr                  (Git LFS)
│   └── lg_scaling_meshes/                    (Git LFS)
├── 03_SDevice_Simulation/
│   ├── baseline_multi_vd/
│   ├── output_id_vd/
│   └── parametric_general/
├── 04_Simulation_Results/
│   ├── baseline_multi_vd/                    (*.plt)
│   ├── output_id_vd/                         (*.plt)
│   ├── lg_scaling/                           (*.plt)
│   ├── temp_sweep/                           (*.plt)
│   └── tdr_snapshots/                        (*.tdr, Git LFS)
├── 05_SVisual_Analysis/
│   ├── *.tcl
│   ├── swb_node_scripts/
│   └── shell_launchers/
├── 06_Python_Analysis/
│   ├── extract_electrical_metrics.py
│   └── requirements.txt
├── 07_Images/
│   └── fig09a..fig12c_*.png                  (14 SVisual GUI captures)
└── references/
    ├── README.md
    └── references.bib
```

---

## 13. Instructions for Reproducing the Simulations

### 13.1 Verify Extracted Metrics Locally (Python, No TCAD License Required)
```bash
python 06_Python_Analysis/extract_electrical_metrics.py
```

### 13.2 Reproduce Plots in Sentaurus Visual (Linux TCAD Environment)
```bash
source /path/to/synopsys/sentaurus/bashrc
cd 05_SVisual_Analysis
svisual -bx plot_all_svisual.tcl          # Batch export to 07_Images/svisual_exports/
./shell_launchers/open_svisual.sh all     # Interactive GUI with all 14 plot tabs
```

### 13.3 Re-Run Full 3D TCAD Simulations in Sentaurus Workbench
Note: Synopsys default material libraries (`Metal.par`, `PolySi.par`, `SiO2.par`, `Silicon.par`) are excluded from this repository for licensing compliance and resolve automatically from your local `$STROOT` Sentaurus installation when running inside an SWB project directory:
```bash
source /path/to/synopsys/sentaurus/bashrc
export STDB=/path/to/your/swb_workspace
# Copy 01_SDE_Geometry/sde_dvs.* and 03_SDevice_Simulation/<project>/* into $STDB/<project>/
spp "$STDB/<project>" && gsub -verbose -q local:default -e all "$STDB/<project>"
```

---

## 14. Limitations and Future Improvements

- **Incomplete $I_D$–$V_D$ Re-Run (`gaa_idvd`):** In the re-run of `gaa_idvd` node `n21`, the $V_G = -4.0\text{ V}$ sweep aborted mid-ramp (`n21_des.sta`: `aborted`), leaving 4 valid $51$-point curves ($V_G = -2.0, -2.5, -3.0, -5.0\text{ V}$) and an empty $V_G = -4.0\text{ V}$ file (excluded). Re-running `n21` with tighter `MinStep` / split $V_D$ stepping will restore the full 5-curve family.
- **Smooth Poly-Si Channel Assumption:** The calibrated bulk `ConstantMobility` ($\mu_{p,\max} = 260\text{ cm}^2/\text{Vs}$) models smooth cuboid sheets without explicit grain-boundary barriers or `Enormal` surface-roughness scattering, resulting in higher peak $g_m$ ($879.84\text{ nS}$) than experimental measurements ($622\text{ nS}$).
- **Quantum Confinement:** Because the nanosheets are $7.0\text{–}8.3\text{ nm}$ thick, enabling `QuantumPotential` (density-gradient model) is recommended for future $V_{TH}$ accuracy refinements.
- **Multi-Gate & Work-Function Extensions:** Future work can add Tri-Gate / $\Omega$-Gate (`w/o GAA`) geometries from Tsai *et al.* and sweep gate metal work functions alongside `Qfixed`.
- **Steady-State GIDL Pinning at $T > 50\,^\circ\text{C}$:** Under steady-state DC drift-diffusion, minority electron inversion at positive $V_G$ pins channel potential above $+0.2\text{ V}$, flattening the high-$V_G$ GIDL branch in Fig. 11(a).

---

## 15. References

1. M.-J. Tsai *et al.*, *"Fabrication and Characterization of Stacked Poly-Si Nanosheet With Gate-All-Around and Multi-Gate Junctionless Field Effect Transistors,"* *IEEE J. Electron Devices Soc.*, vol. 7, pp. 1133–1139, Nov. 2019. DOI: `10.1109/JEDS.2019.2952150`.
2. J.-P. Colinge *et al.*, *"Nanowire transistors without junctions,"* *Nature Nanotechnology*, vol. 5, no. 3, pp. 225–229, Mar. 2010. DOI: `10.1038/nnano.2010.15`.

See [references/references.bib](references/references.bib) for BibTeX citations.
