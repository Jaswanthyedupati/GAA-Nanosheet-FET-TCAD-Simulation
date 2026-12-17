; ================================================================
; DOUBLE STACKED POLY-Si GAA JUNCTIONLESS p-FET (DYNAMIC SWB)
; SENTaurus STRUCTURE EDITOR (SDE) - T-2022.03-SP2
; All geometry & doping values are dynamic SWB parameters
; ================================================================

(sde:clear)
(sdegeo:set-auto-region-naming OFF)
(sdegeo:set-default-boolean "ABA")


; ================================================================
; 1. DYNAMIC DEVICE PARAMETERS (FROM SWB)
; ================================================================

(define Lg        @Lg@)
(define Lsd       @Lsd@)
(define Ltot      (+ Lg (* 2.0 Lsd)))

; Dynamic mesh step bounds in Y scaled safely for any Lg
(define dy_max    (min 0.100 (/ Lg 8.0)))
(define dy_min    (min 0.050 (/ Lg 16.0)))

; Bottom nanosheet
(define W_NS1     @W_NS1@)
(define T_NS1     @T_NS1@)

; Top nanosheet
(define W_NS2     @W_NS2@)
(define T_NS2     @T_NS2@)

; Gate oxide & inter-sheet separation
(define Tox       @Tox@)
(define Tgap      @Tgap@)

; Boron doping
(define NA_JL     @NA_JL@)

; Gate thickness
(define Tgate     @Tgate@)

; Source/drain contact pads
(define TsdMetal  0.0100)
(define PadOver   0.0020)
(define W_Contact (max 0.1800 (+ (max W_NS1 W_NS2) 0.0500)))

; BOX and substrate
(define Tbox      0.4000)
(define Tsub      0.2000)


; ================================================================
; 2. DERIVED COORDINATES
; ================================================================

(define y_source  0.0)
(define y_g0      Lsd)
(define y_g1      (+ Lsd Lg))
(define y_drain   Ltot)
(define y_gmid    (/ (+ y_g0 y_g1) 2.0))

; Vertical coordinates
(define z_sub_bot  0.0)
(define z_sub_top  (+ z_sub_bot Tsub))
(define z_box_bot  z_sub_top)
(define z_box_top  (+ z_box_bot Tbox))
(define z_gate_bot z_box_top)

; Bottom nanosheet
(define z_ns1_bot  (+ z_gate_bot Tgate Tox))
(define z_ns1_top  (+ z_ns1_bot T_NS1))

; Top nanosheet
(define z_ns2_bot  (+ z_ns1_top Tgap))
(define z_ns2_top  (+ z_ns2_bot T_NS2))

; Gate top boundary
(define z_gate_top (+ z_ns2_top Tox Tgate))

; Nanosheet centers
(define z_ns1_mid (/ (+ z_ns1_bot z_ns1_top) 2.0))
(define z_ns2_mid (/ (+ z_ns2_bot z_ns2_top) 2.0))

; X coordinates
(define x_ns1_min (- (/ W_NS1 2.0)))
(define x_ns1_max (/ W_NS1 2.0))

(define x_ns2_min (- (/ W_NS2 2.0)))
(define x_ns2_max (/ W_NS2 2.0))

(define x_gate_outer (+ (max x_ns1_max x_ns2_max) Tox Tgate))
(define x_gate_min (- x_gate_outer))

(define x_oxide_outer (+ (max x_ns1_max x_ns2_max) Tox))

(define x_contact_min (- (/ W_Contact 2.0)))
(define x_contact_max (/ W_Contact 2.0))


; ================================================================
; 3. SUBSTRATE
; ================================================================

(sdegeo:create-cuboid
  (position (- x_gate_min 0.050)
            (- TsdMetal)
            z_sub_bot)
  (position (+ x_gate_outer 0.050)
            (+ y_drain TsdMetal)
            z_sub_top)
  "Silicon"
  "R.Substrate"
)


; ================================================================
; 4. BURIED OXIDE
; ================================================================

(sdegeo:create-cuboid
  (position (- x_gate_min 0.050)
            (- TsdMetal)
            z_box_bot)
  (position (+ x_gate_outer 0.050)
            (+ y_drain TsdMetal)
            z_box_top)
  "SiO2"
  "R.BOX"
)


; ================================================================
; 5. GATE ELECTRODE
; ================================================================

(sdegeo:create-cuboid
  (position x_gate_min
            y_g0
            z_gate_bot)
  (position x_gate_outer
            y_g1
            z_gate_top)
  "Metal"
  "R.GateMetal"
)


; ================================================================
; 6. BOTTOM GATE OXIDE
; ================================================================

