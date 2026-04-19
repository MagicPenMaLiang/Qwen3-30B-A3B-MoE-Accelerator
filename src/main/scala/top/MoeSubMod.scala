package top

import spinal.core._
import spinal.lib._
import moe._
import adapter._

class MoeSubMod(
                 numExperts: Int = 128,
                 topK: Int = 8,
                 hiddenDim: Int = 2048,
                 width: Int = 16,
                 mul_func: (Flow[Bits], Flow[Bits]) => Flow[Bits],
                 add_func: (Flow[Bits], Flow[Bits]) => Flow[Bits]
               ) extends Component {

  val log2N = log2Up(numExperts)

  val io = new Bundle {
    val gateLogit = slave(Flow(Bits(width bits)))
    val startSort = in Bool()
    
    // To DMA command generator
    val expertIdx = master(Flow(Vec(Bits(log2N bits), topK)))
    
    // From Compute Engine (Expert results)
    val expertResultIn = slave(Flow(Fragment(Bits(width bits))))
    val expertResultOut = master(Flow(Fragment(Bits(width bits))))
    
    val busy = out Bool()
  }

  // 1. Router Logic
  val router = new MoERouter(numExperts, topK, hiddenDim, width)
  router.io.gateLogit << io.gateLogit
  router.io.startSort := io.startSort
  io.expertIdx << router.io.expertIdx

  // 2. Weight Storage
  val gateWeights = Reg(Vec(Bits(width bits), topK))
  when(router.io.expertGate.valid) {
    gateWeights := router.io.expertGate.payload
  }

  // 3. Mixing Logic (Weighted Accumulation)
  val expertSubCnt = Reg(UInt(log2Up(topK) bits)) init(0)
  val isFirstExpert = expertSubCnt === 0
  val isLastExpert = expertSubCnt === topK - 1
  
  // Scale the incoming expert result
  val currentWeight = Flow(Bits(width bits))
  currentWeight.valid := io.expertResultIn.valid
  currentWeight.payload := gateWeights(expertSubCnt)
  
  // Convert Fragment[Bits] to Flow[Bits] for mul_func
  val expertResultInFlow = Flow(Bits(width bits))
  expertResultInFlow.valid := io.expertResultIn.valid
  expertResultInFlow.payload := io.expertResultIn.fragment
  
  val scaledResult = mul_func(expertResultInFlow, currentWeight)
  
  // Accumulator
  val accReg = Reg(Bits(width bits)) init(0)
  val accIn = Flow(Bits(width bits))
  accIn.valid := scaledResult.valid
  accIn.payload := Mux(isFirstExpert, B(0, width bits), accReg)
  
  val nextAcc = add_func(scaledResult, accIn)
  
  when(scaledResult.valid) {
    accReg := nextAcc.payload
    // Switch to next expert when current expert's frame is done
    when(io.expertResultIn.last) {
      expertSubCnt := expertSubCnt + 1
      when(isLastExpert) {
        expertSubCnt := 0
      }
    }
  }
  
  io.expertResultOut.valid := scaledResult.valid && isLastExpert
  io.expertResultOut.fragment := nextAcc.payload
  io.expertResultOut.last := io.expertResultIn.last
  
  io.busy := router.io.busy || expertSubCnt =/= 0
}
