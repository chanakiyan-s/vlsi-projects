// Reference model of the core, written from its description and with ordinary
// integer arithmetic, not from the RTL. One call of model_step is one clock.
reg        m_v1, m_carry, m_zero, m_ovf, m_run, m_tc;
reg  [2:0] m_op;
reg  [7:0] m_d, m_acc;
integer    m_tmr;
reg        m_half;        // carry into the upper half of the timer, before the test point

task model_reset;
    begin
        m_v1 = 0; m_carry = 0; m_zero = 0; m_ovf = 0; m_run = 0; m_tc = 0;
        m_op = 0; m_d = 0; m_acc = 0; m_tmr = 0; m_half = 0;
    end
endtask

task model_step(input valid, input [2:0] op, input [7:0] data, input en, input force_carry);
    integer a, b, sa, sb, r, sr, lo, hi;
    reg     go;
    begin
        lo = m_tmr % 128; hi = m_tmr / 128;
        m_half = m_run && en && lo == 127;
        go     = m_half || force_carry;
        // timer
        if (m_v1 && m_op == 6) begin
            m_tmr = m_d * 64; m_run = 1; m_tc = 0;
        end else begin
            if (m_run && en) lo = (lo + 1) % 128;
            if (go && hi == 127) begin m_tc = 1; m_run = 0; end
            if (go) hi = (hi + 1) % 128;
            // Synthesis also uses the net "half" to clear tmr[6] when the lower
            // half wraps, so the test point clears that bit too. Test mode only.
            if (force_carry) lo = lo % 64;
            m_tmr = hi * 128 + lo;
        end
        // ALU
        if (m_v1 && m_op != 6) begin
            a = m_acc; b = m_d;
            sa = a > 127 ? a - 256 : a;
            sb = b > 127 ? b - 256 : b;
            r = 0; sr = 0;
            case (m_op)
                0: r = b;
                1: begin r = a + b;           sr = sa + sb; end
                2: begin r = a - b;           sr = sa - sb; end
                3: r = a & b;
                4: r = a | b;
                5: r = a ^ b;
                7: begin r = a + b + m_carry; sr = sa + sb + m_carry; end
                default: ;
            endcase
            if (m_op == 1 || m_op == 7) m_carry = r > 255;
            if (m_op == 2)              m_carry = a >= b;       // carry = no borrow
            if (m_op == 1 || m_op == 2 || m_op == 7) m_ovf = sr > 127 || sr < -128;
            m_acc  = r & 255;
            m_zero = m_acc == 0;
        end
        // command register
        m_v1 = valid;
        if (valid) begin m_op = op; m_d = data; end
    end
endtask
