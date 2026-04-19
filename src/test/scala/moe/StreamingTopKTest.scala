package moe

import org.scalatest.funsuite.AnyFunSuite
import spinal.core._
import spinal.core.sim._
import spinal.lib._
import scala.util.Random

class StreamingTopKTest extends AnyFunSuite {
  test("StreamingTopK should correctly select top-K elements (FSM version)") {
    val numExperts = 128
    val topK = 8
    val width = 16

    SimConfig.withWave.compile(new StreamingTopK(numExperts, topK, width)).doSim { dut =>
      dut.clockDomain.forkStimulus(10)
      dut.io.input.valid #= false
      dut.io.start #= false
      dut.clockDomain.waitSampling()

      // 1. Start a new sorting session
      dut.io.start #= true
      dut.clockDomain.waitSampling()
      dut.io.start #= false
      dut.clockDomain.waitSampling() // Wait for FSM to enter COMPARE

      // 2. Feed 128 inputs
      val inputs = (0 until numExperts).toList.map(_ * 10 + Random.nextInt(5))
      val shuffledInputs = Random.shuffle(inputs)
      
      val sortedExpected = shuffledInputs.sorted.reverse.take(topK)
      val expectedWithIdx = shuffledInputs.zipWithIndex.sortBy(-_._1).take(topK)

      for (i <- 0 until numExperts) {
        val v = shuffledInputs(i)
        dut.io.input.valid #= true
        dut.io.input.payload #= v
        dut.clockDomain.waitSampling()
        dut.io.input.valid #= false
        
        if (i < numExperts - 1) {
          // FSM takes 2 cycles per input: COMPARE -> SHIFT -> COMPARE
          dut.clockDomain.waitSampling(2)
        }
      }

      // 3. Wait for DONE_STATE and verify
      var timeout = 0
      while(!dut.io.outputIdx.valid.toBoolean && timeout < 1000) {
        dut.clockDomain.waitSampling()
        timeout += 1
      }
      assert(timeout < 1000, "Simulation timed out waiting for valid output")

      val actualIdx = dut.io.outputIdx.payload.map(_.toInt).toList
      val actualVal = dut.io.outputVal.payload.map(_.toInt).toList

      println("Expected Values: " + sortedExpected.mkString(", "))
      println("Actual Values:   " + actualVal.mkString(", "))
      println("Expected Indices: " + expectedWithIdx.map(_._2).mkString(", "))
      println("Actual Indices:   " + actualIdx.mkString(", "))

      // Verify values
      for(i <- 0 until topK) {
        assert(actualVal(i) == sortedExpected(i), s"Value mismatch at position $i")
      }
    }
  }
}
