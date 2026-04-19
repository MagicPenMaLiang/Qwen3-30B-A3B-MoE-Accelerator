package busdemux

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axis._
import util.{LargeBankFifo, StreamAxiFrameFifo}

import scala.language.postfixOps

class AxiBusDistributor(
                         busWidth: Int,
                         dim: Int,
                         numOfCore: Int,
                         scaleBanks: Int,
                         maxToken: Int,
                         lnScaleBusTag: List[Int],
                         denseBusTag: List[Int],
                         kvCacheBusTag: List[Int],
                         sparseDotTagMap: List[(Int, Int, Int)],
                         sparseAxpyTagMap: List[(Int, Int, Int)],
                         denseCfgTag: List[Int],
                         sparseCfgTag: List[Int],
                         lnSqrCfgTag: List[Int],
                         kvCfgTag: (Int, Int),
                         mlpGTag: (Int, Int),
                         fp16ToFp32: Stream[Bits] => Stream[Bits] = x => x
                       ) extends Component {

  val cfg = Axi4StreamConfig(
    dataWidth = busWidth / 8,
    idWidth = 4,
    destWidth = 6,
    useId = true,
    useDest = true,
    useLast = true,
    useKeep = true
  )

  val sparseBusTagMap = sparseDotTagMap ++ sparseAxpyTagMap

  val io = new Bundle {
    val bus = slave(Axi4Stream(cfg))
    val token = in UInt (log2Up(maxToken) bits)
    val preCfgTag = in Bits (6 bits)
    val postCfgTag = in Bits (6 bits)
    val enPredictor = in Bool()
    val kSzOut = slave(Stream(Bits(32 bits)))
    val vSzOut = slave(Stream(Bits(32 bits)))
  }

  val int = new Bundle {
    val bus = master(Stream(Fragment(util.AxiFrame(Bits(busWidth bits), userBit = 6))))
    val lnScale = master(Stream(Bits(16 bits)))
    val zeroInt4 = master(Stream(Bits(8 bits)))
    val zeroInt8 = master(Stream(Bits(8 bits)))
    val preScale = master(Stream(Bits(16 bits)))
    val postScale = master(Stream(Bits(32 bits)))
  }

  val busDeMux = new StreamDemux(NoData(), 5)
  val busMux = new StreamMux(NoData(), 4)
  val miscInMux = new StreamMux(NoData(), 3)
  busDeMux.io.input.arbitrationFrom(io.bus)

  val busTag = UInt(6 bits)
  busTag := io.bus.dest
  val mlpGBusHitNotSparse = if (mlpGTag != null) busTag === mlpGTag._1 & ~io.enPredictor else False
  
  val lnScaleHit = lnScaleBusTag.map(_ === busTag).foldLeft(False)(_ || _)
  val denseHit = denseBusTag.map(_ === busTag).foldLeft(False)(_ || _) || mlpGBusHitNotSparse
  val sparseHit = sparseBusTagMap.map(_._1 === busTag).foldLeft(False)(_ || _) & ~mlpGBusHitNotSparse
  val kvHit = kvCacheBusTag.map(_ === busTag).foldLeft(False)(_ || _)

  val busDeMuxSel = UInt(3 bits)
  busDeMuxSel := 0
  when(denseHit) {
    busDeMuxSel := 1
  }.elsewhen(sparseHit) {
    busDeMuxSel := 2
  }.elsewhen(kvHit) {
    busDeMuxSel := 3
  }.elsewhen(lnScaleHit) {
    busDeMuxSel := 4
  }

  val busMuxSel = UInt(2 bits)
  busMuxSel := 0
  when(denseHit) {
    busMuxSel := 1
  }.elsewhen(sparseHit) {
    busMuxSel := 2
  }.elsewhen(kvHit) {
    busMuxSel := 3
  }

  val miscInMuxSel = UInt(2 bits)
  miscInMuxSel := 0
  when(sparseHit) {
    miscInMuxSel := 1
  }.elsewhen(kvHit) {
    miscInMuxSel := 2
  }

  val busDataFifo = new LargeBankFifo(Bits(busWidth bits), depth = 32, forFMax = true, split = 4, shallow = true)
  val busLinkFifo = new StreamFifo(Fragment(Bits(6 bits)), 32, forFMax = true)
  busDataFifo.io.push.arbitrationFrom(busMux.io.output)
  busDataFifo.io.push.payload := io.bus.data
  busLinkFifo.io.push.valid := busDataFifo.io.push.fire
  busLinkFifo.io.push.last := io.bus.last
  busLinkFifo.io.push.fragment := io.bus.dest.asBits
  busLinkFifo.io.pop.ready := busDataFifo.io.pop.fire
  int.bus.arbitrationFrom(busDataFifo.io.pop)
  int.bus.last := busLinkFifo.io.pop.last
  int.bus.tuser := busLinkFifo.io.pop.fragment
  int.bus.tdata := busDataFifo.io.pop.payload

  val miscFifo = new LargeBankFifo(Bits(busWidth bits), depth = 64, forFMax = true, split = 4, shallow = true)
  miscFifo.io.push.arbitrationFrom(miscInMux.io.output)
  miscFifo.io.push.payload := io.bus.data

  busDeMux.io.select := busDeMuxSel
  busMux.io.select := busMuxSel
  miscInMux.io.select := miscInMuxSel

  val isVOut = if (kvCacheBusTag.size > 1) io.bus.dest === kvCacheBusTag(1) else False
  val axpyHit = sparseAxpyTagMap.map(_._1 === io.bus.dest).foldLeft(False)(_ || _)

  val tagFifo = new StreamFifo(Bits(10 bits), depth = 64, forFMax = true)
  tagFifo.io.push.valid := miscFifo.io.push.fire
  tagFifo.io.push.payload := axpyHit ## isVOut ## miscInMux.io.select ## io.bus.dest

  val tagFifoDest = Bits(6 bits)
  tagFifoDest := tagFifo.io.pop.payload.take(6)
  val tagFifoSel = Bits(2 bits)
  tagFifoSel := tagFifo.io.pop.payload.drop(6).take(2)

  val miscOutDeMux = new StreamDemux(NoData(), 3)
  miscOutDeMux.io.select := tagFifo.io.pop.payload.drop(6).take(2).asUInt
  miscOutDeMux.io.input.arbitrationFrom(tagFifo.io.pop)
  miscFifo.io.pop.ready := tagFifo.io.pop.fire

  val ln = new Area {
    val bufWidth = scala.math.max(16, 16 * dim / 512)
    val buf = new StreamFifo(Bits(bufWidth bits), 512, forFMax = true)
    val bufIn = Stream(Bits(busWidth bits))
    bufIn.arbitrationFrom(busDeMux.io.outputs(4))
    bufIn.payload := io.bus.data
    StreamWidthAdapter(bufIn, buf.io.push)
    val scaleOut = Stream(Bits(16 bits))
    StreamWidthAdapter(buf.io.pop, scaleOut)
    int.lnScale << scaleOut.queue(32, latency = 2, forFMax = true)
  }

  val dense = new Area {
    val gen = if (denseBusTag.nonEmpty || mlpGTag != null) new DenseCase(busWidth) else null
    val bus = Stream(Bits(busWidth bits))
    bus.arbitrationFrom(miscOutDeMux.io.outputs(0))
    bus.payload := miscFifo.io.pop.payload

    val cnt = UInt(3 bits).setAsReg().init(0)
    val cntIsZero = Bool().setAsReg().init(True)
    val cntOvf = cnt === 4
    when(bus.fire) {
      cnt := cnt + 1
      cntIsZero.clear()
      when(cntOvf) {
        cnt := 0
        cntIsZero.set()
      }
    }

    val deMux = new StreamDemux(NoData(), 2)
    deMux.io.input.arbitrationFrom(bus)
    deMux.io.select := cntIsZero.asUInt

    val toScale = Stream(Bits(busWidth bits))
    toScale.arbitrationFrom(deMux.io.outputs(0))
    toScale.payload := bus.payload

    val toZero = Stream(Bits(busWidth bits))
    toZero.arbitrationFrom(deMux.io.outputs(1))
    toZero.payload := bus.payload

    val scaleFifo = new LargeBankFifo(Bits(busWidth bits), 8, forFMax = true, split = 4, shallow = true)
    scaleFifo.io.push << toScale
    val scale = Stream(Bits(16 bits))
    StreamWidthAdapter(scaleFifo.io.pop, scale)

    val zero = Stream(Bits(4 bits))
    val zeroPipe = zero.m2sPipe()
    val zeroAlign = Stream(Bits(8 bits))
    StreamWidthAdapter(toZero.m2sPipe(), zero)
    zeroAlign.arbitrationFrom(zeroPipe)
    zeroAlign.payload := zeroPipe.payload.resized
  }

  val sparse = new Area {
    val scaleZeroPackWidth = 20
    val scaleZeroPerPack = busWidth / scaleZeroPackWidth
    val truncWidth = scaleZeroPerPack * scaleZeroPackWidth

    val gen = if (sparseBusTagMap.nonEmpty) new SparseCase(sparseBusTagMap) else null
    if (gen != null) gen.io.tag := io.bus.dest.asBits

    val bus = Stream(util.AxiFrame(Bits(truncWidth bits), userBit = 6))
    bus.arbitrationFrom(miscOutDeMux.io.outputs(1))
    bus.tdata := miscFifo.io.pop.payload.take(truncWidth)
    bus.tuser := tagFifo.io.pop.payload.take(6)

    val tagHit = if (sparseBusTagMap.nonEmpty) sparseBusTagMap.map(_._1 === bus.tuser).asBits() else B(0)
    val packVec = if (sparseBusTagMap.nonEmpty) sparseBusTagMap.map(x => U(x._3, 8 bits)) else List(U(0, 8 bits))
    val packCnt = if (sparseBusTagMap.nonEmpty) MuxOH(tagHit, packVec) else U(0, 8 bits)

    val packOut = Stream(Bits(scaleZeroPackWidth bits))

    val cntLv1 = UInt(8 bits).setAsReg().init(0)
    val cntLv2 = UInt(8 bits).setAsReg().init(0)
    val cntLv1Ovf = cntLv1 === scaleZeroPerPack - 1
    val cntLv2Ovf = cntLv2 === packCnt - 1
    bus.ready.clear()
    when(packOut.fire) {
      cntLv1 := cntLv1 + 1
      cntLv2 := cntLv2 + 1
      when(cntLv1Ovf) {
        cntLv1.clearAll()
        bus.ready.set()
      }
      when(cntLv2Ovf) {
        cntLv1.clearAll()
        cntLv2.clearAll()
        bus.ready.set()
      }
    }
    cntLv1.addAttribute("max_fanout", 100)

    val busPayloadSubDiv = bus.tdata.subdivideIn(scaleZeroPackWidth bits)
    packOut.valid := bus.valid
    packOut.payload := (if (sparseBusTagMap.nonEmpty) busPayloadSubDiv(cntLv1.resize(log2Up(scaleZeroPerPack) bits)) else B(0))

    val preScaleFifo = StreamFifo(Bits(16 bits), 32, latency = 2, forFMax = true)
    val postScaleFifo = StreamFifo(Bits(16 bits), 32, latency = 2, forFMax = true)
    val zeroFifo = StreamFifo(Bits(4 bits), 64, latency = 1, forFMax = true)

    packOut.freeRun()
    preScaleFifo.io.push.payload := packOut.payload.drop(4)
    postScaleFifo.io.push.payload := packOut.payload.drop(4)
    zeroFifo.io.push.payload := packOut.payload.take(4)

    val selAxpy = tagFifo.io.pop.payload.msb
    preScaleFifo.io.push.valid := packOut.valid & selAxpy
    postScaleFifo.io.push.valid := packOut.valid & ~selAxpy
    zeroFifo.io.push.valid := packOut.valid

    val preScale = preScaleFifo.io.pop
    val postScale = postScaleFifo.io.pop
    val zeroQueue = Stream(Bits(8 bits))
    zeroQueue.arbitrationFrom(zeroFifo.io.pop)
    zeroQueue.payload := B"0000" ## zeroFifo.io.pop.payload
  }

  val kv = new Area {
    val scaleZeroPackWidth = 32
    val scaleZeroPerPack = busWidth / scaleZeroPackWidth

    val gen = new KvCacheCase(busWidth, maxToken)
    gen.io.token := io.token
    val bus = Stream(Bits(busWidth bits))
    bus.arbitrationFrom(miscOutDeMux.io.outputs(2))
    bus.payload := miscFifo.io.pop.payload

    val extPack = Stream(Bits(scaleZeroPackWidth bits))
    StreamWidthAdapter(bus, extPack)

    val kPack = Stream(Bits(scaleZeroPackWidth bits))
    val vPack = Stream(Bits(scaleZeroPackWidth bits))
    val isVOut = tagFifo.io.pop.payload.dropHigh(1).msb

    val kCnt = UInt(log2Up(maxToken) bits).setAsReg().init(0)
    val kCntOvf = kCnt === io.token - 1

    val vCnt = UInt(log2Up(maxToken) bits).setAsReg().init(0)
    val vCntOvf = vCnt === io.token - 1

    val tokenHigh = io.token.drop(log2Up(scaleZeroPerPack)).asUInt
    val kCntHigh = kCnt.drop(log2Up(scaleZeroPerPack)).asUInt
    val vCntHigh = vCnt.drop(log2Up(scaleZeroPerPack)).asUInt
    val kCntLow = kCnt.take(log2Up(scaleZeroPerPack)).asUInt
    val vCntLow = vCnt.take(log2Up(scaleZeroPerPack)).asUInt
    val tokenHighZeroDly = RegNext(tokenHigh === 0, init = True)

    val kCntHighMatch = Bool().setAsReg().init(False)
    when(kPack.fire) {
      kCnt := kCnt + 1
      when(kCntLow.andR & kCntHigh === tokenHigh - 1) {
        kCntHighMatch.set()
      }
      when(kCntOvf) {
        kCnt := 0
        kCntHighMatch.clear()
      }
    }

    val vCntHighMatch = Bool().setAsReg().init(False)
    when(vPack.fire) {
      vCnt := vCnt + 1
      when(vCntLow.andR & vCntHigh === tokenHigh - 1) {
        vCntHighMatch.set()
      }
      when(vCntOvf) {
        vCnt := 0
        vCntHighMatch.clear()
      }
    }

    val kSelLocal = tokenHighZeroDly || kCntHighMatch
    val vSelLocal = tokenHighZeroDly || vCntHighMatch

    val extPackDeMux = new StreamDemux(Bits(scaleZeroPackWidth bits), 2)
    extPackDeMux.io.input << extPack.m2sPipe()
    extPackDeMux.io.select := isVOut.asUInt

    val kMux = new StreamMux(Bits(scaleZeroPackWidth bits), 2)
    kMux.io.inputs(0) << extPackDeMux.io.outputs(0)
    kMux.io.inputs(1) << io.kSzOut
    kMux.io.select := kSelLocal.asUInt
    kMux.io.output >> kPack

    val vMux = new StreamMux(Bits(scaleZeroPackWidth bits), 2)
    vMux.io.inputs(0) << extPackDeMux.io.outputs(1)
    vMux.io.inputs(1) << io.vSzOut
    vMux.io.select := vSelLocal.asUInt
    vMux.io.output >> vPack

    val kFork = new StreamFork(NoData(), 2)
    kFork.io.input.arbitrationFrom(kPack)

    val kScale = Stream(Bits(16 bits))
    kScale.arbitrationFrom(kFork.io.outputs(0))
    kScale.payload := kPack.payload.take(16)
    val kZero = Stream(Bits(8 bits))
    kZero.arbitrationFrom(kFork.io.outputs(1))
    kZero.payload := kPack.payload.drop(16).take(8)

    val vFork = new StreamFork(NoData(), 2)
    vFork.io.input.arbitrationFrom(vPack)

    val vScalePreInsert = Stream(Bits(16 bits))
    vScalePreInsert.arbitrationFrom(vFork.io.outputs(0))
    vScalePreInsert.payload := vPack.payload.take(16)
    val vZero = Stream(Bits(8 bits))
    vZero.arbitrationFrom(vFork.io.outputs(1))
    vZero.payload := vPack.payload.drop(16).take(8)

    val vScale = Stream(Bits(16 bits))
    val vScaleOne = Stream(Bits(16 bits))
    val vScaleCnt = UInt(log2Up(maxToken) bits).setAsReg().init(0)
    val vScaleCntIsZero = Bool().setAsReg().init(True)
    when(vScale.fire) {
      vScaleCnt := vScaleCnt + 1
      vScaleCntIsZero.clear()
      when(vScaleCnt === io.token) {
        vScaleCnt := 0
        vScaleCntIsZero.set()
      }
    }

    vScaleOne.valid := vScalePreInsert.valid & vScaleCntIsZero
    vScaleOne.payload := 0x3c00

    val vScaleMux = new StreamMux(Bits(16 bits), 2)
    vScaleMux.io.inputs(0) << vScalePreInsert
    vScaleMux.io.inputs(1) << vScaleOne
    vScaleMux.io.select := vScaleCntIsZero.asUInt
    vScaleMux.io.output >> vScale
  }

  if (dense.gen != null) dense.gen.io.bus.arbitrationFrom(busDeMux.io.outputs(1)) else busDeMux.io.outputs(1).freeRun()
  if (sparse.gen != null) sparse.gen.io.bus.arbitrationFrom(busDeMux.io.outputs(2)) else busDeMux.io.outputs(2).freeRun()
  kv.gen.io.bus.arbitrationFrom(busDeMux.io.outputs(3))

  busMux.io.inputs(0).arbitrationFrom(busDeMux.io.outputs(0))
  if (dense.gen != null) busMux.io.inputs(1) << dense.gen.io.main else busMux.io.inputs(1).valid := False
  if (sparse.gen != null) busMux.io.inputs(2) << sparse.gen.io.main else busMux.io.inputs(2).valid := False
  busMux.io.inputs(3).arbitrationFrom(kv.gen.io.main)

  if (dense.gen != null) miscInMux.io.inputs(0) << dense.gen.io.misc else miscInMux.io.inputs(0).valid := False
  if (sparse.gen != null) miscInMux.io.inputs(1) << sparse.gen.io.misc else miscInMux.io.inputs(1).valid := False
  miscInMux.io.inputs(2).arbitrationFrom(kv.gen.io.misc)

  val postMlpGBusHitNotSparse = if (mlpGTag != null) int.bus.tuser === mlpGTag._1 & ~io.enPredictor else False
  val postSparseHit = sparseBusTagMap.map(_._1 === int.bus.tuser).foldLeft(False)(_ || _) & ~postMlpGBusHitNotSparse
  val postKHit = if (kvCacheBusTag.nonEmpty) int.bus.tuser === kvCacheBusTag.head else False
  val postVHit = if (kvCacheBusTag.size > 1) int.bus.tuser === kvCacheBusTag.last else False

  val zeroInt4Mux = new StreamMux(Bits(8 bits), 2)
  zeroInt4Mux.io.inputs(0) << dense.zeroAlign
  zeroInt4Mux.io.inputs(1) << sparse.zeroQueue
  zeroInt4Mux.io.select := postSparseHit.asUInt
  int.zeroInt4 << zeroInt4Mux.io.output

  val vZeroFifo = new StreamFifo(Bits(8 bits), 512, forFMax = true)
  vZeroFifo.io.push << kv.vZero
  val vScaleFifo = new StreamFifo(Bits(16 bits), 512, forFMax = true)
  vScaleFifo.io.push << kv.vScale

  val zeroInt8Mux = new StreamMux(Bits(8 bits), 3)
  zeroInt8Mux.io.inputs(0).valid := False
  zeroInt8Mux.io.inputs(0).payload := 0
  zeroInt8Mux.io.inputs(1) << kv.kZero
  zeroInt8Mux.io.inputs(2) << vZeroFifo.io.pop
  zeroInt8Mux.io.select := 0
  when(postKHit)(zeroInt8Mux.io.select := 1)
  when(postVHit)(zeroInt8Mux.io.select := 2)
  int.zeroInt8 << zeroInt8Mux.io.output

  val denseScaleFifo = new StreamFifo(Bits(32 bits), 512, forFMax = true)
  val sparseScaleFifo = new StreamFifo(Bits(32 bits), 512, forFMax = true)
  val kScaleFifo = new StreamFifo(Bits(32 bits), 512, forFMax = true)
  denseScaleFifo.io.push << fp16ToFp32(dense.scale)
  sparseScaleFifo.io.push << fp16ToFp32(sparse.postScale)
  kScaleFifo.io.push << fp16ToFp32(kv.kScale)
  val denseScale = denseScaleFifo.io.pop
  val sparseScale = sparseScaleFifo.io.pop
  val kScale = kScaleFifo.io.pop
  val postScaleMux = new StreamMux(Bits(32 bits), 4)
  postScaleMux.io.inputs(0) << denseScale
  postScaleMux.io.inputs(1) << sparseScale
  postScaleMux.io.inputs(2) << kScale
  postScaleMux.io.inputs(3).valid := False
  postScaleMux.io.inputs(3).payload := 0
  postScaleMux.io.output >> int.postScale

  val postMlpCfgHitNotSparse = if (mlpGTag != null) io.postCfgTag === mlpGTag._2 & ~io.enPredictor else False
  val postCfgDenseHit = denseCfgTag.map(_ === io.postCfgTag).foldLeft(False)(_ || _) || postMlpCfgHitNotSparse
  val postCfgSparseHit = sparseCfgTag.map(_ === io.postCfgTag).foldLeft(False)(_ || _) & ~postMlpCfgHitNotSparse
  val postCfgKvHit = if (kvCfgTag != null) io.postCfgTag === kvCfgTag._1 else False

  val postSel = UInt(2 bits)
  postSel := 3
  when(postCfgDenseHit)(postSel := 0)
  when(postCfgSparseHit)(postSel := 1)
  when(postCfgKvHit)(postSel := 2)
  postScaleMux.io.select := postSel

  val sparsePreScaleFifo = new StreamFifo(Bits(16 bits), 512, forFMax = true)
  sparsePreScaleFifo.io.push << sparse.preScale

  val preScaleMux = new StreamMux(Bits(16 bits), 3)
  preScaleMux.io.inputs(0) << sparsePreScaleFifo.io.pop
  preScaleMux.io.inputs(1) << vScaleFifo.io.pop
  preScaleMux.io.inputs(2).valid := False
  preScaleMux.io.inputs(2).payload := 0
  preScaleMux.io.output >> int.preScale

  val preCfgSparseHit = sparseCfgTag.map(_ === io.preCfgTag).foldLeft(False)(_ || _)
  val preCfgKvHit = if (kvCfgTag != null) io.preCfgTag === kvCfgTag._2 else False

  val preSel = UInt(2 bits)
  preSel := 2
  when(preCfgSparseHit)(preSel := 0)
  when(preCfgKvHit)(preSel := 1)
  preScaleMux.io.select := preSel
}
