# Qwen3-30B-A3B MoE Accelerator (SpinalHDL FP16 IP Heterogeneous Edition)

## 1. Project Significance
This project is a high-fidelity hardware implementation designed to reproduce and validate the architecture proposed in the **Hummingbird+** paper using **SpinalHDL**.
*   **Core Objective**: To demonstrate the feasibility of running massive-scale Mixture-of-Experts (MoE) models, such as Qwen3-30B-A3B, on resource-constrained heterogeneous FPGA platforms like the Zynq UltraScale+ XCZU3EG.
*   **Comparative Value**: By utilizing Scala-based parameterized modeling, this project provides a baseline for comparing SpinalHDL against traditional RTL/HLS approaches in terms of development efficiency, resource mapping precision, and timing closure.

## 2. Development Environment
*   **Hardware Description Language**: SpinalHDL v1.11.0 (Git: 63852c6)
*   **Build Tools**: SBT 1.10.6, Scala 2.12.18
*   **Physical Synthesis**: Xilinx Vivado 2024.2+ (Target Part: `xczu3eg-sbva484-1-e`)
*   **Logic Simulation**: Verilator (Windows version with MSYS2)
*   **Auxiliary Scripts**: Python 3.x (for RoPE trig-table generation)

## 3. Project Status & Comparative Analysis

### Current Completion Status
- [x] **Full-Flow Simulation**: Verified 48-layer inference scheduling for Qwen3-30B; FSM transition logic is fully functional.
- [x] **MoE Core Verification**: `StreamingTopK` router implemented with FP16 sign-sensitive comparison, passing bit-level consistency checks.
- [x] **Heterogeneous IP Mapping**: Automated blackbox integration of FP16 multipliers (mapped to DSPs) and adders (mapped to LUTs).
- [x] **Bus Adaptation**: Resolved AXI4-Stream `tvalid` naming conventions and 512-bit AXI4 Master alignment for Vivado IP Integrator.

### Comparison with Hummingbird+ Paper
| Feature | Original Hummingbird+ Paper | This Project (SpinalHDL) |
| :--- | :--- | :--- |
| **Implementation** | HLS and Manual Verilog Mix | **100% SpinalHDL** (Parametric Logic) |
| **Resource Strategy** | Balanced Heterogeneous Mapping | **Aggressive DSP Compression** (144 Blocks); LUT-based Addition Trees |
| **Data Format** | FP16 / Quantized | **Standard FP16 (Xilinx IP Compatible)** |
| **Performance Target** | High Throughput / Low Latency | Target Fmax: **250MHz**; Full-depth single-core inference |

### Resource Metrics
Verified via Vivado post-implementation (on XCZU3EG):
*   **DSP Blocks**: 142~144 (~40.0% Util) — Matches paper estimates.
*   **Logic LUTs**: ~53K (~75.7% Util) — Achieved via physical logic folding, fitting the MoE router within 3EG constraints.

## 4. Reproduction Guide

### Step 1: Generate Verilog Source
Run the following in the root directory:
```bash
# Windows
./build.bat
# Linux/Shell
sbt "runMain top.Qwen3Inst"
```
*Note: The RoPE module automatically reads `data/sin4096quarter.txt`. Do not move this file.*

### Step 2: Logic Simulation
Pre-configured stubs (`verilog_sim/xilinx_stubs.v`) allow simulation without full Xilinx IP sources:
```bash
sbt "testOnly top.Qwen3TopSim"        # 48-layer scheduling sim
sbt "testOnly moe.StreamingTopKTest"    # Precision MoE router sim
```

### Step 3: Vivado Synthesis & Packaging
1. Run `scripts/build_qwen3_ip.tcl` in Vivado to generate underlying FP IP cores.
2. Use `scripts/create_vivado_project.tcl` to create the project and run synthesis.
3. **Critical**: In IP Packager, ensure `io_tokenIndex` is inferred as AXI4-Stream. Verify that the `clk` interface parameter `ASSOCIATED_BUSIF` includes `io_tokenIndex:io_m_axi`.

## 5. Future work (Roadmap)
1. **Multi-core Parallelism**: Scale from single-token to multi-token parallel processing.
2. **PS-PL Co-design**: Develop Vitis firmware for ARM-side Qwen3 weight loading and driver management.
3. **Hardware Benchmarking**: Measure end-to-end inference latency on XCZU3EG boards.

## 6. Citation
```text
@article{hummingbird_plus,
  title={Hummingbird+: An Efficient and Flexible AI Accelerator on Heterogeneous FPGA Platforms},
  author={Hummingbird+ Team},
  journal={Internal Architecture Design & Analysis Report},
  year={2026}
}
```
