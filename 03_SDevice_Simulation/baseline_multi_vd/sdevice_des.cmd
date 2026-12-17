# =====================================================================
# DOUBLE STACKED POLY-Si GAA P-TYPE JUNCTIONLESS FET (DYNAMIC SWB)
# Multi-Vd Baseline (Fig. 9a-b & Fig. 10a-b) - T-2022.03-SP2
# Reference: M.-J. Tsai et al., IEEE JEDS, Vol. 7, pp. 1133-1139, 2019
# =====================================================================

File {
    Grid      = "@tdr@"
    Parameter = "@parameter@"
    Plot      = "@tdrdat@"
    Current   = "@plot@"
    Output    = "@log@"
}

Electrode {
    { Name = "source"    Voltage = 0.0 Resist = @Rsd_contact@ }
    { Name = "drain"     Voltage = 0.0 Resist = @Rsd_contact@ }
    { Name = "gate"      Voltage = 0.0 }
    { Name = "substrate" Voltage = 0.0 }
}

Physics {
    Temperature = @TempK@
    Fermi
    Mobility (
        DopingDependence
        HighFieldSaturation
    )
    Recombination (
        SRH
        Band2Band ( Model = E2 )
    )
}

Physics (MaterialInterface="PolySi/Oxide") {
    Traps (
        ( FixedCharge Conc = @Qfixed@ )
        ( Donor Gaussian EnergyMid = -0.25 fromMidBandGap EnergySig = 0.14 Conc = @Dit_mid@ )
        ( Donor Gaussian EnergyMid = -0.48 fromMidBandGap EnergySig = 0.10 Conc = @Dit_edge@ )
    )
}

Plot {
    Potential
    ElectricField/Vector
    eDensity
    hDensity
    eCurrent/Vector
    hCurrent/Vector
    Band2BandGeneration
}

Math {
    Extrapolate
    RelErrControl
    ErrRef(electron) = 1e10
    ErrRef(hole)     = 1e10
    Digits           = 5
    Iterations       = 80
    NotDamped        = 5
    Method           = Pardiso
    Number_of_Threads = 4
    RhsMin           = 1e-10
}

Solve {
    # 1. Initial equilibrium at Vg = 0 V, Vd = 0 V (damped step-in for stiff Poly-Si traps)
    Coupled (Iterations = 100 NotDamped = 0) { Poisson }
    Coupled (Iterations = 100 NotDamped = 0) { Poisson Hole }
    Coupled (Iterations = 100 NotDamped = 0) { Poisson Electron Hole }

    # 2. Monotonic drain ramp saving states at Vd = -0.1, -0.5, -1.0, -3.0 V
    Quasistationary (
        InitialStep = 0.1 MinStep = 1e-6 MaxStep = 0.25
        Goal { Name = "drain" Voltage = -0.1 }
    ) { Coupled { Poisson Electron Hole } }
    Save ( FilePrefix = "n@node@_vd01" )

    Quasistationary (
        InitialStep = 0.1 MinStep = 1e-6 MaxStep = 0.25
        Goal { Name = "drain" Voltage = -0.5 }
    ) { Coupled { Poisson Electron Hole } }
    Save ( FilePrefix = "n@node@_vd05" )

    Quasistationary (
        InitialStep = 0.05 MinStep = 1e-6 MaxStep = 0.20
        Goal { Name = "drain" Voltage = -1.0 }
    ) { Coupled { Poisson Electron Hole } }
    Save ( FilePrefix = "n@node@_vd10" )

    Quasistationary (
        InitialStep = 0.05 MinStep = 1e-6 MaxStep = 0.15
        Goal { Name = "drain" Voltage = -3.0 }
    ) { Coupled { Poisson Electron Hole } }
    Save ( FilePrefix = "n@node@_vd30" )

    # 3. SWEEP 1: Vds = -0.1 V (Fig. 9a & Fig. 10a-b, fine 25 mV step resolution + Vg=0 point)
    Load ( FilePrefix = "n@node@_vd01" )
    NewCurrentPrefix = "Pre_m0p1_"
    Quasistationary (
        InitialStep = 0.5 MinStep = 1e-6 MaxStep = 0.5
        Goal { Name = "gate" Voltage = @Vg_start@ }
    ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "VDS_m0p1_"
    Coupled { Poisson Electron Hole }
    Quasistationary (
        InitialStep = 0.002 MinStep = 1e-8 MaxStep = 0.005
        Increment = 1.4 Decrement = 2.0
        Goal { Name = "gate" Voltage = @Vg_end@ }
    ) { Coupled { Poisson Electron Hole } }

    # 4. SWEEP 2: Vds = -0.5 V (Fig. 9b)
    Load ( FilePrefix = "n@node@_vd05" )
    NewCurrentPrefix = "Pre_m0p5_"
    Quasistationary (
        InitialStep = 0.5 MinStep = 1e-6 MaxStep = 0.5
        Goal { Name = "gate" Voltage = @Vg_start@ }
    ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "VDS_m0p5_"
    Coupled { Poisson Electron Hole }
    Quasistationary (
        InitialStep = 0.01 MinStep = 1e-8 MaxStep = 0.025
        Increment = 1.4 Decrement = 2.0
        Goal { Name = "gate" Voltage = @Vg_end@ }
    ) { Coupled { Poisson Electron Hole } }

    # 5. SWEEP 3: Vds = -1.0 V (Fig. 9b)
    Load ( FilePrefix = "n@node@_vd10" )
    NewCurrentPrefix = "Pre_m1p0_"
    Quasistationary (
        InitialStep = 0.5 MinStep = 1e-6 MaxStep = 0.5
        Goal { Name = "gate" Voltage = @Vg_start@ }
    ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "VDS_m1p0_"
    Coupled { Poisson Electron Hole }
    Quasistationary (
        InitialStep = 0.01 MinStep = 1e-8 MaxStep = 0.025
        Increment = 1.4 Decrement = 2.0
        Goal { Name = "gate" Voltage = @Vg_end@ }
    ) { Coupled { Poisson Electron Hole } }

    # 6. SWEEP 4: Vds = -3.0 V (Fig. 9b)
    Load ( FilePrefix = "n@node@_vd30" )
    NewCurrentPrefix = "Pre_m3p0_"
    Quasistationary (
        InitialStep = 0.5 MinStep = 1e-6 MaxStep = 0.5
        Goal { Name = "gate" Voltage = @Vg_start@ }
    ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "VDS_m3p0_"
    Coupled { Poisson Electron Hole }
    Quasistationary (
        InitialStep = 0.01 MinStep = 1e-8 MaxStep = 0.030
        Increment = 1.4 Decrement = 2.0
        Goal { Name = "gate" Voltage = @Vg_end@ }
    ) { Coupled { Poisson Electron Hole } }
}
