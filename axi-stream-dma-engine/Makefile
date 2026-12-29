# Usage:  make sim     -> self-checking testbench, Icarus Verilog (8 configurations, some minutes)
#         make quick   -> only the default configuration
#         make lint    -> Verilator lint, 8 configurations
#         make synth   -> Yosys generic synthesis of the default design
#         make fpga    -> the same design in Xilinx 7-series cells
#         make bugs    -> inject deliberate bugs, the testbench must catch each
#         make perf    -> speed for different latencies, bursts and packet sizes
#         make formal  -> proof that the read buffer can't overflow (needs Z3: pip install z3-solver)
#         make cocotb  -> check against other people's AXI models (pip install cocotb cocotbext-axi)
#         make png     -> redraw docs/waveform.png
#         make wave    -> open waveform in GTKWave
#         make clean
TOP     = axi_dma
TB      = tb_axi_dma
RTL     = $(wildcard rtl/*.v)
ENV     = tb/axi_mem.v tb/axi_checker.v tb/dma_env.v
WARN    = -Wall -Wno-timescale -Wno-sensitivity-entire-array
SHELL   = /bin/bash -o pipefail
export PYTHONDONTWRITEBYTECODE = 1

all: sim lint synth

sim/$(TB).vvp: $(RTL) $(ENV) tb/$(TB).v
	@mkdir -p sim
	iverilog -g2012 $(WARN) -s $(TB) -o $@ $^

sim: sim/$(TB).vvp
	vvp $< | tee sim/sim.log
	@grep -q "ALL TESTS PASSED" sim/sim.log

quick: sim/$(TB).vvp
	vvp $< +only=0

perf:
	@mkdir -p sim
	iverilog -g2012 $(WARN) -s tb_perf -o sim/tb_perf.vvp $(RTL) $(ENV) tb/tb_perf.v
	vvp sim/tb_perf.vvp | tee sim/perf.log

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

formal:
	bash tools/formal.sh | tee sim/formal.log

cocotb:
	python3 tools/run_cocotb.py 2>/dev/null | grep -E "^cocotbext|^COCOTB" | tee sim/cocotb.log

# The same settings as in tb/tb_axi_dma.v
lint:
	set -e; for g in "" "-GDATA_W=32 -GFIFO_AW=5 -GMAX_OUT=2 -GQ_AW=1 -GLEN_W=16" "-GDATA_W=128 -GMAX_BURST=32 -GQ_AW=3" \
	  "-GDATA_W=32 -GMAX_BURST=256 -GFIFO_AW=9 -GMAX_OUT=3 -GLEN_W=20" "-GMAX_BURST=1 -GFIFO_AW=2 -GMAX_OUT=1" \
	  "-GMAX_BURST=8 -GFIFO_AW=3 -GMAX_OUT=8 -GQ_AW=4 -GLEN_W=16" "-GDATA_W=256 -GFIFO_AW=5 -GLEN_W=20" \
	  "-GMAX_BURST=2 -GFIFO_AW=4 -GMAX_OUT=5 -GQ_AW=1 -GLEN_W=14"; do \
	  verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL -Wno-PINCONNECTEMPTY $$g --top-module $(TOP) $(RTL); done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog -sv $(RTL); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF.*_ " synth/yosys.log | tail -8

fpga:
	@mkdir -p synth
	yosys -q -p "read_verilog -sv $(RTL); synth_xilinx -flatten -top $(TOP); tee -o synth/fpga.log stat"

png:
	@mkdir -p sim
	iverilog -g2012 $(WARN) -s tb_wave -o sim/tb_wave.vvp $(RTL) $(ENV) tb/tb_wave.v
	vvp sim/tb_wave.vvp
	python3 tools/vcd2png.py sim/axi_dma.vcd docs/waveform.png 305 535 clk arvalid araddr arlen rvalid rdata \
	  tvalid tdata tkeep tlast awvalid awaddr awlen wvalid wdata wstrb wlast bvalid irq_s2mm

wave:
	gtkwave sim/*.vcd &

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v

.PHONY: all sim quick perf bugs formal cocotb lint synth fpga png wave clean
