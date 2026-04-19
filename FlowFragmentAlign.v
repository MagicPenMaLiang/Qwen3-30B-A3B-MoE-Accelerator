// Generator : SpinalHDL v1.11.0    git head : 63852c61e498798f4e293594ce53fcb02c45eb6b
// Component : FlowFragmentAlign

`timescale 1ns/1ps

module FlowFragmentAlign (
  input  wire          io_input_valid,
  input  wire          io_input_payload_last,
  input  wire [15:0]   io_input_payload_fragment,
  output wire          io_output_valid,
  output wire          io_output_payload_last,
  output wire [15:0]   io_output_payload_fragment,
  input  wire          clk,
  input  wire          reset
);

  reg                 io_input_regNext_valid;
  reg                 io_input_regNext_payload_last;
  reg        [15:0]   io_input_regNext_payload_fragment;

  assign io_output_valid = io_input_regNext_valid;
  assign io_output_payload_last = io_input_regNext_payload_last;
  assign io_output_payload_fragment = io_input_regNext_payload_fragment;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      io_input_regNext_valid <= 1'b0;
    end else begin
      io_input_regNext_valid <= io_input_valid;
    end
  end

  always @(posedge clk) begin
    io_input_regNext_payload_last <= io_input_payload_last;
    io_input_regNext_payload_fragment <= io_input_payload_fragment;
  end


endmodule
