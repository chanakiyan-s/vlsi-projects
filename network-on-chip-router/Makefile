# Usage:  make sim    -> router tests and a small mesh, Icarus Verilog (about 2 minutes)
#         make long   -> the same testbenches, all meshes up to 4x4 and 5x3, more packets (Verilator 5)
#         make load   -> latency against load on an 8x8 mesh, and the deadlock experiment (Verilator)
#         make graph  -> deadlock test on the channel dependency graph (Python)
#         make bugs   -> inject deliberate bugs, the testbench must catch each
#         make lint   -> Verilator lint, router and mesh in several sizes
#         make synth  -> Yosys generic synthesis
#         make area   -> cells and flip-flops for 1, 2 and 4 VCs
#         make png    -> redraw docs/waveform.png
#         make wave   -> open waveform in GTKWave
#         make clean
TOP     = noc_router
RTL     = $(wildcard rtl/*.v)
SHELL   = /bin/bash -o pipefail
IV      = iverilog -g2012 -Wall -Wno-timescale
VL      = verilator --binary --timing -O3 -Wno-fatal -Wno-lint -Wno-style

all: sim lint synth

sim:
	@mkdir -p sim
	$(IV) -s tb_router -Ptb_router.PK=250 -o sim/tb_router.vvp $(RTL) tb/router_env.v tb/tb_router.v
	$(IV) -s tb_mesh -Ptb_mesh.FIRST=8 -Ptb_mesh.PK=250 -o sim/tb_mesh.vvp $(RTL) tb/mesh_env.v tb/tb_mesh.v
	(vvp -n sim/tb_router.vvp && vvp -n sim/tb_mesh.vvp) | tee sim/sim.log
	@test $$(grep -c "TESTS PASSED" sim/sim.log) = 2

long:
	@mkdir -p sim obj_dir
	$(VL) --Mdir obj_dir/router --top-module tb_router -GPK=2500 $(RTL) tb/router_env.v tb/tb_router.v > obj_dir/router.log 2>&1
	$(VL) --Mdir obj_dir/mesh --top-module tb_mesh -GPK=2500 $(RTL) tb/mesh_env.v tb/tb_mesh.v > obj_dir/mesh.log 2>&1
	(obj_dir/router/Vtb_router && obj_dir/mesh/Vtb_mesh) | tee sim/long.log
	@test $$(grep -c "TESTS PASSED" sim/long.log) = 2

load:
	@mkdir -p sim docs
	for c in "1 5 0" "2 5 0" "4 5 0" "2 5 1" "4 5 1"; do bash tools/build_load.sh $$c || exit 1; done
	python3 tools/load_sweep.py | tee sim/load.log

graph:
	@mkdir -p sim
	python3 tools/deadlock_graph.py | tee sim/graph.log

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

LINT = verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL
lint:
	set -e; for c in "1 4 0 32" "2 4 0 32" "2 5 1 32" "3 3 0 24" "4 5 1 64" "2 1 0 32"; do set -- $$c; \
	  $(LINT) -GV=$$1 -GD=$$2 -GO1TURN=$$3 -GDW=$$4 --top-module noc_router $(RTL); \
	  $(LINT) -GV=$$1 -GD=$$2 -GO1TURN=$$3 -GDW=$$4 -GNX=3 -GNY=2 --top-module noc_mesh $(RTL); done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog $(RTL); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF" synth/yosys.log | tail -6

area:
	@mkdir -p synth
	@for c in "1 5 0" "2 5 0" "2 5 1" "4 5 0"; do set -- $$c; echo "== V=$$1 D=$$2 O1TURN=$$3"; \
	  yosys -q -p "read_verilog $(RTL); chparam -set V $$1 -set D $$2 -set O1TURN $$3 $(TOP); synth -flatten -top $(TOP); tee -a /dev/stdout stat" \
	  | awk '/Number of cells/ {c=$$NF} /DFF/ {f+=$$NF} END {print c " cells, " f " of them flip-flops"}'; done | tee synth/area.log

png:
	@mkdir -p sim docs
	$(IV) -s tb_wave -o sim/tb_wave.vvp $(RTL) tb/tb_wave.v
	vvp -n sim/tb_wave.vvp
	python3 tools/vcd2png.py sim/noc_router.vcd docs/waveform.png 20 185 clk local_valid local_data west_valid west_data east_valid east_vc east_head east_tail east_data east_credit credit_vc0 credit_vc1

wave: png
	gtkwave sim/*.vcd &

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v obj_dir

.PHONY: all sim long load graph bugs lint synth area png wave clean
