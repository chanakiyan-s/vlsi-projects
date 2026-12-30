# Usage:  make sim     -> all tests with Icarus Verilog: core alone, then the SoC (about 5 minutes)
#         make quick   -> only the directed tests (ISA, peripherals), a few seconds
#         make console -> boot over the UART and a session with the demo program
#         make lint    -> Verilator lint
#         make synth   -> Yosys: generic gates, memories as black boxes
#         make fpga    -> Yosys: resources in a Xilinx 7-series FPGA, memories as block RAM
#         make paths   -> longest path of the core, in gates
#         make bugs    -> inject deliberate bugs, a testbench must catch each (about 30 minutes)
#         make unicorn -> replay instruction traces with an emulator (pip install unicorn)
#         make fw      -> compile the firmware again (gcc-riscv64-unknown-elf)
#         make png     -> redraw docs/waveform.png
#         make clean
TOP   = mini_soc
CORE  = $(wildcard rtl/core/*.v)
RTL   = rtl/mini_soc.v $(CORE) $(wildcard rtl/bus/*.v) $(wildcard rtl/periph/*.v)
TBC   = tb/core_monitor.v tb/rv32_model.v tb/ahb_lite_checker.v
INC   = $(wildcard tb/*.vh rtl/core/*.vh)
IV    = iverilog -g2012 -Wall -Wno-timescale -Wno-sensitivity-entire-array -Irtl/core -Itb
SHELL = /bin/bash -o pipefail
export PYTHONDONTWRITEBYTECODE = 1

all: sim lint synth

sim/tb_core.vvp: $(CORE) tb/tb_core.v $(TBC) $(INC)
	@mkdir -p sim
	$(IV) -s tb_core -o $@ $(filter %.v,$^)
sim/tb_soc.vvp: $(RTL) tb/tb_soc.v tb/apb_checker.v $(TBC) $(INC)
	@mkdir -p sim
	$(IV) -s tb_soc -o $@ $(filter %.v,$^)

NOISE = grep -v -e "Not enough words" -e "finish called"
sim: sim/tb_core.vvp sim/tb_soc.vvp
	@echo "== Core alone, random programs" | tee sim/sim.log
	@vvp sim/tb_core.vvp | $(NOISE) | tee -a sim/sim.log
	@echo "== SoC" | tee -a sim/sim.log
	@vvp sim/tb_soc.vvp | $(NOISE) | tee -a sim/sim.log
	@[ `grep -c "TEST PASSED" sim/sim.log` = 2 ] && echo "ALL TESTS PASSED" | tee -a sim/sim.log

quick: sim/tb_soc.vvp
	@for i in 0 1; do vvp sim/tb_soc.vvp +only=$$i | $(NOISE); done
console: sim/tb_soc.vvp
	@vvp sim/tb_soc.vvp +only=3 | $(NOISE)

lint:
	verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL -Irtl/core --top-module $(TOP) $(RTL)
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog -Irtl/core $(RTL); blackbox sram_2p; synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF.*_ " synth/yosys.log | tail -8

fpga:
	@mkdir -p synth
	yosys -q -l synth/fpga_full.log -p "read_verilog -Irtl/core $(RTL); chparam -set ROM_INIT \"fw/boot.hex\" -set RAM_INIT \"fw/console.hex\" $(TOP); synth_xilinx -family xc7 -flatten -top $(TOP); stat"
	@grep -A60 "=== $(TOP) ===" synth/fpga_full.log | tail -60 > synth/fpga.log; rm synth/fpga_full.log; cat synth/fpga.log

paths:
	@bash tools/paths.sh | tee synth/paths.log

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

unicorn: sim/tb_core.vvp
	@vvp sim/tb_core.vvp +n=200 +seed=20000 +trace=sim/core.trace > /dev/null
	@python3 tools/check_trace.py sim/core.trace | tee sim/unicorn.log; rm -f sim/core.trace

fw:
	bash tools/fw.sh

# a store without a device, directly in front of a store that must not happen
png: sim/tb_soc.vvp
	@mkdir -p docs
	vvp sim/tb_soc.vvp +only=0 +vcd | grep PASSED
	python3 tools/vcd2png.py sim/soc.vcd docs/waveform.png 13850 14130 clk idex_pc exmem_pc htrans haddr hwrite hready hresp mem_fault flush iaddr mcause_code mtval

clean:
	rm -rf sim/*.vvp sim/*.vcd sim/*.trace synth/*_netlist.v

.PHONY: all sim quick console lint synth fpga paths bugs unicorn fw png clean
