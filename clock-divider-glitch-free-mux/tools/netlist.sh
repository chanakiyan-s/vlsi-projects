#!/bin/bash
# Gate netlist of the clock generator (or of another RTL folder) for tb/gl_cells.v
yosys -q -p "read_verilog ${1:-rtl}/*.v tb/naive_div.v; synth -flatten -top clkgen_top -run begin:check; abc -g AND,OR,XOR,MUX; opt_clean; check -assert; write_verilog -noattr -noexpr ${2:-synth/gl_netlist.v}"
yosys -q -p "read_verilog tb/naive_div.v; synth -flatten -top naive_div -run begin:check; abc -g AND,OR,XOR,MUX; opt_clean; write_verilog -noattr -noexpr ${2:-synth/gl_netlist.v}.n"
cat "${2:-synth/gl_netlist.v}.n" >> "${2:-synth/gl_netlist.v}"; rm "${2:-synth/gl_netlist.v}.n"
