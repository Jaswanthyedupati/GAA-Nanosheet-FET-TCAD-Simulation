
File {
    Grid      = "n99_msh.tdr"
    Parameter = "pp123_des.par"
    Plot      = "n123_des.tdr"
    Current   = "n123_des.plt"
    Output    = "n123_des.log"
}

Electrode {
    { Name = "source"    Voltage = 0.0 Resist = 28500 }
    { Name = "drain"     Voltage = 0.0 Resist = 28500 }
    { Name = "gate"      Voltage = 0.0 }
    { Name = "substrate" Voltage = 0.0 }
}

Physics {
    Temperature = 323.15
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
    Save ( FilePrefix = "n123_vd01" )

    Quasistationary (
        InitialStep = 0.05 MinStep = 1e-6 MaxStep = 0.20
        Goal { Name = "drain" Voltage = -1.0 }
    ) { Coupled { Poisson Electron Hole } }
    Save ( FilePrefix = "n123_vd10" )

    Load ( FilePrefix = "n123_vd01" )
    NewCurrentPrefix = "VDS_m0p1_"
    Coupled { Poisson Electron Hole }
    Quasistationary (
        InitialStep = 0.005 MinStep = 1e-8 MaxStep = 0.008
        Increment = 1.4 Decrement = 2.0
        Goal { Name = "gate" Voltage = -2.2 }
    ) { Coupled { Poisson Electron Hole } }

    Load ( FilePrefix = "n123_vd10" )
    NewCurrentPrefix = "Pre_m1p0_"
    Quasistationary (
        InitialStep = 0.5 MinStep = 1e-6 MaxStep = 0.5
        Goal { Name = "gate" Voltage = 2.0 }
    ) { Coupled { Poisson Electron Hole } }
    NewCurrentPrefix = "VDS_m1p0_"
    Coupled { Poisson Electron Hole }
    Quasistationary (
        InitialStep = 0.005 MinStep = 1e-8 MaxStep = 0.020
        Increment = 1.4 Decrement = 2.0
        Goal { Name = "gate" Voltage = -5.0 }
    ) {
        Coupled { Poisson Electron Hole }
        Plot ( FilePrefix = "n123_fig12" Time = (0.0; 0.464) NoOverwrite )
    }
}

