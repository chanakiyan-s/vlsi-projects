# Usage:  make sim     -> all self-checking testbenches (Icarus Verilog, about 10 minutes)
#         make quick   -> CRC, transmit MAC and FIFO only (about 1 minute)
#         make packets -> real packets, judged by Wireshark (needs tshark and scapy)
#         make formal  -> proof that the CRC logic is right for all inputs (Yosys SAT)
#         make bugs    -> bug injection (about 15 minutes)
#         make lint    -> Verilator lint
#         make synth   -> Yosys: gates for the two MAC halves, FPGA cells for the whole MAC
#         make png     -> redraw the waveform
TOP = eth_mac
RTL = $(wildcard rtl/*.v)
SHELL = /bin/bash

all: sim lint synth

sim:
	@mkdir -p sim
	@set -o pipefail; ( tools/run.sh tb_crc32; tools/run.sh tb_eth_mac_tx; tools/run.sh tb_eth_mac_rx; \
	  tools/run.sh tb_async_frame_fifo; \
	  echo "--- the same with random synchroniser delays"; tools/run.sh tb_async_frame_fifo -DSIM_CDC_STRESS; \
	  echo "--- two MACs, pause time 65535 quanta, random synchroniser delays"; tools/run.sh tb_eth_mac -DSIM_CDC_STRESS; \
	  echo "--- two MACs, pause time 128 quanta"; tools/run.sh tb_eth_mac -DSMALL_QUANTA ) 2>&1 | tee sim/sim.log
	@! grep -q FAIL sim/sim.log && test $$(grep -c 'RESULT.*PASS' sim/sim.log) = 7 && echo "ALL 7 RUNS PASS"

quick:
	tools/run.sh tb_crc32; tools/run.sh tb_eth_mac_tx; tools/run.sh tb_async_frame_fifo

packets:
	@mkdir -p sim
	@set -o pipefail; ( python3 tools/real_packets.py gen && tools/run.sh tb_packets && python3 tools/real_packets.py check ) 2>&1 | tee sim/packets.log

formal:
	@mkdir -p sim
	yosys -q -l sim/formal.log -p "read_verilog rtl/crc32_d8.v tb/crc32_serial_ref.v; proc; opt_clean; \
	  miter -equiv -flatten -make_outputs crc32_d8 crc32_serial_ref miter; hierarchy -top miter; \
	  sat -verify -prove trigger 0 -show-inputs miter"
	@grep -E "SAT proof finished|Solving problem" sim/formal.log

bugs:
	@set -o pipefail; python3 tools/bug_injection.py 2>&1 | tee sim/bugs.log

lint:
	verilator --lint-only -Wall $(RTL) --top-module $(TOP) && echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog $(RTL); design -save s; \
	  synth -flatten -top crc32_d8; check -assert; stat; ltp -noff; design -load s; \
	  synth -flatten -top eth_mac_tx; check -assert; stat; design -load s; \
	  synth -flatten -top eth_mac_rx; check -assert; stat"
	yosys -q -l synth/fpga.log -p "read_verilog $(RTL); synth_xilinx -flatten -top $(TOP); check -assert; stat" 2>&1 | grep -v Resizing || true
	@grep -E "^=== |Number of cells|\$$_DFF|Longest topo" synth/yosys.log
	@grep -E "LUT[1-6]|FD.E|RAMB|CARRY|Estimated|End of script" synth/fpga.log | tail -14

png:
	tools/run.sh tb_wave
	python3 tools/vcd2png.py sim/wave.vcd docs/waveform.png 596 924 tb_wave.clk tb_wave.s_tdata tb_wave.s_tready tb_wave.gmii_tx_en tb_wave.gmii_txd tb_wave.m_tvalid tb_wave.m_tdata tb_wave.m_tlast tb_wave.stat_valid tb_wave.stat_flags

clean:
	rm -rf sim/*.vvp sim/*.vcd sim/*.pcap sim/*.txt sim/*.hex synth/*_netlist.v

.PHONY: all sim quick packets formal bugs lint synth png clean
