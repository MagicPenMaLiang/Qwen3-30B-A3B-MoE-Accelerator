package util

import spinal.core._
import spinal.lib._

import scala.language.postfixOps

class StreamMux[T <: Data](dataType: HardType[T], numOfPorts: Int) extends Component {
  val io = new Bundle {
    val inputs = Vec(slave(Stream(dataType())), numOfPorts)
    val output = master(Stream(dataType()))
    val select = in UInt(log2Up(numOfPorts) bits)
  }
  noIoPrefix()

  io.output.valid := False
  io.output.payload := io.inputs(0).payload

  for (i <- 0 until numOfPorts) {
    io.inputs(i).ready := False
    when(io.select === i) {
      io.output.valid := io.inputs(i).valid
      io.output.payload := io.inputs(i).payload
      io.inputs(i).ready := io.output.ready
    }
  }
}