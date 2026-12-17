# =====================================================================
# DOUBLE STACKED POLY-Si GAA P-TYPE JUNCTIONLESS FET (DYNAMIC GENERAL)
# Parameterized by Lg, TempK, Vg_start, Vg_maxstep, geometry, traps, bias
# Sentaurus Device T-2022.03-SP2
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
    # 1. Equilibrium at Vg = 0 V, Vd = 0 V (damped step-in for stiff Poly-Si traps)
    Coupled (Iterations = 100 NotDamped = 0) { Poisson }
    Coupled (Iterations = 100 NotDamped = 0) { Poisson Hole }
    Coupled (Iterations = 100 NotDamped = 0) { Poisson Electron Hole }

    # 2. Save Vd = -0.1 V and Vd = -1.0 V checkpoints
    Quasistationary (
        InitialStep = 0.1 MinStep = 1e-6 MaxStep = 0.25
        Goal { Name = "drain" Voltage = -0.1 }
    ) { Coupled { Poisson Electron Hole } }
    Save ( FilePrefix = "n@node@_vd01" )

    Quasistationary (
        InitialStep = 0.05 MinStep = 1e-6 MaxStep = 0.20
        Goal { Name = "drain" Voltage = -1.0 }
    ) { Coupled { Poisson Electron Hole } }
    Save ( FilePrefix = "n@node@_vd10" )

    # 3. SWEEP 1: Vds = -0.1 V, Vg = 0 -> -2.2 V (Linear Vth & DIBL, fine 17.6 mV steps)
    Load ( FilePrefix = "n@node@_vd01" )
    NewCurrentPrefix = "VDS_m0p1_"
    Coupled { Poisson Electron Hole }
    Quasistationary (
        InitialStep = 0.005 MinStep = 1e-8 MaxStep = 0.008
        Increment = 1.4 Decrement = 2.0
        Goal { Name = "gate" Voltage = -2.2 }
    ) { Coupled { Poisson Electron Hole } }

    # 4. SWEEP 2: Vds = -1.0 V, Vg = Vg_start -> Vg_end (Fig. 9c/d, Fig. 11a-c, Fig. 12b-c)
    #    For lg_scaling (Vg_start=0, Vg_end=-5): t=0.0 -> OFF (0 V), t=0.464 -> ON (-2.32 V, Vov = -1 V)
    Load ( FilePrefix = "n@node@_vd10" )
    NewCurrentPrefix = "Pre_m1p0_"
    Quasistationary (
        InitialStep = 0.5 MinStep = 1e-6 MaxStep = 0.5
        Goal { Name = "gate" Voltage = @Vg_start@ }
    ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "VDS_m1p0_"
    Coupled { Poisson Electron Hole }
    Quasistationary (
        InitialStep = 0.005 MinStep = 1e-8 MaxStep = @Vg_maxstep@
        Increment = 1.4 Decrement = 2.0
        Goal { Name = "gate" Voltage = @Vg_end@ }
    ) {
        Coupled { Poisson Electron Hole }
        Plot ( FilePrefix = "n@node@_fig12" Time = (0.0; 0.464) NoOverwrite )
    }
}
