# Usage:  make sim      -> self-checking testbench, default configuration (Icarus)
#         make regress  -> the same testbench in 10 configurations
#         make bugs     -> bug injection: every bug must be caught
#         make commpy   -> compare with scikit-commpy (needs Verilator, numpy, scikit-commpy)
#         make ber      -> bit error rate curves and depth table (needs Verilator)
#         make lint     -> Verilator lint          make synth -> Yosys synthesis
#         make area     -> Yosys comparison of the decoder options
#         make png      -> waveform image          make wave  -> GTKWave
TOP     = conv_codec_top
TB      = tb_viterbi
RTL     = $(wildcard rtl/*.v)
TBSRC   = tb/ref_decoder.v tb/tb_viterbi.v
BUILD  ?= /tmp/viterbi_build

all: sim lint synth

sim:
	@mkdir -p sim
	iverilog -g2012 -Wall -Wno-timescale -o sim/$(TB).vvp $(RTL) $(TBSRC)
	vvp sim/$(TB).vvp | tee sim/sim.log

regress:
	sh tools/regress.sh | tee sim/regress.log

bugs:
	python3 tools/bug_injection.py

commpy:
	@mkdir -p $(BUILD)
	sh tools/build_harness.sh $(BUILD)/tb64 3
	python3 tools/check_commpy.py $(BUILD)/tb64/harness $(BUILD) 600 | tee sim/commpy.log

ber:
	@mkdir -p $(BUILD)
	python3 tools/ber.py $(BUILD)

png:
	iverilog -g2012 -o sim/wave.vvp $(RTL) tb/tb_wave.v
	vvp sim/wave.vvp
	python3 tools/vcd2png.py sim/wave.vcd docs/waveform.png 0 300 clk s_valid sent_bit s_a s_b hit s_last pm0 pm1 pm2 pm3 best m_valid m_bit m_last

wave: png
	gtkwave sim/wave.vcd &

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog -sv $(RTL); synth -flatten -top $(TOP); stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF" synth/yosys.log | tail -6

area:
	sh tools/area.sh | tee synth/area.txt

lint:
	verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL $(RTL) --top-module $(TOP)
	verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL -GTRACE=0 $(RTL) --top-module $(TOP)

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v

.PHONY: all sim regress bugs commpy ber png wave synth area lint clean
