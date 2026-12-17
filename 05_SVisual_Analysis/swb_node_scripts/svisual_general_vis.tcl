#setdep @node|sdevice@
set ::sv_keep_plots 1
set ::sv_skip_export 1
unset -nocomplain ::sv_only_plot
set _script_dir "$::env(STDB)/scripts"
if {![file exists "$_script_dir/svisual_helpers.tcl"]} {
    set _script_dir [file dirname [file normalize [info script]]]
}
source "$_script_dir/svisual_helpers.tcl"
if {[llength [list_plots]] > 0} { remove_plots [list_plots] }
if {[llength [list_datasets]] > 0} { remove_datasets [list_datasets] }

set pnode @node|-1@
set tempK @TempK@
set lg_um @Lg@
set lg_nm [expr {int(round($lg_um * 1000.0))}]

load_file "$::env(STDB)/gaa_general/VDS_m0p1_n${pnode}_des.plt" -name ds_self_01
load_file "$::env(STDB)/gaa_general/VDS_m1p0_n${pnode}_des.plt" -name ds_self_10
create_plot -1d -name Node_${pnode}_Transfer
select_plots [list Node_${pnode}_Transfer]
create_curve -axisX {gate OuterVoltage} -axisY {source TotalCurrent} -dataset {ds_self_01 ds_self_10} -plot [list Node_${pnode}_Transfer]
set_curve_prop {Curve_1} -plot [list Node_${pnode}_Transfer] -label "VD = -0.1 V" -color "#E41A1C" -line_width 3
set_curve_prop {Curve_2} -plot [list Node_${pnode}_Transfer] -label "VD = -1.0 V" -color "#1F77B4" -line_width 3
style_axis Node_${pnode}_Transfer x "Gate Voltage, VG (V)" linear -5.0 2.0 1.0 fixed 0
style_axis Node_${pnode}_Transfer y "Drain Current, |ID| (A)" log 1e-16 2e-5 "" scientific 0
style_1d_plot Node_${pnode}_Transfer "Node ${pnode} (LG = ${lg_nm} nm, T = ${tempK} K)" top_right

if {$pnode in {23 45 67 89 111}} {
    source "$_script_dir/plot_fig09cd_lg_scaling.tcl"
}
if {$pnode == 111} {
    source "$_script_dir/plot_fig12abc_hdensity.tcl"
    select_plots {Fig9c_SS_vs_Lg}
}
if {$pnode in {123 135 147 159 171 183 195}} {
    source "$_script_dir/plot_fig11abc_temperature.tcl"
    select_plots {Fig11a_Temp_ID_VG}
}
puts "SWB svisual (@node@): opened [list_plots]"
