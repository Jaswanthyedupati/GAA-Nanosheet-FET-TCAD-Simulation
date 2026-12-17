# Project Overview

## 1. Motivation and Scope

This project implements a 3D Technology Computer-Aided Design (TCAD) study of a **vertically double-stacked Gate-All-Around (GAA) polycrystalline silicon (Poly-Si) nanosheet p-type junctionless field-effect transistor (p-JLFET)** using **Synopsys Sentaurus TCAD (`T-2022.03-SP2`)**.

The simulation campaign models and investigates the GAA device architecture and electrical characteristics reported by **M.-J. Tsai *et al.*** (*IEEE Journal of the Electron Devices Society*, vol. 7, pp. 1133–1139, Nov. 2019), covering:

- **Multi-$V_D$ transfer characteristics** ($V_D = -0.1, -0.5, -1.0, -3.0\text{ V}$) at $L_G = 1000\text{ nm}$ and $T = 300.15\text{ K}$ (corresponding to Paper Fig. 9(a)–(b)).
- **Gate-length scaling** ($L_G \in \{100, 300, 600, 800, 1000\}\text{ nm}$) for Subthreshold Swing ($SS$) and Drain-Induced Barrier Lowering ($DIBL$) (Paper Fig. 9(c)–(d)).
- **Linear-regime transconductance ($g_m$) and total series resistance ($R_{\text{total}}$) extraction** at $V_D = -0.1\text{ V}$ with $W_{\text{eff}} = 4.604\ \mu\text{m}$ (Paper Fig. 10(a)–(b)).
- **Temperature-dependent behavior** from $50\,^\circ\text{C}$ ($323.15\text{ K}$) to $200\,^\circ\text{C}$ ($473.15\text{ K}$) at $V_D = -1.0\text{ V}$ and $L_G = 1000\text{ nm}$ (Paper Fig. 11(a)–(c)).
- **Output characteristics ($I_D$–$V_D$)** across $V_G \in \{-2.0, -2.5, -3.0, -5.0\}\text{ V}$ (note: the $V_G = -4.0\text{ V}$ sweep in the re-run `gaa_idvd` job `n21` aborted mid-sweep).
- **3D electrostatic and carrier-concentration distribution** in ON ($V_{GS} = -2.32\text{ V}, V_{DS} = -1.0\text{ V}$) and OFF ($V_{GS} = 0\text{ V}, V_{DS} = -1.0\text{ V}$) states (Paper Fig. 12(a)–(c)).

Multi-gate benchmark geometries (`w/o GAA` Tri-Gate and $\Omega$-Gate) from the reference paper are outside the scope of the current simulation files.

---

## 2. Device Architecture and Geometry

The simulated structure consists of two vertically stacked, horizontally wide Poly-Si nanosheets (`NS1` bottom, `NS2` top) uniformly doped p-type with Boron at $N_A = 1.0 \times 10^{18}\ \text{cm}^{-3}$ across source extension, channel, and drain extension. Both nanosheets are individually wrapped on all four sides by an $8.3\text{ nm}$ $\text{SiO}_2$ gate dielectric and surrounded by a shared $20\text{ nm}$ thick surrounding metal gate electrode (`R.GateMetal`) over a $400\text{ nm}$ buried oxide (`R.BOX`) and $200\text{ nm}$ silicon handle substrate (`R.Substrate`).

### Geometric Parameters (from `01_SDE_Geometry/sde_dvs.cmd`)

| Parameter | SWB Token | Value ($\mu\text{m}$) | Value ($\text{nm}$) | Description |
|---|---|---:|---:|---|
| Gate length | `@Lg@` | `1.0` (swept `0.1–1.0`) | `1000` (`100–1000`) | Channel length controlled by `R.GateMetal` |
| Source/drain extension | `@Lsd@` | `0.05` | `50.0` | Un-gated Poly-Si extension on each side |
| Bottom nanosheet width | `@W_NS1@` | `0.1266` | `126.6` | X-width of `NS1` |
| Bottom nanosheet thickness | `@T_NS1@` | `0.0083` | `8.3` | Z-thickness of `NS1` |
| Top nanosheet width | `@W_NS2@` | `0.0966` | `96.6` | X-width of `NS2` |
| Top nanosheet thickness | `@T_NS2@` | `0.0070` | `7.0` | Z-thickness of `NS2` |
| Gate oxide thickness | `@Tox@` | `0.0083` | `8.3` | $\text{SiO}_2$ dielectric around each nanosheet |
| Inter-sheet Poly-Si spacing | `@Tgap@` | `0.0400` | `40.0` | Vertical distance from top of `NS1` to bottom of `NS2` |
| Gate metal thickness | `@Tgate@` | `0.0200` | `20.0` | Gate electrode wrap thickness outside gate oxide |
| S/D metal pad length | `TsdMetal` | `0.0100` | `10.0` | Metal contact pad thickness in Y |
| S/D pad vertical margin | `PadOver` | `0.0020` | `2.0` | Vertical overlap above `NS2` and below `NS1` |
| S/D pad width | `W_Contact` | `0.1800` | `180.0` | $\max(0.18, \max(W_{NS1}, W_{NS2}) + 0.05)$ |
| Buried oxide thickness | `Tbox` | `0.4000` | `400.0` | $\text{SiO}_2$ BOX layer |
| Silicon substrate thickness | `Tsub` | `0.2000` | `200.0` | Silicon handle substrate |
| Uniform Boron doping | `@NA_JL@` | — | — | $1.0 \times 10^{18}\ \text{cm}^{-3}$ across all 6 Poly-Si regions |

