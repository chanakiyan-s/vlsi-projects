// Neighbouring LFSR stages carry the same bit stream, one clock apart. If they
// fed the chains directly, each chain would hold a shifted copy of its
// neighbour. Here each chain gets the XOR of three stages, which is the same
// m-sequence from a far-away starting point: these four masks are at least
// 4,118,525 clocks apart (found by tools/find_phase.c).
module phase_shifter (
    input  wire [23:0] state,
    output wire [3:0]  chain_in
);
    assign chain_in[0] = ^(state & 24'h800404);
    assign chain_in[1] = ^(state & 24'h801010);
    assign chain_in[2] = ^(state & 24'ha00040);
    assign chain_in[3] = ^(state & 24'h080401);
endmodule
