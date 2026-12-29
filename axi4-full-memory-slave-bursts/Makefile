# Usage:  make sim     -> self-checking testbench, Icarus Verilog (8 configurations, about 4 minutes)
#         make quick   -> only the default configuration (10 seconds)
#         make lint    -> Verilator lint, 8 configurations
#         make synth   -> Yosys generic synthesis of the control logic (the memory is a macro)
#         make fpga    -> everything in Xilinx 7-series cells, with block RAM
#         make bugs    -> inject deliberate bugs, each must be caught
#         make formal  -> proofs with Z3 (pip install z3-solver)
#         make cocotb  -> check against other people's AXI master (pip install cocotb cocotbext-axi)
#         make perf    -> speed table
#         make png     -> redraw docs/waveform.png
#         make wave    -> open waveform in GTKWave
#         make clean
TOP     = axi4_mem_slave
TB      = tb_axi4_mem_slave
RTL     = $(wildcard rtl/*.v)
WARN    = -Wall -Wno-timescale -Wno-sensitivity-entire-array
SHELL   = /bin/bash -o pipefail
export PYTHONDONTWRITEBYTECODE = 1

all: sim lint synth

sim/%.vvp: tb/%.v tb/axi_env.v $(RTL)
	@mkdir -p sim
	iverilog -g2012 $(WARN) -s $* -o $@ $^

sim: sim/$(TB).vvp
	vvp $< | tee sim/sim.log
	@grep -q "ALL TESTS PASSED" sim/sim.log

quick: sim/$(TB).vvp
	vvp $< +only=0

perf: sim/tb_perf.vvp
	vvp $< | tee sim/perf.log

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

formal:
	bash tools/formal.sh | tee sim/formal.log

cocotb:
	python3 tools/run_cocotb.py 2>/dev/null | grep -E "^cocotbext|^COCOTB" | tee sim/cocotb.log

# The same settings as in tb/tb_axi4_mem_slave.v
lint:
	set -e; for g in "" "-GDATA_W=32 -GMEM_AW=12 -GOUT_REG=1 -GQ_AW=1" "-GDATA_W=8 -GMEM_AW=12 -GID_W=2 -GEX_N=1 -GQ_AW=1" \
	  "-GDATA_W=16 -GMEM_AW=13 -GID_W=3 -GEX_N=3 -GQ_AW=3 -GADDR_W=20" "-GDATA_W=128 -GID_W=6 -GEX_N=4 -GOUT_REG=1 -GADDR_W=40" \
	  "-GDATA_W=256 -GMEM_AW=13 -GEX_N=0" "-GDATA_W=512 -GEX_N=1 -GOUT_REG=1 -GQ_AW=4" "-GDATA_W=1024 -GID_W=3 -GADDR_W=15"; do \
	  verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL $$g --top-module $(TOP) $(RTL); done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog -sv $(RTL); hierarchy -top $(TOP); blackbox *sdp_ram; \
	  synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF|sdp_ram" synth/yosys.log | tail -8

fpga:
	@mkdir -p synth
	yosys -q -p "read_verilog -sv $(RTL); synth_xilinx -flatten -top $(TOP); tee -o synth/fpga.log stat"

png: sim/tb_wave.vvp
	vvp $<
	python3 tools/vcd2png.py sim/axi4_mem_slave.vcd docs/waveform.png 10480 10725 clk arvalid arid araddr arburst arlock rvalid rid rdata \
	  rresp rlast reserved awvalid awid awaddr awlock wvalid wdata bvalid bid bresp

wave:
	gtkwave sim/*.vcd &

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v

.PHONY: all sim quick perf bugs formal cocotb lint synth fpga png wave clean
