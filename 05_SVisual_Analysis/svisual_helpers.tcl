# Shared Sentaurus Visual helper procedures (loaded by plot_*.tcl scripts)

set _tmp_ds_counter 0

proc resolve_repo_root {} {
    set sdir [file dirname [file normalize [info script]]]
    return [file dirname $sdir]
}

proc resolve_results_dir {repo_root swb_name organized_subdir} {
    if {[info exists ::env(STDB)] && [file isdirectory "$::env(STDB)/$swb_name"]} {
        return "$::env(STDB)/$swb_name"
    }
    if {[file isdirectory "$repo_root/$swb_name"]} {
        return "$repo_root/$swb_name"
    }
    return "$repo_root/04_Simulation_Results/$organized_subdir"
}

proc clear_sv_session {} {
    if {[info exists ::sv_keep_plots] && $::sv_keep_plots} {
        return
    }
    if {[llength [list_plots]] > 0} {
        remove_plots [list_plots]
    }
    if {[llength [list_datasets]] > 0} {
        remove_datasets [list_datasets]
    }
}

proc style_1d_plot {plt title {legend_loc "top_right"}} {
    set_plot_prop -plot $plt -title $title -title_font_family arial -title_font_size 15 -title_font_att bold \
        -frame_width 2 -hide_grid
    set_legend_prop -plot $plt -location $legend_loc -label_font_family arial -label_font_size 13 \
        -color_bg "#ffffff" -color_fg "#cccccc"
}

proc style_axis {plt ax title type minv maxv {spacing ""} {fmt "preferred"} {prec 2}} {
    if {$ax eq "y2"} {
        set_axis_prop -plot $plt -axis y2 -show
    }
    set_axis_prop -plot $plt -axis $ax -title $title -title_font_family arial -title_font_size 14 -title_font_att bold \
        -label_font_family arial -label_font_size 13 -label_font_att normal \
        -ticks_position in -major_ticks_length 7 -minor_ticks_length 4 \
        -type $type -min $minv -max $maxv -label_format $fmt -manual_precision -label_precision $prec
    if {$spacing ne ""} {
        set_axis_prop -plot $plt -axis $ax -manual_spacing -spacing $spacing
    }
}

proc write_dfise_plt {filepath datasets functions rows} {
    set fp [open $filepath w]
    puts $fp "DF-ISE text"
    puts $fp ""
    puts $fp "Info {"
    puts $fp "  version   = 1.0"
    puts $fp "  type      = xyplot"
    puts $fp "  datasets  = \["
    foreach d $datasets {
        puts $fp "    \"$d\""
    }
    puts $fp "  \]"
    puts $fp "  functions = \["
    foreach fn $functions {
        puts $fp "    $fn"
    }
    puts $fp "  \]"
    puts $fp "}"
    puts $fp ""
    puts $fp "Data {"
    foreach row $rows {
        set formatted {}
        foreach val $row {
            lappend formatted [format "%.8e" $val]
        }
        puts $fp "  [join $formatted {  }]"
    }
    puts $fp "}"
    close $fp
}

proc get_sorted_idvg_points {plt_path} {
    incr ::_tmp_ds_counter
    set ds "_tmp_metrics_${::_tmp_ds_counter}"
    load_file $plt_path -name $ds
    set vlist [get_variable_data "gate OuterVoltage" -dataset $ds]
    set ilist [get_variable_data "drain TotalCurrent" -dataset $ds]
    remove_datasets $ds

    set pairs {}
    foreach v $vlist i $ilist {
        lappend pairs [list $v [expr {abs($i)}]]
    }
    return [lsort -real -index 0 $pairs]
}

proc extract_idvg_metrics {plt_path {target_i 1e-8}} {
    set sorted [get_sorted_idvg_points $plt_path]

    set imin 1e30
    set vg_min 0.0
    set ion 0.0
    foreach p $sorted {
        lassign $p v iabs
        if {$iabs < $imin} {
            set imin $iabs
            set vg_min $v
        }
        if {$iabs > $ion} {
            set ion $iabs
        }
    }

    # GIDL guard: keep Vg <= Vg_at_Imin so ambipolar branch does not distort Vth or SS
    set v_sub {}
    set i_sub {}
    foreach p $sorted {
        lassign $p v iabs
        if {$v <= ($vg_min + 1e-12) && $iabs > 0.0} {
            lappend v_sub $v
            lappend i_sub $iabs
        }
    }

    set vth "NaN"
    set v1e8 "NaN"
    set v1e10 "NaN"
    set v1e11 "NaN"
    ext::ExtractVti -out vth   -name "noprint" -v $v_sub -i $i_sub -io $target_i
    ext::ExtractVti -out v1e8  -name "noprint" -v $v_sub -i $i_sub -io 1e-8
    ext::ExtractVti -out v1e10 -name "noprint" -v $v_sub -i $i_sub -io 1e-10
    ext::ExtractVti -out v1e11 -name "noprint" -v $v_sub -i $i_sub -io 1e-11

    set ss2 "NaN"
    if {[string is double -strict $v1e8] && [string is double -strict $v1e10]} {
        set ss2 [expr {abs($v1e8 - $v1e10) / 2.0 * 1000.0}]
    }
    set ss3 "NaN"
    if {[string is double -strict $v1e8] && [string is double -strict $v1e11]} {
        set ss3 [expr {abs($v1e8 - $v1e11) / 3.0 * 1000.0}]
    }

    return [dict create vth $vth ss2 $ss2 ss3 $ss3 ion $ion imin $imin vg_min $vg_min]
}
