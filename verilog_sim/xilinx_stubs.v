module LUT2 #(parameter [3:0] INIT = 4'h0) (input I0, input I1, output O); assign O = 0; endmodule
module LUT3 #(parameter [7:0] INIT = 8'h0) (input I0, input I1, input I2, output O); assign O = 0; endmodule
module LUT4 #(parameter [15:0] INIT = 16'h0) (input I0, input I1, input I2, input I3, output O); assign O = 0; endmodule
module SRLC32E #(parameter [31:0] INIT = 32'h0) (input CLK, input D, input CE, input [4:0] A, output Q, output Q31); assign Q = 0; assign Q31 = 0; endmodule
module MUX_Primitive (input I0, input I1, input S, output O); assign O = S ? I1 : I0; endmodule

module AxiDatamover512 (
    input s_axis_s2mm_tvalid, input [63:0] s_axis_s2mm_tdata, input [7:0] s_axis_s2mm_tkeep, input s_axis_s2mm_tlast, output s_axis_s2mm_tready, 
    input s_axis_s2mm_cmd_tvalid, input [71:0] s_axis_s2mm_cmd_tdata, output s_axis_s2mm_cmd_tready, 
    input s_axis_mm2s_cmd_tvalid, input [71:0] s_axis_mm2s_cmd_tdata, output s_axis_mm2s_cmd_tready, 
    output [31:0] m_axi_s2mm_awaddr, output [7:0] m_axi_s2mm_awlen, output [2:0] m_axi_s2mm_awsize, output [1:0] m_axi_s2mm_awburst, output [3:0] m_axi_s2mm_awcache, output [3:0] m_axi_s2mm_awid, output [2:0] m_axi_s2mm_awprot, output [3:0] m_axi_s2mm_awuser, output m_axi_s2mm_awvalid, input m_axi_s2mm_awready, 
    output [511:0] m_axi_s2mm_wdata, output [63:0] m_axi_s2mm_wstrb, output m_axi_s2mm_wlast, output m_axi_s2mm_wvalid, input m_axi_s2mm_wready, 
    input [1:0] m_axi_s2mm_bresp, input m_axi_s2mm_bvalid, output m_axi_s2mm_bready, 
    output [31:0] m_axi_mm2s_araddr, output [7:0] m_axi_mm2s_arlen, output [2:0] m_axi_mm2s_arsize, output [1:0] m_axi_mm2s_arburst, output [3:0] m_axi_mm2s_arcache, output [3:0] m_axi_mm2s_arid, output [2:0] m_axi_mm2s_arprot, output [3:0] m_axi_mm2s_aruser, output m_axi_mm2s_arvalid, input m_axi_mm2s_arready, 
    input [511:0] m_axi_mm2s_rdata, input [1:0] m_axi_mm2s_rresp, input m_axi_mm2s_rlast, input m_axi_mm2s_rvalid, output m_axi_mm2s_rready, 
    output m_axis_s2mm_sts_tvalid, output [7:0] m_axis_s2mm_sts_tdata, output [0:0] m_axis_s2mm_sts_tkeep, output m_axis_s2mm_sts_tlast, input m_axis_s2mm_sts_tready, 
    output m_axis_mm2s_sts_tvalid, output [7:0] m_axis_mm2s_sts_tdata, output [0:0] m_axis_mm2s_sts_tkeep, output m_axis_mm2s_sts_tlast, input m_axis_mm2s_sts_tready, 
    output [511:0] m_axis_mm2s_tdata, output [63:0] m_axis_mm2s_tkeep, output m_axis_mm2s_tlast, output m_axis_mm2s_tvalid, input m_axis_mm2s_tready, 
    input m_axi_mm2s_aclk, input m_axi_mm2s_aresetn, input m_axis_mm2s_cmdsts_aclk, input m_axis_mm2s_cmdsts_aresetn, input m_axi_s2mm_aclk, input m_axi_s2mm_aresetn, input m_axis_s2mm_cmdsts_awclk, input m_axis_s2mm_cmdsts_aresetn, output mm2s_err, output s2mm_err 
); 
    assign s_axis_s2mm_tready = 1; 
    assign s_axis_s2mm_cmd_tready = 1; 
    assign s_axis_mm2s_cmd_tready = 1; 
    assign m_axi_s2mm_awvalid = 0; 
    assign m_axi_s2mm_wvalid = 0; 
    assign m_axi_s2mm_bready = 1; 
    assign m_axi_mm2s_arvalid = 0; 
    assign m_axi_mm2s_rready = 1; 
    assign m_axis_s2mm_sts_tvalid = 0; 
    assign m_axis_mm2s_sts_tvalid = 0; 
    assign m_axis_mm2s_tvalid = 0; 
    assign mm2s_err = 0; 
    assign s2mm_err = 0; 
