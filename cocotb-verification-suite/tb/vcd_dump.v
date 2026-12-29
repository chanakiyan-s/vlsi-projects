// Extra top module, used only by "make waves".
module vcd_dump;
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, pkt_filter_top);
    end
endmodule
