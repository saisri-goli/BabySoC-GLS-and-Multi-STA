# VSDBabySoC - Custom STA
# Clock period: 10 ns
# Setup uncertainty: 0.10 ns
# Hold uncertainty: 0.08 ns

set lib_dir "/pdk/lib"

# Read standard-cell library
read_liberty "$lib_dir/sky130_fd_sc_hd__ff_n40C_1v56.lib"

# Read PLL and DAC timing libraries
read_liberty "src/lib/avsdpll.lib"
read_liberty "src/lib/avsddac.lib"

# Read synthesized netlist
read_verilog "output/synth/vsdbabysoc.synth.v"

# Link design
link_design vsdbabysoc

# Read custom SDC
read_sdc "output/sta/custom.sdc"

# Check constraints
check_setup -verbose

# Setup timing
report_checks -path_delay max

# Hold timing
report_checks -path_delay min

# Worst slack
report_worst_slack -max
report_worst_slack -min

# WNS and TNS
report_wns
report_tns
