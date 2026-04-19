package schedule

object Qwen3LLMCfg {

  val core = 1
  val axiBus = 512

  val dim = 2048
  val head = 32
  val kvHead = 4
  val headDim = 64
  val layer = 48
  val mlpDim = 768
  val predDim = 0
  val maxToken = 1024
  val group = 128
  val expertNum = 128
  val expertTopK = 8

  object quant {
    val w = 4
    val kv = 8
    val s = 16
  }

  object perCore {
    val headPerCore = head / core
    val kvHeadPerCore = kvHead / core

    val attnLn = dim / core * quant.s / 8

    val bytePerHead = dim * headDim * quant.w / 8 +
      dim * headDim / group * quant.s / 8 +
      dim * headDim / group * quant.w / 8

    val bytePerKHead = dim * headDim * quant.w / 8 +
      dim * headDim / group * quant.s / 8 +
      dim * headDim / group * quant.w / 8

    val byteOutProj = dim * dim / core * quant.w / 8 +
      dim * dim / core / group * quant.s / 8 +
      dim * dim / core / group * quant.w / 8

    val kvPerToken = headDim * quant.kv / 8
    val kvCachePerHead = kvPerToken * maxToken

    val numOfKvSzPerPack = axiBus / quant.kv
    val szKvCachePerPack = numOfKvSzPerPack * (quant.s + quant.kv) / 8
    val szKvCachePerHead = (quant.s + quant.kv) * maxToken / 8

    val mlpLn = dim / core * quant.s / 8

    val wRouter = dim * expertNum * 2

    val byteUpPerExpert = dim * mlpDim * quant.w / 8 +
      dim * mlpDim / group * quant.s / 8 +
      dim * mlpDim / group * quant.w / 8

    val byteGatePerExpert = byteUpPerExpert

    val wDownPerCol = mlpDim / core * quant.w / 8
    val szDownPerColBits = mlpDim / core / group * (quant.s + quant.w)
    val szDownPerColBeat = (szDownPerColBits + axiBus - 1) / axiBus
    val byteDownPerCol = wDownPerCol + szDownPerColBeat * axiBus / 8
    val byteDownPerExpert = byteDownPerCol * dim

    val byteSharedUp = byteGatePerExpert + byteUpPerExpert
    val byteSharedDown = byteDownPerExpert

    val bytePerLayer = attnLn +
      bytePerHead * headPerCore +
      bytePerKHead * kvHeadPerCore +
      bytePerKHead * kvHeadPerCore +
      kvCachePerHead * kvHeadPerCore * 2 +
      szKvCachePerHead * kvHeadPerCore * 2 +
      byteOutProj +
      mlpLn +
      wRouter +
      bytePerHead * headPerCore +
      bytePerKHead * kvHeadPerCore
  }

  object state {
    val num = 18

    val attnLn = 0
    val wQ = 1
    val wK = 2
    val kCacheSz = 3
    val kCache = 4
    val wV = 5
    val vCacheSz = 6
    val vCache = 7
    val wo = 8
    val mlpLn = 9
    val routerWeight = 10
    val expertUp = 11
    val expertGate = 12
    val expertDown = 13
    val sharedUp = 14
    val sharedDown = 15
    val qkNormQ = 16
    val qkNormK = 17
  }

  object mmap {
    val attnLn_addr = 0
    val attnLn_len = perCore.attnLn
    val wQ_addr = attnLn_addr + attnLn_len
    val wQ_len = perCore.bytePerHead * perCore.headPerCore
    val wK_addr = wQ_addr + wQ_len
    val wK_len = perCore.bytePerKHead * perCore.kvHeadPerCore
    val wV_addr = wK_addr + wK_len
    val wV_len = perCore.bytePerKHead * perCore.kvHeadPerCore
    val wo_addr = wV_addr + wV_len
    val wo_len = perCore.byteOutProj
    val mlpLn_addr = wo_addr + wo_len
    val mlpLn_len = perCore.mlpLn
    val router_addr = mlpLn_addr + mlpLn_len
    val router_len = perCore.wRouter
    val expertUp_addr = router_addr + router_len
    val expertUp_len = perCore.byteUpPerExpert
    val expertDown_addr = expertUp_addr + expertUp_len
    val expertDown_len = perCore.byteDownPerExpert
    val sharedUp_addr = expertDown_addr + expertDown_len
    val sharedUp_len = perCore.byteSharedUp
    val sharedDown_addr = sharedUp_addr + sharedUp_len
    val sharedDown_len = perCore.byteSharedDown
    val qkNormQ_addr = sharedDown_addr + sharedDown_len
    val qkNormQ_len = perCore.attnLn 
    val qkNormK_addr = qkNormQ_addr + qkNormQ_len
    val qkNormK_len = perCore.attnLn 

    val denseWhereToSplit = perCore.bytePerLayer
    val denseTotalMem = perCore.bytePerLayer * layer
    val mlpDenseU_totalLen = perCore.byteUpPerExpert * expertNum
    val mlpDenseD_totalLen = perCore.byteDownPerExpert * expertNum
  }
}
