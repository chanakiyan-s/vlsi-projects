# Usage:  make sim      -> unit tests and chip test (Icarus Verilog)
#         make dft      -> synthesise core.v, insert scan, fault-simulate, make ATPG patterns
#         make faultsim -> every stuck-at fault in Verilog against the prediction (Verilator, some minutes)
#         make equiv    -> formal proof: scan insertion did not change the function (Yosys)
#         make bugs     -> inject deliberate bugs, every one must be caught
#         make area     -> cost of scan and BIST
#         make png      -> redraw docs/waveform.png
#         make lint / synth / clean
TOP    = lbist_top
RTL    = rtl/lbist_top.v rtl/bist_ctrl.v rtl/lfsr.v rtl/misr.v rtl/phase_shifter.v rtl/scan_dff.v rtl/scan_wrap_in.v
SCAN   = netlist/core_scan.v
IV     = iverilog -g2012 -Wall -Wno-timescale -Irtl -I.
SHELL  = /bin/bash -o pipefail

all: sim lint synth equiv

sim:
	$(IV) -o sim/tb_units.vvp rtl/lfsr.v rtl/misr.v tb/tb_units.v
	$(IV) -o sim/tb_lbist.vvp $(RTL) $(SCAN) tb/tb_lbist.v
	(vvp -n sim/tb_units.vvp && vvp -n sim/tb_lbist.vvp) | grep -v finish | tee sim/sim.log
	@grep -q "UNIT TESTS PASSED" sim/sim.log && grep -q "ALL TESTS PASSED" sim/sim.log

# The whole test flow, from RTL to patterns. The results are kept in netlist/.
dft:
	@mkdir -p build
	python3 tools/make_poly.py rtl/poly.vh
	yosys -q -l synth/core_gates.log synth/core.ys
	(python3 tools/scan_insert.py netlist/core_gates.json build/core_scan_notp && \
	 python3 tools/scan_insert.py netlist/core_gates.json netlist/core_scan --control half && \
	 python3 tools/fault_sim.py) | tee sim/coverage.log
	python3 tools/atpg.py | tee sim/atpg.log

# -fno-life: with this optimisation Verilator 5.020 drops the updates of the
# counters in tb_fault.v, and the test then "passes" without checking anything.
# The second run has two wrong predictions planted and must report two mismatches.
faultsim: build/faults.hex build/full_det.hex
	verilator --binary --timing -O3 -fno-life -fno-life-post --timescale 1ns/1ps -Wno-lint -Wno-style -Irtl -I. --Mdir build/vf \
	  --top-module tb_fault $(RTL) build/core_scan_fault.v tb/tb_fault.v > build/verilator.log
	./build/vf/Vtb_fault +limit=10 +plant | grep -q "^2 mismatches"
	./build/vf/Vtb_fault | grep -v finish | tee sim/faultsim.log
	@grep -q "FAULT SIMULATION PASSED" sim/faultsim.log

build/faults.hex build/full_det.hex:
	$(MAKE) dft

equiv:
	yosys -q -l formal/equiv.log formal/equiv.ys
	@grep "Equivalence successfully proven" formal/equiv.log

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

area:
	bash tools/area.sh | tee synth/area.log

png:
	iverilog -g2012 -Irtl -I. -o sim/tb_wave.vvp $(RTL) $(SCAN) tb/tb_wave.v
	vvp -n sim/tb_wave.vvp
	python3 tools/vcd2png.py sim/wave.vcd docs/waveform.png 20 570 bist_start bist_busy scan_shift capture misr_en chain_in chain_out bist_sig core_rst_n bist_done bist_pass acc

lint:
	verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL -Irtl --top-module $(TOP) $(RTL) $(SCAN)
	verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL -Irtl --top-module core rtl/core.v
	@echo "lint clean"

synth:
	yosys -q -l synth/yosys.log -p "read_verilog -Irtl $(RTL) $(SCAN); synth -flatten -top $(TOP); check -assert; stat"
	@grep -E "Number of cells|_DFF" synth/yosys.log | tail -8

clean:
	rm -rf build sim/*.vvp sim/*.vcd

.PHONY: all sim dft faultsim equiv bugs area png lint synth clean
