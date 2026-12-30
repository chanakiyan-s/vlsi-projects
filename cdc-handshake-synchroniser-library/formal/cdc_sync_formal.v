// cdc_sync for the proofs. Time runs in small steps, and a clock cycle takes at
// least two of them. A bit that changed in the step before the clock edge is
// captured as old or new, and the solver chooses. Same idea as the simulation model.
module cdc_sync #(parameter W = 1, parameter STAGES = 2) (
    input  wire clk, rst_n, input wire [W-1:0] d, output wire [W-1:0] q
);
    (* gclk *) wire gclk;
    (* anyseq *) wire [W-1:0] late;
    reg [W-1:0] d_old = 0;
    always @(posedge gclk) d_old <= d;
    reg [W-1:0] meta = 0;
    reg [W*(STAGES-1)-1:0] settle = 0;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin meta <= 0; settle <= 0; end
        else begin
            meta   <= (late & d_old) | (~late & d);
            settle <= (settle << W) | {{(W*(STAGES-1)-W){1'b0}}, meta};
        end
    assign q = settle[W*(STAGES-1)-1 -: W];
endmodule
