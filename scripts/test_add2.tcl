create_project -force test_ip ./test_ip -part xczu3eg-sbva484-1-e
create_ip -name floating_point -vendor xilinx.com -library ip -version 7.1 -module_name fp16add8_nodsp
set_property -dict [list CONFIG.Add_Sub_Value {Add} CONFIG.Has_ARESETn {true} CONFIG.Maximum_Latency {false} CONFIG.C_Latency {8} CONFIG.Operation_Type {Add_Subtract} CONFIG.Result_Precision_Type {Half} CONFIG.A_Precision_Type {Half} CONFIG.C_Mult_Usage {No_Usage}] [get_ips fp16add8_nodsp]
generate_target all [get_ips]
synth_ip [get_ips fp16add8_nodsp]
report_utilization -hierarchical -file test_add_util.rpt
