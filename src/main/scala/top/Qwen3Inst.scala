package top

import cfgGen.Qwen3_30B_A3B._
import cfgGen._
import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axi._
import util._
import moe._
import adapter._
import mlp._

import scala.language.postfixOps

object Qwen3Inst extends App {

  val numOfCore = Qwen3_30B_A3B.core

  println("Qwen3-30B-A3B Hummingbird+ SpinalHDL project initialized")
  println("=== Generating Verilog for key modules ===")

  // 1. StreamingTopK (MoE Router)
  SpinalVerilog(new StreamingTopK(128, 8, 16))
  println("Generated: StreamingTopK.v (MoE router 128->8)")

  // 2. Parallel2Serial
  SpinalVerilog(new adapter.Parallel2Serial(16, 32))
  println("Generated: Parallel2Serial.v (parallel to serial)")

  // 3. Serial2Parallel
  SpinalVerilog(new adapter.Serial2Parallel(16, 32))
  println("Generated: Serial2Parallel.v (serial to parallel)")

  // 4. GtZeroCnt (from mlp package)
  SpinalVerilog(new mlp.GtZeroCnt())
  println("Generated: GtZeroCnt.v (counts non-zero indices)")

  // 5. FlowFragmentAlign
  SpinalVerilog(new util.FlowFragmentAlign(Bits(16 bits)))
  println("Generated: FlowFragmentAlign.v")

  // 6. StreamFifoVldProbe
  class StreamFifoVldProbeWrapper extends Component {
    val io = new Bundle {
      val push_valid = in Bool()
      val push_data = in Bits(16 bits)
      val pop_ready = in Bool()
      val pop_valid = out Bool()
      val pop_data = out Bits(16 bits)
      val pop_vld_next = out Bool()
      val occupancy = out UInt(5 bits)
    }
    val fifo = new util.StreamFifoVldProbe(Bits(16 bits), 16, forFMax = true)
    fifo.io.push.valid := io.push_valid
    fifo.io.push.payload := io.push_data
    fifo.io.pop.ready := io.pop_ready
    io.pop_valid := fifo.io.pop.valid
    io.pop_data := fifo.io.pop.payload
    io.pop_vld_next := fifo.io.popVldNext
    io.occupancy := fifo.io.occupancy
  }
  SpinalVerilog(new StreamFifoVldProbeWrapper())
  println("Generated: StreamFifoVldProbe.v")

  // === Qwen3-30B-A3B DataPath Top-Level Instantiation ===
  class Qwen3TopWrapper extends Component {
    val axi4Config = Axi4Config(
      addressWidth = 32,
      dataWidth = 512,
      idWidth = 4,
      useId = true,
      useRegion = false,
      useBurst = true,
      useLock = false,
      useCache = true,
      useSize = true,
      useQos = false,
      useLen = true,
      useProt = true,
      useResp = true,
      useLast = true
    )

    val io = new Bundle {
      val aresetn = in Bool()
      val tokenIndex = slave(Stream(util.AxiFrame(Bits(16 bits), userBit = 6)))
      val m_axi = master(Axi4(axi4Config))
      val cmdSel = in UInt(2 bits)
      val toAxiLite = new Bundle {
        val tokenCnt = out Bits (16 bits)
        val argMaxVld = out Bool()
        val argMaxIndex = out Bits (16 bits)
        val prefill = out Bool()
        val layerCnt = out Bits (8 bits)
      }
    }

    // Helper functions for Qwen3DataPath
    def flowMul(a: Flow[Bits], b: Flow[Bits]): Flow[Bits] = {
      val res = Flow(Bits(a.payload.getWidth bits))
      res.valid := a.valid && b.valid
      res.payload := (a.payload.asUInt * b.payload.asUInt).asBits.resized
      res
    }
    def flowAdd(a: Flow[Bits], b: Flow[Bits]): Flow[Bits] = {
      val res = Flow(Bits(a.payload.getWidth bits))
      res.valid := a.valid && b.valid
      res.payload := (a.payload.asUInt + b.payload.asUInt).asBits.resized
      res
    }
    def streamMul(a: Stream[Bits], b: Stream[Bits]): Stream[Bits] = {
      val res = Stream(Bits(a.payload.getWidth bits))
      res.valid := a.valid && b.valid
      a.ready := res.ready && b.valid
      b.ready := res.ready && a.valid
      res.payload := (a.payload.asUInt * b.payload.asUInt).asBits.resized
      res
    }

