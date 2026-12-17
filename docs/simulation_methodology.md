# TCAD Simulation Methodology

## 1. Execution Flow Order

All simulations were designed in **Synopsys Sentaurus Workbench (SWB)** using a unified 20-parameter dynamic template across three independent SWB projects:

```text
1. Sentaurus Workbench Preprocessor (spp)
   └─ Expands @...@ parameter tokens in sde_dvs.cmd, sdevice_des.cmd,
      sdevice.par, and svisual_vis.tcl from gtree.dat + gscens.dat
          │
          ▼
2. Sentaurus Structure Editor (sde -e -l n<id>_dvs.cmd) + snmesh
   └─ Builds 3D cuboid stack with Boolean "ABA", assigns contacts & Boron doping,
      places hierarchical refinement windows, invokes `snmesh -a -c boxmethod`
   └─ Outputs: n<id>_bnd.tdr, n<id>_msh.tdr
          │
          ▼
3. Sentaurus Device (sdevice pp<id>_des.cmd)
   └─ Reads n<id>_msh.tdr and sdevice.par (which includes tool material libs)
   └─ Solves coupled Poisson + Electron + Hole drift-diffusion + traps + BTBT
   └─ Outputs: DF-ISE *.plt electrical sweeps & n111_fig12_*.tdr 3D snapshots
          │
          ▼
4. Sentaurus Visual (svisual) & Python Metric Verification
   └─ Plots I-V curves, extracts Vth/SS/DIBL/gm/Rtotal, renders 3D & A-A' cuts
   └─ Python script (06_Python_Analysis/extract_electrical_metrics.py) verifies
      every metric directly from DF-ISE .plt outputs
```

---

## 2. Geometry Construction in Sentaurus Structure Editor (`01_SDE_Geometry/sde_dvs.cmd`)

### 2.1 Boolean Resolution (`"ABA"`)
The script disables automatic region renaming (`sdegeo:set-auto-region-naming OFF`) and enables `"ABA"` boolean ordering (`sdegeo:set-default-boolean "ABA"`), meaning each newly created cuboid carves out its volume from any earlier overlapping cuboid. Construction proceeds strictly outer-to-inner:

1. **Handle Substrate (`R.Substrate`, `Silicon`)** and **Buried Oxide (`R.BOX`, `SiO2`)**: Span the full footprint `[x_gate_min - 0.05, x_gate_outer + 0.05]` × `[-TsdMetal, y_drain + TsdMetal]`.
2. **Gate Electrode (`R.GateMetal`, `Metal`)**: Created as a single solid metal block spanning `[x_gate_min, x_gate_outer]` × `[y_g0, y_g1]` × `[z_gate_bot, z_gate_top]`.
3. **Gate Oxides (`R.GateOxide_Bottom`, `R.GateOxide_Top`, `SiO2`)**: Created inside the gate metal block surrounding `NS1` and `NS2` on all four sides (`±Tox` in both X and Z over `[y_g0, y_g1]`). By `"ABA"`, these oxides carve cavities out of `R.GateMetal`, leaving a $23.4\text{ nm}$ metal gate bridge in the $40\text{ nm}$ inter-sheet gap (`0.6449 → 0.6683 µm`).
4. **Stacked Nanosheets (`PolySi`)**: Each nanosheet is split axially into three contiguous regions for targeted mesh refinement and doping:
   - Bottom sheet (`NS1`, $126.6 \times 8.3\text{ nm}$): `R.Source_Bottom` (`0 → Lsd`), `R.Channel_Bottom` (`Lsd → Lsd+Lg`), `R.Drain_Bottom` (`Lsd+Lg → Ltot`).
   - Top sheet (`NS2`, $96.6 \times 7.0\text{ nm}$): `R.Source_Top`, `R.Channel_Top`, `R.Drain_Top`.
   By `"ABA"`, the channel cuboids carve the inner Poly-Si core out of the two gate oxide boxes, forming exact conformal `8.3 nm` gate oxide wraps around each nanosheet.
5. **Source and Drain Metal Pads (`R.SourceMetal`, `R.DrainMetal`, `Metal`)**: Wide metal pads (`W_Contact = 0.180 µm`, length `10 nm` in Y) straddling `z_ns1_bot - 2 nm` to `z_ns2_top + 2 nm` so both stacked sheets are shorted in parallel to the `source` and `drain` terminals.

