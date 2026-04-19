// Generator : SpinalHDL v1.11.0    git head : 63852c61e498798f4e293594ce53fcb02c45eb6b
// Component : Parallel2Serial

`timescale 1ns/1ps

module Parallel2Serial (
  input  wire          io_input_valid,
  output wire          io_input_ready,
  input  wire [511:0]  io_input_tdata,
  input  wire [5:0]    io_input_tuser,
  output wire          io_output_valid,
  output wire [15:0]   io_output_tdata,
  output wire [5:0]    io_output_tuser,
  input  wire          clk,
  input  wire          reset
);

  wire       [4:0]    _zz__zz_output_payload_1;
  wire       [0:0]    _zz__zz_output_payload_1_1;
  reg        [15:0]   _zz_output_payload_4;
  wire                input_valid;
  wire                input_ready;
  wire       [511:0]  input_payload;
  wire                output_valid;
  wire                output_ready;
  wire       [15:0]   output_payload;
  wire                output_fire;
  reg                 _zz_output_payload;
  reg        [4:0]    _zz_output_payload_1;
  reg        [4:0]    _zz_output_payload_2;
  wire                _zz_input_ready;
  wire       [511:0]  _zz_output_payload_3;

  assign _zz__zz_output_payload_1_1 = _zz_output_payload;
  assign _zz__zz_output_payload_1 = {4'd0, _zz__zz_output_payload_1_1};
  always @(*) begin
    case(_zz_output_payload_2)
      5'b00000 : _zz_output_payload_4 = _zz_output_payload_3[15 : 0];
      5'b00001 : _zz_output_payload_4 = _zz_output_payload_3[31 : 16];
      5'b00010 : _zz_output_payload_4 = _zz_output_payload_3[47 : 32];
      5'b00011 : _zz_output_payload_4 = _zz_output_payload_3[63 : 48];
      5'b00100 : _zz_output_payload_4 = _zz_output_payload_3[79 : 64];
      5'b00101 : _zz_output_payload_4 = _zz_output_payload_3[95 : 80];
      5'b00110 : _zz_output_payload_4 = _zz_output_payload_3[111 : 96];
      5'b00111 : _zz_output_payload_4 = _zz_output_payload_3[127 : 112];
      5'b01000 : _zz_output_payload_4 = _zz_output_payload_3[143 : 128];
      5'b01001 : _zz_output_payload_4 = _zz_output_payload_3[159 : 144];
      5'b01010 : _zz_output_payload_4 = _zz_output_payload_3[175 : 160];
      5'b01011 : _zz_output_payload_4 = _zz_output_payload_3[191 : 176];
      5'b01100 : _zz_output_payload_4 = _zz_output_payload_3[207 : 192];
      5'b01101 : _zz_output_payload_4 = _zz_output_payload_3[223 : 208];
      5'b01110 : _zz_output_payload_4 = _zz_output_payload_3[239 : 224];
      5'b01111 : _zz_output_payload_4 = _zz_output_payload_3[255 : 240];
      5'b10000 : _zz_output_payload_4 = _zz_output_payload_3[271 : 256];
      5'b10001 : _zz_output_payload_4 = _zz_output_payload_3[287 : 272];
      5'b10010 : _zz_output_payload_4 = _zz_output_payload_3[303 : 288];
      5'b10011 : _zz_output_payload_4 = _zz_output_payload_3[319 : 304];
      5'b10100 : _zz_output_payload_4 = _zz_output_payload_3[335 : 320];
      5'b10101 : _zz_output_payload_4 = _zz_output_payload_3[351 : 336];
      5'b10110 : _zz_output_payload_4 = _zz_output_payload_3[367 : 352];
      5'b10111 : _zz_output_payload_4 = _zz_output_payload_3[383 : 368];
      5'b11000 : _zz_output_payload_4 = _zz_output_payload_3[399 : 384];
      5'b11001 : _zz_output_payload_4 = _zz_output_payload_3[415 : 400];
      5'b11010 : _zz_output_payload_4 = _zz_output_payload_3[431 : 416];
      5'b11011 : _zz_output_payload_4 = _zz_output_payload_3[447 : 432];
      5'b11100 : _zz_output_payload_4 = _zz_output_payload_3[463 : 448];
      5'b11101 : _zz_output_payload_4 = _zz_output_payload_3[479 : 464];
      5'b11110 : _zz_output_payload_4 = _zz_output_payload_3[495 : 480];
      default : _zz_output_payload_4 = _zz_output_payload_3[511 : 496];
    endcase
  end

  assign input_valid = io_input_valid;
  assign io_input_ready = input_ready;
  assign input_payload = io_input_tdata;
  assign output_fire = (output_valid && output_ready);
  always @(*) begin
    _zz_output_payload = 1'b0;
    if(output_fire) begin
      _zz_output_payload = 1'b1;
    end
  end

  assign _zz_input_ready = (_zz_output_payload_2 == 5'h1f);
  always @(*) begin
    _zz_output_payload_1 = (_zz_output_payload_2 + _zz__zz_output_payload_1);
    if(1'b0) begin
      _zz_output_payload_1 = 5'h0;
    end
  end

  assign output_valid = input_valid;
  assign _zz_output_payload_3 = input_payload;
  assign output_payload = _zz_output_payload_4;
  assign input_ready = (output_ready && _zz_input_ready);
  assign output_ready = 1'b1;
  assign io_output_valid = output_valid;
  assign io_output_tdata = output_payload;
  assign io_output_tuser = io_input_tuser;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      _zz_output_payload_2 <= 5'h0;
    end else begin
      _zz_output_payload_2 <= _zz_output_payload_1;
    end
  end


endmodule
