// SHA-256 / SHA-224 hash engine: message bytes in, digest out.
// Padding is automatic. See sha256_core.v for the parameters.
module sha256_top #(
    parameter UNROLL  = 1,
    parameter PRECOMP = 1,
    parameter CSA     = 1
) (
    input  wire         clk,
    input  wire         rst_n,
    input  wire         clear,
    input  wire         in_valid,
    output wire         in_ready,
    input  wire [31:0]  in_data,
    input  wire [3:0]   in_keep,
    input  wire         in_last,
    input  wire         in_sha224,
    output wire         dig_valid,
    input  wire         dig_ready,
    output wire [255:0] digest,
    output wire         dig_sha224
);
    wire         blk_valid, blk_ready, blk_first, blk_last, blk_sha224;
    wire [511:0] blk_data;

    sha256_pad u_pad (
        .clk(clk), .rst_n(rst_n), .clear(clear),
        .in_valid(in_valid), .in_ready(in_ready), .in_data(in_data), .in_keep(in_keep),
        .in_last(in_last), .in_sha224(in_sha224),
        .blk_valid(blk_valid), .blk_ready(blk_ready), .blk_data(blk_data),
        .blk_first(blk_first), .blk_last(blk_last), .blk_sha224(blk_sha224)
    );

    sha256_core #(.UNROLL(UNROLL), .PRECOMP(PRECOMP), .CSA(CSA)) u_core (
        .clk(clk), .rst_n(rst_n), .clear(clear),
        .blk_valid(blk_valid), .blk_ready(blk_ready), .blk_data(blk_data),
        .blk_first(blk_first), .blk_last(blk_last), .blk_sha224(blk_sha224),
        .dig_valid(dig_valid), .dig_ready(dig_ready), .digest(digest), .dig_sha224(dig_sha224)
    );
endmodule
