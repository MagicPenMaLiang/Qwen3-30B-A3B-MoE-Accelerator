// Generator : SpinalHDL v1.11.0    git head : 63852c61e498798f4e293594ce53fcb02c45eb6b
// Component : Serial2Parallel

`timescale 1ns/1ps

module Serial2Parallel (
  input  wire          input_valid,
  input  wire [15:0]   input_tdata,
  input  wire [5:0]    input_tuser,
  output wire          output_tvalid,
  output wire [511:0]  output_tdata,
  output wire [5:0]    output_tuser,
  input  wire          clk,
  input  wire          reset
);

  wire       [255:0]  _zz_output_tdata_32;
  reg        [15:0]   dataDly;
  reg        [5:0]    userDly;
  (* max_fanout = 100 , keep = "true" *) reg                 vldDly;
  (* max_fanout = 100 , keep = "true" *) reg                 outVld;
  reg                 outVldCond;
  reg        [4:0]    cnt;
  wire                cntAboutToOvf;
  wire                cntOvf;
  wire       [15:0]   _zz_output_tdata;
  reg        [15:0]   _zz_output_tdata_1;
  reg        [15:0]   _zz_output_tdata_2;
  reg        [15:0]   _zz_output_tdata_3;
  reg        [15:0]   _zz_output_tdata_4;
  reg        [15:0]   _zz_output_tdata_5;
  reg        [15:0]   _zz_output_tdata_6;
  reg        [15:0]   _zz_output_tdata_7;
  reg        [15:0]   _zz_output_tdata_8;
  reg        [15:0]   _zz_output_tdata_9;
  reg        [15:0]   _zz_output_tdata_10;
  reg        [15:0]   _zz_output_tdata_11;
  reg        [15:0]   _zz_output_tdata_12;
  reg        [15:0]   _zz_output_tdata_13;
  reg        [15:0]   _zz_output_tdata_14;
  reg        [15:0]   _zz_output_tdata_15;
  reg        [15:0]   _zz_output_tdata_16;
  reg        [15:0]   _zz_output_tdata_17;
  reg        [15:0]   _zz_output_tdata_18;
  reg        [15:0]   _zz_output_tdata_19;
  reg        [15:0]   _zz_output_tdata_20;
  reg        [15:0]   _zz_output_tdata_21;
  reg        [15:0]   _zz_output_tdata_22;
  reg        [15:0]   _zz_output_tdata_23;
  reg        [15:0]   _zz_output_tdata_24;
  reg        [15:0]   _zz_output_tdata_25;
  reg        [15:0]   _zz_output_tdata_26;
  reg        [15:0]   _zz_output_tdata_27;
  reg        [15:0]   _zz_output_tdata_28;
  reg        [15:0]   _zz_output_tdata_29;
  reg        [15:0]   _zz_output_tdata_30;
  reg        [15:0]   _zz_output_tdata_31;

  assign _zz_output_tdata_32 = {_zz_output_tdata_16,{_zz_output_tdata_17,{_zz_output_tdata_18,{_zz_output_tdata_19,{_zz_output_tdata_20,{_zz_output_tdata_21,{_zz_output_tdata_22,{_zz_output_tdata_23,{_zz_output_tdata_24,{_zz_output_tdata_25,{_zz_output_tdata_26,{_zz_output_tdata_27,{_zz_output_tdata_28,{_zz_output_tdata_29,{_zz_output_tdata_30,_zz_output_tdata_31}}}}}}}}}}}}}}};
  assign cntAboutToOvf = (cnt == 5'h1e);
  assign cntOvf = (cnt == 5'h1f);
  assign _zz_output_tdata = dataDly;
  assign output_tdata = {_zz_output_tdata,{_zz_output_tdata_1,{_zz_output_tdata_2,{_zz_output_tdata_3,{_zz_output_tdata_4,{_zz_output_tdata_5,{_zz_output_tdata_6,{_zz_output_tdata_7,{_zz_output_tdata_8,{_zz_output_tdata_9,{_zz_output_tdata_10,{_zz_output_tdata_11,{_zz_output_tdata_12,{_zz_output_tdata_13,{_zz_output_tdata_14,{_zz_output_tdata_15,_zz_output_tdata_32}}}}}}}}}}}}}}}};
  assign output_tvalid = (outVldCond && vldDly);
  assign output_tuser = userDly;
  always @(posedge clk) begin
    dataDly <= input_tdata;
    userDly <= input_tuser;
    if(vldDly) begin
      _zz_output_tdata_1 <= _zz_output_tdata;
    end
    if(vldDly) begin
      _zz_output_tdata_2 <= _zz_output_tdata_1;
    end
    if(vldDly) begin
      _zz_output_tdata_3 <= _zz_output_tdata_2;
    end
    if(vldDly) begin
      _zz_output_tdata_4 <= _zz_output_tdata_3;
    end
    if(vldDly) begin
      _zz_output_tdata_5 <= _zz_output_tdata_4;
    end
    if(vldDly) begin
      _zz_output_tdata_6 <= _zz_output_tdata_5;
    end
    if(vldDly) begin
      _zz_output_tdata_7 <= _zz_output_tdata_6;
    end
    if(vldDly) begin
      _zz_output_tdata_8 <= _zz_output_tdata_7;
    end
    if(vldDly) begin
      _zz_output_tdata_9 <= _zz_output_tdata_8;
    end
    if(vldDly) begin
      _zz_output_tdata_10 <= _zz_output_tdata_9;
    end
    if(vldDly) begin
      _zz_output_tdata_11 <= _zz_output_tdata_10;
    end
    if(vldDly) begin
      _zz_output_tdata_12 <= _zz_output_tdata_11;
    end
    if(vldDly) begin
      _zz_output_tdata_13 <= _zz_output_tdata_12;
    end
    if(vldDly) begin
      _zz_output_tdata_14 <= _zz_output_tdata_13;
    end
    if(vldDly) begin
      _zz_output_tdata_15 <= _zz_output_tdata_14;
    end
    if(vldDly) begin
      _zz_output_tdata_16 <= _zz_output_tdata_15;
    end
    if(vldDly) begin
      _zz_output_tdata_17 <= _zz_output_tdata_16;
    end
    if(vldDly) begin
      _zz_output_tdata_18 <= _zz_output_tdata_17;
    end
    if(vldDly) begin
      _zz_output_tdata_19 <= _zz_output_tdata_18;
    end
    if(vldDly) begin
      _zz_output_tdata_20 <= _zz_output_tdata_19;
    end
    if(vldDly) begin
      _zz_output_tdata_21 <= _zz_output_tdata_20;
    end
    if(vldDly) begin
      _zz_output_tdata_22 <= _zz_output_tdata_21;
    end
    if(vldDly) begin
      _zz_output_tdata_23 <= _zz_output_tdata_22;
    end
    if(vldDly) begin
      _zz_output_tdata_24 <= _zz_output_tdata_23;
    end
    if(vldDly) begin
      _zz_output_tdata_25 <= _zz_output_tdata_24;
    end
    if(vldDly) begin
      _zz_output_tdata_26 <= _zz_output_tdata_25;
    end
    if(vldDly) begin
      _zz_output_tdata_27 <= _zz_output_tdata_26;
    end
    if(vldDly) begin
      _zz_output_tdata_28 <= _zz_output_tdata_27;
    end
    if(vldDly) begin
      _zz_output_tdata_29 <= _zz_output_tdata_28;
    end
    if(vldDly) begin
      _zz_output_tdata_30 <= _zz_output_tdata_29;
    end
    if(vldDly) begin
      _zz_output_tdata_31 <= _zz_output_tdata_30;
    end
  end

  always @(posedge clk or posedge reset) begin
    if(reset) begin
      vldDly <= 1'b0;
      outVld <= 1'b0;
      outVldCond <= 1'b0;
      cnt <= 5'h0;
    end else begin
      vldDly <= input_valid;
      outVld <= input_valid;
      if(vldDly) begin
        cnt <= (cnt + 5'h01);
        if(cntAboutToOvf) begin
          outVldCond <= 1'b1;
        end
        if(cntOvf) begin
          outVldCond <= 1'b0;
          cnt <= 5'h0;
        end
      end
    end
  end


endmodule
