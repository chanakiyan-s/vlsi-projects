// `PROP(name, expression) is an assertion with a name.
// Icarus Verilog does not accept a label in front of assert, so there it prints.
`ifndef PROP
 `ifdef __ICARUS__
  `define PROP(name, expr) if ((expr) !== 1'b1) $display("PROPERTY FAILED: %s", `"name`");
 `else
  `define PROP(name, expr) name: assert (expr);
 `endif
`endif
