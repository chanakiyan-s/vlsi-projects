// Written by tools/scan_insert.py. bit = chain * 14 + position, position 0 is next to scan_in.
localparam SCAN_CHAINS = 4, SCAN_LEN = 14, SCAN_BITS = 56;
function get_w_cmd_valid(input [55:0] s); get_w_cmd_valid = {s[0]}; endfunction
task put_w_cmd_valid(inout [55:0] s, input x); begin s[0] = x; end endtask
function [2:0] get_w_cmd_op(input [55:0] s); get_w_cmd_op = {s[42], s[28], s[14]}; endfunction
task put_w_cmd_op(inout [55:0] s, input [2:0] x); begin s[14] = x[0]; s[28] = x[1]; s[42] = x[2]; end endtask
function [7:0] get_w_cmd_data(input [55:0] s); get_w_cmd_data = {s[44], s[30], s[16], s[2], s[43], s[29], s[15], s[1]}; endfunction
task put_w_cmd_data(inout [55:0] s, input [7:0] x); begin s[1] = x[0]; s[15] = x[1]; s[29] = x[2]; s[43] = x[3]; s[2] = x[4]; s[16] = x[5]; s[30] = x[6]; s[44] = x[7]; end endtask
function get_w_tmr_en(input [55:0] s); get_w_tmr_en = {s[3]}; endfunction
task put_w_tmr_en(inout [55:0] s, input x); begin s[3] = x; end endtask
function [7:0] get_acc(input [55:0] s); get_acc = {s[5], s[46], s[32], s[18], s[4], s[45], s[31], s[17]}; endfunction
task put_acc(inout [55:0] s, input [7:0] x); begin s[17] = x[0]; s[31] = x[1]; s[45] = x[2]; s[4] = x[3]; s[18] = x[4]; s[32] = x[5]; s[46] = x[6]; s[5] = x[7]; end endtask
function get_carry(input [55:0] s); get_carry = {s[19]}; endfunction
task put_carry(inout [55:0] s, input x); begin s[19] = x; end endtask
function [7:0] get_d1(input [55:0] s); get_d1 = {s[21], s[7], s[48], s[34], s[20], s[6], s[47], s[33]}; endfunction
task put_d1(inout [55:0] s, input [7:0] x); begin s[33] = x[0]; s[47] = x[1]; s[6] = x[2]; s[20] = x[3]; s[34] = x[4]; s[48] = x[5]; s[7] = x[6]; s[21] = x[7]; end endtask
function [2:0] get_op1(input [55:0] s); get_op1 = {s[8], s[49], s[35]}; endfunction
task put_op1(inout [55:0] s, input [2:0] x); begin s[35] = x[0]; s[49] = x[1]; s[8] = x[2]; end endtask
function get_ovf(input [55:0] s); get_ovf = {s[22]}; endfunction
task put_ovf(inout [55:0] s, input x); begin s[22] = x; end endtask
function get_run(input [55:0] s); get_run = {s[36]}; endfunction
task put_run(inout [55:0] s, input x); begin s[36] = x; end endtask
function get_tc(input [55:0] s); get_tc = {s[50]}; endfunction
task put_tc(inout [55:0] s, input x); begin s[50] = x; end endtask
function [13:0] get_tmr(input [55:0] s); get_tmr = {s[26], s[12], s[53], s[39], s[25], s[11], s[52], s[38], s[24], s[10], s[51], s[37], s[23], s[9]}; endfunction
task put_tmr(inout [55:0] s, input [13:0] x); begin s[9] = x[0]; s[23] = x[1]; s[37] = x[2]; s[51] = x[3]; s[10] = x[4]; s[24] = x[5]; s[38] = x[6]; s[52] = x[7]; s[11] = x[8]; s[25] = x[9]; s[39] = x[10]; s[53] = x[11]; s[12] = x[12]; s[26] = x[13]; end endtask
function get_v1(input [55:0] s); get_v1 = {s[40]}; endfunction
task put_v1(inout [55:0] s, input x); begin s[40] = x; end endtask
function get_zero(input [55:0] s); get_zero = {s[54]}; endfunction
task put_zero(inout [55:0] s, input x); begin s[54] = x; end endtask
function get_po_parity(input [55:0] s); get_po_parity = {s[13]}; endfunction
task put_po_parity(inout [55:0] s, input x); begin s[13] = x; end endtask
function get_po_irq(input [55:0] s); get_po_irq = {s[27]}; endfunction
task put_po_irq(inout [55:0] s, input x); begin s[27] = x; end endtask
function get_cp_half(input [55:0] s); get_cp_half = {s[41]}; endfunction
task put_cp_half(inout [55:0] s, input x); begin s[41] = x; end endtask
function get_pad0(input [55:0] s); get_pad0 = {s[55]}; endfunction
task put_pad0(inout [55:0] s, input x); begin s[55] = x; end endtask
