`timescale 1ns/1ps
// Plays the commands of sim/qemu_vec.txt (see tools/qemu_compare.py) and compares every answer
// and both interrupt outputs with those of QEMU.
module tb_qemu;
    plic_env #(.ID(0), .NSRC(95), .NCTX(2), .PRIO_W(3), .PIPE(1), .CNT_W(1), .EDGE_SRC(~1024'd0)) e ();
    integer f, op, a, d, m, n = 0, bad = 0, ne = 0;
    initial begin
        f = $fopen("sim/qemu_vec.txt", "r");
        if (f == 0) begin $display("sim/qemu_vec.txt is missing"); $finish; end
        e.run = 1; e.reset;
        while ($fscanf(f, "%h %h %h %h\n", op, a, d, m) == 4) begin
            case (op)
                0: e.wr(a, d);
                1: begin e.rd(a); n = n + 1; if ((e.rdata & m) !== d) begin bad = bad + 1; $display("  ERROR read %h: design %h, QEMU %h", a, e.rdata & m, d); end end
                2: begin e.irq[a] <= 1; e.idle(1); e.irq[a] <= 0; e.idle(4); end
                3: begin e.idle(4); ne = ne + 1; if (e.eip !== d[1:0]) begin bad = bad + 1; $display("  [line %0d] ERROR eip: design %b, QEMU %b", n+ne, e.eip, d[1:0]); end end
            endcase
            if (bad > 5) begin $display("QEMU COMPARISON FAILED"); $finish; end
        end
        bad = bad + e.errors;
        if (bad == 0 && n > 100) $display("%0d read answers and %0d states of the interrupt outputs are the same: QEMU COMPARISON PASSED", n, ne);
        else $display("QEMU COMPARISON FAILED: %0d differences", bad);
        $finish;
    end
endmodule
