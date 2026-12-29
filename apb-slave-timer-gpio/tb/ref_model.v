`timescale 1ns/1ps
// =============================================================================
// Reference model. It watches the bus and the pins, predicts every output on
// every clock, and compares. It is written differently from the RTL on purpose:
//   timer : schedules the absolute clock number of the next tick, no prescaler
//   GPIO  : looks up a history of sampled pin values, one pin at a time
// =============================================================================
module ref_model #(parameter integer N = 16)(
    input wire pclk, input wire presetn,
    input wire psel, input wire penable, input wire pwrite,
    input wire [11:0] paddr, input wire [31:0] pwdata, input wire [3:0] pstrb,
    input wire [31:0] prdata, input wire pready, input wire pslverr,
    input wire [N-1:0] gpio_in, input wire [N-1:0] gpio_out, input wire [N-1:0] gpio_oe,
    input wire timer_pwm, input wire timer_irq, input wire gpio_irq
);
    integer errors = 0, checks = 0;
    // coverage of the awkward same-cycle cases
    integer c_expire = 0, c_oneshot = 0, c_setclr = 0, c_restart = 0, c_stop = 0, c_gpio_setclr = 0;
    integer c_rise = 0, c_fall = 0, c_high = 0, c_low = 0, c_err = 0, c_partial = 0;

    reg [31:0] pins_mask;
    initial pins_mask = (N == 32) ? 32'hFFFF_FFFF : ((32'd1 << N) - 1);

    // timer state
    reg run, per, ie, exp;  reg [15:0] presc;  reg [31:0] load, cmp, left;
    reg [63:0] now, next_tick;
    // gpio state
    reg [31:0] out, dir, ien, typ, pol, stat;
    reg [31:0] h1, h2, h3;                    // pin samples 1, 2 and 3 clocks ago

    reg known, bad;  reg [31:0] exp_rd;
    reg hit_tick, hit_exp, wr, wrote_ctrl, ev, clr;  reg [31:0] nv, old;
    integer i;

    task same(input [31:0] got, input [31:0] want, input [8*12-1:0] m);
        begin
            checks = checks + 1;
            if (got !== want) begin
                errors = errors + 1;
                if (errors < 15) $display("  [ERR] %0s = %h, expected %h (addr %h), t=%0t", m, got, want, paddr, $time);
            end
        end
    endtask

    task lookup(input [11:0] a);              // value and legality of an address
        begin
            known = 1; exp_rd = 0;
            case (a)
                12'h000: exp_rd = {ie, per, run};
                12'h004: exp_rd = presc;
                12'h008: exp_rd = load;
                12'h00C: exp_rd = cmp;
                12'h010: exp_rd = left;
                12'h014: exp_rd = exp;
                12'h100: exp_rd = dir;
                12'h104: exp_rd = out;
                12'h108: exp_rd = h2;
                12'h10C, 12'h110: exp_rd = 0;
                12'h114: exp_rd = ien;
                12'h118: exp_rd = typ;
                12'h11C: exp_rd = pol;
                12'h120: exp_rd = stat;
                default: known = 0;
            endcase
        end
    endtask

    always @(posedge pclk) begin
        if (!presetn) begin
            run = 0; per = 0; ie = 0; exp = 0; presc = 0; load = 0; cmp = 0; left = 0;
            now = 0; next_tick = 0;
            out = 0; dir = 0; ien = 0; typ = pins_mask; pol = pins_mask; stat = 0;
            h1 = 0; h2 = 0; h3 = 0;
        end else begin
            // -------------------------------- compare outputs with the prediction
            same(gpio_out, out, "gpio_out");
            same(gpio_oe, dir, "gpio_oe");
            same(timer_irq, exp && ie, "timer_irq");
            same(gpio_irq, (stat & ien) != 0, "gpio_irq");
            same(timer_pwm, run && left < cmp, "timer_pwm");
            wr = 0;
            if (psel && penable && pready) begin
                lookup(paddr);
                bad = !known || (pwrite && (paddr == 12'h010 || paddr == 12'h108));
                same(pslverr, bad, "PSLVERR");
                if (!pwrite) same(prdata, bad ? 0 : exp_rd, "PRDATA");
                wr = pwrite && !bad;
                if (bad) c_err = c_err + 1;
                if (wr && pstrb != 4'hF) c_partial = c_partial + 1;
                old = (paddr == 12'h014 || paddr == 12'h120) ? 0 : exp_rd;
                for (i = 0; i < 4; i = i + 1) nv[8*i +: 8] = pstrb[i] ? pwdata[8*i +: 8] : old[8*i +: 8];
            end

            // -------------------------------- timer
            hit_tick = run && now == next_tick;
            hit_exp  = hit_tick && left == 0;
            clr = wr && paddr == 12'h014 && nv[0];
            if (hit_exp) begin
                c_expire = c_expire + 1;
                if (clr) c_setclr = c_setclr + 1;
                exp = 1;
            end else if (clr) exp = 0;
            wrote_ctrl = wr && paddr == 12'h000;
            if (hit_tick) begin
                next_tick = now + presc + 1;
                if (left != 0) left = left - 1;
                else if (per)  left = load;
                else begin
                    run = 0; c_oneshot = c_oneshot + 1;
                    if (wrote_ctrl && nv[0])  c_restart = c_restart + 1;
                end
                if (hit_exp && wrote_ctrl && !nv[0]) c_stop = c_stop + 1;
            end
            if (wrote_ctrl) begin
                if (nv[0] && !run) begin left = load; next_tick = now + presc + 1; end
                // stopping freezes the prescaler, but a new start always reloads it
                run = nv[0]; per = nv[1]; ie = nv[2];
            end
            if (wr) case (paddr)
                12'h004: presc = nv[15:0];
                12'h008: load  = nv;
                12'h00C: cmp   = nv;
                default: ;
            endcase

            // -------------------------------- GPIO
            for (i = 0; i < N; i = i + 1) begin
                case ({typ[i], pol[i]})
                    2'b11: begin ev =  h2[i] && !h3[i]; c_rise = c_rise + ev; end
                    2'b10: begin ev = !h2[i] &&  h3[i]; c_fall = c_fall + ev; end
                    2'b01: begin ev =  h2[i];           c_high = c_high + ev; end
                    2'b00: begin ev = !h2[i];           c_low  = c_low  + ev; end
                endcase
                clr = wr && paddr == 12'h120 && nv[i];
                if (typ[i] && ev && clr && stat[i]) c_gpio_setclr = c_gpio_setclr + 1;
                if (ev) stat[i] = 1; else if (clr) stat[i] = 0;
            end
            if (wr) case (paddr)
                12'h100: dir = nv & pins_mask;
                12'h104: out = nv & pins_mask;
                12'h10C: out = out |  (nv & pins_mask);
                12'h110: out = out & ~nv;
                12'h114: ien = nv & pins_mask;
                12'h118: typ = nv & pins_mask;
                12'h11C: pol = nv & pins_mask;
                default: ;
            endcase
            h3 = h2; h2 = h1; h1 = gpio_in;
            now = now + 1;
        end
    end
endmodule
