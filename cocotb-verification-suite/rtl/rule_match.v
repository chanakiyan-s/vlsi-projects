// One filter rule: destination prefix, optional protocol, optional port.
module rule_match (
    input  wire [31:0] rule_ip,
    input  wire [31:0] rule_mask,
    input  wire [31:0] rule_cfg,   // [31] valid [30] action [25] use proto [24] use port
                                   // [23:16] proto [15:0] port
    input  wire [31:0] dst_ip,
    input  wire [7:0]  proto,
    input  wire [15:0] dst_port,
    input  wire        has_port,
    output wire        hit
);
    wire ip_ok    = ((dst_ip ^ rule_ip) & rule_mask) == 32'd0;
    wire proto_ok = !rule_cfg[25] || (proto == rule_cfg[23:16]);
    wire port_ok  = !rule_cfg[24] || (has_port && dst_port == rule_cfg[15:0]);
    wire _unused  = &{1'b0, rule_cfg[30:26]};      // the action is used by the top level
    assign hit = rule_cfg[31] && ip_ok && proto_ok && port_ok;
endmodule
