# Exports Fig. 9(a) (VD = -0.1 V) and Fig. 9(b) (VD = -0.5, -1.0, -3.0 V)
# Data source: baseline_multi_vd node 22 (Lg = 1000 nm, T = 300.15 K)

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

# 1. Fig. 9(a): Transfer Curve at VD = -0.1 V, LG = 1000 nm
load_file "$swb_dir/VDS_m0p1_n22_des.plt" -name ds_m0p1
create_plot -1d -name Fig9a_ID_VG
select_plots {Fig9a_ID_VG}

create_curve -axisX {gate OuterVoltage} -axisY {source TotalCurrent} -dataset {ds_m0p1} -plot Fig9a_ID_VG
set_curve_prop {Curve_1} -plot Fig9a_ID_VG -label "GAA (VD = -0.1 V)" -color "#E41A1C" -line_width 3

style_axis Fig9a_ID_VG x "Gate Voltage, VG (V)" linear -5.0 0.0 1.0 fixed 0
style_axis Fig9a_ID_VG y "Drain Current, |ID| (A)" log 1e-17 1e-4 "" scientific 0
style_1d_plot Fig9a_ID_VG "Fig. 9(a) GAA Transfer (VD = -0.1 V, LG = 1000 nm)" top_right
if {![info exists ::sv_skip_export]} {
    export_view "$out_dir/fig09a_idvg_vd_m0p1.png" -plots {Fig9a_ID_VG} -format png -resolution 1000x750 -overwrite
}

# 2. Fig. 9(b): Multi-VD Transfer Curves (VD = -0.5, -1.0, -3.0 V, LG = 1000 nm)
load_file "$swb_dir/VDS_m0p5_n22_des.plt" -name ds_m0p5
load_file "$swb_dir/VDS_m1p0_n22_des.plt" -name ds_m1p0
load_file "$swb_dir/VDS_m3p0_n22_des.plt" -name ds_m3p0

create_plot -1d -name Fig9b_Multi_VD
select_plots {Fig9b_Multi_VD}

create_curve -axisX {gate OuterVoltage} -axisY {source TotalCurrent} -dataset {ds_m1p0 ds_m3p0 ds_m0p5} -plot Fig9b_Multi_VD
set_curve_prop {Curve_1} -plot Fig9b_Multi_VD -label "GAA (VD = -1.0 V)" -color "#0000FF" -line_width 3
set_curve_prop {Curve_2} -plot Fig9b_Multi_VD -label "GAA (VD = -3.0 V)" -color "#FF0000" -line_width 3
set_curve_prop {Curve_3} -plot Fig9b_Multi_VD -label "GAA (VD = -0.5 V)" -color "#000000" -line_width 3

style_axis Fig9b_Multi_VD x "Gate Voltage, VG (V)" linear -5.0 0.0 1.0 fixed 0
style_axis Fig9b_Multi_VD y "Drain Current, |ID| (A)" log 1e-14 1e-4 "" scientific 0
style_1d_plot Fig9b_Multi_VD "Fig. 9(b) GAA Transfer (VD = -0.5, -1.0, -3.0 V)" bottom_left
if {![info exists ::sv_skip_export]} {
    export_view "$out_dir/fig09b_idvg_multi_vd.png" -plots {Fig9b_Multi_VD} -format png -resolution 1000x750 -overwrite
}