endmodule

module AXIDatamover (
    input s_axis_s2mm_tvalid, input [63:0] s_axis_s2mm_tdata, input [7:0] s_axis_s2mm_tkeep, input s_axis_s2mm_tlast, output s_axis_s2mm_tready, 
    input s_axis_s2mm_cmd_tvalid, input [71:0] s_axis_s2mm_cmd_tdata, output s_axis_s2mm_cmd_tready, 
    input s_axis_mm2s_cmd_tvalid, input [71:0] s_axis_mm2s_cmd_tdata, output s_axis_mm2s_cmd_tready, 
    output [31:0] m_axi_s2mm_awaddr, output [7:0] m_axi_s2mm_awlen, output [2:0] m_axi_s2mm_awsize, output [1:0] m_axi_s2mm_awburst, output [3:0] m_axi_s2mm_awcache, output [3:0] m_axi_s2mm_awid, output [2:0] m_axi_s2mm_awprot, output [3:0] m_axi_s2mm_awuser, output m_axi_s2mm_awvalid, input m_axi_s2mm_awready, 
    output [511:0] m_axi_s2mm_wdata, output [63:0] m_axi_s2mm_wstrb, output m_axi_s2mm_wlast, output m_axi_s2mm_wvalid, input m_axi_s2mm_wready, 
    input [1:0] m_axi_s2mm_bresp, input m_axi_s2mm_bvalid, output m_axi_s2mm_bready, 
    output [31:0] m_axi_mm2s_araddr, output [7:0] m_axi_mm2s_arlen, output [2:0] m_axi_mm2s_arsize, output [1:0] m_axi_mm2s_arburst, output [3:0] m_axi_mm2s_arcache, output [3:0] m_axi_mm2s_arid, output [2:0] m_axi_mm2s_arprot, output [3:0] m_axi_mm2s_aruser, output m_axi_mm2s_arvalid, input m_axi_mm2s_arready, 
    input [511:0] m_axi_mm2s_rdata, input [1:0] m_axi_mm2s_rresp, input m_axi_mm2s_rlast, input m_axi_mm2s_rvalid, output m_axi_mm2s_rready, 
    output m_axis_s2mm_sts_tvalid, output [7:0] m_axis_s2mm_sts_tdata, output [0:0] m_axis_s2mm_sts_tkeep, output m_axis_s2mm_sts_tlast, input m_axis_s2mm_sts_tready, 
    output m_axis_mm2s_sts_tvalid, output [7:0] m_axis_mm2s_sts_tdata, output [0:0] m_axis_mm2s_sts_tkeep, output m_axis_mm2s_sts_tlast, input m_axis_mm2s_sts_tready, 
    output [511:0] m_axis_mm2s_tdata, output [63:0] m_axis_mm2s_tkeep, output m_axis_mm2s_tlast, output m_axis_mm2s_tvalid, input m_axis_mm2s_tready, 
    input m_axi_mm2s_aclk, input m_axi_mm2s_aresetn, input m_axis_mm2s_cmdsts_aclk, input m_axis_mm2s_cmdsts_aresetn, input m_axi_s2mm_aclk, input m_axi_s2mm_aresetn, input m_axis_s2mm_cmdsts_awclk, input m_axis_s2mm_cmdsts_aresetn, output mm2s_err, output s2mm_err 
); 
    assign s_axis_s2mm_tready = 1; 
    assign s_axis_s2mm_cmd_tready = 1; 
    assign s_axis_mm2s_cmd_tready = 1; 
    assign m_axi_s2mm_awvalid = 0; 
    assign m_axi_s2mm_wvalid = 0; 
    assign m_axi_s2mm_bready = 1; 
    assign m_axi_mm2s_arvalid = 0; 
    assign m_axi_mm2s_rready = 1; 
    assign m_axis_s2mm_sts_tvalid = 0; 
    assign m_axis_mm2s_sts_tvalid = 0; 
    assign m_axis_mm2s_tvalid = 0; 
    assign mm2s_err = 0; 
    assign s2mm_err = 0; 
