    // Random programs. Few registers and few addresses, so that almost every instruction
    // depends on a recent one. x8 = 0 and x9 = device address are never overwritten here.
    integer pp;
    task put(input [31:0] w); begin prog[pp] = w; pp = pp + 1; end endtask
    function integer rn(input integer n); rn = $unsigned(rnd(0) >> 1) % n; endfunction
    function [4:0] src(input integer dummy);
        src = (rn(12) == 0) ? 5'd0 : (rn(10) == 0) ? 5'd10 + rn(22) : 5'd1 + rn(6);
    endfunction
    function [4:0] dst(input integer dummy);
        dst = (rn(20) == 0) ? 5'd0 : (rn(10) == 0) ? 5'd10 + rn(19) : 5'd1 + rn(6);
    endfunction
    function [31:0] any_val(input integer dummy);
        case (rn(6))
            0: any_val = 0; 1: any_val = 32'hFFFFFFFF; 2: any_val = 32'h80000000; 3: any_val = rn(20);
            default: any_val = rnd(0);
        endcase
    endfunction
    localparam BODY = 16, WORDS = 1024;
    integer w_alu, w_md, w_mem, w_br, w_sys;
    reg [2:0] f;
    reg [4:0] ptr;
    task gen_program(input integer seed);
        integer n, r, sz, o;
        begin
            unified = 0; code_mask = 32'hFFC;
            for (n = 0; n < 16384; n = n + 1) begin dm[n] = rnd(0); prog[n] = NOP; end
            // different programs stress different parts
            w_alu = 10 + rn(50); w_md = rn(40); w_mem = 5 + rn(60); w_br = rn(40); w_sys = (seed % 3 == 0) ? 0 : 1 + rn(6);
            istall = (seed % 4 == 1) ? rn(60) : 0; dstall = (seed % 4 >= 2) ? rn(60) : 0;
            lat = (seed % 5 == 4) ? 1 + rn(8) : 0;
            pp = 0;
            put(LUI(9, 32'h80000000)); put(JAL(0, 4 * (BODY - 1)));
            pp = 4;                                        // trap handler: skip the instruction
            put(CSR(2, 31, 12'h342, 0)); put(CSR(2, 30, 12'h341, 0)); put(CSR(2, 29, 12'h343, 0));
            put(ADDI(30, 30, 4)); put(CSR(1, 0, 12'h341, 30)); put(MRET);
            pp = BODY;
            for (n = 1; n < 7; n = n + 1) begin put(LUI(n, any_val(0))); put(ADDI(n, n, any_val(0))); end
            while (pp < WORDS - 4) begin
                r = rn(w_alu + w_md + w_mem + w_br + w_sys);
                if (r < w_alu) case (rn(8))
                    0: put(LUI(dst(0), any_val(0)));
                    1: put(AUIPC(dst(0), any_val(0)));
                    2, 3, 4: begin
                        f = rn(8);
                        if (f == 1) put(I(rn(32), src(0), 1, dst(0)));
                        else if (f == 5) put(I(rn(32) + 1024 * rn(2), src(0), 5, dst(0)));
                        else put(I(any_val(0), src(0), f, dst(0)));
                    end
                    default: begin
                        f = rn(8);
                        put(R(((f == 0 || f == 5) && rn(2)) ? 7'h20 : 7'h00, src(0), src(0), f, dst(0)));
                    end
                endcase else if (r < w_alu + w_md)
                    put(R(7'd1, src(0), src(0), (rn(4) == 0) ? 4 + rn(4) : rn(4), dst(0)));
                else if (r < w_alu + w_md + w_mem) begin
                    // base: x8 = 0, or a register that is computed late from another result
                    ptr = 5'd8;
                    if (rn(3) == 0) begin
                        ptr = 5'd1 + rn(6);
                        if (rn(3) == 0) put(MUL(ptr, ptr, src(0)));
                        put(I(32'h1C, ptr, 7, ptr));                  // andi: keeps the address small
                    end else if (rn(12) == 0) ptr = 5'd9;
                    else if (rn(40) == 0) ptr = src(0);               // anywhere
                    for (n = rn(3); n >= 0; n = n - 1) begin
                        sz = rn(3); o = rn(32) & ~((1 << sz) - 1);
                        if (rn(60) == 0) o = rn(32);                  // perhaps misaligned
                        if (rn(2)) put(ST(sz, src(0), ptr, o));
                        else put(LD((sz < 2 && rn(2)) ? sz + 4 : sz, dst(0), ptr, o));
                    end
                end else if (r < w_alu + w_md + w_mem + w_br) case (rn(10))
                    0: put(JAL(dst(0), 4 * (1 + rn(6))));
                    1: begin
                        ptr = 5'd1 + rn(6); put(AUIPC(ptr, 0));
                        put(JALR(dst(0), ptr, 8 + 4 * rn(4) + ((rn(12) == 0) ? 2 : rn(2))));
                    end
                    2: if (pp > BODY + 40) begin                      // short loop
                        ptr = 5'd20 + rn(4);
                        put(ADDI(ptr, 0, 1 + rn(5)));
                        n = pp;
                        o = 1 + rn(6);
                        while (o > 0) begin put(R(rn(2), src(0), src(0), rn(4), 1 + rn(6))); o = o - 1; end
                        put(ADDI(ptr, ptr, -1)); put(BR(1, ptr, 0, 4 * (n - pp)));
                    end
                    3: if (rn(8) == 0) put(BR(rn(2), src(0), src(0), 4 * (1 + rn(4)) + 2));      // misaligned if taken
                       else if (rn(8) == 0) put(JAL(dst(0), 4 * (1 + rn(4)) + 2));
                    default: begin
                        f = rn(6); if (f > 1) f = f + 2;
                        put(BR(f, src(0), src(0), 4 * (1 + rn(9))));
                    end
                endcase else case (rn(14))
                    0: put(ECALL);
                    1: put(EBREAK);
                    2: put(rnd(0));                          // mostly illegal
                    3: put(FENCE);
                    4: put(FENCEI);
                    5: put(WFI);
                    6: put(rnd(0) & 32'hFFFFFF80 | 32'h33);  // bad funct7
                    7: put(CSR(2, dst(0), 12'hC02, 0));
                    8: put(CSR(2, dst(0), (rn(2)) ? 12'hC00 : 12'hF14, rn(2)));      // writing is illegal
                    9: put(CSR(1 + rn(3), dst(0), 12'h343 - rn(2), src(0)));
                    10: put(rnd(0) & 32'hFFFFFF80 | 32'h13 | (rn(4) << 5));
                    11: put(CSR(rn(8), dst(0), rnd(0), src(0)));
                    default: put(CSR(((rn(2)) ? 5 : 1) + rn(3), dst(0), 12'h340, src(0)));
                endcase
            end
            pp = WORDS - 1; put(JAL(0, 4 * (BODY + 12 - (WORDS - 1))));
        end
    endtask
