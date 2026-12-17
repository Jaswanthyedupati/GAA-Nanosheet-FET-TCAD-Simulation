# Interactive Sentaurus Visual GUI Launcher: open_all_svisual_gui.tcl
# Opens all 14 plots simultaneously as tabs inside one Sentaurus Visual GUI window.

set script_dir [file dirname [file normalize [info script]]]
source "$script_dir/svisual_helpers.tcl"

unset -nocomplain ::sv_keep_plots
unset -nocomplain ::sv_only_plot
clear_sv_session

set ::sv_keep_plots 1
set ::sv_skip_export 1
set grp [expr {[info exists ::sv_group] ? $::sv_group : "all"}]

if {$grp eq "all" || $grp eq "fig9" || $grp eq "fig9ab"} {
    source "$script_dir/plot_fig09ab_transfer.tcl"
}
if {$grp eq "all" || $grp eq "fig9" || $grp eq "fig9cd"} {
    source "$script_dir/plot_fig09cd_lg_scaling.tcl"
}
if {$grp eq "all" || $grp eq "fig10"} {
    source "$script_dir/plot_fig10_idvd_gm_rtot.tcl"
}
if {$grp eq "all" || $grp eq "fig11"} {
    source "$script_dir/plot_fig11abc_temperature.tcl"
}
if {$grp eq "all" || $grp eq "fig12"} {
    source "$script_dir/plot_fig12abc_hdensity.tcl"
}

set loaded_plots [list_plots]
if {[llength $loaded_plots] > 0} {
    select_plots [list [lindex $loaded_plots 0]]
}

puts "Loaded [llength $loaded_plots] interactive Sentaurus Visual plot(s): $loaded_plots"
