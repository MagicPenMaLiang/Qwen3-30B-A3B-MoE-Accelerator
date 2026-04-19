package cfgGen

import spinal.core._

import scala.language.postfixOps

object Qwen3_30B_A3B {

  val core = 1              
  val axiBus = 512          

  val dim = 2048            
  val head = 32             
  val kvHead = 4            
  val headDim = 64          
  val layer = 48            
  val mlpDim = 768          
  val expertNum = 128       
  val expertTopK = 8        
  val sharedExpertNum = 2   
  val predDim = 0            
  val maxToken = 1024        
  val vocabSize = 151936     
  val group = 128            

  object quant {
    val w = 4                
    val kv = 8              
    val s = 16              
  }

  val bankLen = axiBus / 4  
  val sgSplit = 2           
  val sqrtHeadDim = 0x4800  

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

  object tag {
    val logitsTag = 0
    val resAddTag = 1
    val vLocalTag = 2
    val normFilterTag = 3
    val routerGateTag = 4  
    val expertSelectTag = 5 
  }
}

object Qwen3ConfigGen {
  val modelCfg = new {
    val dim = Qwen3_30B_A3B.dim
    val head = Qwen3_30B_A3B.head
    val headDim = Qwen3_30B_A3B.headDim
    val layer = Qwen3_30B_A3B.layer
    val mlpDim = Qwen3_30B_A3B.mlpDim
    val predDim = Qwen3_30B_A3B.predDim
    val vocabSize = Qwen3_30B_A3B.vocabSize
    val sqrtHeadDim = Qwen3_30B_A3B.sqrtHeadDim
  }
}

object LLaMA2_7B {

  val core = 2
  val axiBus = 512

  val dim = 4096
  val head = 32
  val headDim = dim / head
  val layer = 32
  val mlpDim = 11008
  val predDim = 1024
  val maxToken = 1024
  val group = 128

  object quant {
    val w = 4
    val kv = 8
    val s = 16
  }

  val sqrtHeadDim: Int = 0x4800  

  val modelCfg = new {
    val dim = LLaMA2_7B.dim
    val head = LLaMA2_7B.head
    val headDim = LLaMA2_7B.headDim
    val layer = LLaMA2_7B.layer
    val mlpDim = LLaMA2_7B.mlpDim
    val predDim = LLaMA2_7B.predDim
    val vocabSize = 32000
    val sqrtHeadDim = LLaMA2_7B.sqrtHeadDim
  }
}