### 2.2 Contacts and Uniform Junctionless Doping
- Four contacts are attached via `find-face-id` and `sdegeo:set-contact`:
  - `"source"`: outer `-Y` face of `R.SourceMetal` at `(0, -0.010, (z_ns1_mid + z_ns2_mid)/2)`
  - `"drain"`: outer `+Y` face of `R.DrainMetal` at `(0, y_drain + 0.010, (z_ns1_mid + z_ns2_mid)/2)`
  - `"gate"`: top `+Z` face of `R.GateMetal` at `(0, y_gmid, z_gate_top)`
  - `"substrate"`: bottom `-Z` face of `R.Substrate` at `(0, y_gmid, 0)`
- Uniform p-type Boron concentration (`Profile.JL.Boron = @NA_JL@ = 1.0e18 cm^-3`) is applied identically to all six `PolySi` regions (`R.Source_*`, `R.Channel_*`, `R.Drain_*`) via `sdedr:define-constant-profile-region`.

---

## 3. Dynamic Mesh Refinement Strategy (`01_SDE_Geometry/sde_dvs.cmd`, `02_Meshing/`)

Mesh spacing scales automatically with `@Lg@`, `@Lsd@`, `@T_NS1@`, `@T_NS2@`, and `@Tox@` so $100\text{ nm}$ to $1000\text{ nm}$ devices preserve resolution without manual editing:

| Window / Region | Max `(ΔX, ΔY, ΔZ)` [µm] | Min `(ΔX, ΔY, ΔZ)` [µm] | Purpose |
|---|---|---|---|
| `RW.Global` | `0.250, 0.250, 0.150` | `0.120, 0.120, 0.080` | Coarse substrate/BOX background |
| `RW.ActiveGate` & `Ref.Channel` | `0.040, min(0.100, Lg/8), min(0.005, Tmin/2)` | `0.020, min(0.050, Lg/16), min(0.0025, Tmin/3)` | Vertical depletion & channel transport ($2.33\text{–}3.5\text{ nm}$ Z-min) |
| `Ref.Access` (`Source/Drain_*`) | `0.050, min(0.050, Lsd/2), 0.0060` | `0.025, min(0.025, Lsd/4), 0.0030` | S/D extension transport |
| `Ref.GateOxide` | `0.010, dy_max, min(0.0040, Tox/2)` | `0.005, dy_min, min(0.0020, Tox/3)` | Lateral/vertical oxide field resolution |
| `RW.SrcEdge` & `RW.DrnEdge` | `0.020, 0.0050, 0.0030` | `0.010, 0.0020, 0.0015` | $20\text{ nm}$ Y-windows at gate edges ($1.5\text{–}2\text{ nm}$ Z/Y resolution for GIDL/BTBT) |

Mesh generation runs `(sde:build-mesh "snmesh" "-a -c boxmethod" "n@node@_msh")`, producing `32,955` vertices and `182,463` 3D tetrahedral elements (total `202,675` elements including boundaries/interfaces) for the $L_G = 1000\text{ nm}$ baseline (`02_Meshing/n11_msh_Lg1000nm.tdr`).

---

## 4. Sentaurus Device Physical Models & Parameter Calibration (`03_SDevice_Simulation/`)

### 4.1 Enabled Bulk & Interface Models (`sdevice_des.cmd`)
- **Carrier Statistics & Temperature:** `Fermi` statistics at `Temperature = @TempK@` (`300.15 K` baseline; `323.15–473.15 K` in `temp_sweep`).
- **Mobility (`PolySi`):**
  - `DopingDependence` (Masetti model calibrated in `sdevice.par`: $\mu_{p,\max} = @Mu\_p\_max@ = 260.0\text{ cm}^2/\text{Vs}$, $\mu_{\min,1} = 40.0$, $\mu_1 = 22.0$, $P_c = 9.23\times 10^{16}$, $C_r = 2.23\times 10^{17}$, $C_s = 6.10\times 10^{20}$).
  - `HighFieldSaturation` (Canali model: $v_{\text{sat},0,p} = 1.95\times 10^7\text{ cm/s}$, $\beta_p = 0.52$).
- **Recombination & Tunneling (`PolySi`):**
  - `SRH` with `Scharfetter` doping-dependent lifetime ($\tau_{\max} = 1.0\times 10^{-10}\text{ s}$).
  - `Band2Band ( Model = E2 )` with calibrated Kane/E2 tunneling parameters (`A2 = @B2B_A2@ = 3.5e20`, `B2 = @B2B_B2@ = 1.13e7`, `dDist = 1.0e-7`).
- **`PolySi/Oxide` Interface Traps & Fixed Charge:**
  - `FixedCharge`: `@Qfixed@ = 1.28e12 cm^-2`
  - Mid-gap Donor Gaussian traps: `EnergyMid = -0.25 eV` (from mid-gap), `EnergySig = 0.14 eV`, `Conc = @Dit_mid@ = 1.25e12 cm^-2`
  - Band-edge Donor Gaussian traps: `EnergyMid = -0.48 eV` (from mid-gap), `EnergySig = 0.10 eV`, `Conc = @Dit_edge@ = 3.8e12 cm^-2`
