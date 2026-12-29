// Dimension-ordered routing. The output port is one-hot:
//   bit 0 Local, 1 North (y+1), 2 East (x+1), 3 South (y-1), 4 West (x-1)
// yx = 0: finish the X direction first, then Y.   yx = 1: Y first, then X.
module route_compute #(
    parameter XW = 2,
    parameter YW = 2
) (
    input  wire [XW-1:0] my_x,
    input  wire [YW-1:0] my_y,
    input  wire [XW-1:0] dst_x,
    input  wire [YW-1:0] dst_y,
    input  wire          yx,
    output wire [4:0]    port
);
    wire e = dst_x > my_x;
    wire w = dst_x < my_x;
    wire n = dst_y > my_y;
    wire s = dst_y < my_y;
    wire x_done = !(e | w);
    wire y_done = !(n | s);
    wire use_x  = yx ? y_done : 1'b1;        // may an X move be made now?
    wire use_y  = yx ? 1'b1   : x_done;
    assign port = {w & use_x, s & use_y, e & use_x, n & use_y, x_done & y_done};
endmodule
