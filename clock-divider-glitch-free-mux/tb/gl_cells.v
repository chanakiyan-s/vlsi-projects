`timescale 1ps/1ps
// Yosys gates with a random delay for each instance (20 to 90 ps). The delays are
// transport delays, so even the shortest glitch reaches the next gate.
`define DLY integer d; initial d = $urandom_range(90, 20);
module \$_NOT_ (input A, output reg Y);           `DLY always @(A)       Y <= #d ~A;       endmodule
module \$_BUF_ (input A, output reg Y);           `DLY always @(A)       Y <= #d A;        endmodule
module \$_AND_ (input A, B, output reg Y);        `DLY always @(A, B)    Y <= #d A & B;    endmodule
module \$_OR_  (input A, B, output reg Y);        `DLY always @(A, B)    Y <= #d A | B;    endmodule
module \$_XOR_ (input A, B, output reg Y);        `DLY always @(A, B)    Y <= #d A ^ B;    endmodule
module \$_MUX_ (input A, B, S, output reg Y);     `DLY always @(A, B, S) Y <= #d S ? B : A; endmodule
module \$_DLATCH_N_ (input E, D, output reg Q);   `DLY always @(E, D) if (!E) Q <= #d D;   endmodule
module \$_DFF_PN0_ (input C, R, D, output reg Q); `DLY always @(posedge C or negedge R) if (!R) Q <= #d 0; else Q <= #d D; endmodule
module \$_DFF_PN1_ (input C, R, D, output reg Q); `DLY always @(posedge C or negedge R) if (!R) Q <= #d 1; else Q <= #d D; endmodule
module \$_DFF_NN0_ (input C, R, D, output reg Q); `DLY always @(negedge C or negedge R) if (!R) Q <= #d 0; else Q <= #d D; endmodule
module \$_DFFE_PN0P_ (input C, R, E, D, output reg Q); `DLY always @(posedge C or negedge R) if (!R) Q <= #d 0; else if (E) Q <= #d D; endmodule
module \$_DFFE_PN0N_ (input C, R, E, D, output reg Q); `DLY always @(posedge C or negedge R) if (!R) Q <= #d 0; else if (!E) Q <= #d D; endmodule
module \$_DFFE_PN1P_ (input C, R, E, D, output reg Q); `DLY always @(posedge C or negedge R) if (!R) Q <= #d 1; else if (E) Q <= #d D; endmodule
