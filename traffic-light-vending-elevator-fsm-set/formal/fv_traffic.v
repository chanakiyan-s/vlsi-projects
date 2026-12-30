// Proof for the traffic light: any cars, buttons, emergencies and ticks, for ever.
`default_nettype none
// The waiting time is measured from outside, on the lamps. They are one clock behind the
// state, so a request can look up to two ticks older than it is: 38 in place of the calculated 36.
module fv_traffic #(parameter LIM_S = 38, LIM_P = 41) (input wire clk, tick, cm, cs, pb, em, es, night);
    reg run = 0;                                    // reset in the first clock only
    always @(posedge clk) run <= 1;
    wire [2:0] m, s, m1, s1, c0, c1; wire w, d, p, f, w1, d1, p1, f1;
    traffic_top #(.ONEHOT(0)) a (clk, run, tick, cm, cs, pb, em, es, night, m, s, w, d, p, f, c0);
    traffic_top #(.ONEHOT(1)) b (clk, run, tick, cm, cs, pb, em, es, night, m1, s1, w1, d1, p1, f1, c1);

    reg [2:0] mq = 4, sq = 4;
    reg [6:0] ws = 0, wp = 0;                       // ticks since the request, no emergency, no night
    reg       qs = 0, qp = 0;
    reg       side_wait = 0;                        // a car came while side was not green
    wire      calm = !(em || es || night);
    always @(posedge clk) if (run) begin
        mq <= m; sq <= s;
        side_wait <= s != 1 && (side_wait || cs);
        qs <= calm && (qs || !side_wait);
        qp <= calm && (qp || !p);
        ws <= (!side_wait || !qs || !calm) ? 0 : (tick && !(&ws)) ? ws + 1 : ws;
        wp <= (!p         || !qp || !calm) ? 0 : (tick && !(&wp)) ? wp + 1 : wp;
    end
    always @* if (run) begin
`ifdef SAFE
        assert (!((m[0] | m[1]) && s[0]));          // main yellow may flash together with side red
        assert (!((s[0] | s[1]) && m[0]));
        assert (!(m[1] && s[1]));
        assert (!w || (m == 4 && s == 4));          // people walk only when all cars have red
        assert (mq != 1 || m == 1 || m == 2);       // green is followed by yellow
        assert (sq != 1 || s == 1 || s == 2);
        assert (!f);                                // no false alarm: yellow always long enough, never dark
`endif
`ifdef SAME
        assert ({m, s, w, d, p, f} == {m1, s1, w1, d1, p1, f1});
`endif
`ifdef WAIT_S
        assert (ws <= LIM_S);
`endif
`ifdef WAIT_P
        assert (wp <= LIM_P);
`endif
    end
endmodule
`default_nettype wire
