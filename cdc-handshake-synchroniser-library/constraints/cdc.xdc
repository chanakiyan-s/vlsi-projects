# Example constraints for cdc_lib_top, Vivado syntax. Written for reading and learning:
# no vendor tool was available for this project, so this file has not been run.
# Numbers: s_clk 100 MHz (10 ns), d_clk 80 MHz (12.5 ns), STAGES = 2.
create_clock -name s_clk -period 10.0 [get_ports s_clk]
create_clock -name d_clk -period 12.5 [get_ports d_clk]

# 1. Data held by a handshake. Simulation shows that STAGES periods of the capturing
#    clock are allowed (experiment L6). One period is the usual, safer budget.
set_max_delay -datapath_only 12.5 -from [get_cells u_hs4/hold_reg*]        -to [get_cells u_hs4/d_data_reg*]
set_max_delay -datapath_only 12.5 -from [get_cells u_hs2/hold_reg*]        -to [get_cells u_hs2/d_data_reg*]
set_max_delay -datapath_only 12.5 -from [get_cells u_fifo2/slot*_reg*]     -to [get_cells u_fifo2/d_data_reg*]

# 2. Gray buses. The skew between the bits must stay below one period of the clock
#    that LAUNCHES them.
set_max_delay -datapath_only 10.0 -from [get_cells u_gray/g_reg*]   -to [get_cells u_gray/u_sync/meta_reg*]
set_max_delay -datapath_only 10.0 -from [get_cells u_event/sg_reg*] -to [get_cells u_event/u_sg/meta_reg*]
set_max_delay -datapath_only 12.5 -from [get_cells u_event/dg_reg*] -to [get_cells u_event/u_dg/meta_reg*]
set_max_delay -datapath_only 10.0 -from [get_cells u_fifo2/wg_reg*] -to [get_cells u_fifo2/u_wg/meta_reg*]
set_max_delay -datapath_only 12.5 -from [get_cells u_fifo2/rg_reg*] -to [get_cells u_fifo2/u_rg/meta_reg*]
set_bus_skew 10.0 -from [get_cells u_gray/g_reg*] -to [get_cells u_gray/u_sync/meta_reg*]

# 3. Single-bit synchronisers and asynchronous resets need no timing check.
set_false_path -to [get_cells {u_level/meta_reg* u_pulse/u_sync/meta_reg* u_pulse_fb/u_*/meta_reg* u_hs*/u_req/meta_reg* u_hs*/u_ack/meta_reg*}]
set_false_path -to [get_pins {u_rst/u_*/r_reg*/CLR}]

# Do not use "set_clock_groups -asynchronous" here: it overrides every set_max_delay above.
