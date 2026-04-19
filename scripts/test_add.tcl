create_project -force test_ip ./test_ip -part xczu3eg-sbva484-1-e
create_ip -name floating_point -vendor xilinx.com -library ip -version 7.1 -module_name fp16add8_test
set_property -dict [list CONFIG.Add_Sub_Value {Add} CONFIG.Has_ARESETn {true} CONFIG.Maximum_Latency {false} CONFIG.C_Latency {8} CONFIG.Operation_Type {Add_Subtract} CONFIG.Result_Precision_Type {Half} CONFIG.A_Precision_Type {Half}] [get_ips fp16add8_test]
report_property [get_ips fp16add8_test]
