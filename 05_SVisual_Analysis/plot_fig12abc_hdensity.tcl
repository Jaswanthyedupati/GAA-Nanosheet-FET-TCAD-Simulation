# Exports Fig. 12(a) 3D Structure, Fig. 12(b) ON-state & Fig. 12(c) OFF-state hDensity
# Uses TDR snapshots from parametric_general node 111:
#   n111_fig12_0000_des.tdr -> OFF state (Vgs = 0 V, Vds = -1 V)
#   n111_fig12_0001_des.tdr -> ON  state (Vgs = -2.32 V, Vds = -1 V)

set script_dir [file dirname [file normalize [info script]]]
if {[info procs clear_sv_session] eq ""} {
    source "$script_dir/svisual_helpers.tcl"
}
set base_dir [resolve_repo_root]
clear_sv_session

set gen_dir [resolve_results_dir $base_dir "gaa_general" "tdr_snapshots"]
set out_dir "$base_dir/07_Images/svisual_exports"
if {![info exists ::sv_skip_export]} {
    file mkdir $out_dir
}

set is_batch [expr {![info exists ::sv_only_plot] && ![info exists ::sv_keep_plots] && ![namespace exists ::customButtons]}]
set only_plot [expr {[info exists ::sv_only_plot] ? $::sv_only_plot : ""}]
set do_export [expr {![info exists ::sv_skip_export]}]
set tdr_off "$gen_dir/n111_fig12_0000_des.tdr"
set tdr_on  "$gen_dir/n111_fig12_0001_des.tdr"

# 1. Fig. 12(a): 3D GAA Stacked Nanosheet Structure
if {$only_plot eq "" || $only_plot eq "Plot_fig12_struct"} {
    load_file $tdr_on -name fig12_struct
    create_plot -dataset fig12_struct
    select_plots {Plot_fig12_struct}
    set_material_prop {Silicon Contact Interface} -plot Plot_fig12_struct -geom fig12_struct -hide_all
    set_region_prop {R.BOX} -plot Plot_fig12_struct -geom fig12_struct -hide_all
    set_material_prop {SiO2} -plot Plot_fig12_struct -geom fig12_struct -translucency_on -translucency_level 70
    set_region_prop {R.GateMetal} -plot Plot_fig12_struct -geom fig12_struct -translucency_on -translucency_level 50
    set_plot_prop -plot Plot_fig12_struct -title "Fig. 12(a) 3D GAA Stacked Nanosheet Structure (LG = 1000 nm)" -title_font_factor 1.2 -title_font_att bold
    zoom_plot -plot Plot_fig12_struct -reset
    zoom_plot -plot Plot_fig12_struct -factor 1.35
    if {$do_export} {
        export_view "$out_dir/fig12a_structure_3d.png" -plots {Plot_fig12_struct} -format png -resolution 1000x750 -overwrite
    }
    if {$is_batch} {
        remove_plots {Plot_fig12_struct}
        remove_datasets {fig12_struct}
    }
}

# Helper proc to render ON/OFF 3D channel and horizontal A-A' cross-section at Y = 0.55 um
proc render_hdensity_state {tdr_path ds_name min_val max_val title_3d title_cut out_3d out_cut is_batch only_plot do_export} {
    set plot_3d "Plot_${ds_name}"
    set cut_name "cut_${ds_name}_y"
    set plot_cut "Plot_${cut_name}"
    if {$only_plot ne "" && $only_plot ne $plot_3d && $only_plot ne $plot_cut} {
        return
    }

    load_file $tdr_path -name $ds_name
    create_plot -dataset $ds_name
    select_plots [list $plot_3d]
    set_material_prop {Silicon SiO2 Metal Contact Interface} -plot $plot_3d -geom $ds_name -hide_all
    set_field_prop hDensity -plot $plot_3d -geom $ds_name -show_bands -min $min_val -min_fixed -max $max_val -max_fixed -scale log
    set_plot_prop -plot $plot_3d -title $title_3d -title_font_factor 1.2 -title_font_att bold
    set_legend_prop -plot $plot_3d -position {0.06 0.18} -label_font_factor 1.6 -title_font_factor 1.6
    zoom_plot -plot $plot_3d -reset
    zoom_plot -plot $plot_3d -factor 1.05
    if {$do_export && ($only_plot eq "" || $only_plot eq $plot_3d)} {
        export_view $out_3d -plots [list $plot_3d] -format png -resolution 1000x750 -overwrite
    }

    if {$only_plot eq "" || $only_plot eq $plot_cut} {
        create_cutplane -plot $plot_3d -type y -at 0.55 -name $cut_name
        if {$is_batch || $only_plot ne ""} {
            remove_plots [list $plot_3d]
        }
        create_plot -dataset $cut_name
        select_plots [list $plot_cut]
        set_material_prop {Silicon Contact Interface} -plot $plot_cut -geom $cut_name -hide_all
        set_material_prop {SiO2} -plot $plot_cut -geom $cut_name -show_bulk -show_border -hide_mesh -color "#b3d9ff" -border_color "#1f4e79" -border_width 1
        set_material_prop {Metal} -plot $plot_cut -geom $cut_name -show_bulk -show_border -hide_mesh -color "#7a1414" -border_color "#000000" -border_width 2
        set_region_prop {R.BOX} -plot $plot_cut -geom $cut_name -hide_all
        set_material_prop {PolySi} -plot $plot_cut -geom $cut_name -hide_mesh -show_border -border_color "#333333" -border_width 1
        set_field_prop hDensity -plot $plot_cut -geom $cut_name -show_bands -min $min_val -min_fixed -max $max_val -max_fixed -scale log
        set_plot_prop -plot $plot_cut -not_axes_interchanged -not_keep_aspect_ratio -title $title_cut -title_font_factor 1.2 -title_font_att bold
        set_legend_prop -plot $plot_cut -label_font_factor 1.8 -title_font_factor 1.8
        zoom_plot -plot $plot_cut -reset
        zoom_plot -plot $plot_cut -window {-0.110 0.584 0.160 0.726}
        if {$do_export} {
            export_view $out_cut -plots [list $plot_cut] -format png -resolution 1000x750 -overwrite
        }
        if {$is_batch} {
            remove_plots [list $plot_cut]
            remove_datasets [list $cut_name $ds_name]
        }
    }
}

# 2. Fig. 12(b): ON-state (Vds = -1 V, Vov ~ -1 V, hDensity 1e12..1e18 cm^-3)
render_hdensity_state $tdr_on fig12_on 1e12 1e18 \
    "Fig. 12(b) ON-State 3D hDensity (Vds = -1 V, Vov = -1 V)" \
    "Fig. 12(b) ON-State A-A' hDensity (1e12 to 1e18 cm^-3)" \
    "$out_dir/fig12b_on_3d_hdensity.png" \
    "$out_dir/fig12b_on_cut_hdensity.png" \
    $is_batch $only_plot $do_export

# 3. Fig. 12(c): OFF-state (Vgs = 0 V, Vds = -1 V, hDensity 1e7..1e15 cm^-3)
render_hdensity_state $tdr_off fig12_off 1e7 1e15 \
    "Fig. 12(c) OFF-State 3D hDensity (Vgs = 0 V, Vds = -1 V)" \
    "Fig. 12(c) OFF-State A-A' hDensity (1e7 to 1e15 cm^-3)" \
    "$out_dir/fig12c_off_3d_hdensity.png" \
    "$out_dir/fig12c_off_cut_hdensity.png" \
    $is_batch $only_plot $do_export
