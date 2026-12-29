# Usage:  make sim      -> self-checking testbench, Icarus Verilog (about a minute)
#         make mag      -> all 4 million (Gx, Gy) pairs against sqrt and atan2 (Verilator)
#         make image    -> compare whole images with OpenCV, redraw docs/edges.png
#         make bugs     -> inject deliberate bugs, the testbench must catch each
#         make lint     -> Verilator lint, 7 configurations
#         make synth    -> Yosys generic synthesis, line buffers kept as memories
#         make compare  -> gates of the direct and the separable 3x3 filter, and a proof that they agree
#         make fpga     -> LUTs, block RAMs and clock estimate for an iCE40 HX8K
#         make png      -> redraw docs/waveform.png
#         make wave     -> open waveform in GTKWave
#         make clean
TOP     = sobel_edge
RTL     = $(wildcard rtl/*.v)
SHELL   = /bin/bash -o pipefail
export PYTHONDONTWRITEBYTECODE = 1

all: sim lint synth

sim:
	@mkdir -p sim
	iverilog -g2012 -Wall -Wno-timescale -s tb_sobel -o sim/tb_sobel.vvp $(RTL) tb/tb_sobel.v tb/sobel_env.v
	vvp sim/tb_sobel.vvp +wave | tee sim/sim.log
	@grep -q "ALL TESTS PASSED" sim/sim.log

mag:
	@mkdir -p obj_dir sim
	verilator --cc --exe --build -O3 --Mdir obj_dir/mag rtl/sobel_mag.v $(CURDIR)/tools/check_mag.cpp > obj_dir/build.log
	obj_dir/mag/Vsobel_mag | tee sim/mag.log

image:
	@mkdir -p sim docs
	iverilog -g2012 -Wall -Wno-timescale -s tb_image -o sim/tb_image.vvp $(RTL) tb/tb_image.v
	python3 tools/check_opencv.py | tee sim/opencv.log

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

lint:
	set -e; for c in "640 8" "1920 10" "100 8" "33 12" "16 8" "5 10" "2 2"; do set -- $$c; \
	  verilator --lint-only -Wall -Wno-DECLFILENAME -GMAXW=$$1 -GDW=$$2 --top-module $(TOP) $(RTL); done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog -lib rtl/line_buffer.v; read_verilog $(filter-out rtl/line_buffer.v,$(RTL)); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF|line_buffer" synth/yosys.log | tail -8

compare:
	@mkdir -p synth
	@for k in direct separable; do echo "== $$k"; \
	  yosys -q -p "read_verilog tools/kernel_compare.v; synth -flatten -top kernel_$$k; tee -a /dev/stdout stat" \
	  | grep -E "Number of cells|DFF"; done | tee synth/compare.log
	yosys -p "read_verilog tools/kernel_compare.v; proc; miter -equiv -flatten -make_assert kernel_direct kernel_separable mi; hierarchy -top mi; opt; sat -seq 5 -prove-asserts -tempinduct -set in_en 1 -maxsteps 12 mi" \
	  | grep "Induction step proven: SUCCESS" | sed 's/^/both forms always give the same Gx and Gy: /' | tee -a synth/compare.log

fpga:
	@mkdir -p obj_dir synth
	yosys -q -p "read_verilog $(RTL); synth_ice40 -device hx -top $(TOP) -json obj_dir/fpga.json"
	nextpnr-ice40 --hx8k --package ct256 --json obj_dir/fpga.json --pcf-allow-unconstrained --freq 100 --timing-allow-fail --seed 1 > obj_dir/pnr.log 2>&1
	@grep -E "ICESTORM_(LC|RAM): |Warning: Max frequency" obj_dir/pnr.log | tee synth/fpga.log

png:
	python3 tools/vcd2png.py sim/sobel.vcd docs/waveform.png 30 500 clk rst_n s_valid s_ready s_user s_last s_data u_ctrl.x u_ctrl.y u_ctrl.tail u_ctrl.flush u_window.emit m_valid m_user m_last m_data m_edge

wave:
	gtkwave sim/*.vcd &

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v obj_dir

.PHONY: all sim mag image bugs lint synth compare fpga png wave clean
