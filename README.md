# VSDBabySoC – GLS and Multi-Corner STA Analysis

## Index

* [Task Configuration](#task-configuration)
* [Step 1 – Pre-Synthesis and Post-Synthesis Simulation](#step-1--pre-synthesis-and-post-synthesis-simulation)
* [Step 2: 13-Corner Reference Static Timing Analysis (STA)](#step-2-13-corner-reference-static-timing-analysis-sta)
* [Step 3: Manual STA Prediction](#step-3-manual-sta-prediction)
* [Step 4: Custom STA – With Clock Uncertainty](#step-4-custom-sta--with-clock-uncertainty)
* [Step 5: Deep Dive – Setup and Hold Timing Analysis](#step-5-deep-dive-setup-and-hold-timing-analysis)
* [Step 6: Think and Answer – PVT Corner Comparison](#step-6-think-and-answer-pvt-corner-comparison)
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

![Setup and Hold Slack Prediction Calculations](images/day3_prediction_calculations.jpeg)

## Reference vs Predicted Setup Slack Across 13 PVT Corners

| S.No | PVT Corner     | Reference Setup Slack (ns) | Predicted Setup Slack (ns) |
| ---: | -------------- | -------------------------: | -------------------------: |
|    1 | `tt_025C_1v80` |                      -0.70 |                      -0.80 |
|    2 | `ff_100C_1v65` |                      +0.78 |                      +0.68 |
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

![Reference vs Predicted Setup Slack Across 13 PVT Corners](images/setup_slack_vs_pvt.jpeg)

## Observations

* Best reference setup slack: +2.30 ns at `ff_100C_1v95`.
* Worst reference setup slack: -56.12 ns at `ss_n40C_1v28`.
* Setup uncertainty reduces predicted setup slack by 0.10 ns.
* Hold uncertainty reduces predicted hold slack by 0.08 ns.

# Step 4: Custom STA – With Clock Uncertainty

## Objective

Perform Static Timing Analysis (STA) on VSDBabySoC using custom clock constraints with setup and hold uncertainty. Run the analysis across all 13 PVT corners and compare the results against the reference STA performed without uncertainty.

## 1. Timing Constraints

| Parameter | Value |
|---|---:|
| Clock pin | `pll/CLK` |
| Clock period | 10.00 ns |
| Setup uncertainty | 0.10 ns |
| Hold uncertainty | 0.08 ns |
| Focus corner | `ff_n40C_1v56` |
| Number of PVT corners | 13 |

## 2. Custom SDC File

**File:** `constraints/custom.sdc`

```tcl
set_units -time ns

# Clock constraint
create_clock [get_pins {pll/CLK}] -name clk -period 10.00

# Clock uncertainty
set_clock_uncertainty -setup 0.10 [get_clocks clk]
set_clock_uncertainty -hold 0.08 [get_clocks clk]
```

The custom SDC applies:
- 0.10 ns setup uncertainty.
- 0.08 ns hold uncertainty.

## 3. STA Execution

OpenSTA was used to analyse the synthesized VSDBabySoC netlist across all 13 PVT corners.

The standard-cell timing library was changed for each corner, while the synthesized netlist, PLL/DAC timing libraries and custom SDC constraints remained the same.

### Execution command

```bash
sta -exit output/sta/run_custom_sta.tcl \
> output/sta/custom_results/${corner}.log 2>&1
```


## 4. Reference vs Custom STA Results

The following tables compare the reference STA results without clock uncertainty against the custom STA results with setup uncertainty of 0.10 ns and hold uncertainty of 0.08 ns.

### 4.1 Worst Setup Slack vs PVT Corner

| PVT Corner | Without Uncertainty (ns) | With Uncertainty (ns) |
|---|---:|---:|
| `tt_025C_1v80` | -0.70 | -0.80 |
| `ff_100C_1v65` | +0.78 | +0.68 |
| `ff_100C_1v95` | +2.30 | +2.20 |
| `ff_n40C_1v56` | -0.73 | -0.83 |
| `ff_n40C_1v65` | +0.37 | +0.27 |
| `ff_n40C_1v76` | +1.31 | +1.21 |
| `ss_100C_1v40` | -16.05 | -16.15 |
| `ss_100C_1v60` | -8.70 | -8.80 |
| `ss_n40C_1v28` | -56.12 | -56.22 |
| `ss_n40C_1v35` | -35.70 | -35.80 |
| `ss_n40C_1v40` | -26.87 | -26.97 |
| `ss_n40C_1v44` | -22.19 | -22.29 |
| `ss_n40C_1v76` | -6.27 | -6.37 |

### Graph 1: Worst Setup Slack vs PVT Corner

![Worst Setup Slack vs PVT Corner](images/worst_setup_slack_vs_pvt_corner.png)

### 4.2 Worst Hold Slack vs PVT Corner

| PVT Corner | Without Uncertainty (ns) | With Uncertainty (ns) |
|---|---:|---:|
| `tt_025C_1v80` | +0.32 | +0.24 |
| `ff_100C_1v65` | +0.25 | +0.17 |
| `ff_100C_1v95` | +0.20 | +0.12 |
| `ff_n40C_1v56` | +0.30 | +0.22 |
| `ff_n40C_1v65` | +0.26 | +0.18 |
| `ff_n40C_1v76` | +0.23 | +0.15 |
| `ss_100C_1v40` | +0.91 | +0.83 |
| `ss_100C_1v60` | +0.65 | +0.57 |
| `ss_n40C_1v28` | +1.84 | +1.76 |
| `ss_n40C_1v35` | +1.36 | +1.28 |
| `ss_n40C_1v40` | +1.13 | +1.05 |
| `ss_n40C_1v44` | +1.00 | +0.92 |
| `ss_n40C_1v76` | +0.51 | +0.43 |

### Graph 2: Worst Hold Slack vs PVT Corner

![Worst Hold Slack vs PVT Corner](images/worst_hold_slack_vs_pvt_corner.png)


### 4.3 Worst Negative Slack (WNS) vs PVT Corner

| PVT Corner | Without Uncertainty (ns) | With Uncertainty (ns) |
|---|---:|---:|
| `tt_025C_1v80` | -0.70 | -0.80 |
| `ff_100C_1v65` | 0.00 | 0.00 |
| `ff_100C_1v95` | 0.00 | 0.00 |
| `ff_n40C_1v56` | -0.73 | -0.83 |
| `ff_n40C_1v65` | 0.00 | 0.00 |
| `ff_n40C_1v76` | 0.00 | 0.00 |
| `ss_100C_1v40` | -16.05 | -16.15 |
| `ss_100C_1v60` | -8.70 | -8.80 |
| `ss_n40C_1v28` | -56.12 | -56.22 |
| `ss_n40C_1v35` | -35.70 | -35.80 |
| `ss_n40C_1v40` | -26.87 | -26.97 |
| `ss_n40C_1v44` | -22.19 | -22.29 |
| `ss_n40C_1v76` | -6.27 | -6.37 |

### Graph 3: WNS vs PVT Corner

![WNS vs PVT Corner](images/wns_vs_pvt_corner.png)

### 4.4 Total Negative Slack (TNS) vs PVT Corner

| PVT Corner | Without Uncertainty (ns) | With Uncertainty (ns) |
|---|---:|---:|
| `tt_025C_1v80` | -174.17 | -199.57 |
| `ff_100C_1v65` | 0.00 | 0.00 |
| `ff_100C_1v95` | 0.00 | 0.00 |
| `ff_n40C_1v56` | -180.33 | -205.73 |
| `ff_n40C_1v65` | 0.00 | 0.00 |
| `ff_n40C_1v76` | 0.00 | 0.00 |
| `ss_100C_1v40` | -9505.30 | -9599.30 |
| `ss_100C_1v60` | -4079.73 | -4148.98 |
| `ss_n40C_1v28` | -40763.79 | -40864.43 |
| `ss_n40C_1v35` | -26333.94 | -26431.27 |
| `ss_n40C_1v40` | -19820.87 | -19918.19 |
| `ss_n40C_1v44` | -16109.90 | -16207.22 |
| `ss_n40C_1v76` | -2940.31 | -3007.00 |

### Graph 4: TNS vs PVT Corner

![TNS vs PVT Corner](images/tns_vs_pvt_corner.jpeg)

## 5. Graphical Comparison

All four graphs compare reference STA without uncertainty against custom STA with uncertainty.

- Blue line: Without uncertainty.
- Orange line: With uncertainty.
- X-axis: PVT corners.
- Y-axis: Timing (ns).

## 6. Key Observations

- All 13 corners have positive hold slack.
- Seven corners show setup timing violations.
- Setup slack decreases by 0.10 ns across all corners.
- Hold slack decreases by 0.08 ns across all corners.
- WNS becomes more negative at corners with setup violations.
- TNS also becomes more negative after applying uncertainty.

## 7. Focus Corner Analysis – ff_n40C_1v56

| Metric | Without Uncertainty | With Uncertainty |
|---|---:|---:|
| Worst Setup Slack (ns) | -0.73 | -0.83 |
| Worst Hold Slack (ns) | +0.30 | +0.22 |
| WNS (ns) | -0.73 | -0.83 |
| TNS (ns) | -180.33 | -205.73 |

## 8. Conclusion

Custom STA was successfully performed on the synthesized VSDBabySoC design across all 13 PVT corners using OpenSTA.

The addition of setup and hold clock uncertainty reduced the corresponding timing margins. The comparison of setup slack, hold slack, WNS and TNS demonstrates the impact of clock uncertainty on timing analysis across different process, voltage and temperature conditions.

The `ss_n40C_1v28` corner remains the worst setup corner, while `ff_100C_1v95` has the smallest positive hold margin in the custom STA results.

# Step 5 – Deep Dive: Setup and Hold Timing Analysis

## Objective

Perform a detailed timing-path analysis for the `ff_n40C_1v56` PVT corner using OpenSTA.

The objective is to identify the worst setup and hold paths, examine the cell-by-cell delay contributions, calculate timing slack, and manually draw both timing paths.

## 1. Analysis Configuration

| Parameter         | Value                               |
| ----------------- | ----------------------------------- |
| Design            | VSDBabySoC                          |
| Timing tool       | OpenSTA 2.3.0                       |
| PVT corner        | `ff_n40C_1v56`                      |
| Clock             | `pll/CLK`                           |
| Clock period      | 10.00 ns                            |
| Setup uncertainty | 0.10 ns                             |
| Hold uncertainty  | 0.08 ns                             |
| Timing library    | `sky130_fd_sc_hd__ff_n40C_1v56.lib` |

The synthesized netlist and custom SDC constraints from Step 4 were used.

## 2. OpenSTA Commands

### Worst Setup Path – Maximum Delay

```tcl
report_checks -path_delay max -fields {slew cap input_pins fanout}
```

### Worst Hold Path – Minimum Delay

```tcl
report_checks -path_delay min -fields {slew cap input_pins fanout}
```

## 3. Worst Setup Path Analysis

**Path Type:** Maximum delay

| Parameter          | Value        |
| ------------------ | ------------ |
| Startpoint         | `_9532_`     |
| Endpoint           | `_10513_`    |
| Path Group         | `clk`        |
| Data Arrival Time  | 10.53 ns     |
| Data Required Time | 9.71 ns      |
| Setup Slack        | **-0.83 ns** |
| Status             | VIOLATED     |

### Cell-by-cell delay breakdown

| Cell                | Cell Type                | Incremental Delay (ns) |
| ------------------- | ------------------------ | ---------------------: |
| `_9532_`            | D Flip-Flop (clock-to-Q) |                   4.91 |
| `_8103_`            | Inverter                 |                   5.07 |
| `_9334_`            | O21AI                    |                   0.49 |
| `_9335_`            | A21OI                    |                   0.05 |
| **Total (rounded)** |                          |              **10.52** |

The reported total data arrival time is 10.53 ns. The small difference is due to rounding of the displayed incremental delays.

### Setup Slack Calculation

Data arrival time:

$$
T_{arrival}=4.91+5.07+0.49+0.05
$$

$$
T_{arrival}\approx10.53\ ns
$$

Data required time:

$$
T_{required}=T_{clock}-T_{uncertainty}-T_{setup}
$$

$$
=10.00-0.10-0.19
$$

$$
T_{required}=9.71\ ns
$$

Setup slack:

$$
Slack=T_{required}-T_{arrival}
$$

$$
=9.71-10.53
$$

$$
\boxed{Slack=-0.83\ ns}
$$

**Observation:** The setup path violates timing by 0.83 ns. The inverter `_8103_` contributes the largest incremental delay of 5.07 ns in this path.

### Setup Path – Terminal Output

![Worst Setup Path Terminal Output](images/setup_output.png)

### Setup Path – Handwritten Diagram and Calculation

![Worst Setup Path Handwritten Notes](images/setup_handwritten.jpeg)

## 4. Worst Hold Path Analysis

**Path Type:** Minimum delay

| Parameter          | Value        |
| ------------------ | ------------ |
| Startpoint         | `_9404_`     |
| Endpoint           | `_9414_`     |
| Path Group         | `clk`        |
| Data Arrival Time  | 0.27 ns      |
| Data Required Time | 0.05 ns      |
| Hold Slack         | **+0.22 ns** |
| Status             | MET          |

### Cell-by-cell delay breakdown

| Path Element | Description              | Delay (ns) |
| ------------ | ------------------------ | ---------: |
| `_9404_`     | D Flip-Flop (clock-to-Q) |       0.26 |
| Direct net   | Net delay (rounded)      |       0.01 |
| **Total**    | Data arrival time        |   **0.27** |

There are no intermediate combinational cells in the reported hold path.

### Hold Slack Calculation

Data arrival time:

$$
T_{arrival}=0.26+0.01
$$

$$
T_{arrival}=0.27\ ns
$$

Data required time:

$$
T_{required}=T_{uncertainty}-T_{hold}
$$

$$
=0.08-0.03
$$

$$
T_{required}=0.05\ ns
$$

Hold slack:

$$
Slack=T_{arrival}-T_{required}
$$

$$
=0.27-0.05
$$

$$
\boxed{Slack=+0.22\ ns}
$$

**Observation:** The hold path meets timing with a positive slack of 0.22 ns.

### Hold Path – Terminal Output

![Worst Hold Path Terminal Output](images/hold_output.png)

### Hold Path – Handwritten Diagram and Calculation

![Worst Hold Path Handwritten Notes](images/hold_handwritten.jpeg)

## 5. Final Comparison

| Parameter     | Worst Setup Path | Worst Hold Path |
| ------------- | ---------------: | --------------: |
| Path Type     |          Maximum |         Minimum |
| Startpoint    |         `_9532_` |        `_9404_` |
| Endpoint      |        `_10513_` |        `_9414_` |
| Data Arrival  |         10.53 ns |         0.27 ns |
| Data Required |          9.71 ns |         0.05 ns |
| Slack         |         -0.83 ns |        +0.22 ns |
| Timing Status |         VIOLATED |             MET |

## 6. Conclusion

Detailed setup and hold timing analysis was performed for the `ff_n40C_1v56` corner using OpenSTA.

The worst setup path was identified between flip-flops `_9532_` and `_10513_`, with a negative slack of 0.83 ns. The path contains an inverter, an O21AI gate and an A21OI gate.

The worst hold path was identified between flip-flops `_9404_` and `_9414_`, with a positive slack of 0.22 ns and no intermediate combinational cells.

This analysis helped understand the difference between maximum-delay setup analysis and minimum-delay hold analysis, along with cell-level timing contributions and slack calculations.

# Step 6 – Think and Answer: PVT Corner Comparison

## Objective

Compare the worst setup timing path at two PVT corners:

* Typical corner: `tt_025C_1v80`
* Focus corner: `ff_n40C_1v56`

The objective is to check whether the critical path has the same startpoint and endpoint and understand how PVT variations affect timing.

## 1. Analysis Configuration

| Parameter         | Value          |
| ----------------- | -------------- |
| Design            | VSDBabySoC     |
| Timing Tool       | OpenSTA 2.3.0  |
| Clock Period      | 10.00 ns       |
| Setup Uncertainty | 0.10 ns        |
| Hold Uncertainty  | 0.08 ns        |
| Typical Corner    | `tt_025C_1v80` |
| Focus Corner      | `ff_n40C_1v56` |

The same synthesized netlist and custom SDC constraints from Step 4 were used. Only the standard-cell timing library was changed.

## 2. Worst Setup Path Comparison

The following table compares the worst setup paths obtained from both PVT corners.

![PVT Corner Comparison Table](images/pvt_corner_comparison.jpeg)

## Ubuntu Output
<img width="842" height="733" alt="step 6" src="https://github.com/user-attachments/assets/9a150b58-dd4d-411f-9a54-8e92d3531778" />


### Key Results

| Parameter          |                    tt_025C_1v80 |                    ff_n40C_1v56 |
| ------------------ | ------------------------------: | ------------------------------: |
| Startpoint         |                        `_9532_` |                        `_9532_` |
| Endpoint           |                       `_10513_` |                       `_10513_` |
| Cell Sequence      | DFF → INV → O21AI → A21OI → DFF | DFF → INV → O21AI → A21OI → DFF |
| Data Arrival Time  |                        10.53 ns |                        10.53 ns |
| Data Required Time |                         9.73 ns |                         9.71 ns |
| Worst Setup Slack  |                    **-0.80 ns** |                    **-0.83 ns** |
| Timing Status      |                        Violated |                        Violated |

## 3. Observations

1. Both PVT corners have the same startpoint (`_9532_`) and endpoint (`_10513_`).
2. The critical path follows the same sequence of standard cells in both corners.
3. Individual cell delays differ because process, voltage and temperature conditions affect cell propagation delays.
4. The setup slack is -0.80 ns at the typical corner and -0.83 ns at the focus corner.

## 4. Why Can the Critical Path Move Between PVT Corners?

Different PVT conditions affect standard-cell delays differently.

* Process variations change transistor characteristics and drive strength.
* Supply voltage affects switching speed.
* Temperature influences transistor performance and propagation delay.

Since different logic paths contain different cells, their delays may change by different amounts across PVT corners. Consequently, a different path can become the critical path at another corner, even though the synthesized netlist remains unchanged.

### Four-Digit Setup and Hold Timing Reports

The custom STA analysis was performed with the following clock constraints:

* Clock period: 10.00 ns
* Setup uncertainty: 0.10 ns
* Hold uncertainty: 0.08 ns
* Focus corner: `ff_n40C_1v56`

The OpenSTA `-digits 4` option was used to display timing values with four decimal places.

**Maximum Delay Report – Setup Analysis**

The worst setup path starts at `_9532_` and ends at `_10513_`. The inverter `_8103_` (`sky130_fd_sc_hd__clkinv_1`) contributes a delay of 5.0691 ns.

| Parameter          | Value (ns) |
| ------------------ | ---------: |
| Data arrival time  |    10.5349 |
| Data required time |     9.7092 |
| Worst setup slack  |    -0.8257 |
| WNS                |    -0.8257 |
| TNS                |  -205.7342 |

![Custom STA Maximum Delay Report](images/custom_sta_max_4digit.png)

**Minimum Delay Report – Hold Analysis**

The worst hold path starts at `_9404_` and ends at `_9414_`.

| Parameter          | Value (ns) |
| ------------------ | ---------: |
| Data arrival time  |     0.2680 |
| Data required time |     0.0501 |
| Worst hold slack   |    +0.2179 |

![Custom STA Minimum Delay Report](images/custom_sta_min_4digit.png)

**Observation**

The maximum-delay report shows a setup violation with a worst slack of -0.8257 ns. The minimum-delay report shows that the hold requirement is met, with a positive slack of 0.2179 ns.

These four-decimal reports provide the precise setup and hold timing results for the custom SDC with clock uncertainties.

---

## Step 5 – High-Fanout Inverter Analysis

The worst setup path contains inverter `_8103_`, a `sky130_fd_sc_hd__clkinv_1` standard cell.

The maximum-delay report provides the following values:

| Parameter               |                       Value |
| ----------------------- | --------------------------: |
| Inverter instance       |                    `_8103_` |
| Cell type               | `sky130_fd_sc_hd__clkinv_1` |
| Inverter delay          |                   5.0671 ns |
| Output load capacitance |                   0.4394 pF |
| Fanout                  |                   255 loads |

The fanout value of 255 was identified in the earlier Task 17 analysis for the same net.

**Maximum-Delay Report – Slew, Capacitance, Delay and Time**

![Maximum Delay Report Showing Inverter Load and Delay](images/max_delay_fanout_load.png)

### Explanation

The inverter `_8103_` drives a high-fanout net connected to 255 loads. The accumulated output load capacitance is 0.4394 pF.

This capacitive load affects the inverter's output transition and propagation delay. The inverter contributes 5.0671 ns to the worst setup path, making it the largest individual delay contribution in the reported path.

Thus, the fanout of 255 and output load of 0.4394 pF provide a numerical explanation of the high-fanout delay observed in Task 17.


## 5. Conclusion

The worst setup path at `tt_025C_1v80` and `ff_n40C_1v56` has the same startpoint (`_9532_`) and endpoint (`_10513_`). However, individual cell delays and setup slack differ due to PVT variations. The setup slack is -0.80 ns at the typical corner and -0.83 ns at the focus corner.

This comparison demonstrates how process, voltage and temperature variations influence cell delays and can cause the critical path to change across different PVT corners.

