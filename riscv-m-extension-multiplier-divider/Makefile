# Usage:  make sim        -> self-checking testbench, 144 configurations (Icarus Verilog, about 4 minutes)
#         make quick      -> the default configuration only (a few seconds)
#         make cpu        -> compare with the processor of this computer (Verilator)
#         make qemu       -> compare with a RISC-V emulator (Verilator, pip install unicorn)
#         make core       -> the unit inside a 5-stage pipeline (Icarus Verilog, unicorn)
#         make formal     -> proof for all inputs and all sequences, small widths
#         make bugs       -> inject deliberate bugs, the testbench must catch each
#         make lint       -> Verilator lint, 72 configurations and the pipeline
#         make synth      -> Yosys generic synthesis of the default design
#         make compare    -> gates and logic depth of the architectures
#         make programs   -> recompile cpu/bench.c (needs gcc-riscv64-unknown-elf)
#         make png        -> redraw docs/waveform.png
#         make wave       -> open waveform in GTKWave
#         make clean
TOP     = muldiv_unit
RTL     = $(wildcard rtl/*.v)
SHELL   = /bin/bash -o pipefail
export PYTHONDONTWRITEBYTECODE = 1

all: sim lint synth

sim:
	@mkdir -p sim
	bash tools/run_sim.sh | tee sim/sim.log

quick:
	@mkdir -p sim
	iverilog -g2012 -Wall -Wno-timescale -s tb_muldiv -Ptb_muldiv.FIRST=86 -Ptb_muldiv.LAST=86 -o sim/quick.vvp $(RTL) tb/muldiv_env.v tb/tb_muldiv.v
	vvp sim/quick.vvp

cpu:
	bash tools/run_cpu.sh | tee sim/cpu.log

qemu:
	bash tools/run_qemu.sh | tee sim/qemu.log

core:
	bash tools/run_core.sh | tee sim/core.log

formal:
	bash tools/formal.sh | tee sim/formal.log

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

LINT = verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL
lint:
	set -e; for x in 8 32 64 6; do for m in 0 1 2; do for d in 0 1 2; do for s in 0 1; do \
	  $(LINT) -GXLEN=$$x -GMUL_ARCH=$$m -GDIV_ARCH=$$d -GSKIP=$$s --top-module $(TOP) $(RTL); done; done; done; done
	$(LINT) -Wno-PINCONNECTEMPTY -Icpu --top-module riscv_core cpu/riscv_core.v cpu/alu.v cpu/decoder.v cpu/regfile.v $(RTL)
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog $(RTL); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF" synth/yosys.log | tail -6

compare:
	@mkdir -p synth
	bash tools/compare.sh | tee synth/compare.log

programs:
	set -e; for m in rv32i rv32im; do \
	  riscv64-unknown-elf-gcc -march=$$m -mabi=ilp32 -O2 -ffreestanding -nostartfiles -nostdlib \
	    -Wl,--no-warn-rwx-segments -T cpu/link.ld -o sim/$$m.elf cpu/start.S cpu/bench.c -lgcc; \
	  riscv64-unknown-elf-objcopy -O binary sim/$$m.elf sim/$$m.bin; \
	  python3 -c "import sys, struct; b = open(sys.argv[1], 'rb').read(); b += bytes(-len(b) % 4); print('\n'.join('%08x' % w for w in struct.unpack('<%dI' % (len(b) // 4), b)))" \
	    sim/$$m.bin > cpu/bench_$$m.hex; rm -f sim/$$m.elf sim/$$m.bin; done

png:
	iverilog -g2012 -s tb_wave -o sim/wave.vvp $(RTL) tb/tb_wave.v
	vvp sim/wave.vvp
	python3 tools/vcd2png.py sim/muldiv.vcd docs/waveform.png 10 255 clk req_valid req_ready req_op req_a req_b flush dut.st dut.hit u_div.cnt u_div.r u_div.q resp_valid resp_data

wave: png
	gtkwave sim/muldiv.vcd &

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v

.PHONY: all sim quick cpu qemu core formal bugs lint synth compare programs png wave clean