(sdegeo:create-cuboid
  (position (- x_ns1_min Tox)
            y_g0
            (- z_ns1_bot Tox))
  (position (+ x_ns1_max Tox)
            y_g1
            (+ z_ns1_top Tox))
  "SiO2"
  "R.GateOxide_Bottom"
)


; ================================================================
; 7. TOP GATE OXIDE
; ================================================================

(sdegeo:create-cuboid
  (position (- x_ns2_min Tox)
            y_g0
            (- z_ns2_bot Tox))
  (position (+ x_ns2_max Tox)
            y_g1
            (+ z_ns2_top Tox))
  "SiO2"
  "R.GateOxide_Top"
)


; ================================================================
; 8. BOTTOM NANOSHEET
; ================================================================

(sdegeo:create-cuboid
  (position x_ns1_min y_source z_ns1_bot)
  (position x_ns1_max y_g0 z_ns1_top)
  "PolySi"
  "R.Source_Bottom"
)

(sdegeo:create-cuboid
  (position x_ns1_min y_g0 z_ns1_bot)
  (position x_ns1_max y_g1 z_ns1_top)
  "PolySi"
  "R.Channel_Bottom"
)

(sdegeo:create-cuboid
  (position x_ns1_min y_g1 z_ns1_bot)
  (position x_ns1_max y_drain z_ns1_top)
  "PolySi"
  "R.Drain_Bottom"
)


; ================================================================
; 9. TOP NANOSHEET
; ================================================================

(sdegeo:create-cuboid
  (position x_ns2_min y_source z_ns2_bot)
  (position x_ns2_max y_g0 z_ns2_top)
  "PolySi"
  "R.Source_Top"
)

(sdegeo:create-cuboid
  (position x_ns2_min y_g0 z_ns2_bot)
  (position x_ns2_max y_g1 z_ns2_top)
  "PolySi"
  "R.Channel_Top"
)

(sdegeo:create-cuboid
  (position x_ns2_min y_g1 z_ns2_bot)
  (position x_ns2_max y_drain z_ns2_top)
  "PolySi"
  "R.Drain_Top"
)


; ================================================================
; 10. SOURCE AND DRAIN CONTACT PADS
; ================================================================

(sdegeo:create-cuboid
  (position x_contact_min
            (- TsdMetal)
            (- z_ns1_bot PadOver))
  (position x_contact_max
            y_source
            (+ z_ns2_top PadOver))
  "Metal"
  "R.SourceMetal"
)

(sdegeo:create-cuboid
  (position x_contact_min
            y_drain
            (- z_ns1_bot PadOver))
  (position x_contact_max
            (+ y_drain TsdMetal)
            (+ z_ns2_top PadOver))
  "Metal"
  "R.DrainMetal"
)


; ================================================================
; 11. CONTACT DEFINITIONS
; ================================================================

(sdegeo:define-contact-set "source" 4.0
  (color:rgb 1.0 0.0 0.0) "##")

(sdegeo:define-contact-set "drain" 4.0
  (color:rgb 0.0 0.0 1.0) "##")

(sdegeo:define-contact-set "gate" 4.0
  (color:rgb 0.0 1.0 0.0) "##")

(sdegeo:define-contact-set "substrate" 4.0
  (color:rgb 0.6 0.6 0.6) "##")


; Source contact
(sdegeo:set-contact
  (find-face-id
    (position 0.0
              (- TsdMetal)
              (/ (+ z_ns1_mid z_ns2_mid) 2.0)))
  "source"
)

; Drain contact
(sdegeo:set-contact
  (find-face-id
    (position 0.0
              (+ y_drain TsdMetal)
              (/ (+ z_ns1_mid z_ns2_mid) 2.0)))
  "drain"
)

; Gate contact
(sdegeo:set-contact
  (find-face-id
    (position 0.0 y_gmid z_gate_top))
  "gate"
)

; Substrate contact
(sdegeo:set-contact
  (find-face-id
    (position 0.0 y_gmid z_sub_bot))
  "substrate"
)


; ================================================================
; 12. BORON DOPING
; ================================================================

(sdedr:define-constant-profile
  "Profile.JL.Boron"
  "BoronActiveConcentration"
  NA_JL
)

(sdedr:define-constant-profile-region "Place.Source.Bottom"  "Profile.JL.Boron" "R.Source_Bottom")
(sdedr:define-constant-profile-region "Place.Channel.Bottom" "Profile.JL.Boron" "R.Channel_Bottom")
(sdedr:define-constant-profile-region "Place.Drain.Bottom"   "Profile.JL.Boron" "R.Drain_Bottom")
(sdedr:define-constant-profile-region "Place.Source.Top"     "Profile.JL.Boron" "R.Source_Top")
(sdedr:define-constant-profile-region "Place.Channel.Top"    "Profile.JL.Boron" "R.Channel_Top")
(sdedr:define-constant-profile-region "Place.Drain.Top"      "Profile.JL.Boron" "R.Drain_Top")


