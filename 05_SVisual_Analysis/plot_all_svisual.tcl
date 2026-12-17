# Master Sentaurus Visual Batch Script: plot_all_svisual.tcl
# Reproduces all plots from simulation outputs into 07_Images/svisual_exports/

set script_dir [file dirname [file normalize [info script]]]
source "$script_dir/svisual_helpers.tcl"

clear_sv_session
source "$script_dir/plot_fig09ab_transfer.tcl"

clear_sv_session
source "$script_dir/plot_fig09cd_lg_scaling.tcl"

clear_sv_session
source "$script_dir/plot_fig10_idvd_gm_rtot.tcl"

clear_sv_session
source "$script_dir/plot_fig11abc_temperature.tcl"

clear_sv_session
source "$script_dir/plot_fig12abc_hdensity.tcl"

puts "All svisual plots exported cleanly."
exit 0
