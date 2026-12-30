// Connects core_monitor to the core. `CORE is the path of the rv32_core instance.
    core_monitor #(.ROM_BYTES(ROM_BYTES), .RAM_BYTES(RAM_BYTES)) mon (
        .clk(`CORE.clk), .rst_n(`CORE.rst_n), .go(`CORE.go), .ex_done(`CORE.ex_done), .ex_trap(`CORE.ex_trap),
        .mem_fault(`CORE.mem_fault), .id_move(!`CORE.hold && !`CORE.flush),
        .ex_instr(`CORE.idex_instr), .mem_pc(`CORE.exmem_pc), .mem_valid(`CORE.exmem_valid),
        .rf_we(`CORE.u_rf.we), .rf_rd(`CORE.u_rf.waddr), .rf_val(`CORE.u_rf.wdata),
        .t_en(`CORE.u_csr.trap), .t_irq(`CORE.u_csr.trap_irq), .t_code(`CORE.u_csr.trap_code),
        .t_pc(`CORE.u_csr.trap_pc), .t_val(`CORE.u_csr.trap_val),
        .haddr(`CORE.haddr), .htrans(`CORE.htrans), .hwrite(`CORE.hwrite), .hsize(`CORE.hsize), .hwdata(`CORE.hwdata),
        .hrdata(`CORE.hrdata), .hready(`CORE.hready), .hresp(`CORE.hresp),
        .irq_timer(`CORE.irq_timer), .irq_ext(`CORE.irq_ext), .sleeping(`CORE.sleeping),
        .load_use(`CORE.load_use), .csr_wait(`CORE.csr_wait), .ex_wait(`CORE.ex_wait), .ex_jump(`CORE.ex_live && `CORE.ex_jump || `CORE.idex_valid && `CORE.mem_fault && `CORE.ex_jump),
        .ex_mem(`CORE.idex_valid && `CORE.is_mem && !`CORE.ex_trap), .ex_csr(`CORE.idex_valid && `CORE.idex_csr && !`CORE.ex_trap),
        .ex_fencei(`CORE.idex_fencei),
        .fwd({`CORE.fwd_b_wb, `CORE.fwd_a_wb, `CORE.fwd_b_mem, `CORE.fwd_a_mem} & {4{`CORE.idex_valid}}));
