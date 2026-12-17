# Exports Fig. 9(c) SS vs. Gate Length and Fig. 9(d) DIBL vs. Gate Length
# Data source: lg_scaling (Lg = 100, 300, 600, 800, 1000 nm; T = 300.15 K)

set script_dir [file dirname [file normalize [info script]]]
if {[info procs clear_sv_session] eq ""} {
    source "$script_dir/svisual_helpers.tcl"
}
set base_dir [resolve_repo_root]
clear_sv_session

set gen_dir [resolve_results_dir $base_dir "gaa_general" "lg_scaling"]
set out_dir "$base_dir/07_Images/svisual_exports"
if {![info exists ::sv_skip_export]} {
    file mkdir $out_dir
}

set lg_nodes {
    {100  23}
    {300  45}
    {600  67}
    {800  89}
    {1000 111}
}

set metric_rows {}
puts "=== Gate-Length Scaling Extraction (lg_scaling) ==="
foreach item $lg_nodes {
    lassign $item lg_nm nid
    set ith_dibl [expr {1e-10 * (1000.0 / $lg_nm)}]
    set m01 [extract_idvg_metrics "$gen_dir/VDS_m0p1_n${nid}_des.plt" $ith_dibl]
    set m10 [extract_idvg_metrics "$gen_dir/VDS_m1p0_n${nid}_des.plt" $ith_dibl]

    set vth01 [dict get $m01 vth]
    set vth10 [dict get $m10 vth]
    set ss3   [dict get $m10 ss3]
    set ss2   [dict get $m10 ss2]
    set ion   [dict get $m10 ion]
    set dibl  [expr {abs($vth01 - $vth10) / 0.9 * 1000.0}]

    puts [format "  Lg=%4d nm (n%d) | Vth01=%.4f V | Vth10=%.4f V | SS(3dec)=%.2f mV/dec | DIBL=%.2f mV/V | Ion=%.3e A" \
        $lg_nm $nid $vth01 $vth10 $ss3 $dibl $ion]
    lappend metric_rows [list [expr {double($lg_nm)}] $ss3 $ss2 $dibl $vth01 $vth10]
}

set tmp_plt "/tmp/_sv_lg_metrics_[pid].plt"
write_dfise_plt $tmp_plt \
    {"Lg_nm" "SS_3dec_mV_dec" "SS_2dec_mV_dec" "DIBL_mV_V" "Vth_0p1_V" "Vth_1p0_V"} \
    {X Y Y Y Y Y} \
    $metric_rows

load_file $tmp_plt -name ds_lg_metrics

# 1. Fig. 9(c): SS vs. Gate Length
create_plot -1d -name Fig9c_SS_vs_Lg
select_plots {Fig9c_SS_vs_Lg}
create_curve -name SS_Curve -axisX Lg_nm -axisY SS_3dec_mV_dec -dataset ds_lg_metrics -plot Fig9c_SS_vs_Lg
set_curve_prop {SS_Curve} -plot Fig9c_SS_vs_Lg -label "GAA (VD = -1.0 V)" -color "#E41A1C" -line_width 3 -show_markers -markers_type squaref -markers_size 10

style_axis Fig9c_SS_vs_Lg x "Gate Length, LG (nm)" linear 0.0 1080.0 200.0 fixed 0
style_axis Fig9c_SS_vs_Lg y "SS (mV/dec)" linear 90.0 150.0 10.0 fixed 0
style_1d_plot Fig9c_SS_vs_Lg "Fig. 9(c) Subthreshold Swing vs. LG" top_right
if {![info exists ::sv_skip_export]} {
    export_view "$out_dir/fig09c_ss_vs_lg.png" -plots {Fig9c_SS_vs_Lg} -format png -resolution 1000x750 -overwrite
}

# 2. Fig. 9(d): DIBL vs. Gate Length
create_plot -1d -name Fig9d_DIBL_vs_Lg
select_plots {Fig9d_DIBL_vs_Lg}
create_curve -name DIBL_Curve -axisX Lg_nm -axisY DIBL_mV_V -dataset ds_lg_metrics -plot Fig9d_DIBL_vs_Lg
set_curve_prop {DIBL_Curve} -plot Fig9d_DIBL_vs_Lg -label "GAA (VD = -0.1 to -1.0 V)" -color "#E41A1C" -line_width 3 -show_markers -markers_type squaref -markers_size 10

style_axis Fig9d_DIBL_vs_Lg x "Gate Length, LG (nm)" linear 0.0 1080.0 200.0 fixed 0
style_axis Fig9d_DIBL_vs_Lg y "DIBL (mV/V)" linear 0.0 20.0 5.0 fixed 0
style_1d_plot Fig9d_DIBL_vs_Lg "Fig. 9(d) DIBL vs. Gate Length" top_right
if {![info exists ::sv_skip_export]} {
    export_view "$out_dir/fig09d_dibl_vs_lg.png" -plots {Fig9d_DIBL_vs_Lg} -format png -resolution 1000x750 -overwrite
}

file delete -force $tmp_plt
