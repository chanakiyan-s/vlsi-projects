// D clocks of delay for W bits. RST = 1 clears the registers (needed for valid bits only).
module delay #(parameter W = 1, parameter D = 1, parameter RST = 0) (
    input  wire         clk, rst_n,
    input  wire [W-1:0] d,
    output wire [W-1:0] q
);
    generate
        if (D == 0) begin : g_wire
            assign q = d;
            wire unused = &{1'b0, clk, rst_n};
        end else begin : g_reg
            reg [W-1:0] r [0:D-1];
            integer i;
            if (RST != 0) begin : g_rst
                always @(posedge clk or negedge rst_n)
                    if (!rst_n) for (i = 0; i < D; i = i + 1) r[i] <= {W{1'b0}};
                    else begin
                        r[0] <= d;
                        for (i = 1; i < D; i = i + 1) r[i] <= r[i-1];
                    end
            end else begin : g_nrst
                wire unused = &{1'b0, rst_n};
                always @(posedge clk) begin
                    r[0] <= d;
                    for (i = 1; i < D; i = i + 1) r[i] <= r[i-1];
                end
            end
            assign q = r[D-1];
        end
    endgenerate
endmodule
