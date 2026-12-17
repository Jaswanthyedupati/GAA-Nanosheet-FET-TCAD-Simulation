
File {
    Grid      = "n11_msh.tdr"
    Parameter = "pp22_des.par"
    Plot      = "n22_des.tdr"
    Current   = "n22_des.plt"
    Output    = "n22_des.log"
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
    Iterations       = 80
    NotDamped        = 5
    Method           = Pardiso
    Number_of_Threads = 4
    RhsMin           = 1e-10
}

Solve {
    Coupled (Iterations = 100 NotDamped = 0) { Poisson }
    Coupled (Iterations = 100 NotDamped = 0) { Poisson Hole }
    Coupled (Iterations = 100 NotDamped = 0) { Poisson Electron Hole }

    Quasistationary (
        InitialStep = 0.1 MinStep = 1e-6 MaxStep = 0.25
        Goal { Name = "drain" Voltage = -0.1 }
    ) { Coupled { Poisson Electron Hole } }
    Save ( FilePrefix = "n22_vd01" )

    Quasistationary (
        InitialStep = 0.1 MinStep = 1e-6 MaxStep = 0.25
        Goal { Name = "drain" Voltage = -0.5 }
    ) { Coupled { Poisson Electron Hole } }
    Save ( FilePrefix = "n22_vd05" )

    Quasistationary (
        InitialStep = 0.05 MinStep = 1e-6 MaxStep = 0.20
        Goal { Name = "drain" Voltage = -1.0 }
    ) { Coupled { Poisson Electron Hole } }
    Save ( FilePrefix = "n22_vd10" )

    Quasistationary (
        InitialStep = 0.05 MinStep = 1e-6 MaxStep = 0.15
        Goal { Name = "drain" Voltage = -3.0 }
    ) { Coupled { Poisson Electron Hole } }
    Save ( FilePrefix = "n22_vd30" )

    Load ( FilePrefix = "n22_vd01" )
    NewCurrentPrefix = "Pre_m0p1_"
    Quasistationary (
        InitialStep = 0.5 MinStep = 1e-6 MaxStep = 0.5
        Goal { Name = "gate" Voltage = 0.0 }
    ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "VDS_m0p1_"
    Coupled { Poisson Electron Hole }
    Quasistationary (
        InitialStep = 0.002 MinStep = 1e-8 MaxStep = 0.005
        Increment = 1.4 Decrement = 2.0
        Goal { Name = "gate" Voltage = -5.0 }
    ) { Coupled { Poisson Electron Hole } }

    Load ( FilePrefix = "n22_vd05" )
    NewCurrentPrefix = "Pre_m0p5_"
    Quasistationary (
        InitialStep = 0.5 MinStep = 1e-6 MaxStep = 0.5
        Goal { Name = "gate" Voltage = 0.0 }
    ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "VDS_m0p5_"
    Coupled { Poisson Electron Hole }
    Quasistationary (
        InitialStep = 0.01 MinStep = 1e-8 MaxStep = 0.025
        Increment = 1.4 Decrement = 2.0
        Goal { Name = "gate" Voltage = -5.0 }
    ) { Coupled { Poisson Electron Hole } }

    Load ( FilePrefix = "n22_vd10" )
    NewCurrentPrefix = "Pre_m1p0_"
    Quasistationary (
        InitialStep = 0.5 MinStep = 1e-6 MaxStep = 0.5
        Goal { Name = "gate" Voltage = 0.0 }
    ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "VDS_m1p0_"
    Coupled { Poisson Electron Hole }
    Quasistationary (
        InitialStep = 0.01 MinStep = 1e-8 MaxStep = 0.025
        Increment = 1.4 Decrement = 2.0
        Goal { Name = "gate" Voltage = -5.0 }
    ) { Coupled { Poisson Electron Hole } }

    Load ( FilePrefix = "n22_vd30" )
    NewCurrentPrefix = "Pre_m3p0_"
    Quasistationary (
        InitialStep = 0.5 MinStep = 1e-6 MaxStep = 0.5
        Goal { Name = "gate" Voltage = 0.0 }
    ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "VDS_m3p0_"
    Coupled { Poisson Electron Hole }
    Quasistationary (
        InitialStep = 0.01 MinStep = 1e-8 MaxStep = 0.030
        Increment = 1.4 Decrement = 2.0
        Goal { Name = "gate" Voltage = -5.0 }
    ) { Coupled { Poisson Electron Hole } }
}

