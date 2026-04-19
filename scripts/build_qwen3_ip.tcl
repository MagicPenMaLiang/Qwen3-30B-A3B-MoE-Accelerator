# ========================================================
# Hummingbird+ Qwen3 Full Implementation Script (BRAM FORCED)
# ========================================================
set project_name "Qwen3_Inference_IP"
set device "xczu3eg-sbva484-1-e"
set top_module "Qwen3TopWrapper"

catch {close_project}
create_project -force $project_name ./vivado_out -part $device

# Add Sources
add_files -norecurse ./Qwen3TopWrapper.v
add_files -norecurse ./vivado_datamover_stub.v

# Create and Fully Generate IPs
create_ip -name floating_point -vendor xilinx.com -library ip -version 7.1 -module_name fp16add8
set_property -dict [list CONFIG.Add_Sub_Value {Add} CONFIG.Has_ARESETn {true} CONFIG.Maximum_Latency {false} CONFIG.C_Latency {8} CONFIG.Operation_Type {Add_Subtract} CONFIG.Result_Precision_Type {Half} CONFIG.A_Precision_Type {Half} CONFIG.C_Mult_Usage {No_Usage}] [get_ips fp16add8]

create_ip -name floating_point -vendor xilinx.com -library ip -version 7.1 -module_name fp16mul6
set_property -dict [list CONFIG.Operation_Type {Multiply} CONFIG.Has_ARESETn {true} CONFIG.Maximum_Latency {false} CONFIG.C_Latency {6} CONFIG.Result_Precision_Type {Half} CONFIG.A_Precision_Type {Half} CONFIG.C_Mult_Usage {Full_Usage}] [get_ips fp16mul6]

generate_target all [get_ips]
synth_ip [get_ips]

# Synthesis with Heavy BRAM Strategy
puts "\[INFO\] Starting Synthesis..."
# -mode out_of_context
# 关键：设置 ram_style 优先级，防止 LUT 溢出
synth_design -top $top_module -part $device -mode out_of_context -flatten_hierarchy rebuilt -ram_style block

# 综合后检查并强制转换任何仍然被识别为分布式 RAM 的单元（如果存在）
set inferred_mems [get_cells -hierarchical -filter {PRIMITIVE_SUBGROUP == "LUT_RAM" || PRIMITIVE_SUBGROUP == "dram"}]
if {$inferred_mems != ""} {
    puts "\[INFO\] Forcing [llength $inferred_mems] distributed RAMs to block RAM style..."
    set_property ram_style block $inferred_mems
}

# 报告综合面积
report_utilization -hierarchical -file utilization_qwen3_synth_hier.rpt

# Implementation
puts "\[INFO\] Starting Implementation..."
opt_design
place_design
route_design

# Final Reports
report_utilization -file utilization_qwen3_final.rpt
report_timing_summary -file timing_qwen3_final.rpt