; ================================================================
; 13. DYNAMIC MESH REFINEMENT
; ================================================================

(define dz_ch_max (min 0.0050 (/ (min T_NS1 T_NS2) 2.0)))
(define dz_ch_min (min 0.0025 (/ (min T_NS1 T_NS2) 3.0)))

; 13.1 GLOBAL MESH
(sdedr:define-refeval-window
  "RW.Global"
  "Cuboid"
  (position (- x_gate_min 0.050)
            (- TsdMetal)
            z_sub_bot)
  (position (+ x_gate_outer 0.050)
            (+ y_drain TsdMetal)
            z_gate_top)
)

(sdedr:define-refinement-size
  "Ref.Global"
  0.250 0.250 0.150
  0.120 0.120 0.080
)

(sdedr:define-refinement-placement "Place.Global" "Ref.Global" "RW.Global")

; 13.2 ACTIVE GATE REGION
(sdedr:define-refeval-window
  "RW.ActiveGate"
  "Cuboid"
  (position (- x_oxide_outer)
            y_g0
            (- z_ns1_bot Tox))
  (position x_oxide_outer
            y_g1
            (+ z_ns2_top Tox))
)

(sdedr:define-refinement-size
  "Ref.ActiveGate"
  0.040 dy_max dz_ch_max
  0.020 dy_min dz_ch_min
)

(sdedr:define-refinement-placement "Place.ActiveGate" "Ref.ActiveGate" "RW.ActiveGate")

; 13.3 CHANNEL REFINEMENT
(sdedr:define-refinement-size
  "Ref.Channel"
  0.040 dy_max dz_ch_max
  0.020 dy_min dz_ch_min
)

(sdedr:define-refinement-region "Mesh.Channel.Bottom" "Ref.Channel" "R.Channel_Bottom")
(sdedr:define-refinement-region "Mesh.Channel.Top"    "Ref.Channel" "R.Channel_Top")

; 13.4 SOURCE AND DRAIN ACCESS REGIONS
(sdedr:define-refinement-size
  "Ref.Access"
  0.050 (min 0.050 (/ Lsd 2.0)) 0.0060
  0.025 (min 0.025 (/ Lsd 4.0)) 0.0030
)

(sdedr:define-refinement-region "Mesh.Source.Bottom" "Ref.Access" "R.Source_Bottom")
(sdedr:define-refinement-region "Mesh.Drain.Bottom"  "Ref.Access" "R.Drain_Bottom")
(sdedr:define-refinement-region "Mesh.Source.Top"    "Ref.Access" "R.Source_Top")
(sdedr:define-refinement-region "Mesh.Drain.Top"     "Ref.Access" "R.Drain_Top")

; 13.5 GATE OXIDE REFINEMENT
(sdedr:define-refinement-size
  "Ref.GateOxide"
  0.010 dy_max (min 0.0040 (/ Tox 2.0))
  0.005 dy_min (min 0.0020 (/ Tox 3.0))
)

(sdedr:define-refinement-region "Mesh.Oxide.Bottom" "Ref.GateOxide" "R.GateOxide_Bottom")
(sdedr:define-refinement-region "Mesh.Oxide.Top"    "Ref.GateOxide" "R.GateOxide_Top")

; 13.6 GATE-EDGE GIDL JUNCTION REFINEMENT
(define dy_edge_win (min 0.020 (/ Lsd 2.0)))

(sdedr:define-refeval-window
  "RW.SrcEdge"
  "Cuboid"
  (position (- x_oxide_outer) (- y_g0 dy_edge_win) (- z_ns1_bot Tox))
  (position x_oxide_outer    (+ y_g0 dy_edge_win) (+ z_ns2_top Tox))
)

(sdedr:define-refeval-window
  "RW.DrnEdge"
  "Cuboid"
  (position (- x_oxide_outer) (- y_g1 dy_edge_win) (- z_ns1_bot Tox))
  (position x_oxide_outer    (+ y_g1 dy_edge_win) (+ z_ns2_top Tox))
)

(sdedr:define-refinement-size
  "Ref.JuncEdge"
  0.020 0.0050 0.0030
  0.010 0.0020 0.0015
)

(sdedr:define-refinement-placement "Place.SrcEdge" "Ref.JuncEdge" "RW.SrcEdge")
(sdedr:define-refinement-placement "Place.DrnEdge" "Ref.JuncEdge" "RW.DrnEdge")


; ================================================================
; 14. BUILD MESH AND SAVE
; ================================================================

(sde:save-model "n@node@_model")

(sde:build-mesh
  "snmesh"
  "-a -c boxmethod"
  "n@node@_msh"
)
