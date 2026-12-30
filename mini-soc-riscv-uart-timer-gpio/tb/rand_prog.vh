// =============================================================================
// Random program generator. The including testbench has a task poke(address, word), which
// writes the program memory of the design and of the model.
//
//   0x2000_0000  fw/kernel.S: start-up code and trap handler
//   0x2000_0E00  initial values of x0 to x31, then the value of mtvec bit 0
//   0x2000_1000  512 random instructions, the last one jumps back to the start
//   0x2000_2000  4 KB data, x30 points to the middle
//
// Registers x24 to x31 keep fixed meanings, so that stores hit only data and peripherals:
//   x24 timer/GPIO   x25 UART   x27, x28 scratch for snippets   x30 data
// =============================================================================
    localparam [31:0] CODE = 32'h2000_1000, REGS = 32'h2000_0E00, DATA = 32'h2000_2000;
    localparam integer NCODE = 512;
    integer seed, pos, gi, devices;
    function integer rnd(input integer n); rnd = $unsigned($random(seed)) % n; endfunction
    function [4:0] src(input integer d); src = rnd(2) ? 1 + rnd(4) : rnd(32); endfunction
    function [4:0] dst(input integer d); dst = rnd(2) ? 1 + rnd(4) : rnd(24); endfunction
    reg [31:0] gw; reg [11:0] g12; reg [12:0] gbr; reg [20:0] gj;

    task put(input [31:0] w); begin if (pos < NCODE - 1) begin poke(CODE + 4*pos, w); pos = pos + 1; end end endtask
    function [31:0] addi(input [4:0] rd, input [4:0] rs, input [11:0] im); addi = {im, rs, 3'd0, rd, 7'h13}; endfunction
    function [31:0] sw(input [4:0] rs2, input [4:0] rs1, input [11:0] im); sw = {im[11:5], rs2, rs1, 3'd2, im[4:0], 7'h23}; endfunction
    function [31:0] csrw(input [11:0] c, input [4:0] rs); csrw = {c, rs, 3'd1, 5'd0, 7'h73}; endfunction
    function [11:0] some_csr(input integer d); case (rnd(28))
        0, 1, 2: some_csr = 12'h300; 3: some_csr = 12'h301; 4, 5: some_csr = 12'h304; 6: some_csr = 12'h305;
        7: some_csr = 12'h340; 8, 9: some_csr = 12'h341; 10: some_csr = 12'h342; 11: some_csr = 12'h343;
        12, 13: some_csr = 12'h344; 14, 15: some_csr = 12'hB00; 16: some_csr = 12'hB80; 17, 18: some_csr = 12'hB02;
        19: some_csr = 12'hB82; 20: some_csr = 12'hC00; 21: some_csr = 12'hC02; 22: some_csr = 12'hC82;
        23: some_csr = 12'hF11 + rnd(5); 24: some_csr = 12'h323 + rnd(29); 25: some_csr = 12'hB83 + rnd(29);
        26: some_csr = 12'h310; default: some_csr = rnd(4096);
    endcase endfunction

    task random_instr; begin
        g12 = rnd(4096);
        case (rnd(40))
        0, 1, 2, 3, 4, 5, 6: begin                                    // register, register
            gw = {7'd0, src(0), src(0), 3'd0, dst(0), 7'h33}; gw[14:12] = rnd(8);
            if ((gw[14:12] == 0 || gw[14:12] == 5) && rnd(2)) gw[30] = 1;
            put(gw); end
        7, 8, 9, 10, 11, 12: begin                                    // register, immediate
            gw = {g12, src(0), 3'd0, dst(0), 7'h13}; gw[14:12] = rnd(8);
            if (gw[13:12] == 1) gw[31:25] = (gw[14] && rnd(2)) ? 7'h20 : 7'h00;
            put(gw); end
        13: put({g12, src(0), 3'b000, dst(0), 7'h37});                // LUI
        14: put({12'd0, src(0), 3'b000, rnd(2) ? 5'd28 : dst(0), 7'h17});
        15, 16, 17, 18, 19, 20: begin                                 // load, sometimes misaligned
            gw = {g12, 5'd30, 3'd0, dst(0), 7'h03};
            case (rnd(5)) 0: gw[14:12] = 0; 1: gw[14:12] = 1; 2: gw[14:12] = 4; 3: gw[14:12] = 5; default: gw[14:12] = 2; endcase
            if (rnd(2)) gw[31:24] = 0;                                // few addresses: hits on recent stores
            if (rnd(8)) begin if (gw[13:12] != 0) gw[20] = 0; if (gw[13:12] == 2) gw[21] = 0; end
            put(gw); end
        21, 22, 23, 24, 25: begin                                     // store
            gw = {g12[11:5], src(0), 5'd30, 3'd0, g12[4:0], 7'h23}; gw[13:12] = rnd(3);
            if (rnd(2)) begin gw[31:25] = 0; gw[11] = 0; end
            if (rnd(8)) begin if (gw[13:12] != 0) gw[7] = 0; if (gw[13:12] == 2) gw[8] = 0; end
            put(gw);
            if (rnd(3) == 0) put({gw[31:25], gw[11:9], 2'd0, 5'd30, 3'd2, dst(0), 7'h03});     // read it back at once
            end
        26, 27, 28: begin                                             // branch, mostly forward
            gbr = rnd(8) ? 4 * (1 + rnd(12)) : -4 * (1 + rnd(12));
            if (rnd(40) == 0) gbr[1] = 1;
            gw = {gbr[12], gbr[10:5], src(0), src(0), 3'd0, gbr[4:1], gbr[11], 7'h63};
            case (rnd(6)) 0: gw[14:12] = 0; 1: gw[14:12] = 1; 2: gw[14:12] = 4; 3: gw[14:12] = 5; 4: gw[14:12] = 6; default: gw[14:12] = 7; endcase
            put(gw); end
        29: begin gj = 4 * (1 + rnd(10)); if (rnd(20) == 0) gj[1] = 1;
            put({gj[20], gj[10:1], gj[11], gj[19:12], dst(0), 7'h6F}); end
        30: begin                                                     // AUIPC and JALR
            put({20'd0, 5'd28, 7'h17});
            gj = 8 + 4 * rnd(8) + rnd(2); if (rnd(20) == 0) gj[1] = 1;
            put({gj[11:0], 5'd28, 3'd0, dst(0), 7'h67}); end
        31, 32: begin                                                 // CSR instruction
            g12 = some_csr(0);
            gw = {g12, src(0), 1'b0, 2'd1, dst(0), 7'h73}; gw[13:12] = 1 + rnd(3); gw[14] = rnd(2);
            if (g12 == 12'h305 || g12 == 12'h340) begin gw[13] = 1; gw[19:15] = 0; end    // read only
            put(gw); end
        33: case (rnd(4))
            0: put(32'h0000_0073); 1: put(32'h0010_0073); 2: put(32'h3020_0073); default: put(32'h0FF0_000F);
            endcase
        34: begin                                                     // enable all interrupts, maybe sleep
            put(32'h0000_1DB7); put(addi(27, 27, 12'h880)); put(csrw(12'h304, 27));
            if (rnd(2)) put(32'h3004_6073);                           // csrsi mstatus, 8
            if (rnd(3) == 0) put(32'h1050_0073); end
        35: begin                                                     // write an instruction, FENCE.I, run it
            gw = addi(dst(0), src(0), g12);
            put({gw[31:12] + {19'd0, gw[11]}, 5'd27, 7'h37}); put(addi(27, 27, gw[11:0]));
            put({20'd0, 5'd28, 7'h17});
            if (rnd(2)) begin put(sw(27, 28, 12'd12)); put(32'h0000_100F); end
            else begin put(sw(27, 28, 12'd16)); put({7'd0, 5'd0, 5'd30, 3'd2, dst(0), 7'h03}); put(32'h0000_100F); end
            put(32'h0000_0013); end
        36: begin                                                     // any 32 bits
            gw = $random(seed); if (rnd(2)) gw[1:0] = 3;
            if (gw[6:0] == 7'h23 || (gw[6:0] == 7'h73 && gw[14:12] != 0) || gw[11:7] >= 24) gw[1:0] = 0;
            put(gw); end
        37: put({g12, src(0), rnd(2) ? 3'd2 : 3'd0, dst(0), 7'h03});  // load from anywhere
        38: if (rnd(3) == 0) put({7'd0, src(0), 5'd0, 3'd2, 5'd0, 7'h23});   // store to the ROM
            else put({5'd0, rnd(2) ? 7'd0 : 7'd8 + rnd(12), rnd(2) ? 5'd24 : 5'd25, 3'd2, dst(0), 7'h03});
        39: case (rnd(4))                                             // give the peripherals something to do
            0: begin put(addi(27, 0, 1 + rnd(60))); put(sw(27, 24, 8)); put(addi(27, 0, 5 + 2*rnd(2))); put(sw(27, 24, 0)); end
            1: begin put(addi(27, 0, g12)); put(sw(27, 24, 12'h114)); end
            2: begin put(addi(27, 0, 1)); put(sw(27, 25, 8)); end
            default: put(sw(src(0), rnd(2) ? 24 : 25, rnd(2) ? 12'h0 : 12'h104));
            endcase
        endcase
    end endtask

    task make_program(input integer s); begin
        seed = s; pos = 0;
        while (pos < NCODE - 1) random_instr;
        poke(CODE + 4*(NCODE-1), 32'h805F_F06F);                      // j CODE  (-2044)
        for (gi = 0; gi < 32; gi = gi + 1) poke(REGS + 4*gi, rnd(4) ? $random(seed) : rnd(3) - 1);
        poke(REGS + 4*24, 32'h4000_1000); poke(REGS + 4*25, 32'h4000_0000);
        poke(REGS + 4*27, 0); poke(REGS + 4*28, CODE); poke(REGS + 4*30, DATA + 32'h800);
        poke(REGS + 4*32, rnd(2));
        for (gi = 0; gi < 1024; gi = gi + 1) poke(DATA + 4*gi, $random(seed));
    end endtask
    function in_program(input [31:0] a); in_program = a >= 32'h2000_0000 && a < CODE + 4*NCODE; endfunction
