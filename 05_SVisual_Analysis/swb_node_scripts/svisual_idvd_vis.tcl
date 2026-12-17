#setdep @node|sdevice@
set _script_dir "$::env(STDB)/scripts"
if {![file exists "$_script_dir/svisual_helpers.tcl"]} {
    set _script_dir [file dirname [file normalize [info script]]]
}
source "$_script_dir/svisual_helpers.tcl"
if {[llength [list_plots]] > 0} { remove_plots [list_plots] }
if {[llength [list_datasets]] > 0} { remove_datasets [list_datasets] }

set curves {
    {m2p0 "VG = -2.0 V" "#E41A1C"}
    {m2p5 "VG = -2.5 V" "#2CA02C"}
    {m3p0 "VG = -3.0 V" "#1F77B4"}
    {m4p0 "VG = -4.0 V" "#9467BD"}
    {m5p0 "VG = -5.0 V" "#000000"}
}
create_plot -1d -name GAA_ID_VD
select_plots {GAA_ID_VD}
set idx 1
foreach item $curves {
    lassign $item tag lbl col
    set ds "ds_${tag}"
    set plt_file "$::env(STDB)/gaa_idvd/IDVD_vg_${tag}_n@node|-1@_des.plt"
    if {[file exists $plt_file]} {
        load_file $plt_file -name $ds
        create_curve -axisX {drain OuterVoltage} -axisY {source TotalCurrent} -dataset [list $ds] -plot GAA_ID_VD
        set_curve_prop [list "Curve_${idx}"] -plot GAA_ID_VD -label $lbl -color $col -line_width 3
        incr idx
    }
}
style_axis GAA_ID_VD x "Drain Voltage, VD (V)" linear -5.0 0.0 1.0 fixed 1
style_axis GAA_ID_VD y "Drain Current, |ID| (A)" linear 0.0 3.2e-5 0.5e-5 scientific 1
style_1d_plot GAA_ID_VD "GAA Output Characteristics (ID-VD, n@node|-1@)" top_left
puts "SWB svisual (@node@): opened GAA_ID_VD"
