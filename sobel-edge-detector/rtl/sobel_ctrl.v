// Scan control. Turns the pixel stream into a stream of "columns".
//
// When pixel (x, y) arrives, the line buffers hold (x, y-1) and (x, y-2), so the
// filter can work on row y-1. We call that the centre row. The last row of a
// frame has no row below it to push it out. Two things can push it:
//   * row 0 of the next frame, if it is already waiting (no dead time), or
//   * W empty "flush" columns made here, if the input is idle.
// "tail" means that such a last row is still waiting in the line buffers.
module sobel_ctrl #(parameter MAXW = 640, XW = 10, YW = 12, CW = 15) (
    input  wire          clk, rst_n, go,
    // configuration, sampled together with the first pixel of a frame
    input  wire [XW-1:0] cfg_w,
    input  wire [YW-1:0] cfg_h,
    input  wire [CW-1:0] cfg_misc,
    // pixel stream
    input  wire          s_valid, s_user, s_last,
    output wire          s_ready,
    // column stream
    output wire          col_en,      // a column moves into the pipeline
    output wire          col_we,      // ... and brings a new pixel
    output wire [XW-1:0] col_x,
    output wire          col_cval,    // the centre row belongs to a frame
    output wire          col_first, col_last, col_top, col_bot,
    output wire [CW-1:0] col_misc,    // settings of the centre row's frame
    // one-clock error pulses: {pixel dropped, wrong line length, early start of frame}
    output reg  [2:0]    err
);
    reg  [XW-1:0] x, w, w_m1;                       // w_m1 = w - 1, h_m1 = h - 1
    reg  [YW-1:0] y, h, h_m1;
    reg  [CW-1:0] misc, misc_prev;
    reg           active, tail, flush, flush_prev;

    wire cfg_ok   = (cfg_w != 0) && (cfg_w <= MAXW[XW-1:0]) && (cfg_h != 0);
    wire cfg_same = (cfg_w == w) && (cfg_h == h);

    // The two cases where a start of frame must wait until the tail is out:
    // the new frame has another size, or the current frame was cut in row 0
    // while it was still pushing out the row before it.
    wire resize = tail && !active && !cfg_same;
    wire cut    = tail && active && s_valid && s_user;
    assign s_ready = go && !flush && !resize && !cut;

    wire take  = s_valid && s_ready;
    wire sof   = take && s_user && cfg_ok;          // frame starts
    wire pix   = take && !s_user && active;         // frame continues
    wire start = go && !flush && (cut || (tail && !active && !sof));
    wire dummy = (go && flush) || start;            // flush column

    // Position of this column. sof arrives late, so every compare is done for
    // both cases first and sof only selects the answer.
    wire          at0   = start && !cut;            // flush starts at column 0
    wire [XW-1:0] cx    = (sof || at0) ? {XW{1'b0}} : x;
    wire          eol   = sof ? (cfg_w == 1) : at0 ? (w_m1 == 0) : (x == w_m1);
    wire          last_row = sof ? (cfg_h == 1) : (y == h_m1);
    wire          row0  = sof || (y == 0);
    wire          tail_row = dummy || row0;
    // In row 0 the settings registers already belong to the new frame.
    wire          use_prev = dummy ? (flush ? flush_prev : cut) : (row0 && !sof);

    assign col_en    = dummy || sof || pix;
    assign col_we    = !dummy;
    assign col_x     = cx;
    assign col_cval  = dummy || (sof ? (tail && !active) : (!row0 || tail));
    assign col_first = (sof || at0 || x == 0);
    assign col_last  = eol;
    assign col_top   = tail_row ? (h_m1 == 0) : (y == 1);
    assign col_bot   = tail_row;
    assign col_misc  = use_prev ? misc_prev : misc;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            x <= 0; y <= 0; w <= 0; h <= 0; w_m1 <= 0; h_m1 <= 0; misc <= 0; misc_prev <= 0;
            active <= 1'b0; tail <= 1'b0; flush <= 1'b0; flush_prev <= 1'b0; err <= 3'b0;
        end else begin
            err <= 3'b0;
            if (dummy) begin
                x     <= eol ? {XW{1'b0}} : cx + 1'b1;
                flush <= !eol;
                if (eol)   tail <= 1'b0;
                if (start) flush_prev <= cut;
                if (cut && start) active <= 1'b0;
                err[0] <= cut && start;
            end else if (sof || pix) begin
                if (sof) begin
                    w <= cfg_w; h <= cfg_h; w_m1 <= cfg_w - 1'b1; h_m1 <= cfg_h - 1'b1;
                    misc <= cfg_misc; misc_prev <= misc;
                    active <= 1'b1;
                    err[0] <= active;
                end
                x <= eol ? {XW{1'b0}} : cx + 1'b1;
                y <= sof ? {{(YW-1){1'b0}}, eol} : y + {{(YW-1){1'b0}}, eol};
                if (eol && row0) tail <= 1'b0;
                if (eol && last_row) begin active <= 1'b0; tail <= 1'b1; end
                err[1] <= (s_last != eol);
            end
            if (take && !sof && !pix) begin         // no frame, or an illegal size
                err[2] <= 1'b1;
                if (s_user) begin active <= 1'b0; err[0] <= active; end
            end
        end
endmodule
