# Exports Fig. 10(a) Log ID-VG & Gm (nS) and Fig. 10(b) Rtotal
# Data source: baseline_multi_vd node 22 (Lg = 1000 nm, VD = -0.1 V, T = 300.15 K)

set script_dir [file dirname [file normalize [info script]]]
if {[info procs clear_sv_session] eq ""} {
    source "$script_dir/svisual_helpers.tcl"
}
set base_dir [resolve_repo_root]
clear_sv_session

set swb_dir [resolve_results_dir $base_dir "gaa_swb" "baseline_multi_vd"]
set out_dir "$base_dir/07_Images/svisual_exports"
if {![info exists ::sv_skip_export]} {
    file mkdir $out_dir
}

# 1. Fig. 10(a): Log ID-VG (left) & Transconductance Gm in nS (right)
load_file "$swb_dir/VDS_m0p1_n22_des.plt" -name ds_swb_m0p1
create_plot -1d -name Fig10a_IDVG_Gm
select_plots {Fig10a_IDVG_Gm}

create_curve -name Id_Log -axisX {gate OuterVoltage} -axisY {source TotalCurrent} -dataset {ds_swb_m0p1} -plot Fig10a_IDVG_Gm
set_curve_prop {Id_Log} -plot Fig10a_IDVG_Gm -label "GAA |ID| (A)" -color "#E41A1C" -line_width 3

create_curve -name Gm_Curve -function "abs(diff(<Id_Log>))" -plot Fig10a_IDVG_Gm -y 2
set_curve_prop {Gm_Curve} -plot Fig10a_IDVG_Gm -label "GAA Gm (nS)" -color "#1F77B4" -line_width 3 -yScale 1e9

style_axis Fig10a_IDVG_Gm x  "Gate Voltage, VG (V)" linear -5.0 0.0 1.0 fixed 0
style_axis Fig10a_IDVG_Gm y  "Drain Current, |ID| (A)" log 1e-15 3e-6 "" scientific 0
style_axis Fig10a_IDVG_Gm y2 "Transconductance, Gm (nS)" linear 0.0 1000.0 200.0 fixed 0
style_1d_plot Fig10a_IDVG_Gm "Fig. 10(a) Transfer & Transconductance (VD = -0.1 V)" top_right
if {![info exists ::sv_skip_export]} {
    export_view "$out_dir/fig10a_idvg_gm.png" -plots {Fig10a_IDVG_Gm} -format png -resolution 1000x750 -overwrite
}

# 2. Fig. 10(b): Total Resistance Rtotal vs 1 / (Weff * |VG - VTH|)
set m01 [extract_idvg_metrics "$swb_dir/VDS_m0p1_n22_des.plt" 1e-8]
set vth01 [dict get $m01 vth]
set weff 4.604

set pts [get_sorted_idvg_points "$swb_dir/VDS_m0p1_n22_des.plt"]
set rtot_all {}
set sx 0.0
set sy 0.0
set sxx 0.0
set sxy 0.0
set nfit 0

foreach p $pts {
    lassign $p vg idabs
    if {$vg < ($vth01 - 0.5) && $idabs > 1e-9} {
        set vov [expr {abs($vg - $vth01)}]
        set xinv [expr {1.0 / ($weff * $vov)}]
        set rmohm [expr {(0.1 / $idabs) / 1e6}]
        if {$xinv <= 0.10} {
            lappend rtot_all [list $xinv $rmohm]
            set sx  [expr {$sx + $xinv}]
            set sy  [expr {$sy + $rmohm}]
            set sxx [expr {$sxx + $xinv * $xinv}]
            set sxy [expr {$sxy + $xinv * $rmohm}]
            incr nfit
        }
    }
}

set slope [expr {($nfit * $sxy - $sx * $sy) / ($nfit * $sxx - $sx * $sx)}]
set intercept [expr {($sy - $slope * $sx) / $nfit}]
puts [format "=== Fig. 10(b) Rtotal Fit (n22) === Vth=%.4f V | R_intercept=%.2f kOhm | Slope=%.4f" \
    $vth01 [expr {$intercept * 1000.0}] $slope]

set rtot_sorted [lsort -real -index 0 $rtot_all]
set rtot_rows {}
set k 0
foreach row $rtot_sorted {
    if {($k % 4) == 0} {
        lappend rtot_rows $row
    }
    incr k
}
lappend rtot_rows [lindex $rtot_sorted end]

set fit_rows [list [list 0.0 $intercept] [list 0.10 [expr {$intercept + 0.10 * $slope}]]]

set tmp_rtot "/tmp/_sv_rtot_[pid].plt"
set tmp_rfit "/tmp/_sv_rfit_[pid].plt"
write_dfise_plt $tmp_rtot {"inv_Weff_Vov" "Rtotal_MOhm"} {X Y} $rtot_rows
write_dfise_plt $tmp_rfit {"inv_Weff_Vov" "Rfit_MOhm"}   {X Y} $fit_rows

load_file $tmp_rtot -name ds_rtot
load_file $tmp_rfit -name ds_rfit

create_plot -1d -name Fig10b_Rtotal
select_plots {Fig10b_Rtotal}
create_curve -name Rtot_Sim -axisX inv_Weff_Vov -axisY Rtotal_MOhm -dataset ds_rtot -plot Fig10b_Rtotal
create_curve -name Rtot_Fit -axisX inv_Weff_Vov -axisY Rfit_MOhm   -dataset ds_rfit -plot Fig10b_Rtotal

set_curve_prop {Rtot_Sim} -plot Fig10b_Rtotal -label "GAA Rtotal (VD = -0.1 V)" -color "#E41A1C" -line_width 3 -show_markers -markers_type circlef -markers_size 8
set_curve_prop {Rtot_Fit} -plot Fig10b_Rtotal -label [format "Linear Fit (Rint = %.1f kOhm)" [expr {$intercept * 1000.0}]] -color "#000000" -line_width 2 -line_style dash

style_axis Fig10b_Rtotal x "1 / (Weff |VG - VTH|) (V^-1 um^-1)" linear 0.0 0.10 0.02 fixed 2
style_axis Fig10b_Rtotal y "Rtotal (MOhm)" linear 0.0 0.20 0.05 fixed 2
style_1d_plot Fig10b_Rtotal "Fig. 10(b) Total Resistance (LG = 1000 nm)" top_left
if {![info exists ::sv_skip_export]} {
    export_view "$out_dir/fig10b_rtotal_vs_inv_vov.png" -plots {Fig10b_Rtotal} -format png -resolution 1000x750 -overwrite
}

file delete -force $tmp_rtot $tmp_rfit
