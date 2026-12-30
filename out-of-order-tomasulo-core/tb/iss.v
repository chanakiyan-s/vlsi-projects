// Reference model: executes one RV32IM instruction per call, no pipeline and no reordering.
// Written separately from the RTL: fields are decoded again here, memory is an array of
// bytes, and arithmetic uses 64-bit integers.
`timescale 1ns/1ps
module iss;
    reg [31:0] x [0:31];
    reg [31:0] pc, mepc, mtvec, mscratch, mtval;
    reg [3:0]  mcause;
    reg [31:0] instret;
    reg [7:0]  m    [0:65535];     // data memory
    reg [31:0] code [0:16383];     // program, used when unified = 0
    reg        unified;            // 1: instructions come from the data memory
    reg [31:0] code_mask;
    reg [31:0] dev;                // device register: every read adds 1, a write adds its data

    // what the last instruction did
    reg        o_trap, o_we, o_store, o_load, o_isbr, o_taken;
    reg [31:0] o_pc, o_instr, o_val, o_addr, o_sdata, o_tval;
    reg [4:0]  o_rd;
    reg [3:0]  o_cause, o_strb;

    task reset;
        integer i;
        begin
            for (i = 0; i < 32; i = i + 1) x[i] = 0;
            pc = 0; mepc = 0; mtvec = 32'h10; mscratch = 0; mtval = 0; mcause = 0; instret = 0; dev = 0; far_n = 0;
        end
    endtask

    // addresses above the 64 KB: a short list of written bytes, everything else reads a pattern
    reg [31:0] far_a [0:1023];
    reg [7:0]  far_d [0:1023];
    integer    far_n;
    function [7:0] rdb(input [31:0] a);
        integer j;
        begin
            rdb = (a < 32'h10000) ? m[a[15:0]] : (a[9:2] ^ a[17:10] ^ {a[1:0], 6'h15});
            if (a >= 32'h10000) for (j = 0; j < far_n; j = j + 1) if (far_a[j] == a) rdb = far_d[j];
        end
    endfunction

    task fault(input [3:0] c, input [31:0] v);
        begin o_trap = 1; o_cause = c; o_tval = v; end
    endtask

    // cyc: the cycle counter of the design, the only value the model cannot know
    task step(input [31:0] cyc);
        reg [31:0] in, a, b, r, npc, immi, imms, immb, immj, ea, old, src;
        reg signed [63:0] sa, sb, p;
        reg [63:0] ua, ub;
        reg [6:0] f7;
        reg [2:0] f3;
        reg we, wr, ok;
        integer n, i;
        begin
            in = unified ? {m[{pc[15:2],2'd3}], m[{pc[15:2],2'd2}], m[{pc[15:2],2'd1}], m[{pc[15:2],2'd0}]}
                         : code[(pc & code_mask) >> 2];
            f7 = in[31:25]; f3 = in[14:12];
            a = x[in[19:15]]; b = x[in[24:20]];
            sa = {{32{a[31]}}, a}; sb = {{32{b[31]}}, b}; ua = {32'd0, a}; ub = {32'd0, b};
            immi = $signed(in) >>> 20;
            imms = {immi[31:5], in[11:7]};
            immb = {{20{in[31]}}, in[7], in[30:25], in[11:8], 1'b0};
            immj = {{12{in[31]}}, in[19:12], in[20], in[30:21], 1'b0};
            npc = pc + 4; r = 0; we = 0;
            o_pc = pc; o_instr = in; o_trap = 0; o_cause = 0; o_tval = 0; o_store = 0; o_load = 0;
            o_addr = 0; o_sdata = 0; o_strb = 0; o_isbr = 0; o_taken = 0;
            case (in[6:0])
                7'h37: begin r = in & 32'hFFFFF000; we = 1; end
                7'h17: begin r = pc + (in & 32'hFFFFF000); we = 1; end
                7'h6F: begin r = pc + 4; we = 1; npc = pc + immj; if (npc[1]) fault(0, npc); end
                7'h67: if (f3 != 0) fault(2, in); else begin
                    r = pc + 4; we = 1; npc = (a + immi) & ~32'd1; if (npc[1]) fault(0, npc);
                end
                7'h63: begin
                    o_isbr = 1;
                    case (f3)
                        0: o_taken = (sa == sb);
                        1: o_taken = (sa != sb);
                        4: o_taken = (sa <  sb);
                        5: o_taken = (sa >= sb);
                        6: o_taken = (ua <  ub);
                        7: o_taken = (ua >= ub);
                        default: fault(2, in);
                    endcase
                    if (o_taken) begin npc = pc + immb; if (npc[1]) fault(0, npc); end
                end
                7'h03: begin
                    ea = a + immi; n = 1 << f3[1:0]; o_load = 1; o_addr = ea;
                    if (f3 == 3 || f3 > 5) fault(2, in);
                    else if (ea % n != 0) fault(4, ea);
                    else begin
                        we = 1;
                        if (ea[31]) begin
                            r = dev >> (8 * ea[1:0]); dev = dev + 1;
                        end else for (i = 0; i < n; i = i + 1) r = r | ({24'd0, rdb(ea + i)} << (8 * i));
                        if (n == 1) r = f3[2] ? (r & 32'hFF) : (((r & 32'hFF) ^ 32'h80) - 32'h80);
                        if (n == 2) r = f3[2] ? (r & 32'hFFFF) : (((r & 32'hFFFF) ^ 32'h8000) - 32'h8000);
                    end
                end
                7'h23: begin
                    ea = a + imms; n = 1 << f3[1:0]; o_addr = ea;
                    if (f3 > 2) fault(2, in);
                    else if (ea % n != 0) fault(6, ea);
                    else begin
                        o_store = 1;
                        for (i = 0; i < n; i = i + 1) begin
                            o_strb[ea[1:0] + i] = 1;
                            o_sdata = o_sdata | (((b >> (8 * i)) & 32'hFF) << (8 * (ea[1:0] + i)));
                            if (ea < 32'h10000) m[ea[15:0] + i] = b >> (8 * i);
                            else if (!ea[31]) begin
                                far_a[far_n] = ea + i; far_d[far_n] = b >> (8 * i); far_n = far_n + 1;
                            end
                        end
                        if (ea[31]) dev = dev + o_sdata;
                    end
                end
                7'h13: begin
                    we = 1;
                    case (f3)
                        0: r = a + immi;
                        1: begin r = ua << in[24:20]; if (f7 != 0) fault(2, in); end
                        2: r = (sa < $signed({{32{immi[31]}}, immi})) ? 1 : 0;
                        3: r = (ua < {32'd0, immi}) ? 1 : 0;
                        4: r = a ^ immi;
                        5: if (f7 == 0) r = ua >> in[24:20]; else if (f7 == 32) r = sa >>> in[24:20]; else fault(2, in);
                        6: r = a | immi;
                        7: r = a & immi;
                    endcase
                end
                7'h33: begin
                    we = 1;
                    case ({f7, f3})
                        {7'd0, 3'd0}: r = ua + ub;
                        {7'd32, 3'd0}: r = ua - ub;
                        {7'd0, 3'd1}: r = ua << ub[4:0];
                        {7'd0, 3'd2}: r = (sa < sb) ? 1 : 0;
                        {7'd0, 3'd3}: r = (ua < ub) ? 1 : 0;
                        {7'd0, 3'd4}: r = a ^ b;
                        {7'd0, 3'd5}: r = ua >> ub[4:0];
                        {7'd32, 3'd5}: r = sa >>> ub[4:0];
                        {7'd0, 3'd6}: r = a | b;
                        {7'd0, 3'd7}: r = a & b;
                        {7'd1, 3'd0}: begin p = sa * sb; r = p[31:0]; end
                        {7'd1, 3'd1}: begin p = sa * sb; r = p[63:32]; end
                        {7'd1, 3'd2}: begin p = sa * $signed(ub); r = p[63:32]; end
                        {7'd1, 3'd3}: begin p = ua * ub; r = p[63:32]; end
                        {7'd1, 3'd4}: begin if (b == 0) r = 32'hFFFFFFFF; else begin p = sa / sb; r = p[31:0]; end end
                        {7'd1, 3'd5}: r = (b == 0) ? 32'hFFFFFFFF : ua / ub;
                        {7'd1, 3'd6}: begin if (b == 0) r = a; else begin p = sa % sb; r = p[31:0]; end end
                        {7'd1, 3'd7}: r = (b == 0) ? a : ua % ub;
                        default: fault(2, in);
                    endcase
                end
                7'h0F: if (f3 > 1) fault(2, in);
                7'h73: begin
                    if (in == 32'h73) fault(11, 0);
                    else if (in == 32'h100073) fault(3, pc);
                    else if (in == 32'h30200073) npc = mepc;
                    else if (in == 32'h10500073) ;
                    else if (f3 == 0 || f3 == 4) fault(2, in);
                    else begin
                        ok = 1;
                        case (in[31:20])
                            12'h305: old = mtvec;
                            12'h340: old = mscratch;
                            12'h341: old = mepc;
                            12'h342: old = mcause;
                            12'h343: old = mtval;
                            12'hC00, 12'hB00: old = cyc;
                            12'hC02, 12'hB02: old = instret;
                            12'hC80, 12'hB80, 12'hC82, 12'hB82, 12'hF14: old = 0;
                            default: ok = 0;
                        endcase
                        src = f3[2] ? in[19:15] : a;
                        wr = (f3[1:0] == 1) || (in[19:15] != 0);
                        if (!ok || (wr && in[31:30] == 3)) fault(2, in);
                        else begin
                            r = old; we = 1;
                            case (f3[1:0])
                                1: old = src;
                                2: old = old | src;
                                3: old = old & ~src;
                            endcase
                            if (wr) case (in[31:20])
                                12'h305: mtvec = old & ~32'd3;
                                12'h340: mscratch = old;
                                12'h341: mepc = old & ~32'd3;
                                12'h342: mcause = old[3:0];
                                12'h343: mtval = old;
                                default: ;
                            endcase
                        end
                    end
                end
                default: fault(2, in);
            endcase
            if (o_trap) begin
                we = 0; o_store = 0;
                mepc = pc; mcause = o_cause; mtval = o_tval; pc = mtvec;
            end else begin
                pc = npc; instret = instret + 1;
            end
            if (in[11:7] == 0) we = 0;
            o_we = we; o_rd = in[11:7]; o_val = r;
            if (we) x[in[11:7]] = r;
        end
    endtask
endmodule
