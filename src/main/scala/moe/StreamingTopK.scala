package moe

import norm.RMSNormFp32
import spinal.core._
import spinal.lib._
import spinal.lib.fsm._

import scala.language.postfixOps

class StreamingTopK(
                      numExperts: Int,
                      topK: Int,
                      width: Int = 16
                    ) extends Component {

  val log2N = log2Up(numExperts)

  val io = new Bundle {
    val input = slave(Flow(Bits(width bits)))
    val start = in Bool()
    val outputIdx = master(Flow(Vec(Bits(log2N bits), topK)))
    val outputVal = master(Flow(Vec(Bits(width bits), topK)))
    val busy = out Bool()
  }

  val fp16NegInf = B(0xfc00, width bits)

  val topKValues = Vec(Reg(Bits(width bits)) init (fp16NegInf), topK)
  val topKIndices = Vec(Reg(Bits(log2N bits)) init (0), topK)

  val inputCnt = Reg(UInt(log2N bits)) init(0)
  
  val fsm = new StateMachine {
    val IDLE = new State with EntryPoint
    val COMPARE = new State
    val SHIFT = new State
    val DONE_STATE = new State

    val newValReg = Reg(Bits(width bits))
    val newIdxReg = Reg(Bits(log2N bits))
    val insertPosReg = Reg(UInt(log2Up(topK + 1) bits))
    val foundPosReg = Reg(Bool())

    io.busy := !isActive(IDLE)
    io.outputIdx.valid := isEntering(DONE_STATE)
    io.outputVal.valid := isEntering(DONE_STATE)
    io.outputIdx.payload := Vec(topKIndices.map(RegNext(_)))
    io.outputVal.payload := Vec(topKValues.map(RegNext(_)))

    IDLE.whenIsActive {
      when(io.start) {
        inputCnt := 0
        for (k <- 0 until topK) {
          topKValues(k) := fp16NegInf
          topKIndices(k) := 0
        }
        goto(COMPARE)
      }
    }

    COMPARE.whenIsActive {
      when(io.input.valid) {
        newValReg := io.input.payload
        newIdxReg := inputCnt.asBits.resize(log2N)
        
        // Proper FP16 comparison logic
        def fp16GreaterThan(a: Bits, b: Bits): Bool = {
          val aSign = a(15)
          val bSign = b(15)
          val aAbs = a(14 downto 0).asUInt
          val bAbs = b(14 downto 0).asUInt
          
          val bothPos = !aSign && !bSign
          val bothNeg = aSign && bSign
          val aPosBNeg = !aSign && bSign
          
          val res = Bool()
          res := False
          when(aPosBNeg) {
            res := True
          } elsewhen(bothPos) {
            res := aAbs > bAbs
          } elsewhen(bothNeg) {
            res := aAbs < bAbs
          }
          res
        }

        val foundMap = (0 until topK).map { k =>
          fp16GreaterThan(io.input.payload, topKValues(k))
        }
        
        val insertPos = UInt(log2Up(topK + 1) bits)
        insertPos := topK
        for (k <- (0 until topK).reverse) {
          when(foundMap(k)) {
            insertPos := k
          }
        }
        val foundPos = foundMap.orR
        
        insertPosReg := insertPos
        foundPosReg := foundPos
        goto(SHIFT)
      }
    }

    SHIFT.whenIsActive {
      when(foundPosReg) {
        for (k <- 0 until topK) {
          when(insertPosReg <= k) {
            if (k == 0) {
              topKValues(k) := newValReg
              topKIndices(k) := newIdxReg
            } else {
              when(insertPosReg === k) {
                topKValues(k) := newValReg
                topKIndices(k) := newIdxReg
              } otherwise {
                topKValues(k) := topKValues(k - 1)
                topKIndices(k) := topKIndices(k - 1)
              }
            }
          }
        }
      }
      
      when(inputCnt === numExperts - 1) {
        goto(DONE_STATE)
      } otherwise {
        inputCnt := inputCnt + 1
        goto(COMPARE)
      }
    }

    DONE_STATE.whenIsActive {
      goto(IDLE)
    }
  }
}

class MoERouter(
                  numExperts: Int = 128,
                  topK: Int = 8,
                  hiddenDim: Int = 2048,
                  width: Int = 16
                ) extends Component {

  val log2N = log2Up(numExperts)

  val io = new Bundle {
    val gateLogit = slave(Flow(Bits(width bits)))
    val startSort = in Bool()
    val expertIdx = master(Flow(Vec(Bits(log2N bits), topK)))
    val expertGate = master(Flow(Vec(Bits(width bits), topK)))
    val busy = out Bool()
  }

  val topKSel = new StreamingTopK(numExperts, topK, width)
  topKSel.io.input.valid := io.gateLogit.valid
  topKSel.io.input.payload := io.gateLogit.payload
  topKSel.io.start := io.startSort

  io.expertIdx <> topKSel.io.outputIdx
  io.expertGate <> topKSel.io.outputVal
  io.busy := topKSel.io.busy
}

class QKNorm(
              headDim: Int = 64,
              id: Int = 0,
              numOfCore: Int = 1,
              fp16toFp32_func: Flow[Bits] => Flow[Bits],
              fp16toFp32_func_block: Stream[Bits] => Stream[Bits],
              fp32toFp16_func: Flow[Bits] => Flow[Bits],
              fp32mul_func: (Flow[Bits], Flow[Bits]) => Flow[Bits],
              fp32mul_func_block: (Stream[Bits], Stream[Bits]) => Stream[Bits],
              fp32acc_func: Flow[Fragment[Bits]] => Flow[Fragment[Bits]],
              fp32rsqrt_func: Flow[Bits] => Flow[Bits]
            ) extends Component {

  val io = new Bundle {
    val qInput = slave(Flow(Bits(16 bits)))
    val kInput = slave(Flow(Bits(16 bits)))
    val qScale = slave(Stream(Bits(16 bits)))
    val kScale = slave(Stream(Bits(16 bits)))
    val qOutput = master(Flow(Bits(16 bits)))
    val kOutput = master(Flow(Bits(16 bits)))
  }

  val qNorm = new RMSNormFp32(
    dim = headDim,
    id = id,
    numOfCore = numOfCore,
    toFp32_func = fp16toFp32_func,
    toFp32_func_block = fp16toFp32_func_block,
    toFp16_func = fp32toFp16_func,
    mul_func = fp32mul_func,
    mul_func_block = fp32mul_func_block,
    acc_func = fp32acc_func,
    rsqrt_func = fp32rsqrt_func
  )

  val kNorm = new RMSNormFp32(
    dim = headDim,
    id = id,
    numOfCore = numOfCore,
    toFp32_func = fp16toFp32_func,
    toFp32_func_block = fp16toFp32_func_block,
    toFp16_func = fp32toFp16_func,
    mul_func = fp32mul_func,
    mul_func_block = fp32mul_func_block,
    acc_func = fp32acc_func,
    rsqrt_func = fp32rsqrt_func
  )

  qNorm.isAttnLn := True
  qNorm.isLmHeadLn := False
  kNorm.isAttnLn := True
  kNorm.isLmHeadLn := False

  qNorm.io.toBeNorm.valid := io.qInput.valid
  qNorm.io.toBeNorm.payload := io.qInput.payload
  qNorm.io.scale << io.qScale
  io.qOutput << qNorm.io.normOut

  kNorm.io.toBeNorm.valid := io.kInput.valid
  kNorm.io.toBeNorm.payload := io.kInput.payload
  kNorm.io.scale << io.kScale
  io.kOutput << kNorm.io.normOut
}
