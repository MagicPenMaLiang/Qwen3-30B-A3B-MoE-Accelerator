package cfgGen

import spinal.core._
import schedule.Qwen3LLMCfg
import schedule.Qwen3LLMCfg.perCore
import schedule.Qwen3LLMCfg.state

import scala.language.postfixOps

object Qwen3TagMap {
  val ATTN_LN_SCALE = 0
  val ATTN_W_Q = 1
  val ATTN_W_K = 2
  val ATTN_W_V = 3
  val ATTN_W_O = 4
  val MLP_LN_SCALE = 5
  val MLP_W_ROUTER = 6
  val MLP_W_UP = 7
  val MLP_W_DOWN = 8
  val MLP_W_SHARED_UP = 9
  val MLP_W_SHARED_DOWN = 10
  val QK_NORM_Q = 11
  val QK_NORM_K = 12

  val ATTN_LN_OUT = 0
  val ATTN_LN_SQR_OUT = 1
  val ATTN_Q_OUT = 2
  val ATTN_K_OUT = 3
  val ATTN_V_OUT = 4
  val ATTN_QKV_OUT = 5
  val ATTN_SOFTMAX_OUT = 6
  val ATTN_PROJ_OUT = 7
  val ATTN_K_CACHE = 8
  val ATTN_V_CACHE = 9

  val MLP_LN_OUT = 10
  val MLP_G_PROJ_OUT = 11
  val MLP_U_PROJ_OUT = 12
  val MLP_D_PROJ_OUT = 13
  val MLP_OUT = 14
  val MLP_PRED_U_OUT = 15
  val MLP_PRED_D_OUT = 16

  val LOGITS_LN_OUT = 17
  val LOGITS_LN_SQR_OUT = 18
  val LOGITS_OUT = 19

  val LOGITS_LN_SCALE = 20

  val MLP_W_G = 14

  val ropeTagMap: List[(Int, Int)] = List(
    (ATTN_Q_OUT, ATTN_Q_OUT),
    (ATTN_K_OUT, ATTN_K_OUT)
  )

  val quantTagMap: List[(Int, Int)] = List(
    (ATTN_K_OUT, ATTN_K_OUT),
    (ATTN_V_OUT, ATTN_V_OUT)
  )

  val softmaxTag: (Int, Int, Int) = (ATTN_QKV_OUT, ATTN_SOFTMAX_OUT, 1)

  val lnInTagMap: List[(Int, Int)] = List(
    (ATTN_LN_OUT, ATTN_LN_SCALE),
    (MLP_LN_OUT, MLP_LN_SCALE),
    (LOGITS_LN_OUT, LOGITS_LN_SCALE)
  )

  val zeroFilterTagMap: List[(Int, Int)] = List(
    (MLP_G_PROJ_OUT, MLP_G_PROJ_OUT),
    (MLP_U_PROJ_OUT, MLP_U_PROJ_OUT)
  )

  val logitsTag: (Int, Int) = (LOGITS_LN_OUT, LOGITS_OUT)
  val resAddTag: Int = ATTN_PROJ_OUT
  val vLocalTag: Int = ATTN_V_CACHE
  val normFilterTag: Int = ATTN_LN_SQR_OUT

  val resOut2NodeTag: Int = MLP_OUT
  val p2sOut2NodeTag: List[Int] = List(ATTN_LN_OUT, MLP_LN_OUT, LOGITS_LN_OUT)
  val index2NodeTag: Int = MLP_G_PROJ_OUT
  val index2UgTag: (Int, Int, Int) = (MLP_G_PROJ_OUT, MLP_U_PROJ_OUT, 1)

  val attnLnTag: Int = ATTN_LN_OUT
  val logitsLnTag: Int = LOGITS_LN_OUT
  val lmHeadParamTag: Int = LOGITS_OUT
  val attnVParamTag: Int = ATTN_W_V
  val mlpDParamTag: Int = MLP_W_DOWN
  val kvInTag: List[Int] = List(ATTN_K_CACHE, ATTN_V_CACHE)

  val lnScaleBusTag: List[Int] = List(ATTN_LN_SCALE, MLP_LN_SCALE, LOGITS_LN_SCALE)
  val denseBusTag: List[Int] = List()
  val kvCacheBusTag: List[Int] = List(ATTN_K_CACHE, ATTN_V_CACHE)

  val sparseDotTagMap: List[(Int, Int, Int)] = List()
  val sparseAxpyTagMap: List[(Int, Int, Int)] = List()

  val denseCfgTag: List[Int] = List(ATTN_W_Q, ATTN_W_K, ATTN_W_V, ATTN_W_O, MLP_W_SHARED_UP, MLP_W_SHARED_DOWN)
  val sparseCfgTag: List[Int] = List(MLP_W_UP, MLP_W_DOWN)

  val qkMulTag: (Int, Int, Int) = (ATTN_K_OUT, ATTN_QKV_OUT, 1)
  val ugMulTag: (Int, Int, Int) = (MLP_U_PROJ_OUT, MLP_D_PROJ_OUT, 1)
  val axpyTensorInTag: (Int, Int, Int) = (ATTN_V_OUT, MLP_OUT, 1)
  val axpyParamInTag: List[Int] = List(ATTN_SOFTMAX_OUT, MLP_G_PROJ_OUT)
  val tokenTag: (Int, Int, Int) = (ATTN_LN_OUT, ATTN_LN_OUT, 1)
  val vTensorTag: (Int, Int) = (ATTN_V_OUT, ATTN_W_V)

  val lnSqrCfgTag: List[Int] = List(ATTN_LN_SQR_OUT, LOGITS_LN_SQR_OUT)
  val kvCfgTag: (Int, Int) = (ATTN_K_CACHE, ATTN_V_CACHE)
  val mlpGTag: (Int, Int) = (MLP_G_PROJ_OUT, MLP_W_G)

  val cfgInsertTag: (Int, Int, Int, Int) = (0, 0, 0, 0)

  val vecIn2ResTag: List[Int] = List(MLP_OUT)
  val vecIn2ScalarTag: List[Int] = List(MLP_G_PROJ_OUT, MLP_U_PROJ_OUT)
  val serial2VecOutTag: List[Int] = List(ATTN_Q_OUT, ATTN_K_OUT, ATTN_V_OUT)
  val busIn2VecOutTag: List[Int] = List(MLP_PRED_U_OUT)
  val engine2VecOutTag: List[Int] = List(MLP_PRED_D_OUT)
  val lnOut2VecTag: List[Int] = List(ATTN_LN_SQR_OUT, LOGITS_LN_OUT)
  val dotOut2VecTag: List[Int] = List(ATTN_QKV_OUT, ATTN_PROJ_OUT)
  val rope2VecTag: Int = ATTN_Q_OUT
  val dotOut2NodeTag: List[Int] = List(ATTN_QKV_OUT)

  val zeroFilterTag2SeqLen: List[(Int, Int)] = List(
    (MLP_G_PROJ_OUT, perCore.bytePerHead * Qwen3LLMCfg.head / Qwen3LLMCfg.core),
    (MLP_U_PROJ_OUT, perCore.byteUpPerExpert)
  )
}

object Qwen3Param {
  // Alias for compatibility
  val MLP_W_ROUTER = Qwen3TagMap.MLP_W_ROUTER
}

object Qwen3Tensor {
  val MLP_OUT = 14 
}