endmodule

module fp16add8 (input aclk, input s_axis_a_tvalid, input [15:0] s_axis_a_tdata, input s_axis_b_tvalid, input [15:0] s_axis_b_tdata, output m_axis_result_tvalid, output [15:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
module fp16add6 (input aclk, input s_axis_a_tvalid, input [15:0] s_axis_a_tdata, input s_axis_b_tvalid, input [15:0] s_axis_b_tdata, output m_axis_result_tvalid, output [15:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
module fp16mul6 (input aclk, input s_axis_a_tvalid, input [15:0] s_axis_a_tdata, input s_axis_b_tvalid, input [15:0] s_axis_b_tdata, output m_axis_result_tvalid, output [15:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
module fp16sub8 (input aclk, input s_axis_a_tvalid, input [15:0] s_axis_a_tdata, input s_axis_b_tvalid, input [15:0] s_axis_b_tdata, output m_axis_result_tvalid, output [15:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
module fp16div12 (input aclk, input s_axis_a_tvalid, input [15:0] s_axis_a_tdata, input s_axis_b_tvalid, input [15:0] s_axis_b_tdata, output m_axis_result_tvalid, output [15:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
module fp16rev8 (input aclk, input s_axis_a_tvalid, input [15:0] s_axis_a_tdata, output m_axis_result_tvalid, output [15:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
module fp16ex12 (input aclk, input s_axis_a_tvalid, input [15:0] s_axis_a_tdata, output m_axis_result_tvalid, output [15:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
module fp32exp20 (input aclk, input s_axis_a_tvalid, input [31:0] s_axis_a_tdata, output m_axis_result_tvalid, output [31:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
module fp16lt0 (input aclk, input s_axis_a_tvalid, input [15:0] s_axis_a_tdata, input s_axis_b_tvalid, input [15:0] s_axis_b_tdata, output m_axis_result_tvalid, output [7:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
module fp32lt0 (input aclk, input s_axis_a_tvalid, input [31:0] s_axis_a_tdata, input s_axis_b_tvalid, input [31:0] s_axis_b_tdata, output m_axis_result_tvalid, output [7:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
module fp16acc16 (input aclk, input aresetn, input s_axis_a_tvalid, input [15:0] s_axis_a_tdata, input s_axis_a_tlast, output m_axis_result_tvalid, output [15:0] m_axis_result_tdata, output m_axis_result_tlast); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; assign m_axis_result_tlast = s_axis_a_tlast; endmodule
module fp32acc22 (input aclk, input aresetn, input s_axis_a_tvalid, input [31:0] s_axis_a_tdata, input s_axis_a_tlast, output m_axis_result_tvalid, output [31:0] m_axis_result_tdata, output m_axis_result_tlast); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; assign m_axis_result_tlast = s_axis_a_tlast; endmodule
module fp16rsqrt4 (input aclk, input s_axis_a_tvalid, input [15:0] s_axis_a_tdata, output m_axis_result_tvalid, output [15:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
module fp32rsqrt32 (input aclk, input s_axis_a_tvalid, input [31:0] s_axis_a_tdata, output m_axis_result_tvalid, output [31:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
module fp16int5d4 (input aclk, input s_axis_a_tvalid, input [7:0] s_axis_a_tdata, output m_axis_result_tvalid, output [15:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
module fp16int9d4 (input aclk, input s_axis_a_tvalid, input [15:0] s_axis_a_tdata, output m_axis_result_tvalid, output [15:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
module fp16toint9d4 (input aclk, input s_axis_a_tvalid, input [15:0] s_axis_a_tdata, output m_axis_result_tvalid, output [15:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
module fp32mul8 (input aclk, input s_axis_a_tvalid, input [31:0] s_axis_a_tdata, input s_axis_b_tvalid, input [31:0] s_axis_b_tdata, output m_axis_result_tvalid, output [31:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
module fp32div28 (input aclk, input s_axis_a_tvalid, input [31:0] s_axis_a_tdata, input s_axis_b_tvalid, input [31:0] s_axis_b_tdata, output m_axis_result_tvalid, output [31:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
module fp32mul8s (input aclk, input s_axis_a_tvalid, input [31:0] s_axis_a_tdata, output s_axis_a_tready, input s_axis_b_tvalid, input [31:0] s_axis_b_tdata, output s_axis_b_tready, output m_axis_result_tvalid, output [31:0] m_axis_result_tdata, input m_axis_result_tready); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; assign s_axis_a_tready = m_axis_result_tready; assign s_axis_b_tready = m_axis_result_tready; endmodule
module fp32add11 (input aclk, input s_axis_a_tvalid, input [31:0] s_axis_a_tdata, input s_axis_b_tvalid, input [31:0] s_axis_b_tdata, output m_axis_result_tvalid, output [31:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
module fp32sub11 (input aclk, input s_axis_a_tvalid, input [31:0] s_axis_a_tdata, input s_axis_b_tvalid, input [31:0] s_axis_b_tdata, output m_axis_result_tvalid, output [31:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
module fp32toint32d6 (input aclk, input s_axis_a_tvalid, input [31:0] s_axis_a_tdata, output m_axis_result_tvalid, output [31:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
module fp32toFp16 (input aclk, input s_axis_a_tvalid, input [31:0] s_axis_a_tdata, output m_axis_result_tvalid, output [15:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
module fp16toFp32 (input aclk, input s_axis_a_tvalid, input [15:0] s_axis_a_tdata, output m_axis_result_tvalid, output [31:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
module fp16toFp32s (input aclk, input s_axis_a_tvalid, input [15:0] s_axis_a_tdata, output s_axis_a_tready, output m_axis_result_tvalid, output [31:0] m_axis_result_tdata, input m_axis_result_tready); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; assign s_axis_a_tready = m_axis_result_tready; endmodule
module fp32int16d4 (input aclk, input s_axis_a_tvalid, input [15:0] s_axis_a_tdata, output m_axis_result_tvalid, output [31:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
module fp32int16d6 (input aclk, input s_axis_a_tvalid, input [15:0] s_axis_a_tdata, output s_axis_a_tready, output m_axis_result_tvalid, output [31:0] m_axis_result_tdata, input m_axis_result_tready); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; assign s_axis_a_tready = m_axis_result_tready; endmodule
module fp16mul7s (input aclk, input s_axis_a_tvalid, input [15:0] s_axis_a_tdata, output s_axis_a_tready, input s_axis_b_tvalid, input [15:0] s_axis_b_tdata, output s_axis_b_tready, output m_axis_result_tvalid, output [15:0] m_axis_result_tdata, input m_axis_result_tready); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; assign s_axis_a_tready = m_axis_result_tready; assign s_axis_b_tready = m_axis_result_tready; endmodule
module fp32fix48d6 (input aclk, input s_axis_a_tvalid, input [47:0] s_axis_a_tdata, output m_axis_result_tvalid, output [31:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
module fp32toFix24d6 (input aclk, input s_axis_a_tvalid, input [31:0] s_axis_a_tdata, output m_axis_result_tvalid, output [23:0] m_axis_result_tdata); assign m_axis_result_tvalid = s_axis_a_tvalid; assign m_axis_result_tdata = 0; endmodule
