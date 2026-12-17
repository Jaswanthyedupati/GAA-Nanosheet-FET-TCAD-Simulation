# =====================================================================
# DOUBLE STACKED POLY-Si GAA P-TYPE JUNCTIONLESS FET (DYNAMIC SWB)
# Output Characteristics ID-VD (Vg = -2.0, -2.5, -3.0, -4.0, -5.0 V)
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
    Iterations       = 100
    NotDamped        = 10
    Method           = Pardiso
    Number_of_Threads = 4
    RhsMin           = 1e-10
}

Solve {
    # 1. Equilibrium at Vg = 0 V, Vd = 0 V
    Coupled (Iterations = 100 NotDamped = 0) { Poisson }
    Coupled (Iterations = 100 NotDamped = 0) { Poisson Hole }
    Coupled (Iterations = 100 NotDamped = 0) { Poisson Electron Hole }

    # 2. Stable pre-bias via drain = -0.1 V, ramp gate to -5.0 V, return drain to 0.0 V
    NewCurrentPrefix = "Pre_bias_"
    Quasistationary (
        InitialStep = 0.1 MinStep = 1e-6 MaxStep = 0.25
        Goal { Name = "drain" Voltage = -0.1 }
    ) { Coupled { Poisson Electron Hole } }

    Quasistationary (
        InitialStep = 0.02 MinStep = 1e-6 MaxStep = 0.05
        Goal { Name = "gate" Voltage = -5.0 }
    ) { Coupled { Poisson Electron Hole } }

    Quasistationary (
        InitialStep = 0.2 MinStep = 1e-6 MaxStep = 0.5
        Goal { Name = "drain" Voltage = 0.0 }
    ) { Coupled { Poisson Electron Hole } }
    Save ( FilePrefix = "n@node@_vd0_m5" )

    # 3. ID-VD at Vg = -5.0 V (Vd: 0 -> Vd_end)
    NewCurrentPrefix = "IDVD_vg_m5p0_"
    Coupled { Poisson Electron Hole }
    Quasistationary (
        InitialStep = 0.02 MinStep = 1e-7 MaxStep = 0.02
        Increment = 1.4 Decrement = 2.0
        Goal { Name = "drain" Voltage = @Vd_end@ }
    ) { Coupled { Poisson Electron Hole } }

    # 4. ID-VD at Vg = -4.0 V (reload Vd = 0 V checkpoint)
    Load ( FilePrefix = "n@node@_vd0_m5" )
    NewCurrentPrefix = "Pre_bias_"
    Quasistationary ( InitialStep = 0.2 MinStep = 1e-6 MaxStep = 0.5 Goal { Name = "gate" Voltage = -4.0 } ) { Coupled { Poisson Electron Hole } }
    Save ( FilePrefix = "n@node@_vd0_m4" )
    NewCurrentPrefix = "IDVD_vg_m4p0_"
    Coupled { Poisson Electron Hole }
    Quasistationary (
        InitialStep = 0.02 MinStep = 1e-7 MaxStep = 0.02
        Increment = 1.4 Decrement = 2.0
        Goal { Name = "drain" Voltage = @Vd_end@ }
    ) { Coupled { Poisson Electron Hole } }

    # 5. ID-VD at Vg = -3.0 V
    Load ( FilePrefix = "n@node@_vd0_m4" )
    NewCurrentPrefix = "Pre_bias_"
    Quasistationary ( InitialStep = 0.2 MinStep = 1e-6 MaxStep = 0.5 Goal { Name = "gate" Voltage = -3.0 } ) { Coupled { Poisson Electron Hole } }
    Save ( FilePrefix = "n@node@_vd0_m3" )
    NewCurrentPrefix = "IDVD_vg_m3p0_"
    Coupled { Poisson Electron Hole }
    Quasistationary (
        InitialStep = 0.02 MinStep = 1e-7 MaxStep = 0.02
        Increment = 1.4 Decrement = 2.0
        Goal { Name = "drain" Voltage = @Vd_end@ }
    ) { Coupled { Poisson Electron Hole } }

    # 6. ID-VD at Vg = -2.5 V
    Load ( FilePrefix = "n@node@_vd0_m3" )
    NewCurrentPrefix = "Pre_bias_"
    Quasistationary ( InitialStep = 0.2 MinStep = 1e-6 MaxStep = 0.5 Goal { Name = "gate" Voltage = -2.5 } ) { Coupled { Poisson Electron Hole } }
    Save ( FilePrefix = "n@node@_vd0_m25" )
    NewCurrentPrefix = "IDVD_vg_m2p5_"
    Coupled { Poisson Electron Hole }
    Quasistationary (
        InitialStep = 0.02 MinStep = 1e-7 MaxStep = 0.02
        Increment = 1.4 Decrement = 2.0
        Goal { Name = "drain" Voltage = @Vd_end@ }
    ) { Coupled { Poisson Electron Hole } }

    # 7. ID-VD at Vg = -2.0 V
    Load ( FilePrefix = "n@node@_vd0_m25" )
    NewCurrentPrefix = "Pre_bias_"
    Quasistationary ( InitialStep = 0.2 MinStep = 1e-6 MaxStep = 0.5 Goal { Name = "gate" Voltage = -2.0 } ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "IDVD_vg_m2p0_"
    Coupled { Poisson Electron Hole }
    Quasistationary (
        InitialStep = 0.02 MinStep = 1e-7 MaxStep = 0.02
        Increment = 1.4 Decrement = 2.0
        Goal { Name = "drain" Voltage = @Vd_end@ }
    ) { Coupled { Poisson Electron Hole } }
}
