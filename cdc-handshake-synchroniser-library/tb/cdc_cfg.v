`timescale 1ns/1ps
// Settings shared by the simulation models. It is compiled as a second top module,
// so any model can read cdc_cfg.window and the other values.
module cdc_cfg;
    real window = 0;     // ns before a clock edge in which a change may be missed
    real hold   = 0;     // ns after a clock edge in which a change may be caught early
    real dly    = 0;     // worst wire delay of a held data bus, ns
    real skew   = 0;     // worst wire delay of a Gray bus, ns (the best bit has none)
    integer late = 0;    // how often a synchroniser kept the old value
    integer early = 0;   // how often it caught a value that changed after the edge
    integer xs = 0;      // how often a data bit was in motion
endmodule
