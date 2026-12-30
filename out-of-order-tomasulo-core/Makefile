# Usage:  make sim        -> random programs against the reference model, 10 configurations, and
#                            exact timing tests (Verilator, about 4 minutes)
#         make quick      -> 5 random programs and the timing tests with Icarus Verilog
#         make trace      -> the Tomasulo table of a short program
#         make bench      -> C programs: instructions per clock for different cores
#         make emulator   -> compare with the QEMU-based emulator Unicorn (pip install unicorn)
#         make bugs       -> inject deliberate bugs, the testbench must catch each
#         make lint       -> Verilator lint
#         make synth      -> Yosys generic synthesis
#         make compare    -> size of different configurations
#         make programs   -> recompile sw/*.c (needs gcc-riscv64-unknown-elf)
#         make png        -> redraw docs/waveform.png
#         make wave       -> open waveform in GTKWave
#         make clean
TOP     = ooo_core
RTL     = $(wildcard rtl/*.v)
TBSRC   = $(wildcard tb/*.v)
PNG     = 130 580 clk dut.ib_pc dut.disp dut.new_tag dut.cdb_valid dut.cdb_tag dut.cdb_data u_mul.v3 u_div.busy dmem_valid dmem_rvalid dut.kill dut.u_rat.busy commit_valid commit_rd commit_data
SHELL   = /bin/bash -o pipefail
IVL     = iverilog -g2012 -Irtl -Itb -s tb_ooo_core
export PYTHONDONTWRITEBYTECODE = 1

all: sim lint synth

sim:
	bash tools/run_sim.sh | tee sim/sim.log

sim/ooo.vvp: $(RTL) $(TBSRC) $(wildcard tb/*.vh)
	$(IVL) -o $@ $(RTL) $(TBSRC)

quick: sim/ooo.vvp
	vvp sim/ooo.vvp +seeds=5
	vvp sim/ooo.vvp +timing=1

trace: sim/ooo.vvp
	vvp sim/ooo.vvp +trace=1

bench:
	bash tools/run_bench.sh | tee sim/bench.log

emulator:
	bash tools/run_emulator.sh | tee sim/emulator.log

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

LINT = verilator --lint-only -Irtl -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL --top-module $(TOP)
lint:
	$(LINT) $(RTL)
	$(LINT) -GCKPTS=0 -GINORDER=1 $(RTL)
	$(LINT) -GROB_AW=6 -GALU_RS=12 -GMD_RS=6 -GLSQ_AW=4 -GLBUF=8 -GCKPTS=8 -GBHT_AW=8 $(RTL)
	$(LINT) -GROB_AW=2 -GALU_RS=2 -GMD_RS=2 -GLSQ_AW=2 -GLBUF=1 -GCKPTS=1 -GBHT_AW=2 $(RTL)
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/full.log -p "read_verilog -Irtl $(RTL); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -vE "Activation pattern|^Warning: Replacing memory|.{250}" synth/full.log > synth/yosys.log; rm synth/full.log
	@grep -E "Number of cells|_DFF|LATCH" synth/yosys.log | tail -12

compare:
	bash tools/compare.sh | tee synth/compare.log

programs:
	bash sw/build.sh

png: sim/ooo.vvp
	vvp sim/ooo.vvp +trace=1 +vcd
	python3 tools/vcd2png.py sim/ooo.vcd docs/waveform.png $(PNG)

wave: png
	gtkwave sim/ooo.vcd &

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v

.PHONY: all sim quick trace bench emulator bugs lint synth compare programs png wave clean
