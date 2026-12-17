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
source "$_script_dir/plot_fig09ab_transfer.tcl"
source "$_script_dir/plot_fig10_idvd_gm_rtot.tcl"
select_plots {Fig9a_ID_VG}
puts "SWB svisual (@node@): opened [list_plots]"
