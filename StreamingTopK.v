// Generator : SpinalHDL v1.11.0    git head : 63852c61e498798f4e293594ce53fcb02c45eb6b
// Component : StreamingTopK

`timescale 1ns/1ps

module StreamingTopK (
  input  wire          io_input_valid,
  input  wire [15:0]   io_input_payload,
  input  wire          io_start,
  output wire          io_outputIdx_valid,
  output wire [6:0]    io_outputIdx_payload_0,
  output wire [6:0]    io_outputIdx_payload_1,
  output wire [6:0]    io_outputIdx_payload_2,
  output wire [6:0]    io_outputIdx_payload_3,
  output wire [6:0]    io_outputIdx_payload_4,
  output wire [6:0]    io_outputIdx_payload_5,
  output wire [6:0]    io_outputIdx_payload_6,
  output wire [6:0]    io_outputIdx_payload_7,
  output wire          io_outputVal_valid,
  output wire [15:0]   io_outputVal_payload_0,
  output wire [15:0]   io_outputVal_payload_1,
  output wire [15:0]   io_outputVal_payload_2,
  output wire [15:0]   io_outputVal_payload_3,
  output wire [15:0]   io_outputVal_payload_4,
  output wire [15:0]   io_outputVal_payload_5,
  output wire [15:0]   io_outputVal_payload_6,
  output wire [15:0]   io_outputVal_payload_7,
  output wire          io_busy,
  input  wire          clk,
  input  wire          reset
);
  localparam fsm_BOOT = 3'd0;
  localparam fsm_IDLE = 3'd1;
  localparam fsm_COMPARE = 3'd2;
  localparam fsm_SHIFT = 3'd3;
  localparam fsm_DONE_STATE = 3'd4;

  wire       [15:0]   fp16NegInf;
  reg        [15:0]   topKValues_0;
  reg        [15:0]   topKValues_1;
  reg        [15:0]   topKValues_2;
  reg        [15:0]   topKValues_3;
  reg        [15:0]   topKValues_4;
  reg        [15:0]   topKValues_5;
  reg        [15:0]   topKValues_6;
  reg        [15:0]   topKValues_7;
  reg        [6:0]    topKIndices_0;
  reg        [6:0]    topKIndices_1;
  reg        [6:0]    topKIndices_2;
  reg        [6:0]    topKIndices_3;
  reg        [6:0]    topKIndices_4;
  reg        [6:0]    topKIndices_5;
  reg        [6:0]    topKIndices_6;
  reg        [6:0]    topKIndices_7;
  reg        [6:0]    inputCnt;
  wire                fsm_wantExit;
  reg                 fsm_wantStart;
  wire                fsm_wantKill;
  reg        [15:0]   fsm_newValReg;
  reg        [6:0]    fsm_newIdxReg;
  reg        [3:0]    fsm_insertPosReg;
  reg                 fsm_foundPosReg;
  reg        [6:0]    _zz_io_outputIdx_payload_0;
  reg        [6:0]    _zz_io_outputIdx_payload_1;
  reg        [6:0]    _zz_io_outputIdx_payload_2;
  reg        [6:0]    _zz_io_outputIdx_payload_3;
  reg        [6:0]    _zz_io_outputIdx_payload_4;
  reg        [6:0]    _zz_io_outputIdx_payload_5;
  reg        [6:0]    _zz_io_outputIdx_payload_6;
  reg        [6:0]    _zz_io_outputIdx_payload_7;
  reg        [15:0]   _zz_io_outputVal_payload_0;
  reg        [15:0]   _zz_io_outputVal_payload_1;
  reg        [15:0]   _zz_io_outputVal_payload_2;
  reg        [15:0]   _zz_io_outputVal_payload_3;
  reg        [15:0]   _zz_io_outputVal_payload_4;
  reg        [15:0]   _zz_io_outputVal_payload_5;
  reg        [15:0]   _zz_io_outputVal_payload_6;
  reg        [15:0]   _zz_io_outputVal_payload_7;
  reg        [2:0]    fsm_stateReg;
  reg        [2:0]    fsm_stateNext;
  wire                _zz_when_StreamingTopK_l81;
  wire                _zz_when_StreamingTopK_l81_1;
  wire       [14:0]   _zz_when_StreamingTopK_l96;
  wire       [14:0]   _zz_when_StreamingTopK_l96_1;
  wire                when_StreamingTopK_l81;
  wire                when_StreamingTopK_l83;
  wire                when_StreamingTopK_l79;
  reg                 when_StreamingTopK_l96;
  wire                _zz_when_StreamingTopK_l81_2;
  wire                _zz_when_StreamingTopK_l81_3;
  wire       [14:0]   _zz_when_StreamingTopK_l96_2;
  wire       [14:0]   _zz_when_StreamingTopK_l96_3;
  wire                when_StreamingTopK_l81_1;
  wire                when_StreamingTopK_l83_1;
  wire                when_StreamingTopK_l79_1;
  reg                 when_StreamingTopK_l96_1;
  wire                _zz_when_StreamingTopK_l81_4;
  wire                _zz_when_StreamingTopK_l81_5;
  wire       [14:0]   _zz_when_StreamingTopK_l96_4;
  wire       [14:0]   _zz_when_StreamingTopK_l96_5;
  wire                when_StreamingTopK_l81_2;
  wire                when_StreamingTopK_l83_2;
  wire                when_StreamingTopK_l79_2;
  reg                 when_StreamingTopK_l96_2;
  wire                _zz_when_StreamingTopK_l81_6;
  wire                _zz_when_StreamingTopK_l81_7;
  wire       [14:0]   _zz_when_StreamingTopK_l96_6;
  wire       [14:0]   _zz_when_StreamingTopK_l96_7;
  wire                when_StreamingTopK_l81_3;
  wire                when_StreamingTopK_l83_3;
  wire                when_StreamingTopK_l79_3;
  reg                 when_StreamingTopK_l96_3;
  wire                _zz_when_StreamingTopK_l81_8;
  wire                _zz_when_StreamingTopK_l81_9;
  wire       [14:0]   _zz_when_StreamingTopK_l96_8;
  wire       [14:0]   _zz_when_StreamingTopK_l96_9;
  wire                when_StreamingTopK_l81_4;
  wire                when_StreamingTopK_l83_4;
  wire                when_StreamingTopK_l79_4;
  reg                 when_StreamingTopK_l96_4;
  wire                _zz_when_StreamingTopK_l81_10;
  wire                _zz_when_StreamingTopK_l81_11;
  wire       [14:0]   _zz_when_StreamingTopK_l96_10;
  wire       [14:0]   _zz_when_StreamingTopK_l96_11;
  wire                when_StreamingTopK_l81_5;
  wire                when_StreamingTopK_l83_5;
  wire                when_StreamingTopK_l79_5;
  reg                 when_StreamingTopK_l96_5;
  wire                _zz_when_StreamingTopK_l81_12;
  wire                _zz_when_StreamingTopK_l81_13;
  wire       [14:0]   _zz_when_StreamingTopK_l96_12;
  wire       [14:0]   _zz_when_StreamingTopK_l96_13;
  wire                when_StreamingTopK_l81_6;
  wire                when_StreamingTopK_l83_6;
  wire                when_StreamingTopK_l79_6;
  reg                 when_StreamingTopK_l96_6;
  wire                _zz_when_StreamingTopK_l81_14;
  wire                _zz_when_StreamingTopK_l81_15;
  wire       [14:0]   _zz_when_StreamingTopK_l96_14;
  wire       [14:0]   _zz_when_StreamingTopK_l96_15;
  wire                when_StreamingTopK_l81_7;
  wire                when_StreamingTopK_l83_7;
  wire                when_StreamingTopK_l79_7;
  reg                 when_StreamingTopK_l96_7;
  reg        [3:0]    _zz_fsm_insertPosReg;
  wire                when_StreamingTopK_l111;
  wire                when_StreamingTopK_l111_1;
  wire                when_StreamingTopK_l116;
  wire                when_StreamingTopK_l111_2;
  wire                when_StreamingTopK_l116_1;
  wire                when_StreamingTopK_l111_3;
  wire                when_StreamingTopK_l116_2;
  wire                when_StreamingTopK_l111_4;
  wire                when_StreamingTopK_l116_3;
  wire                when_StreamingTopK_l111_5;
  wire                when_StreamingTopK_l116_4;
  wire                when_StreamingTopK_l111_6;
  wire                when_StreamingTopK_l116_5;
  wire                when_StreamingTopK_l111_7;
  wire                when_StreamingTopK_l116_6;
  wire                when_StreamingTopK_l128;
  wire                fsm_onExit_BOOT;
  wire                fsm_onExit_IDLE;
  wire                fsm_onExit_COMPARE;
  wire                fsm_onExit_SHIFT;
  wire                fsm_onExit_DONE_STATE;
  wire                fsm_onEntry_BOOT;
  wire                fsm_onEntry_IDLE;
  wire                fsm_onEntry_COMPARE;
  wire                fsm_onEntry_SHIFT;
  wire                fsm_onEntry_DONE_STATE;
  `ifndef SYNTHESIS
  reg [79:0] fsm_stateReg_string;
  reg [79:0] fsm_stateNext_string;
  `endif


  `ifndef SYNTHESIS
  always @(*) begin
    case(fsm_stateReg)
      fsm_BOOT : fsm_stateReg_string = "BOOT      ";
      fsm_IDLE : fsm_stateReg_string = "IDLE      ";
      fsm_COMPARE : fsm_stateReg_string = "COMPARE   ";
      fsm_SHIFT : fsm_stateReg_string = "SHIFT     ";
      fsm_DONE_STATE : fsm_stateReg_string = "DONE_STATE";
      default : fsm_stateReg_string = "??????????";
    endcase
  end
  always @(*) begin
    case(fsm_stateNext)
      fsm_BOOT : fsm_stateNext_string = "BOOT      ";
      fsm_IDLE : fsm_stateNext_string = "IDLE      ";
      fsm_COMPARE : fsm_stateNext_string = "COMPARE   ";
      fsm_SHIFT : fsm_stateNext_string = "SHIFT     ";
      fsm_DONE_STATE : fsm_stateNext_string = "DONE_STATE";
      default : fsm_stateNext_string = "??????????";
    endcase
  end
  `endif

  assign fp16NegInf = 16'hfc00;
  assign fsm_wantExit = 1'b0;
  always @(*) begin
    fsm_wantStart = 1'b0;
    case(fsm_stateReg)
      fsm_IDLE : begin
      end
      fsm_COMPARE : begin
      end
      fsm_SHIFT : begin
      end
      fsm_DONE_STATE : begin
      end
      default : begin
        fsm_wantStart = 1'b1;
      end
    endcase
  end

  assign fsm_wantKill = 1'b0;
  assign io_busy = (! (fsm_stateReg == fsm_IDLE));
  assign io_outputIdx_valid = ((fsm_stateNext == fsm_DONE_STATE) && (fsm_stateReg != fsm_DONE_STATE));
  assign io_outputVal_valid = ((fsm_stateNext == fsm_DONE_STATE) && (fsm_stateReg != fsm_DONE_STATE));
  assign io_outputIdx_payload_0 = _zz_io_outputIdx_payload_0;
  assign io_outputIdx_payload_1 = _zz_io_outputIdx_payload_1;
  assign io_outputIdx_payload_2 = _zz_io_outputIdx_payload_2;
  assign io_outputIdx_payload_3 = _zz_io_outputIdx_payload_3;
  assign io_outputIdx_payload_4 = _zz_io_outputIdx_payload_4;
  assign io_outputIdx_payload_5 = _zz_io_outputIdx_payload_5;
  assign io_outputIdx_payload_6 = _zz_io_outputIdx_payload_6;
  assign io_outputIdx_payload_7 = _zz_io_outputIdx_payload_7;
  assign io_outputVal_payload_0 = _zz_io_outputVal_payload_0;
  assign io_outputVal_payload_1 = _zz_io_outputVal_payload_1;
  assign io_outputVal_payload_2 = _zz_io_outputVal_payload_2;
  assign io_outputVal_payload_3 = _zz_io_outputVal_payload_3;
  assign io_outputVal_payload_4 = _zz_io_outputVal_payload_4;
  assign io_outputVal_payload_5 = _zz_io_outputVal_payload_5;
  assign io_outputVal_payload_6 = _zz_io_outputVal_payload_6;
  assign io_outputVal_payload_7 = _zz_io_outputVal_payload_7;
  always @(*) begin
    fsm_stateNext = fsm_stateReg;
    case(fsm_stateReg)
      fsm_IDLE : begin
        if(io_start) begin
          fsm_stateNext = fsm_COMPARE;
        end
      end
      fsm_COMPARE : begin
        if(io_input_valid) begin
          fsm_stateNext = fsm_SHIFT;
        end
      end
      fsm_SHIFT : begin
        if(when_StreamingTopK_l128) begin
          fsm_stateNext = fsm_DONE_STATE;
        end else begin
          fsm_stateNext = fsm_COMPARE;
        end
      end
      fsm_DONE_STATE : begin
        fsm_stateNext = fsm_IDLE;
      end
      default : begin
      end
    endcase
    if(fsm_wantStart) begin
      fsm_stateNext = fsm_IDLE;
    end
    if(fsm_wantKill) begin
      fsm_stateNext = fsm_BOOT;
    end
  end

  assign _zz_when_StreamingTopK_l81 = io_input_payload[15];
  assign _zz_when_StreamingTopK_l81_1 = topKValues_0[15];
  assign _zz_when_StreamingTopK_l96 = io_input_payload[14 : 0];
  assign _zz_when_StreamingTopK_l96_1 = topKValues_0[14 : 0];
  assign when_StreamingTopK_l81 = ((! _zz_when_StreamingTopK_l81) && (! _zz_when_StreamingTopK_l81_1));
  assign when_StreamingTopK_l83 = (_zz_when_StreamingTopK_l81 && _zz_when_StreamingTopK_l81_1);
  assign when_StreamingTopK_l79 = ((! _zz_when_StreamingTopK_l81) && _zz_when_StreamingTopK_l81_1);
  always @(*) begin
    when_StreamingTopK_l96 = 1'b0;
    if(when_StreamingTopK_l79) begin
      when_StreamingTopK_l96 = 1'b1;
    end else begin
      if(when_StreamingTopK_l81) begin
        when_StreamingTopK_l96 = (_zz_when_StreamingTopK_l96_1 < _zz_when_StreamingTopK_l96);
      end else begin
        if(when_StreamingTopK_l83) begin
          when_StreamingTopK_l96 = (_zz_when_StreamingTopK_l96 < _zz_when_StreamingTopK_l96_1);
        end
      end
    end
  end

  assign _zz_when_StreamingTopK_l81_2 = io_input_payload[15];
  assign _zz_when_StreamingTopK_l81_3 = topKValues_1[15];
  assign _zz_when_StreamingTopK_l96_2 = io_input_payload[14 : 0];
  assign _zz_when_StreamingTopK_l96_3 = topKValues_1[14 : 0];
  assign when_StreamingTopK_l81_1 = ((! _zz_when_StreamingTopK_l81_2) && (! _zz_when_StreamingTopK_l81_3));
  assign when_StreamingTopK_l83_1 = (_zz_when_StreamingTopK_l81_2 && _zz_when_StreamingTopK_l81_3);
  assign when_StreamingTopK_l79_1 = ((! _zz_when_StreamingTopK_l81_2) && _zz_when_StreamingTopK_l81_3);
  always @(*) begin
    when_StreamingTopK_l96_1 = 1'b0;
    if(when_StreamingTopK_l79_1) begin
      when_StreamingTopK_l96_1 = 1'b1;
    end else begin
      if(when_StreamingTopK_l81_1) begin
        when_StreamingTopK_l96_1 = (_zz_when_StreamingTopK_l96_3 < _zz_when_StreamingTopK_l96_2);
      end else begin
        if(when_StreamingTopK_l83_1) begin
          when_StreamingTopK_l96_1 = (_zz_when_StreamingTopK_l96_2 < _zz_when_StreamingTopK_l96_3);
        end
      end
    end
  end

  assign _zz_when_StreamingTopK_l81_4 = io_input_payload[15];
  assign _zz_when_StreamingTopK_l81_5 = topKValues_2[15];
  assign _zz_when_StreamingTopK_l96_4 = io_input_payload[14 : 0];
  assign _zz_when_StreamingTopK_l96_5 = topKValues_2[14 : 0];
  assign when_StreamingTopK_l81_2 = ((! _zz_when_StreamingTopK_l81_4) && (! _zz_when_StreamingTopK_l81_5));
  assign when_StreamingTopK_l83_2 = (_zz_when_StreamingTopK_l81_4 && _zz_when_StreamingTopK_l81_5);
  assign when_StreamingTopK_l79_2 = ((! _zz_when_StreamingTopK_l81_4) && _zz_when_StreamingTopK_l81_5);
  always @(*) begin
    when_StreamingTopK_l96_2 = 1'b0;
    if(when_StreamingTopK_l79_2) begin
      when_StreamingTopK_l96_2 = 1'b1;
    end else begin
      if(when_StreamingTopK_l81_2) begin
        when_StreamingTopK_l96_2 = (_zz_when_StreamingTopK_l96_5 < _zz_when_StreamingTopK_l96_4);
      end else begin
        if(when_StreamingTopK_l83_2) begin
          when_StreamingTopK_l96_2 = (_zz_when_StreamingTopK_l96_4 < _zz_when_StreamingTopK_l96_5);
        end
      end
    end
  end

  assign _zz_when_StreamingTopK_l81_6 = io_input_payload[15];
  assign _zz_when_StreamingTopK_l81_7 = topKValues_3[15];
  assign _zz_when_StreamingTopK_l96_6 = io_input_payload[14 : 0];
  assign _zz_when_StreamingTopK_l96_7 = topKValues_3[14 : 0];
  assign when_StreamingTopK_l81_3 = ((! _zz_when_StreamingTopK_l81_6) && (! _zz_when_StreamingTopK_l81_7));
  assign when_StreamingTopK_l83_3 = (_zz_when_StreamingTopK_l81_6 && _zz_when_StreamingTopK_l81_7);
  assign when_StreamingTopK_l79_3 = ((! _zz_when_StreamingTopK_l81_6) && _zz_when_StreamingTopK_l81_7);
  always @(*) begin
    when_StreamingTopK_l96_3 = 1'b0;
    if(when_StreamingTopK_l79_3) begin
      when_StreamingTopK_l96_3 = 1'b1;
    end else begin
      if(when_StreamingTopK_l81_3) begin
        when_StreamingTopK_l96_3 = (_zz_when_StreamingTopK_l96_7 < _zz_when_StreamingTopK_l96_6);
      end else begin
        if(when_StreamingTopK_l83_3) begin
          when_StreamingTopK_l96_3 = (_zz_when_StreamingTopK_l96_6 < _zz_when_StreamingTopK_l96_7);
        end
      end
    end
  end

  assign _zz_when_StreamingTopK_l81_8 = io_input_payload[15];
  assign _zz_when_StreamingTopK_l81_9 = topKValues_4[15];
  assign _zz_when_StreamingTopK_l96_8 = io_input_payload[14 : 0];
  assign _zz_when_StreamingTopK_l96_9 = topKValues_4[14 : 0];
  assign when_StreamingTopK_l81_4 = ((! _zz_when_StreamingTopK_l81_8) && (! _zz_when_StreamingTopK_l81_9));
  assign when_StreamingTopK_l83_4 = (_zz_when_StreamingTopK_l81_8 && _zz_when_StreamingTopK_l81_9);
  assign when_StreamingTopK_l79_4 = ((! _zz_when_StreamingTopK_l81_8) && _zz_when_StreamingTopK_l81_9);
  always @(*) begin
    when_StreamingTopK_l96_4 = 1'b0;
    if(when_StreamingTopK_l79_4) begin
      when_StreamingTopK_l96_4 = 1'b1;
    end else begin
      if(when_StreamingTopK_l81_4) begin
        when_StreamingTopK_l96_4 = (_zz_when_StreamingTopK_l96_9 < _zz_when_StreamingTopK_l96_8);
      end else begin
        if(when_StreamingTopK_l83_4) begin
          when_StreamingTopK_l96_4 = (_zz_when_StreamingTopK_l96_8 < _zz_when_StreamingTopK_l96_9);
        end
      end
    end
  end

  assign _zz_when_StreamingTopK_l81_10 = io_input_payload[15];
  assign _zz_when_StreamingTopK_l81_11 = topKValues_5[15];
  assign _zz_when_StreamingTopK_l96_10 = io_input_payload[14 : 0];
  assign _zz_when_StreamingTopK_l96_11 = topKValues_5[14 : 0];
  assign when_StreamingTopK_l81_5 = ((! _zz_when_StreamingTopK_l81_10) && (! _zz_when_StreamingTopK_l81_11));
  assign when_StreamingTopK_l83_5 = (_zz_when_StreamingTopK_l81_10 && _zz_when_StreamingTopK_l81_11);
  assign when_StreamingTopK_l79_5 = ((! _zz_when_StreamingTopK_l81_10) && _zz_when_StreamingTopK_l81_11);
  always @(*) begin
    when_StreamingTopK_l96_5 = 1'b0;
    if(when_StreamingTopK_l79_5) begin
      when_StreamingTopK_l96_5 = 1'b1;
    end else begin
      if(when_StreamingTopK_l81_5) begin
        when_StreamingTopK_l96_5 = (_zz_when_StreamingTopK_l96_11 < _zz_when_StreamingTopK_l96_10);
      end else begin
        if(when_StreamingTopK_l83_5) begin
          when_StreamingTopK_l96_5 = (_zz_when_StreamingTopK_l96_10 < _zz_when_StreamingTopK_l96_11);
        end
      end
    end
  end

  assign _zz_when_StreamingTopK_l81_12 = io_input_payload[15];
  assign _zz_when_StreamingTopK_l81_13 = topKValues_6[15];
  assign _zz_when_StreamingTopK_l96_12 = io_input_payload[14 : 0];
  assign _zz_when_StreamingTopK_l96_13 = topKValues_6[14 : 0];
  assign when_StreamingTopK_l81_6 = ((! _zz_when_StreamingTopK_l81_12) && (! _zz_when_StreamingTopK_l81_13));
  assign when_StreamingTopK_l83_6 = (_zz_when_StreamingTopK_l81_12 && _zz_when_StreamingTopK_l81_13);
  assign when_StreamingTopK_l79_6 = ((! _zz_when_StreamingTopK_l81_12) && _zz_when_StreamingTopK_l81_13);
  always @(*) begin
    when_StreamingTopK_l96_6 = 1'b0;
    if(when_StreamingTopK_l79_6) begin
      when_StreamingTopK_l96_6 = 1'b1;
    end else begin
      if(when_StreamingTopK_l81_6) begin
        when_StreamingTopK_l96_6 = (_zz_when_StreamingTopK_l96_13 < _zz_when_StreamingTopK_l96_12);
      end else begin
        if(when_StreamingTopK_l83_6) begin
          when_StreamingTopK_l96_6 = (_zz_when_StreamingTopK_l96_12 < _zz_when_StreamingTopK_l96_13);
        end
      end
    end
  end

  assign _zz_when_StreamingTopK_l81_14 = io_input_payload[15];
  assign _zz_when_StreamingTopK_l81_15 = topKValues_7[15];
  assign _zz_when_StreamingTopK_l96_14 = io_input_payload[14 : 0];
  assign _zz_when_StreamingTopK_l96_15 = topKValues_7[14 : 0];
  assign when_StreamingTopK_l81_7 = ((! _zz_when_StreamingTopK_l81_14) && (! _zz_when_StreamingTopK_l81_15));
  assign when_StreamingTopK_l83_7 = (_zz_when_StreamingTopK_l81_14 && _zz_when_StreamingTopK_l81_15);
  assign when_StreamingTopK_l79_7 = ((! _zz_when_StreamingTopK_l81_14) && _zz_when_StreamingTopK_l81_15);
  always @(*) begin
    when_StreamingTopK_l96_7 = 1'b0;
    if(when_StreamingTopK_l79_7) begin
      when_StreamingTopK_l96_7 = 1'b1;
    end else begin
      if(when_StreamingTopK_l81_7) begin
        when_StreamingTopK_l96_7 = (_zz_when_StreamingTopK_l96_15 < _zz_when_StreamingTopK_l96_14);
      end else begin
        if(when_StreamingTopK_l83_7) begin
          when_StreamingTopK_l96_7 = (_zz_when_StreamingTopK_l96_14 < _zz_when_StreamingTopK_l96_15);
        end
      end
    end
  end

  always @(*) begin
    _zz_fsm_insertPosReg = 4'b1000;
    if(when_StreamingTopK_l96_7) begin
      _zz_fsm_insertPosReg = 4'b0111;
    end
    if(when_StreamingTopK_l96_6) begin
      _zz_fsm_insertPosReg = 4'b0110;
    end
    if(when_StreamingTopK_l96_5) begin
      _zz_fsm_insertPosReg = 4'b0101;
    end
    if(when_StreamingTopK_l96_4) begin
      _zz_fsm_insertPosReg = 4'b0100;
    end
    if(when_StreamingTopK_l96_3) begin
      _zz_fsm_insertPosReg = 4'b0011;
    end
    if(when_StreamingTopK_l96_2) begin
      _zz_fsm_insertPosReg = 4'b0010;
    end
    if(when_StreamingTopK_l96_1) begin
      _zz_fsm_insertPosReg = 4'b0001;
    end
    if(when_StreamingTopK_l96) begin
      _zz_fsm_insertPosReg = 4'b0000;
    end
  end

  assign when_StreamingTopK_l111 = (fsm_insertPosReg <= 4'b0000);
  assign when_StreamingTopK_l111_1 = (fsm_insertPosReg <= 4'b0001);
  assign when_StreamingTopK_l116 = (fsm_insertPosReg == 4'b0001);
  assign when_StreamingTopK_l111_2 = (fsm_insertPosReg <= 4'b0010);
  assign when_StreamingTopK_l116_1 = (fsm_insertPosReg == 4'b0010);
  assign when_StreamingTopK_l111_3 = (fsm_insertPosReg <= 4'b0011);
  assign when_StreamingTopK_l116_2 = (fsm_insertPosReg == 4'b0011);
  assign when_StreamingTopK_l111_4 = (fsm_insertPosReg <= 4'b0100);
  assign when_StreamingTopK_l116_3 = (fsm_insertPosReg == 4'b0100);
  assign when_StreamingTopK_l111_5 = (fsm_insertPosReg <= 4'b0101);
  assign when_StreamingTopK_l116_4 = (fsm_insertPosReg == 4'b0101);
  assign when_StreamingTopK_l111_6 = (fsm_insertPosReg <= 4'b0110);
  assign when_StreamingTopK_l116_5 = (fsm_insertPosReg == 4'b0110);
  assign when_StreamingTopK_l111_7 = (fsm_insertPosReg <= 4'b0111);
  assign when_StreamingTopK_l116_6 = (fsm_insertPosReg == 4'b0111);
  assign when_StreamingTopK_l128 = (inputCnt == 7'h7f);
  assign fsm_onExit_BOOT = ((fsm_stateNext != fsm_BOOT) && (fsm_stateReg == fsm_BOOT));
  assign fsm_onExit_IDLE = ((fsm_stateNext != fsm_IDLE) && (fsm_stateReg == fsm_IDLE));
  assign fsm_onExit_COMPARE = ((fsm_stateNext != fsm_COMPARE) && (fsm_stateReg == fsm_COMPARE));
  assign fsm_onExit_SHIFT = ((fsm_stateNext != fsm_SHIFT) && (fsm_stateReg == fsm_SHIFT));
  assign fsm_onExit_DONE_STATE = ((fsm_stateNext != fsm_DONE_STATE) && (fsm_stateReg == fsm_DONE_STATE));
  assign fsm_onEntry_BOOT = ((fsm_stateNext == fsm_BOOT) && (fsm_stateReg != fsm_BOOT));
  assign fsm_onEntry_IDLE = ((fsm_stateNext == fsm_IDLE) && (fsm_stateReg != fsm_IDLE));
  assign fsm_onEntry_COMPARE = ((fsm_stateNext == fsm_COMPARE) && (fsm_stateReg != fsm_COMPARE));
  assign fsm_onEntry_SHIFT = ((fsm_stateNext == fsm_SHIFT) && (fsm_stateReg != fsm_SHIFT));
  assign fsm_onEntry_DONE_STATE = ((fsm_stateNext == fsm_DONE_STATE) && (fsm_stateReg != fsm_DONE_STATE));
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      topKValues_0 <= fp16NegInf;
      topKValues_1 <= fp16NegInf;
      topKValues_2 <= fp16NegInf;
      topKValues_3 <= fp16NegInf;
      topKValues_4 <= fp16NegInf;
      topKValues_5 <= fp16NegInf;
      topKValues_6 <= fp16NegInf;
      topKValues_7 <= fp16NegInf;
      topKIndices_0 <= 7'h0;
      topKIndices_1 <= 7'h0;
      topKIndices_2 <= 7'h0;
      topKIndices_3 <= 7'h0;
      topKIndices_4 <= 7'h0;
      topKIndices_5 <= 7'h0;
      topKIndices_6 <= 7'h0;
      topKIndices_7 <= 7'h0;
      inputCnt <= 7'h0;
      fsm_stateReg <= fsm_BOOT;
    end else begin
      fsm_stateReg <= fsm_stateNext;
      case(fsm_stateReg)
        fsm_IDLE : begin
          if(io_start) begin
            inputCnt <= 7'h0;
            topKValues_0 <= fp16NegInf;
            topKIndices_0 <= 7'h0;
            topKValues_1 <= fp16NegInf;
            topKIndices_1 <= 7'h0;
            topKValues_2 <= fp16NegInf;
            topKIndices_2 <= 7'h0;
            topKValues_3 <= fp16NegInf;
            topKIndices_3 <= 7'h0;
            topKValues_4 <= fp16NegInf;
            topKIndices_4 <= 7'h0;
            topKValues_5 <= fp16NegInf;
            topKIndices_5 <= 7'h0;
            topKValues_6 <= fp16NegInf;
            topKIndices_6 <= 7'h0;
            topKValues_7 <= fp16NegInf;
            topKIndices_7 <= 7'h0;
          end
        end
        fsm_COMPARE : begin
        end
        fsm_SHIFT : begin
          if(fsm_foundPosReg) begin
            if(when_StreamingTopK_l111) begin
              topKValues_0 <= fsm_newValReg;
              topKIndices_0 <= fsm_newIdxReg;
            end
            if(when_StreamingTopK_l111_1) begin
              if(when_StreamingTopK_l116) begin
                topKValues_1 <= fsm_newValReg;
                topKIndices_1 <= fsm_newIdxReg;
              end else begin
                topKValues_1 <= topKValues_0;
                topKIndices_1 <= topKIndices_0;
              end
            end
            if(when_StreamingTopK_l111_2) begin
              if(when_StreamingTopK_l116_1) begin
                topKValues_2 <= fsm_newValReg;
                topKIndices_2 <= fsm_newIdxReg;
              end else begin
                topKValues_2 <= topKValues_1;
                topKIndices_2 <= topKIndices_1;
              end
            end
            if(when_StreamingTopK_l111_3) begin
              if(when_StreamingTopK_l116_2) begin
                topKValues_3 <= fsm_newValReg;
                topKIndices_3 <= fsm_newIdxReg;
              end else begin
                topKValues_3 <= topKValues_2;
                topKIndices_3 <= topKIndices_2;
              end
            end
            if(when_StreamingTopK_l111_4) begin
              if(when_StreamingTopK_l116_3) begin
                topKValues_4 <= fsm_newValReg;
                topKIndices_4 <= fsm_newIdxReg;
              end else begin
                topKValues_4 <= topKValues_3;
                topKIndices_4 <= topKIndices_3;
              end
            end
            if(when_StreamingTopK_l111_5) begin
              if(when_StreamingTopK_l116_4) begin
                topKValues_5 <= fsm_newValReg;
                topKIndices_5 <= fsm_newIdxReg;
              end else begin
                topKValues_5 <= topKValues_4;
                topKIndices_5 <= topKIndices_4;
              end
            end
            if(when_StreamingTopK_l111_6) begin
              if(when_StreamingTopK_l116_5) begin
                topKValues_6 <= fsm_newValReg;
                topKIndices_6 <= fsm_newIdxReg;
              end else begin
                topKValues_6 <= topKValues_5;
                topKIndices_6 <= topKIndices_5;
              end
            end
            if(when_StreamingTopK_l111_7) begin
              if(when_StreamingTopK_l116_6) begin
                topKValues_7 <= fsm_newValReg;
                topKIndices_7 <= fsm_newIdxReg;
              end else begin
                topKValues_7 <= topKValues_6;
                topKIndices_7 <= topKIndices_6;
              end
            end
          end
          if(!when_StreamingTopK_l128) begin
            inputCnt <= (inputCnt + 7'h01);
          end
        end
        fsm_DONE_STATE : begin
        end
        default : begin
        end
      endcase
    end
  end

  always @(posedge clk) begin
    _zz_io_outputIdx_payload_0 <= topKIndices_0;
    _zz_io_outputIdx_payload_1 <= topKIndices_1;
    _zz_io_outputIdx_payload_2 <= topKIndices_2;
    _zz_io_outputIdx_payload_3 <= topKIndices_3;
    _zz_io_outputIdx_payload_4 <= topKIndices_4;
    _zz_io_outputIdx_payload_5 <= topKIndices_5;
    _zz_io_outputIdx_payload_6 <= topKIndices_6;
    _zz_io_outputIdx_payload_7 <= topKIndices_7;
    _zz_io_outputVal_payload_0 <= topKValues_0;
    _zz_io_outputVal_payload_1 <= topKValues_1;
    _zz_io_outputVal_payload_2 <= topKValues_2;
    _zz_io_outputVal_payload_3 <= topKValues_3;
    _zz_io_outputVal_payload_4 <= topKValues_4;
    _zz_io_outputVal_payload_5 <= topKValues_5;
    _zz_io_outputVal_payload_6 <= topKValues_6;
    _zz_io_outputVal_payload_7 <= topKValues_7;
    case(fsm_stateReg)
      fsm_IDLE : begin
      end
      fsm_COMPARE : begin
        if(io_input_valid) begin
          fsm_newValReg <= io_input_payload;
          fsm_newIdxReg <= inputCnt;
          fsm_insertPosReg <= _zz_fsm_insertPosReg;
          fsm_foundPosReg <= (|{when_StreamingTopK_l96_7,{when_StreamingTopK_l96_6,{when_StreamingTopK_l96_5,{when_StreamingTopK_l96_4,{when_StreamingTopK_l96_3,{when_StreamingTopK_l96_2,{when_StreamingTopK_l96_1,when_StreamingTopK_l96}}}}}}});
        end
      end
      fsm_SHIFT : begin
      end
      fsm_DONE_STATE : begin
      end
      default : begin
      end
    endcase
  end


endmodule
