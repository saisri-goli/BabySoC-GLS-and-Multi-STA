# VSDBabySoC – GLS and Multi-Corner STA Analysis

## Index

* [Task Configuration](#task-configuration)
* [Step 1 – Pre-Synthesis and Post-Synthesis Simulation](#step-1--pre-synthesis-and-post-synthesis-simulation)

---

## Task Configuration

| Parameter               | Value                           |
| ----------------------- | ------------------------------- |
| Clock Source            | `pll/CLK`                       |
| Clock Period            | 10.00 ns                        |
| Setup Clock Uncertainty | 0.10 ns                         |
| Hold Clock Uncertainty  | 0.08 ns                         |
| Focus PVT Corner        | `ff_n40C_1v56`                  |
| GLS Checkpoint          | 53.64 µs                        |
| Synthesis Library       | `sky130_fd_sc_hd__tt_025C_1v80` |
| Synthesis Tool          | Yosys                           |
| Simulation Tool         | Icarus Verilog                  |
| Waveform Viewer         | GTKWave                         |
| Timing Analysis Tool    | OpenSTA                         |

---

# STEP 1 – Pre-Synthesis and Post-Synthesis Simulation

## Objective

To perform pre-synthesis RTL simulation and post-synthesis Gate-Level Simulation (GLS) of the VSDBabySoC design.

The outputs from both simulations are observed and compared at the specified checkpoint of approximately **53.64 µs** to verify that the synthesized design preserves the expected functional behaviour of the RTL design.

---

## 1.1 Pre-Synthesis RTL Simulation

### Description

The original RTL design was simulated using Icarus Verilog.

The testbench used was:

```text
src/module/testbench.v
```

The `PRE_SYNTH_SIM` macro selects the original RTL modules for simulation.

### Run Simulation

```bash
cd ~/soc_task/VSDBabySoC/output/pre_synth_sim

vvp pre_synth_sim.out
```

The simulation generates:

```text
pre_synth_sim.vcd
```

### Open Waveform

```bash
gtkwave pre_synth_sim.vcd
```

### Pre-Synthesis Waveform

The following signals were observed in GTKWave:

* `reset`
* `CLK`
* `RV_TO_DAC[9:0]`
* Digital `OUT`
* Analog `OUT`

**Screenshot 1 – Pre-Synthesis RTL Simulation**

![Pre-Synthesis Waveform](images/pre_synth_waveform.png)

---

## 1.2 Post-Synthesis Gate-Level Simulation

### Description

After synthesis, the generated gate-level netlist was used for simulation.

The synthesized netlist was generated using Yosys and the Sky130 standard-cell library.

**Synthesized netlist:**

```text
output/synth/vsdbabysoc.synth.v
```

**Synthesis log:**

```text
output/synth/synth.log
```

The `POST_SYNTH_SIM` macro in the testbench selects the synthesized netlist and the required Sky130 standard-cell models.

### Compilation

The official Sky130A standard-cell Verilog models were included during compilation.

```bash
cd ~/soc_task/VSDBabySoC

mkdir -p output/post_synth_sim

iverilog -g2012 -DFUNCTIONAL -DPOST_SYNTH_SIM \
-s vsdbabysoc_tb \
-I src/module \
-I output/synth \
-I ~/vlsi/tools/open_pdks/sky130/sky130A/libs.ref/sky130_fd_sc_hd/verilog \
-o output/post_synth_sim/post_synth_sim.out \
src/module/testbench.v
```

### Run Simulation

```bash
cd ~/soc_task/VSDBabySoC/output/post_synth_sim

vvp post_synth_sim.out
```

The simulation generates:

```text
post_synth_sim.vcd
```

### Open Waveform

```bash
gtkwave post_synth_sim.vcd
```

---

## 1.3 Waveform Observation

The post-synthesis waveform was opened in GTKWave.

The following signals were observed:

| Signal       | Description                                                                     |
| ------------ | ------------------------------------------------------------------------------- |
| `reset`      | Reset signal                                                                    |
| `CLK`        | Clock signal                                                                    |
| `D[9:0]`     | 10-bit digital input bus of the DAC, corresponding to the `RV_TO_DAC` data path |
| `OUT`        | Digital output signal                                                           |
| Analog `OUT` | Real-valued analog DAC output                                                   |

**Screenshot 2 – Post-Synthesis Gate-Level Simulation**

![Post-Synthesis Waveform](images/post_synth_waveform.png)

---

## 1.4 Pre-Synthesis vs Post-Synthesis Comparison

The required signals were observed at approximately **53.64 µs** in both simulations.

### Checkpoint Output Comparison

| Parameter        |  Pre-Synthesis RTL | Post-Synthesis GLS |
| ---------------- | -----------------: | -----------------: |
| Simulation Time  |        53640500 ps |        53641700 ps |
| Reset (`rst`)    |                  0 |                  0 |
| Clock (`clk`)    |                  0 |                  0 |
| `RV_TO_DAC[9:0]` |              `2BF` |              `2BF` |
| Digital `OUT`    |                  1 |                  1 |
| Analog `OUT`     | 0.6871945259042033 | 0.6871945259042033 |

### Comparison Observation

* The digital DAC input bus has the same value, `2BF`, in both simulations.
* The digital `OUT` signal is `1` in both simulations.
* The analog DAC output is `0.6871945259042033` in both simulations.
* Reset and clock values are also identical at the selected checkpoints.

---