- **External Series Contact Resistance:**
  - `source` and `drain` electrodes each include `Resist = @Rsd_contact@ = 28500` $\Omega$ ($R_{SD} = 57\text{ k}\Omega$ total).

### 4.2 Coupled Solver & Bias Ramp Protocol
- **Numerical Solver (`Math`):** `Pardiso` direct solver (`Number_of_Threads = 4`), `Extrapolate`, `RelErrControl` (`ErrRef = 1e10`, `Digits = 5`, `Iterations = 80` or `100` in `gaa_idvd`, `NotDamped = 5` or `10`, `RhsMin = 1e-10`).
- **Equilibrium Step-In (`Solve`):** Staged damped initialization (`Coupled (Iterations = 100 NotDamped = 0) { Poisson }` $\to$ `{ Poisson Hole }` $\to$ `{ Poisson Electron Hole }`) to ensure convergence with stiff Poly-Si traps and BTBT.
- **Checkpointing & Prefix Isolation:**
  - `baseline_multi_vd` (`gaa_swb`): Saves checkpoints at $V_D = -0.1, -0.5, -1.0, -3.0\text{ V}$, reloads each, settles `Pre_*_` prefix at `@Vg_start@ = 0.0 V`, then sweeps `VDS_*_` to `@Vg_end@ = -5.0 V`.
  - `parametric_general` (`gaa_general`): Saves $V_D = -0.1\text{ V}$ and $-1.0\text{ V}$ checkpoints; sweeps $V_G: 0 \to -2.2\text{ V}$ at $V_D = -0.1\text{ V}$ and $V_G: @Vg\_start@ \to -5.0\text{ V}$ at $V_D = -1.0\text{ V}$, saving 3D `.tdr` snapshots at $t = 0.0$ ($V_G = 0\text{ V}$) and $t = 0.464$ ($V_G = -2.32\text{ V}$).
  - `output_id_vd` (`gaa_idvd`): Pre-biases to $V_D = -0.1\text{ V}$, ramps gate to $-5.0\text{ V}$, returns drain to $0.0\text{ V}$, and sweeps $V_D: 0 \to -5.0\text{ V}$ at stepped gate biases ($-5.0, -4.0, -3.0, -2.5, -2.0\text{ V}$).

---

## 5. Sentaurus Visual & Python Post-Processing (`05_SVisual_Analysis/`, `06_Python_Analysis/`)

- **Current Sign Convention:** For this p-FET (`drain` negative, `source` grounded), `drain TotalCurrent` is negative and `source TotalCurrent` is equal in magnitude and positive. All `svisual` 1D scripts plot `source TotalCurrent` on a logarithmic/linear Y-axis, while `extract_idvg_metrics` uses `abs(drain TotalCurrent)` or `abs(source TotalCurrent)`.
- **GIDL Guard in Metric Extraction:** Because `Band2Band` leakage produces a V-shaped current minimum $I_{\min}$ at $V_{G,\min}$ near $-0.37\text{ to }-1.07\text{ V}$ (and up to $+2\text{ V}$ in temperature sweeps), both Tcl (`svisual_helpers.tcl`) and Python (`extract_electrical_metrics.py`) restrict constant-current $V_{TH}$ and log-linear $SS$ interpolation strictly to $V_G \le V_{G,\min}$.
- **Scaled Threshold Criterion for DIBL:** Consistent with the benchmark methodology, gate-length scaling DIBL uses $I_{\text{th}}(L_G) = 10^{-10} \cdot (1\ \mu\text{m} / L_G)\text{ A}$ between $V_D = -0.1\text{ V}$ and $V_D = -1.0\text{ V}$: $\text{DIBL} = |V_{TH}(-0.1\text{ V}) - V_{TH}(-1.0\text{ V})| / 0.9 \times 1000\ [\text{mV/V}]$.
- **Total Resistance & $g_m$:** Transconductance is extracted as $g_m = |dI_D/dV_G|$ at $V_D = -0.1\text{ V}$ ($212$ bias points); total resistance $R_{\text{total}} = |V_D / I_D|$ is regressed linearly against $1 / (W_{\text{eff}} |V_G - V_{TH}|)$ with $W_{\text{eff}} = 4.604\ \mu\text{m}$ for $V_G < V_{TH} - 0.5\text{ V}$ and $x \le 0.10\ \text{V}^{-1}\mu\text{m}^{-1}$.
