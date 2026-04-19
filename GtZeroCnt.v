// Generator : SpinalHDL v1.11.0    git head : 63852c61e498798f4e293594ce53fcb02c45eb6b
// Component : GtZeroCnt

`timescale 1ns/1ps

module GtZeroCnt (
  input  wire          io_index_valid,
  input  wire          io_index_payload_last,
  input  wire [15:0]   io_index_payload_tdata,
  input  wire [5:0]    io_index_payload_tuser,
  output wire          io_output_valid,
  input  wire          io_output_ready,
  output wire [15:0]   io_output_tdata,
  output wire [5:0]    io_output_tuser,
  input  wire          clk,
  input  wire          reset
);

  reg        [15:0]   cnt;
  wire                output_valid;
  reg                 output_ready;
  wire       [15:0]   output_tdata;
  wire       [5:0]    output_tuser;
  wire                output_m2sPipe_valid;
  wire                output_m2sPipe_ready;
  wire       [15:0]   output_m2sPipe_tdata;
  wire       [5:0]    output_m2sPipe_tuser;
  reg                 output_rValid;
  reg        [15:0]   _zz_output_m2sPipe_tdata;
  reg        [5:0]    _zz_output_m2sPipe_tuser;
  wire                when_Stream_l393;

  assign output_valid = (io_index_valid && io_index_payload_last);
  assign output_tdata = cnt;
  assign output_tuser = io_index_payload_tuser;
  always @(*) begin
    output_ready = output_m2sPipe_ready;
    if(when_Stream_l393) begin
      output_ready = 1'b1;
    end
  end

  assign when_Stream_l393 = (! output_m2sPipe_valid);
  assign output_m2sPipe_valid = output_rValid;
  assign output_m2sPipe_tdata = _zz_output_m2sPipe_tdata;
  assign output_m2sPipe_tuser = _zz_output_m2sPipe_tuser;
  assign io_output_valid = output_m2sPipe_valid;
  assign output_m2sPipe_ready = io_output_ready;
  assign io_output_tdata = output_m2sPipe_tdata;
  assign io_output_tuser = output_m2sPipe_tuser;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      cnt <= 16'h0;
      output_rValid <= 1'b0;
    end else begin
      if(io_index_valid) begin
        cnt <= (cnt + 16'h0001);
        if(io_index_payload_last) begin
          cnt <= 16'h0;
        end
      end
      if(output_ready) begin
        output_rValid <= output_valid;
      end
    end
  end

  always @(posedge clk) begin
    if(output_ready) begin
      _zz_output_m2sPipe_tdata <= output_tdata;
      _zz_output_m2sPipe_tuser <= output_tuser;
    end
  end


endmodule
