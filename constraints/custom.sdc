set_units -time ns

# Clock constraint
create_clock [get_pins {pll/CLK}] -name clk -period 10.00

# Clock uncertainty
set_clock_uncertainty -setup 0.10 [get_clocks clk]
set_clock_uncertainty -hold 0.08 [get_clocks clk]
