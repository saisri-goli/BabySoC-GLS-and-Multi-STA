# VSDBabySoC – GLS and Multi-Corner STA Analysis

## Index

* [Task Configuration](#task-configuration)
* [Step 1 – Pre-Synthesis and Post-Synthesis Simulation](#step-1--pre-synthesis-and-post-synthesis-simulation)
* [Step 2: 13-Corner Reference Static Timing Analysis (STA)](#step-2-13-corner-reference-static-timing-analysis-sta)
* [Step 3: Manual STA Prediction](#step-3-manual-sta-prediction)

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
# Step 2: 13-Corner Reference Static Timing Analysis (STA)

## Objective

To perform reference Static Timing Analysis (STA) on the synthesized VSDBabySoC netlist across 13 process-voltage-temperature (PVT) corners using OpenSTA.

## Tools Used

* Yosys – RTL synthesis
* OpenSTA 2.3.0 – Static Timing Analysis
* Sky130 HD Standard Cell Library
* Icarus Verilog – Previous GLS validation

## Design and Constraint Details

| Parameter             | Value                             |
| --------------------- | --------------------------------- |
| Design                | VSDBabySoC                        |
| Synthesized netlist   | `output/synth/vsdbabysoc.synth.v` |
| Top module            | `vsdbabysoc`                      |
| Clock pin             | `pll/CLK`                         |
| Clock period          | 10.00 ns                          |
| Clock uncertainty     | Not applied (reference analysis)  |
| Standard-cell library | Sky130 HD                         |
| PLL timing library    | `src/lib/avsdpll.lib`             |
| DAC timing library    | `src/lib/avsddac.lib`             |
| STA tool              | OpenSTA 2.3.0                     |

## PVT Corners Analysed

A total of 13 PVT corners were analysed:

1. tt_025C_1v80
2. ff_100C_1v65
3. ff_100C_1v95
4. ff_n40C_1v56
5. ff_n40C_1v65
6. ff_n40C_1v76
7. ss_100C_1v40
8. ss_100C_1v60
9. ss_n40C_1v28
10. ss_n40C_1v35
11. ss_n40C_1v40
12. ss_n40C_1v44
13. ss_n40C_1v76

## Reference SDC

The reference constraint file is `output/sta/reference.sdc`.

```tcl
set_units -time ns
create_clock [get_pins {pll/CLK}] -name clk -period 10.00
```

No clock uncertainty was applied in this baseline analysis.

## STA Execution

OpenSTA was executed inside the Docker environment containing OpenSTA 2.3.0.

The TCL script `output/sta/run_reference_sta.tcl` performs the following operations:

1. Reads the Sky130 HD standard-cell timing library.
2. Reads the PLL and DAC timing libraries.
3. Reads the synthesized VSDBabySoC netlist.
4. Links the top-level design.
5. Reads the reference SDC.
6. Checks the design constraints.
7. Reports maximum-delay (setup) and minimum-delay (hold) paths.
8. Reports worst slack (WNS) and total negative slack (TNS).

Command used for an individual corner:

```bash
sta -exit output/sta/run_reference_sta.tcl \
2>&1 | tee output/sta/pvt_results/ff_n40C_1v56.log
```

For the remaining corners, the standard-cell library corner was changed and the same STA procedure was executed.

## 13-Corner Reference STA Results
The detailed setup and hold results for all 13 PVT corners are documented in the results table.

| S.No | PVT Corner | Setup Slack (ns) | Hold Slack (ns) | WNS (ns) | TNS (ns) |
|---:|---|---:|---:|---:|---:|
| 1 | tt_025C_1v80 | -0.70 | +0.32 | -0.70 | -174.17 |
| 2 | ff_100C_1v65 | +0.78 | +0.25 | 0.00 | 0.00 |
| 3 | ff_100C_1v95 | +2.30 | +0.20 | 0.00 | 0.00 |
| 4 | ff_n40C_1v56 | -0.73 | +0.30 | -0.73 | -180.33 |
| 5 | ff_n40C_1v65 | +0.37 | +0.26 | 0.00 | 0.00 |
| 6 | ff_n40C_1v76 | +1.31 | +0.23 | 0.00 | 0.00 |
| 7 | ss_100C_1v40 | -16.05 | +0.91 | -16.05 | -9505.30 |
| 8 | ss_100C_1v60 | -8.70 | +0.65 | -8.70 | -4079.73 |
| 9 | ss_n40C_1v28 | **-56.12** | +1.84 | **-56.12** | **-40763.79** |
| 10 | ss_n40C_1v35 | -35.70 | +1.36 | -35.70 | -26333.94 |
| 11 | ss_n40C_1v40 | -26.87 | +1.13 | -26.87 | -19820.87 |
| 12 | ss_n40C_1v44 | -22.19 | +1.00 | -22.19 | -16109.90 |
| 13 | ss_n40C_1v76 | -6.27 | +0.51 | -6.27 | -2940.31 |

<img width="933" height="737" alt="image" src="https://github.com/user-attachments/assets/5f09b98e-79e0-465d-8d0b-5b05e8cb1539" />


### Key Observations

- Worst setup slack: **-56.12 ns** at `ss_n40C_1v28`.
- Best setup slack: **+2.30 ns** at `ff_100C_1v95`.
- Minimum positive hold slack: **+0.20 ns** at `ff_100C_1v95`.
- Setup violations: **7 out of 13 corners**.
- Hold violations: **0 out of 13 corners**.

## Worst Setup Corner Analysis

The worst setup timing was observed at:

**Corner:** `ss_n40C_1v28`

| Parameter          |       Result |
| ------------------ | -----------: |
| Startpoint         |     `_9426_` |
| Endpoint           |     `_9713_` |
| Data arrival time  |     64.26 ns |
| Data required time |      8.15 ns |
| Setup slack        |    -56.12 ns |
| WNS                |    -56.12 ns |
| TNS                | -40763.79 ns |

The critical path contains multiple combinational logic stages, including NOR, NAND, inverter, and complex gates.

## Conclusion

Reference STA was successfully performed on the synthesized VSDBabySoC netlist across all 13 PVT corners. The results identify `ss_n40C_1v28` as the worst setup corner and establish a baseline for comparison with the subsequent custom-constraint STA analysis.

## Output Files

* `output/sta/reference.sdc`
* `output/sta/run_reference_sta.tcl`
* `output/sta/pvt_results/` – 13 corner-wise STA log files

# Step 3: Manual STA Prediction

## Objective

Manually predict the effect of setup and hold clock uncertainty on timing slack before performing custom-constrained STA.

## Clock Uncertainty

* Setup uncertainty: 0.10 ns
* Hold uncertainty: 0.08 ns
* Focus corner: `ff_n40C_1v56`

## Manual Prediction Formulas

### Setup Slack

Predicted Setup Slack = Reference Setup Slack − Setup Uncertainty

### Hold Slack

Predicted Hold Slack = Reference Hold Slack − Hold Uncertainty

## Prediction Calculations

For the focus corner `ff_n40C_1v56`:

* Reference setup slack = -0.73 ns
* Predicted setup slack = -0.73 − 0.10 = **-0.83 ns**
* Reference hold slack = +0.30 ns
* Predicted hold slack = 0.30 − 0.08 = **+0.22 ns**

## Prediction Calculations Hand Written 

![Setup and Hold Slack Prediction Calculations](images/day3_prediction_calculations.png)

## Reference vs Predicted Setup Slack Across 13 PVT Corners

| S.No | PVT Corner     | Reference Setup Slack (ns) | Predicted Setup Slack (ns) |
| ---: | -------------- | -------------------------: | -------------------------: |
|    1 | `tt_025C_1v80` |                      -0.70 |                      -0.80 |
|    2 | `ff_100C_1v65` |                      +0.78 |                      -0.68 |
|    3 | `ff_100C_1v95` |                      +2.30 |                      +2.20 |
|    4 | `ff_n40C_1v56` |                      -0.73 |                      -0.83 |
|    5 | `ff_n40C_1v65` |                      +0.37 |                      -0.27 |
|    6 | `ff_n40C_1v76` |                      +1.31 |                      +1.21 |
|    7 | `ss_100C_1v40` |                     -16.05 |                     -16.15 |
|    8 | `ss_100C_1v60` |                      -8.70 |                      -8.80 |
|    9 | `ss_n40C_1v28` |                     -56.12 |                     -56.22 |
|   10 | `ss_n40C_1v35` |                     -35.70 |                     -35.80 |
|   11 | `ss_n40C_1v40` |                     -26.87 |                     -26.97 |
|   12 | `ss_n40C_1v44` |                     -22.19 |                     -22.29 |
|   13 | `ss_n40C_1v76` |                      -6.27 |                      -6.37 |

## Setup Slack vs PVT Corner

![Reference vs Predicted Setup Slack Across 13 PVT Corners](images/setup_slack_vs_pvt.png)

## Observations

* Best reference setup slack: +3.44 ns at `ff_100C_1v95`.
* Worst reference setup slack: -57.57 ns at `ss_n40C_1v28`.
* Setup uncertainty reduces predicted setup slack by 0.10 ns.
* Hold uncertainty reduces predicted hold slack by 0.08 ns.
* The predicted values will be verified against actual STA results in the next step.

## Conclusion

Manual timing prediction provides an estimate of the impact of clock uncertainty on setup and hold timing. These predicted values serve as a reference for comparison with custom-constrained OpenSTA results.

