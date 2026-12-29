# Usage:  make sim     -> library self-test, then all tests on 6 FIFO configurations (about 5 minutes)
#         make quick   -> one configuration, all tests, a few seconds after the build
#         make run TEST=random_test SEED=7 N=5000 VERBOSITY=200    -> one test
#         make lint    -> Verilator lint of the RTL in all configurations
#         make synth   -> Yosys synthesis
#         make bugs    -> bug injection: which checker finds which bug? (about 10 minutes)
#         make curve   -> coverage against clock cycles, for three ways of testing
#         make codecov -> line and toggle coverage of the RTL
#         make png     -> redraw the waveform
TOP       = sync_fifo
RTL       = rtl/sync_fifo.v
TEST      = random_test
SEED      = 1
N         = 2000
VERBOSITY = 200
CFG       = 8 16 14 2 0
# DW DEPTH AF AE FWFT, separated by commas
LINT_CFGS = 8,16,14,2,0 8,16,12,4,1 32,5,4,1,0 13,7,6,1,1 1,2,1,1,1 16,64,60,4,0

all: sim lint synth

sim:
	@mkdir -p sim
	@bash -c 'set -o pipefail; tools/regression.sh 2>&1 | tee sim/sim.log'

build/one/Vtb_top: $(RTL) $(wildcard tb/*.sv tb/*.svh tb/env/*.svh)
	tools/build.sh build/one $(RTL) $(CFG)

run: build/one/Vtb_top
	./build/one/Vtb_top +TEST=$(TEST) +N=$(N) +VERBOSITY=$(VERBOSITY) +verilator+seed+$(SEED)

quick: build/one/Vtb_top
	@for t in smoke fill_drain streaming boundary flush reset random override uniform; do \
	  ./build/one/Vtb_top +TEST=$${t}_test | grep RESULT; done

lint:
	@for c in $(LINT_CFGS); do set -- $$(echo $$c | tr , ' '); \
	  verilator --lint-only -Wall $(RTL) --top-module $(TOP) \
	    -GDW=$$1 -GDEPTH=$$2 -GAF_LEVEL=$$3 -GAE_LEVEL=$$4 -GFWFT=$$5 \
	    && echo "lint clean: DW=$$1 DEPTH=$$2 AF=$$3 AE=$$4 FWFT=$$5" || exit 1; done

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog -sv $(RTL); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF|Found and reported" synth/yosys.log | tail -9

bugs:
	@mkdir -p sim
	@bash -c 'set -o pipefail; python3 tools/bug_injection.py 2>&1 | tee sim/bugs.log'

curve:
	python3 tools/coverage_curve.py

codecov:
	tools/code_coverage.sh

png: build/one/Vtb_top
	./build/one/Vtb_top +TEST=fill_drain_test +WAVE > /dev/null
	python3 tools/vcd2png.py sim/tb_top.vcd docs/waveform.png 100 460 dut.clk dut.rst_n dut.wr_en dut.wdata dut.full dut.overflow dut.rd_en dut.rvalid dut.rdata dut.empty dut.underflow dut.count

clean:
	rm -rf build sim/*.vcd sim/cov synth/*_netlist.v

.PHONY: all sim run quick lint synth bugs curve codecov png clean