### Verified 3D Coordinate Bounding Box (from `02_Meshing/n11_msh_Lg1000nm.tdr`)

- **X-axis:** `[-0.1416, +0.1416] µm` (Gate metal outer bounds `[-0.0916, +0.0916] µm`, substrate/BOX margin `±0.050 µm`).
- **Y-axis (for $L_G = 1.0\ \mu\text{m}$):** `[-0.0100, +1.1100] µm` (`source` contact at `Y = -0.0100`, gate spans `[0.0500, 1.0500]`, `drain` contact at `Y = 1.1100`).
- **Z-axis:** `[0.0000, 0.7119] µm`:
  - `R.Substrate`: `0.0000 → 0.2000 µm`
  - `R.BOX`: `0.2000 → 0.6000 µm`
  - `R.GateMetal` bottom: `0.6000 → 0.6200 µm`
  - `R.GateOxide_Bottom`: `0.6200 → 0.6449 µm` (enclosing `NS1` at `0.6283 → 0.6366 µm`)
  - Inter-sheet `R.GateMetal` core: `0.6449 → 0.6683 µm` (23.4 nm metal thickness between bottom and top gate oxides)
  - `R.GateOxide_Top`: `0.6683 → 0.6919 µm` (enclosing `NS2` at `0.6766 → 0.6836 µm`)
  - `R.GateMetal` top: `0.6919 → 0.7119 µm`

---

## 3. Working Principle of the GAA Poly-Si p-JLFET

Unlike conventional inversion-mode p-MOSFETs that require $n$-type channel doping and $p^+$/$n$ source/drain junctions, a **junctionless FET** uses uniform $p$-type doping ($N_A = 10^{18}\ \text{cm}^{-3}$) from source to drain:

1. **OFF State ($V_{GS} = 0\text{ V}$):** Because the nanosheets are ultra-thin ($T_{NS1} = 8.3\text{ nm}$, $T_{NS2} = 7.0\text{ nm}$), the metal/Poly-Si work-function difference and `PolySi/Oxide` fixed charge/interface traps deplete majority holes from all four sides (`360°` GAA electrostatic pinch-off). As seen in `n111_fig12_0000_des.tdr`, channel hole density drops down to $\sim 1.69 \times 10^5\text{–}10^9\ \text{cm}^{-3}$ at mid-channel (`Y = 0.55 µm`).
2. **Subthreshold & Turn-On ($V_{GS} \to V_{TH} \approx -1.32\text{ V}$):** Applying a negative gate bias lowers the potential barrier for holes, expanding the neutral/bulk conductive core in the center of both nanosheets before surface accumulation begins at higher negative overdrive.
3. **ON State ($V_{GS} < V_{TH}$, e.g. $-2.32\text{ V}$ to $-5.0\text{ V}$):** Holes conduct throughout the full Poly-Si volume (`hDensity` $\ge 10^{18}\ \text{cm}^{-3}$ in the core and up to $1.31 \times 10^{20}\ \text{cm}^{-3}$ at the oxide interface in `n111_fig12_0001_des.tdr`), while external S/D series resistance ($28.5\text{ k}\Omega$ per contact, $57\text{ k}\Omega$ total) limits linear-regime current.
4. **High-$|V_D|$ / Positive-$V_G$ GIDL Leakage:** At $V_D = -3.0\text{ V}$ or positive $V_G$ near $0\text{ V}$ to $+2.0\text{ V}$, the steep potential gradient at the gate-drain overlap edge generates peak electric fields up to $4.85 \times 10^6\ \text{V/cm}$, triggering `Band2Band` tunneling (`Band2BandGeneration` up to $2.35 \times 10^{26}\ \text{cm}^{-3}\text{s}^{-1}$ in OFF state) and creating the characteristic V-shaped minimum in $I_D$–$V_G$.
