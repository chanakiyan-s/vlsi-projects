# Usage:  make sim     -> self-checking testbench, Icarus Verilog (10 configurations, about 10 minutes)
#         make quick   -> only the default configuration
#         make lint    -> Verilator lint, the same 10 configurations
#         make synth   -> Yosys generic synthesis of the default design
#         make bugs    -> inject deliberate bugs, the testbench must catch each
#         make formal  -> proof against a specification model (needs Z3: pip install z3-solver)
#         make qemu    -> the same commands to QEMU's PLIC (needs qemu-system-riscv32)
#         make paths   -> area and logic depth for several sizes
#         make png     -> redraw docs/waveform.png
#         make wave    -> open waveform in GTKWave
#         make clean
TOP     = plic
TB      = tb_plic
RTL     = $(wildcard rtl/*.v)
ENV     = tb/plic_env.v
WARN    = -Wall -Wno-timescale -Wno-sensitivity-entire-array
SHELL   = /bin/bash -o pipefail
export PYTHONDONTWRITEBYTECODE = 1
MIX     = 1024'h$(shell printf 'F0F0AA0C%.0s' {1..32})
ALL     = 1024'h$(shell printf 'FFFFFFFF%.0s' {1..32})

all: sim lint synth

sim/$(TB).vvp: $(RTL) $(ENV) tb/$(TB).v
	@mkdir -p sim
	iverilog -g2012 $(WARN) -s $(TB) -o $@ $^

sim: sim/$(TB).vvp
	vvp $< | tee sim/sim.log
	@grep -q "ALL TESTS PASSED" sim/sim.log

quick: sim/$(TB).vvp
	vvp $< +only=0

# The same settings as in tb/tb_plic.v
lint:
	set -e; for g in "-GEDGE_SRC=$(MIX)" "-GEDGE_SRC=$(MIX) -GPIPE=0" "-GEDGE_SRC=$(MIX) -GPIPE=2" \
	  "-GNSRC=1 -GNCTX=1 -GPRIO_W=1 -GPIPE=2 -GSYNC=0" "-GNSRC=7 -GNCTX=4 -GPRIO_W=2 -GPIPE=0 -GSYNC=0 -GCNT_W=0 -GEDGE_SRC=$(ALL)" \
	  "-GNSRC=95 -GEDGE_SRC=$(MIX) -GCNT_W=1" "-GNSRC=127 -GNCTX=4 -GPRIO_W=4 -GPIPE=2 -GEDGE_SRC=$(MIX)" "-GNSRC=32 -GNCTX=3 -GPRIO_W=8 -GSYNC=1" \
	  "-GNSRC=1023 -GNCTX=1 -GPIPE=2 -GEDGE_SRC=$(MIX)" "-GNSRC=10 -GNCTX=16 -GSYNC=3 -GCNT_W=4 -GEDGE_SRC=$(MIX)"; do \
	  verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL $$g --top-module $(TOP) $(RTL); done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog $(RTL); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF.*_ " synth/yosys.log | tail -5

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

formal:
	bash tools/formal.sh | tee sim/formal.log

qemu:
	@mkdir -p sim
	iverilog -g2012 $(WARN) -s tb_qemu -o sim/tb_qemu.vvp $(RTL) $(ENV) tb/tb_qemu.v
	(python3 tools/qemu_compare.py && vvp sim/tb_qemu.vvp) | grep -v finish | tee sim/qemu.log
	@rm -f sim/qemu_vec.txt; grep -q PASSED sim/qemu.log

paths:
	@bash tools/paths.sh | tee synth/paths.log

png:
	@mkdir -p sim docs
	iverilog -g2012 $(WARN) -s tb_wave -o sim/tb_wave.vvp $(RTL) $(ENV) tb/tb_wave.v
	vvp sim/tb_wave.vvp
	python3 tools/vcd2png.py sim/plic.vcd docs/waveform.png 75 325 clk irq2 irq5 tb_wave.pending eip psel penable pwrite paddr pready prdata pwdata

wave:
	gtkwave sim/*.vcd &

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v

.PHONY: all sim quick lint synth bugs formal qemu paths png wave clean
