
File {
    Grid      = "n11_msh.tdr"
    Parameter = "pp21_des.par"
    Plot      = "n21_des.tdr"
    Current   = "n21_des.plt"
    Output    = "n21_des.log"
}

Electrode {
    { Name = "source"    Voltage = 0.0 Resist = 28500 }
    { Name = "drain"     Voltage = 0.0 Resist = 28500 }
    { Name = "gate"      Voltage = 0.0 }
    { Name = "substrate" Voltage = 0.0 }
}

Physics {
    Temperature = 300.15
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
        ( FixedCharge Conc = 1.28e12 )
        ( Donor Gaussian EnergyMid = -0.25 fromMidBandGap EnergySig = 0.14 Conc = 1.25e12 )
        ( Donor Gaussian EnergyMid = -0.48 fromMidBandGap EnergySig = 0.10 Conc = 3.8e12 )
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
    Coupled (Iterations = 100 NotDamped = 0) { Poisson }
    Coupled (Iterations = 100 NotDamped = 0) { Poisson Hole }
    Coupled (Iterations = 100 NotDamped = 0) { Poisson Electron Hole }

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
    Save ( FilePrefix = "n21_vd0_m5" )

    NewCurrentPrefix = "IDVD_vg_m5p0_"
    Coupled { Poisson Electron Hole }
    Quasistationary (
        InitialStep = 0.02 MinStep = 1e-7 MaxStep = 0.02
        Increment = 1.4 Decrement = 2.0
        Goal { Name = "drain" Voltage = -5.0 }
    ) { Coupled { Poisson Electron Hole } }

    Load ( FilePrefix = "n21_vd0_m5" )
    NewCurrentPrefix = "Pre_bias_"
    Quasistationary ( InitialStep = 0.2 MinStep = 1e-6 MaxStep = 0.5 Goal { Name = "gate" Voltage = -4.0 } ) { Coupled { Poisson Electron Hole } }
    Save ( FilePrefix = "n21_vd0_m4" )
    NewCurrentPrefix = "IDVD_vg_m4p0_"
    Coupled { Poisson Electron Hole }
    Quasistationary (
        InitialStep = 0.02 MinStep = 1e-7 MaxStep = 0.02
        Increment = 1.4 Decrement = 2.0
        Goal { Name = "drain" Voltage = -5.0 }
    ) { Coupled { Poisson Electron Hole } }

    Load ( FilePrefix = "n21_vd0_m4" )
    NewCurrentPrefix = "Pre_bias_"
    Quasistationary ( InitialStep = 0.2 MinStep = 1e-6 MaxStep = 0.5 Goal { Name = "gate" Voltage = -3.0 } ) { Coupled { Poisson Electron Hole } }
    Save ( FilePrefix = "n21_vd0_m3" )
    NewCurrentPrefix = "IDVD_vg_m3p0_"
    Coupled { Poisson Electron Hole }
    Quasistationary (
        InitialStep = 0.02 MinStep = 1e-7 MaxStep = 0.02
        Increment = 1.4 Decrement = 2.0
        Goal { Name = "drain" Voltage = -5.0 }
    ) { Coupled { Poisson Electron Hole } }

    Load ( FilePrefix = "n21_vd0_m3" )
    NewCurrentPrefix = "Pre_bias_"
    Quasistationary ( InitialStep = 0.2 MinStep = 1e-6 MaxStep = 0.5 Goal { Name = "gate" Voltage = -2.5 } ) { Coupled { Poisson Electron Hole } }
    Save ( FilePrefix = "n21_vd0_m25" )
    NewCurrentPrefix = "IDVD_vg_m2p5_"
    Coupled { Poisson Electron Hole }
    Quasistationary (
        InitialStep = 0.02 MinStep = 1e-7 MaxStep = 0.02
        Increment = 1.4 Decrement = 2.0
        Goal { Name = "drain" Voltage = -5.0 }
    ) { Coupled { Poisson Electron Hole } }

    Load ( FilePrefix = "n21_vd0_m25" )
    NewCurrentPrefix = "Pre_bias_"
    Quasistationary ( InitialStep = 0.2 MinStep = 1e-6 MaxStep = 0.5 Goal { Name = "gate" Voltage = -2.0 } ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "IDVD_vg_m2p0_"
    Coupled { Poisson Electron Hole }
    Quasistationary (
        InitialStep = 0.02 MinStep = 1e-7 MaxStep = 0.02
        Increment = 1.4 Decrement = 2.0
        Goal { Name = "drain" Voltage = -5.0 }
    ) { Coupled { Poisson Electron Hole } }
}

