package cfgGen

import spinal.core._
import spinal.core.sim._
import spinal.lib._
import spinal.lib.bus.amba4.axis._
import schedule.Qwen3LLMCfg
import util.GenSplitAlignTransfer

import scala.language.postfixOps

case class GenMemCmdLenAlign(
                              baseAddr: Long,
                              cmdAddrWidth: Int = 32,
                              id: Int = 0,
                              busWidth: Int = 512,
                              dim: Int = 2048,
                              mlpDim: Int = 2048,
                              predDim: Int = 0,
                              head: Int = 32,
                              layer: Int = 32,
                              vocabSize: Int = 32000,
                              bankLen: Int = 128,
                              numOfCore: Int = 1,
                              extTokenTag: (Int, Int, Int) = (0, 0, 0),
                              dmaSplit: Int = 1,
                              maxToken: Int = 1024
                            ) extends Component {

  val mmap = Qwen3LLMCfg.mmap
  val topK = Qwen3LLMCfg.expertTopK
  val s = Qwen3LLMCfg.state
  
  val status = new Bundle {
    val cmdSel = in UInt (2 bits)
    val layerCnt = out UInt (log2Up(layer) bits)
    val enPredictor = in Bool()
  }

  val io = new Bundle {
    val mm2sCmd = master(Stream(Bits(cmdAddrWidth + 40 bits)))
    val s2mmCmd = master(Stream(Bits(cmdAddrWidth + 40 bits)))
    val tokenIndex = slave(Stream(util.AxiFrame(Bits(16 bits), userBit = 6)))
    val expertIdx = slave(Flow(Vec(Bits(log2Up(Qwen3LLMCfg.expertNum) bits), topK)))
    val mm2s = slave(Axi4Stream(Axi4StreamConfig(busWidth / 8, useLast = true, useKeep = true)))
    val s2mm = master(Axi4Stream(Axi4StreamConfig(busWidth / 8, useLast = true, useKeep = true)))
  }
  
  val expertIdxReg = Reg(Vec(Bits(log2Up(Qwen3LLMCfg.expertNum) bits), topK))
  when(io.expertIdx.valid) {
    expertIdxReg := io.expertIdx.payload
  }
  
  val local = new Bundle {
    val bus = master(Axi4Stream(Axi4StreamConfig(busWidth / 8, useDest = true, destWidth = 6, useLast = true, useKeep = true)))
    val index = slave(Flow(Fragment(util.AxiFrame(Bits(16 bits), userBit = 6))))
    val kvBus = slave(Axi4Stream(Axi4StreamConfig(busWidth / 8, useDest = true, destWidth = 6, useLast = true, useKeep = true)))
  }

  // Implementation Placeholders
  io.s2mmCmd.valid := False
  io.s2mmCmd.payload := 0
  io.tokenIndex.ready.set()
  io.mm2s.ready.set()
  io.s2mm.valid := False
  io.s2mm.data := 0
  io.s2mm.last := False
  if (io.s2mm.config.useKeep) io.s2mm.keep.clearAll()
  
  local.bus.valid := False
  local.bus.data := 0
  local.bus.last := False
  if (local.bus.config.useDest) local.bus.dest := 0
  if (local.bus.config.useKeep) local.bus.keep.clearAll()
  
  local.kvBus.ready.set()

  val layerCnt = Reg(UInt(log2Up(layer) bits)) init (0)
  layerCnt.simPublic()
  val layerCntOvf = layerCnt === layer - 1
  val layerBase = Reg(UInt(cmdAddrWidth bits)) init (U(baseAddr))
  val layerBaseNext = UInt(cmdAddrWidth bits)
  layerBaseNext := layerBase
  status.layerCnt := layerCnt

  val stateCnt = Reg(UInt(5 bits)) init (0)
  stateCnt.simPublic()
  val expertSubCnt = Reg(UInt(log2Up(topK) bits)) init(0)
  
  val stateDone = Bool().setAsReg().init(False)
  when(stateDone) {
    stateDone.clear()
  }

  layerBase := layerBaseNext

  // Individual command streams (Temporary Wires)
  val attnLnCmd = util.GenSplitAlignTransfer(mmap.attnLn_addr, mmap.attnLn_len, layerBase, bankLen)
  val wQCmd = util.GenSplitAlignTransfer(mmap.wQ_addr, mmap.wQ_len, layerBase, bankLen)
  val wKCmd = util.GenSplitAlignTransfer(mmap.wK_addr, mmap.wK_len, layerBase, bankLen)
  val wVCmd = util.GenSplitAlignTransfer(mmap.wV_addr, mmap.wV_len, layerBase, bankLen)
  val woCmd = util.GenSplitAlignTransfer(mmap.wo_addr, mmap.wo_len, layerBase, bankLen)
  val mlpLnCmd = util.GenSplitAlignTransfer(mmap.mlpLn_addr, mmap.mlpLn_len, layerBase, bankLen)
  val routerCmd = util.GenSplitAlignTransfer(mmap.router_addr, mmap.router_len, layerBase, bankLen)
  val sharedUpCmd = util.GenSplitAlignTransfer(mmap.sharedUp_addr, mmap.sharedUp_len, layerBase, bankLen)
  val sharedDownCmd = util.GenSplitAlignTransfer(mmap.sharedDown_addr, mmap.sharedDown_len, layerBase, bankLen)
  val qkNormQCmd = util.GenSplitAlignTransfer(mmap.qkNormQ_addr, mmap.qkNormQ_len, layerBase, bankLen)
  val qkNormKCmd = util.GenSplitAlignTransfer(mmap.qkNormK_addr, mmap.qkNormQ_len, layerBase, bankLen)
  
  // Dynamic MoE commands
  def buildDmaCmd(addr: UInt, len: Int): Stream[Fragment[Bits]] = {
    val s = Stream(Fragment(Bits(72 bits)))
    s.valid := True 
    val bLen = U(len, 23 bits)
    val cmd = B(0, 72 bits)
    cmd(31 downto 0) := addr.asBits.resized
    cmd(33)          := True
    cmd(63 downto 41) := bLen.asBits
    s.payload.fragment := cmd
    s.payload.last := True
    s
  }

  val currentExpertIdx = expertIdxReg(expertSubCnt).asUInt
  val expertUpAddr = layerBase + U(mmap.expertUp_addr) + currentExpertIdx * mmap.expertUp_len
  val expertDownAddr = layerBase + U(mmap.expertDown_addr) + currentExpertIdx * mmap.expertDown_len
  
  val moeExpertUpCmd = buildDmaCmd(expertUpAddr, mmap.expertUp_len)
  val moeExpertDownCmd = buildDmaCmd(expertDownAddr, mmap.expertDown_len)
  
  // Mux Integration
  val mux = new StreamMux(Fragment(Bits(72 bits)), 18)
  for(i <- 0 until 18) {
    val src = i match {
      case 0  => attnLnCmd
      case 1  => wQCmd
      case 2  => wKCmd
      case 5  => wVCmd
      case 8  => woCmd
      case 9  => mlpLnCmd
      case 10 => routerCmd
      case 11 => moeExpertUpCmd
      case 13 => moeExpertDownCmd
      case 14 => sharedUpCmd
      case 15 => sharedDownCmd
      case 16 => qkNormQCmd
      case 17 => qkNormKCmd
      case _ => {
        val idle = Stream(Fragment(Bits(72 bits)))
        idle.valid := False
        idle.payload.fragment := 0
        idle.payload.last := False
        idle
      }
    }
    mux.io.inputs(i) << src
  }
  
  mux.io.select := stateCnt

  io.mm2sCmd.arbitrationFrom(mux.io.output)
  io.mm2sCmd.payload := mux.io.output.fragment
  mux.io.output.simPublic()
  
  val isMoeState = stateCnt === 11 || stateCnt === 13
  val lastExpert = expertSubCnt === topK - 1

  val nextState = UInt(5 bits)
  nextState := stateCnt + 1
  
  val finishLayer = nextState === 18
  
  when(mux.io.output.valid === False && stateCnt <= 17) {
     stateCnt := nextState
     when(finishLayer) {
        stateCnt := 0
        layerCnt := layerCnt + 1
        layerBaseNext := layerBase + mmap.denseWhereToSplit
        when(layerCntOvf) {
          layerCnt := 0
          layerBaseNext := U(baseAddr)
        }
     }
  } elsewhen(mux.io.output.fire && mux.io.output.last) {
    when(isMoeState && !lastExpert) {
      expertSubCnt := expertSubCnt + 1
    } otherwise {
      expertSubCnt := 0
      stateCnt := nextState
      stateDone.set()
      when(finishLayer) {
        stateCnt := 0
        layerCnt := layerCnt + 1
        layerBaseNext := layerBase + mmap.denseWhereToSplit
        when(layerCntOvf) {
          layerCnt := 0
          layerBaseNext := U(baseAddr)
        }
      }
    }
  }
}

class GenCfg(
              val dim: Int,
              val mlpDim: Int,
              val predDim: Int,
              val vocabSize: Int,
              val head: Int,
              val layer: Int,
              val bankLen: Int,
              val numOfCore: Int,
              val maxToken: Int
            ) extends Component {
  val io = new Bundle {
    val cfg = master(Stream(Bits(32 bits)))
  }
  val status = new Bundle {
    val attnOSplit = out UInt(8 bits)
    val mlpDenseGSplit = out UInt(8 bits)
    val lgSplit = out UInt(8 bits)
    val enPredictor = in Bool()
    val tokenIndexFlow = slave(Flow(Bits(16 bits)))
  }
  
  io.cfg.valid := False
  io.cfg.payload := 0
  status.attnOSplit := 0
  status.mlpDenseGSplit := 0
  status.lgSplit := 0
}
