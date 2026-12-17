# Exports Fig. 11(a) Temperature ID-VG, Fig. 11(b) SS vs. T, and Fig. 11(c) VTH vs. T
# Data source: temp_sweep (50 C to 200 C, VD = -1.0 V, LG = 1000 nm)

set script_dir [file dirname [file normalize [info script]]]
if {[info procs clear_sv_session] eq ""} {
    source "$script_dir/svisual_helpers.tcl"
}
set base_dir [resolve_repo_root]
clear_sv_session

set gen_dir [resolve_results_dir $base_dir "gaa_general" "temp_sweep"]
set out_dir "$base_dir/07_Images/svisual_exports"
if {![info exists ::sv_skip_export]} {
    file mkdir $out_dir
}

set temp_nodes {
    {50  323.15 123 "#E41A1C"}
    {75  348.15 135 "#2CA02C"}
    {100 373.15 147 "#0000FF"}
    {125 398.15 159 "#FF00FF"}
    {150 423.15 171 "#009999"}
    {175 448.15 183 "#800000"}
    {200 473.15 195 "#000000"}
}

set metric_rows {}
set ds_list {}
puts "=== Temperature Dependence Extraction (temp_sweep) ==="
foreach item $temp_nodes {
    lassign $item tc tk nid color
    set plt_path "$gen_dir/VDS_m1p0_n${nid}_des.plt"
    set dname "t_${tc}"
    load_file $plt_path -name $dname
    lappend ds_list $dname

    set m [extract_idvg_metrics $plt_path 1e-8]
    set vth [dict get $m vth]
    set ss2 [dict get $m ss2]
    set ion [dict get $m ion]
    set imin [dict get $m imin]
    puts [format "  T=%3d C (%.2f K, n%d) | Vth=%.4f V | SS(2dec)=%.2f mV/dec | Ion=%.3e A | Imin=%.3e A" \
        $tc $tk $nid $vth $ss2 $ion $imin]
    lappend metric_rows [list [expr {double($tc)}] $ss2 $vth]
}

# 1. Fig. 11(a): ID-VG at 50 C to 200 C (VD = -1.0 V, VG: -4 to +2 V)
create_plot -1d -name Fig11a_Temp_ID_VG
select_plots {Fig11a_Temp_ID_VG}
create_curve -axisX {gate OuterVoltage} -axisY {source TotalCurrent} -dataset $ds_list -plot Fig11a_Temp_ID_VG

set idx 1
foreach item $temp_nodes {
    lassign $item tc tk nid color
    set_curve_prop [list "Curve_${idx}"] -plot Fig11a_Temp_ID_VG -label "${tc} C" -color $color -line_width 3
    incr idx
}

style_axis Fig11a_Temp_ID_VG x "Gate Voltage, VG (V)" linear -4.0 2.0 2.0 fixed 0
style_axis Fig11a_Temp_ID_VG y "Drain Current, |ID| (A)" log 1e-13 2e-5 "" scientific 0
style_1d_plot Fig11a_Temp_ID_VG "Fig. 11(a) Temperature ID-VG (50 to 200 C)" bottom_left
if {![info exists ::sv_skip_export]} {
    export_view "$out_dir/fig11a_temp_idvg.png" -plots {Fig11a_Temp_ID_VG} -format png -resolution 1000x750 -overwrite
}

set tmp_temp "/tmp/_sv_temp_metrics_[pid].plt"
write_dfise_plt $tmp_temp {"Temp_C" "SS_mV_dec" "Vth_V"} {X Y Y} $metric_rows
load_file $tmp_temp -name ds_temp_metrics

# 2. Fig. 11(b): SS vs. Temperature
create_plot -1d -name Fig11b_SS_vs_Temp
select_plots {Fig11b_SS_vs_Temp}
create_curve -name SS_Temp -axisX Temp_C -axisY SS_mV_dec -dataset ds_temp_metrics -plot Fig11b_SS_vs_Temp
set_curve_prop {SS_Temp} -plot Fig11b_SS_vs_Temp -label "GAA (VD = -1.0 V)" -color "#0000FF" -line_width 3 -show_markers -markers_type circlef -markers_size 9

style_axis Fig11b_SS_vs_Temp x "Temperature (C)" linear 25.0 205.0 25.0 fixed 0
style_axis Fig11b_SS_vs_Temp y "SS (mV/dec)" linear 100.0 160.0 10.0 fixed 0
style_1d_plot Fig11b_SS_vs_Temp "Fig. 11(b) SS vs. Temperature (GAA)" top_left
if {![info exists ::sv_skip_export]} {
    export_view "$out_dir/fig11b_ss_vs_temp.png" -plots {Fig11b_SS_vs_Temp} -format png -resolution 1000x750 -overwrite
}

# 3. Fig. 11(c): VTH vs. Temperature
create_plot -1d -name Fig11c_Vth_vs_Temp
select_plots {Fig11c_Vth_vs_Temp}
create_curve -name Vth_Temp -axisX Temp_C -axisY Vth_V -dataset ds_temp_metrics -plot Fig11c_Vth_vs_Temp
set_curve_prop {Vth_Temp} -plot Fig11c_Vth_vs_Temp -label "GAA VTH @ 10 nA" -color "#0000FF" -line_width 3 -show_markers -markers_type circlef -markers_size 9

style_axis Fig11c_Vth_vs_Temp x "Temperature (C)" linear 25.0 205.0 25.0 fixed 0
style_axis Fig11c_Vth_vs_Temp y "Threshold Voltage, VTH (V)" linear -1.4 -0.9 0.1 fixed 1
style_1d_plot Fig11c_Vth_vs_Temp "Fig. 11(c) VTH vs. Temperature (GAA)" top_left
if {![info exists ::sv_skip_export]} {
    export_view "$out_dir/fig11c_vth_vs_temp.png" -plots {Fig11c_Vth_vs_Temp} -format png -resolution 1000x750 -overwrite
}

file delete -force $tmp_temp