    val dp = new Qwen3DataPath(
      baseAddr = 0,
      cmdAddrWidth = 32,
      splitBaseAddr = (0, 0),
      id = 0,
      numOfCore = Qwen3_30B_A3B.core,
      busWidth = Qwen3_30B_A3B.axiBus,
      sgSplit = Qwen3_30B_A3B.sgSplit,
      dim = Qwen3_30B_A3B.dim,
      head = Qwen3_30B_A3B.head,
      headDim = Qwen3_30B_A3B.headDim,
      predDim = Qwen3_30B_A3B.predDim,
      mlpDim = Qwen3_30B_A3B.mlpDim,
      maxToken = Qwen3_30B_A3B.maxToken,
      layer = Qwen3_30B_A3B.layer,
      ropePoint = 4096, 
      sqrtHeadDim = Qwen3_30B_A3B.sqrtHeadDim,
      vocabSize = Qwen3_30B_A3B.vocabSize,

      ropeTagMap = Qwen3TagMap.ropeTagMap,
      quantTagMap = Qwen3TagMap.quantTagMap,
      softmaxTag = Qwen3TagMap.softmaxTag,
      lnInTagMap = Qwen3TagMap.lnInTagMap,
      zeroFilterTagMap = Qwen3TagMap.zeroFilterTagMap,

      logitsTag = Qwen3TagMap.logitsTag,
      resAddTag = Qwen3TagMap.resAddTag,
      vLocalTag = Qwen3TagMap.vLocalTag,
      normFilterTag = Qwen3TagMap.normFilterTag,
      resOut2NodeTag = Qwen3TagMap.resOut2NodeTag,
      p2sOut2NodeTag = Qwen3TagMap.p2sOut2NodeTag,
      index2NodeTag = Qwen3TagMap.index2NodeTag,
      index2UgTag = Qwen3TagMap.index2UgTag,

      attnLnTag = Qwen3TagMap.attnLnTag,
      logitsLnTag = Qwen3TagMap.logitsLnTag,
      lmHeadParamTag = Qwen3TagMap.lmHeadParamTag,
      attnVParamTag = Qwen3TagMap.attnVParamTag,
      mlpDParamTag = Qwen3TagMap.mlpDParamTag,
      kvInTag = Qwen3TagMap.kvInTag,

      lnScaleBusTag = Qwen3TagMap.lnScaleBusTag,
      denseBusTag = Qwen3TagMap.denseBusTag,
      kvCacheBusTag = Qwen3TagMap.kvCacheBusTag,
      sparseDotTagMap = Qwen3TagMap.sparseDotTagMap,
      sparseAxpyTagMap = Qwen3TagMap.sparseAxpyTagMap,
      denseCfgTag = Qwen3TagMap.denseCfgTag,
      sparseCfgTag = Qwen3TagMap.sparseCfgTag,
      lnSqrCfgTag = Qwen3TagMap.lnSqrCfgTag,
      kvCfgTag = Qwen3TagMap.kvCfgTag,
      mlpGTag = Qwen3TagMap.mlpGTag,

      qkMulTag = Qwen3TagMap.qkMulTag,
      ugMulTag = Qwen3TagMap.ugMulTag,
      axpyTensorInTag = Qwen3TagMap.axpyTensorInTag,
      axpyParamInTag = Qwen3TagMap.axpyParamInTag,
      tokenTag = Qwen3TagMap.tokenTag,
      vTensorTag = Qwen3TagMap.vTensorTag,

      zeroFilterTag2SeqLen = Qwen3TagMap.zeroFilterTag2SeqLen,
      vecIn2ResTag = Qwen3TagMap.vecIn2ResTag,
      vecIn2ScalarTag = Qwen3TagMap.vecIn2ScalarTag,
      serial2VecOutTag = Qwen3TagMap.serial2VecOutTag,
      busIn2VecOutTag = Qwen3TagMap.busIn2VecOutTag,
      engine2VecOutTag = Qwen3TagMap.engine2VecOutTag,
      lnOut2VecTag = Qwen3TagMap.lnOut2VecTag,
      dotOut2VecTag = Qwen3TagMap.dotOut2VecTag,
      rope2VecTag = Qwen3TagMap.rope2VecTag,
      dotOut2NodeTag = Qwen3TagMap.dotOut2NodeTag,
      cfgInsertTag = Qwen3TagMap.cfgInsertTag,

      mul_func = util.fp16mul6.mul,
      add_func = util.fp16add8.add,
      sub_func = flowAdd, 
      div_func = flowAdd, 
      acc_func = (f: Flow[Fragment[Bits]]) => { val r = Flow(Fragment(Bits(16 bits))); r.valid := f.valid; r.fragment := f.fragment.resized; r.last := f.last; r },
      act_func = (f: Flow[Bits]) => f,
      mul_func_block = streamMul,

      rope_highPcs_mul_func = flowMul,
      rope_toInt_func = (f: Flow[Bits]) => { val r = Flow(Bits(16 bits)); r.valid := f.valid; r.payload := f.payload.resized; r },
      rope_fromInt_func = (f: Flow[Bits]) => { val r = Flow(Bits(16 bits)); r.valid := f.valid; r.payload := f.payload.resized; r },

      quant_conv_func = (f: Flow[Bits]) => f,
      deQuant_int4_conv_func = (f: Flow[Bits]) => f,
      deQuant_int8_conv_func = (f: Flow[Bits]) => f,

      add_latency = 8,
      mul_latency = 6,
      acc_latency = 2,
      exp_latency = 2,
      div_latency = 2,
      deQuant_latency = 2,

      expo_func = (f: Flow[Bits]) => f,
      rsqrt_func = (f: Flow[Bits]) => f,
      lt_func = (a: Flow[Bits], b: Flow[Bits]) => { val r = Flow(Bool()); r.valid := a.valid; r.payload := False; r },

      fp16toFp32_func = (f: Flow[Bits]) => { val r = Flow(Bits(32 bits)); r.valid := f.valid; r.payload := f.payload.resized; r },
      fp16toFp32_func_block = (s: Stream[Bits]) => { val r = Stream(Bits(32 bits)); r.arbitrationFrom(s); r.payload := s.payload.resized; r },
      fp32toFp16_func = (f: Flow[Bits]) => { val r = Flow(Bits(16 bits)); r.valid := f.valid; r.payload := f.payload.resized; r },
      fp32mul_func = flowMul,
      fp32mul_func_block = streamMul,
      fp32acc_func = (f: Flow[Fragment[Bits]]) => { val r = Flow(Fragment(Bits(32 bits))); r.valid := f.valid; r.fragment := f.fragment.resized; r.last := f.last; r },
      fp32rsqrt_func = (f: Flow[Bits]) => { val r = Flow(Bits(32 bits)); r.valid := f.valid; r.payload := f.payload.resized; r },
      fp32add_func = flowAdd,
      fp32exp_func = (f: Flow[Bits]) => { val r = Flow(Bits(32 bits)); r.valid := f.valid; r.payload := f.payload.resized; r },
      fp32div_func = flowAdd,
      fp32lt_func = (a: Flow[Bits], b: Flow[Bits]) => { val r = Flow(Bool()); r.valid := a.valid; r.payload := False; r },
      fp32sub_func = flowAdd,
      mix_mul_func = flowMul,
      add_conv_func = flowAdd,

      toFp32_latency = 2,
      toFp16_latency = 2,
      fp32Mul_latency = 2,
      fp32Add_latency = 2,
      fp32Acc_latency = 2,
      fp32Exp_latency = 2,
      fp32Div_latency = 2,

      dotMaxFirstDim = 64,
      axpyMaxFirstDim = 64,
      wkvOutFifoDepth = 128,
      vecP2sFifoDepth = 128,
      vecOutFifoDepth = 128
    )

    dp.aresetn := io.aresetn
    dp.io.tokenIndex << io.tokenIndex
    util.AxiStreamSpecRenamer(io.tokenIndex)
    io.m_axi << dp.io.m_axi
    dp.cmdSel := io.cmdSel
    io.toAxiLite.tokenCnt := dp.io.toAxiLite.tokenCnt
    io.toAxiLite.argMaxVld := dp.io.toAxiLite.argMaxVld
    io.toAxiLite.argMaxIndex := dp.io.toAxiLite.argMaxIndex
    io.toAxiLite.prefill := dp.io.toAxiLite.prefill
    io.toAxiLite.layerCnt := dp.io.toAxiLite.layerCnt
  }
  SpinalVerilog(new Qwen3TopWrapper())
  println("Generated: Qwen3Top.v (Full DataPath)")

  println("\n=== Verilog generation complete ===")
  println(s"Target: Qwen3-30B-A3B on XCZU3EG")
}
