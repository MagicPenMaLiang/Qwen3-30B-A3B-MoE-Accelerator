create_project -force test_ip ./test_ip -part xczu3eg-sbva484-1-e
create_ip -name floating_point -vendor xilinx.com -library ip -version 7.1 -module_name fp16mul6_test
report_property [get_ips fp16mul6_test]
