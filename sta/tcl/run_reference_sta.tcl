
# ==========================================
# VSDBabySoC - Reference STA
# Focus corner: ff_n40C_1v56
# Clock period: 10 ns
# No clock uncertainty
# ==========================================

set lib_dir "/pdk/lib"

# Read standard-cell library
read_liberty "$lib_dir/sky130_fd_sc_hd__ff_n40C_1v56.lib"

# Read PLL and DAC timing libraries
read_liberty "src/lib/avsdpll.lib"
read_liberty "src/lib/avsddac.lib"

# Read synthesized netlist
read_verilog "output/synth/vsdbabysoc.synth.v"

# Link top-level design
link_design vsdbabysoc

# Read reference constraints
read_sdc "output/sta/reference.sdc"

# Check design and constraints
check_setup -verbose

# Setup timing analysis
report_checks -path_delay max

# Hold timing analysis
report_checks -path_delay min

# Worst slack
report_worst_slack -max
report_worst_slack -min

# WNS and TNS
report_wns
report_tns
