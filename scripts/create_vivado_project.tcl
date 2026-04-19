# ============================================================
# Hummingbird+ SpinalHDL - Vivado Project Creation Script
# Target: XCZU3EG-SBVA484-1-E (ZCU104)
# ============================================================

# NOTE: Run build.bat first to generate Verilog files
# Then source this script in Vivado TCL console:
#   vivado -mode tcl
#   source D:/mywork/Hummingbird/spinalhdl/scripts/create_vivado_project.tcl

set script_path [ file normalize [ info script ] ]
set script_dir [ file dirname $script_path ]
set root_dir [ file normalize "$script_dir/.." ]

set project_name "hbird_qwen3_spinalhdl"
set project_dir "$root_dir/vivado_project"
set source_dir "$root_dir"
set part "xczu3eg-sbva484-1-e"
set top_module "Qwen3TopWrapper"

puts "Creating Vivado project for Hummingbird+ SpinalHDL..."
puts "  Project: $project_name"
puts "  Part: $part"
puts "  Top: $top_module"

# Create project
create_project $project_name $project_dir -part $part -force
set_property target_language Verilog [current_project]

# Set synthesis strategy for high performance
set_property strategy Flow_PerfOptimized_high [get_runs synth_1]

# Get list of all Verilog files in source directory
set verilog_files {}
foreach f [glob -nocomplain -directory $source_dir *.v] {
    lappend verilog_files $f
}

if {[llength $verilog_files] > 0} {
    puts "  Adding [llength $verilog_files] Verilog files..."
    add_files -fileset sources_1 $verilog_files
} else {
    puts "  WARNING: No Verilog files found"
    puts "  Run 'build.bat' first to generate Verilog"
}

# Set top module
if {[llength $verilog_files] > 0} {
    set_property top $top_module [current_fileset]
}

# Create constraints directory
file mkdir $project_dir/constraints

# Create timing constraints
set constraints_file "$project_dir/constraints/timing.xdc"
set fp [open $constraints_file w]
puts $fp "# Timing constraints for Hummingbird+ SpinalHDL"
puts $fp "# Target: 250MHz (4ns period)"
puts $fp ""
puts $fp "create_clock -period 4.000 -name ap_clk \[get_ports clk\]"
puts $fp "create_clock -period 4.000 -name clk"
puts $fp ""
puts $fp "# Input delays (DDR4 interface)"
puts $fp "set_input_delay -clock \[get_clocks clk\] -min 0.000 \[get_ports {m_axis_*}*\]"
puts $fp "set_input_delay -clock \[get_clocks clk\] -max 1.500 \[get_ports {m_axis_*}*\]"
puts $fp ""
puts $fp "# Output delays"
puts $fp "set_output_delay -clock \[get_clocks clk\] -min 0.000 \[get_ports {s_axis_*}*\]"
puts $fp "set_output_delay -clock \[get_clocks clk\] -max 1.500 \[get_ports {s_axis_*}*\]"
puts $fp ""
puts $fp "# False paths for async reset"
puts $fp "set_false_path -from \[get_ports reset\] -to \[get_pins */C\]"
close $fp

# Create pin constraints
set pins_file "$project_dir/constraints/pins.xdc"
set fp [open $pins_file w]
puts $fp "# Pin constraints for ZCU104"
puts $fp ""
puts $fp "# System clock - 300MHz differential"
puts $fp "set_property PACKAGE_PIN H9 \[get_ports clk\]"
puts $fp "set_property IOSTANDARD DIFF_HST_LVDS_75 \[get_ports clk\]"
puts $fp ""
puts $fp "# Reset button"
puts $fp "set_property PACKAGE_PIN T20 \[get_ports reset\]"
puts $fp "set_property IOSTANDARD LVCMOS18 \[get_ports reset\]"
close $fp

# Add constraints
add_files -fileset constrs_1 $constraints_file
add_files -fileset constrs_1 $pins_file

# Run synthesis
puts "Running synthesis..."
launch_runs synth_1 -jobs 4
wait_on_run synth_1

# Check if synthesis succeeded
if {[get_property PROGRESS [get_runs synth_1]] != "100%"} {
    puts "ERROR: Synthesis failed"
    exit 1
}

# Open synthesis results
open_run synth_1

# Report utilization
puts "Synthesis utilization:"
report_utilization -file $project_dir/utilization_synth.txt
report_utilization

# Report timing
puts "Timing summary:"
report_timing_summary -file $project_dir/timing_synth.txt

# Check timing
set wns [get_property STATS.WNS [get_runs synth_1]]
set whs [get_property STATS.WHS [get_runs synth_1]]
puts "  WNS: $wns ns"
puts "  WHS: $whs ns"

if {$wns < 0} {
    puts "WARNING: Timing not met!"
} else {
    puts "Timing constraints met"
}

puts "========================================"
puts "Synthesis complete"
puts "Results saved to: $project_dir"
puts "========================================"