# Usage:  make sim     -> self-checking testbenches for all three machines (Icarus Verilog, about 4 minutes)
#         make upset   -> flip state bits in the gate netlists and watch what happens
#         make lint    -> Verilator lint of every top module, several sizes
#         make synth   -> Yosys generic synthesis
#         make bugs    -> inject deliberate bugs, the testbenches must catch each
#         make formal  -> unbounded proofs (Yosys + ABC, and Z3: pip install z3-solver)
#         make png     -> redraw the waveforms in docs/
#         make wave    -> open waveforms in GTKWave
#         make clean
RTL   = $(wildcard rtl/*.v)
IV    = iverilog -g2012 -Wall -Wno-timescale
SHELL = /bin/bash -o pipefail
# second set of times: shortest possible phases, long main green
TL2   = -Ptb_traffic.MMIN=1 -Ptb_traffic.MMAX=31 -Ptb_traffic.SMIN=2 -Ptb_traffic.SMAX=3 -Ptb_traffic.YEL=5 -Ptb_traffic.AR=1 -Ptb_traffic.WLK=1 -Ptb_traffic.CLR=1

all: sim upset lint synth

sim:
	@mkdir -p sim
	$(IV) -s tb_traffic        -o sim/t1.vvp $(RTL) tb/tb_traffic.v
	$(IV) -s tb_traffic $(TL2) -o sim/t2.vvp $(RTL) tb/tb_traffic.v
	$(IV) -s tb_vending        -o sim/v.vvp  $(RTL) tb/tb_vending.v
	$(IV) -s tb_elevator -Ptb_elevator.N=2 -Ptb_elevator.FW=1 -o sim/e2.vvp $(RTL) tb/tb_elevator.v
	$(IV) -s tb_elevator -Ptb_elevator.N=6 -Ptb_elevator.FW=3 -o sim/e6.vvp $(RTL) tb/tb_elevator.v
	$(IV) -s tb_elevator -Ptb_elevator.N=8 -Ptb_elevator.FW=3 -o sim/e8.vvp $(RTL) tb/tb_elevator.v
	( echo "== Traffic light, default times";        vvp -n sim/t1.vvp; \
	  echo "== Traffic light, second set of times";  vvp -n sim/t2.vvp; \
	  echo "== Vending machine";                     vvp -n sim/v.vvp; \
	  echo "== Elevator, 2, 6 and 8 floors";         vvp -n sim/e2.vvp; vvp -n sim/e6.vvp; vvp -n sim/e8.vvp ) | grep -v finish | tee sim/sim.log
	@[ $$(grep -c "^PASSED" sim/sim.log) = 6 ] && ! grep -q "ERROR\|FAILED" sim/sim.log && echo "ALL TESTS PASSED" | tee -a sim/sim.log

upset:
	@mkdir -p sim
	bash tools/netlists.sh
	iverilog -g2012 -s tb_upset -o sim/u.vvp synth/*_netlist.v tb/tb_upset.v
	vvp -n sim/u.vvp | grep -v finish | tee sim/upset.log
	@grep -q "^PASSED" sim/upset.log

lint:
	set -e; for t in traffic_top "traffic_top -GONEHOT=1" conflict_monitor vending_machine elevator_ctrl "elevator_ctrl -GN=2 -GFW=1" "elevator_ctrl -GN=8 -GFW=3" "elevator_ctrl -GN=16 -GFW=4"; do \
	  verilator --lint-only -Wall -Wno-DECLFILENAME --top-module $$t $(RTL); done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog $(RTL); synth -flatten -top traffic_top; check -assert; stat; \
	  design -reset; read_verilog $(RTL); chparam -set ONEHOT 1 traffic_top; synth -flatten -top traffic_top; check -assert; stat; \
	  design -reset; read_verilog $(RTL); synth -flatten -top vending_machine; check -assert; stat; \
	  design -reset; read_verilog $(RTL); synth -flatten -top elevator_ctrl; check -assert; stat"
	@grep -E "^=== |Number of cells" synth/yosys.log

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log
	@! grep -qE "MISSED|NOT" sim/bugs.log

formal:
	bash tools/formal.sh | tee sim/formal.log

png:
	@mkdir -p sim docs
	iverilog -g2012 -s tb_wave -o sim/wave.vvp $(RTL) tb/tb_wave.v
	vvp -n sim/wave.vvp
	python3 tools/vcd2png.py sim/wave.vcd docs/waveform.png 10 1500 tick car_side ped_btn state cnt main_o side_o walk_o dont_o
	python3 tools/vcd2png.py sim/wave.vcd docs/vending.png 1590 1990 coin_valid coin_type sel_valid vstate credit motor drop pay_valid pay_type pay_ready
	python3 tools/vcd2png.py sim/wave.vcd docs/elevator.png 2000 3600 btn_up btn_dn btn_car estate motor_up motor_dn door_open floor call_up call_dn call_car lamp_up lamp_dn

wave:
	gtkwave sim/*.vcd &

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v

.PHONY: all sim upset lint synth bugs formal png wave clean
