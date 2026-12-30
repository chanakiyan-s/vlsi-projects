// Test bench top: driver, cycle-accurate pipeline shadow, scoreboard, coverage sampling.
//
// Plus arguments:
//   +MODE=uniform | constrained | feedback | exhaustive     (exhaustive needs W = 8)
//   +N=number of operations      +CLOSE  stop as soon as coverage is 100%
//   +CURVE  print coverage at growing operation counts      +COV=file  save the bins
//   +STOP_FIRST  end at the first error                     +WAVE  write sim/tb_top.vcd
//   +NOCHECK  switch the checkers off (to show what coverage alone is worth)
`timescale 1ns/1ps
module tb_top;
  import cov_pkg::*;
  import alu_tb_pkg::*;
  parameter int W = 32;

  logic clk = 0, rst_n = 0;
  always #5 clk = ~clk;

  logic         in_valid = 0, in_ready, in_use_acc = 0, out_valid, out_ready = 0, out_err, q_clr = 0, q;
  logic [4:0]   in_op = 0;
  logic [W-1:0] in_a = 0, in_b = 0, out_res;
  logic [3:0]   in_tag = 0, out_flags, out_tag;

  alu_pipe #(.W(W), .TW(4)) dut (.*);

  // ---------------------------------------------------------------- state
  typedef struct {
    longint unsigned res;
    int  flags, err, sat;
    int  op;
    bit  use_acc, wr_acc;
    logic [3:0] tag;
    longint unsigned a, b;
    longint num;
  } exp_t;

  string  mode_s = "constrained", cov_file;
  mode_e  mode;
  longint n_ops = 20000, n_acc = 0, n_out = 0, checks = 0, errors = 0, clocks = 0;
  bit     close_run, curve, stop_first, nocheck, exhaustive;
  alu_coverage  cov;
  alu_generator gen;

  // Shadow of the pipeline: which operation should be in which stage
  exp_t s1, s2, s3;
  bit   v1 = 0, v2 = 0, v3 = 0, xq = 0;
  int   stall_run = 0, idle = 0;
  longint next_mark = 100, closed_at = -1;

  function automatic void fail(string what);
    errors++;
    if (errors <= 5 && !stop_first)
      $display("ERROR at clock %0d: %s (operation %0d: op=%0d a=%h b=%h)", clocks, what, s3.num, s3.op, s3.a, s3.b);
  endfunction

  // ---------------------------------------------------------------- exhaustive stimulus, W = 8
  int ex_op = 0, ex_ab = 0, ex_c = 0;
  bit ex_setup = 1, ex_done = 0;
  // Every pair a, b for every operation code with both values of the carry before it.
  function automatic alu_item ex_next();
    alu_item it = new;
    it.use_acc = 0; it.gap = 0;
    if (ex_setup) begin                      // ADD that leaves the wanted carry
      it.op = ADD; it.a = ex_c == 1 ? 64'hff : 0; it.b = 1;
      ex_setup = 0;
      return it;
    end
    it.op = ex_op; it.a = 64'(ex_ab >> 8); it.b = 64'(ex_ab & 255);
    ex_setup = ex_op <= CMP || is_shift(ex_op) || ex_op == 31;     // operations that touch carry
    if (ex_ab == 65535) begin
      ex_ab = 0; ex_setup = 1;
      if (ex_c == 1) begin ex_c = 0; ex_op++; end else ex_c = 1;
      if (ex_op == 32) ex_done = 1;
    end else ex_ab++;
    return it;
  endfunction

  // ---------------------------------------------------------------- driver (falling edge)
  alu_item cur;
  int  gap_left = 0, hold = 0;
  bit  stop_drive = 0, taken = 0;
  int  rdy_mood = 0, rdy_left = 0, rdy_stall = 0;

  function automatic bit next_out_ready();
    if (exhaustive)      return 1;
    if (mode == UNIFORM) return $urandom_range(1);
    // Episodes: always ready, random, mostly stalled, long stalls
    if (rdy_left == 0) begin rdy_mood = $urandom_range(3); rdy_left = $urandom_range(120, 10); end
    rdy_left--;
    if (rdy_stall > 0) begin rdy_stall--; return 0; end
    case (rdy_mood)
      0: return 1;
      1: return $urandom_range(1);
      2: return $urandom_range(3) == 0;
      default: begin
        if ($urandom_range(9) == 0) rdy_stall = $urandom_range(12, 1);
        return 1;
      end
    endcase
  endfunction

  // Resets in the middle of traffic. The shadow and the model restart too.
  int rst_left = 0, resets = 0;
  function automatic bit want_reset();
    int occ = int'(v1) + int'(v2) + int'(v3);
    if (exhaustive || stop_drive) return 0;
    if (mode == FEEDBACK && cov.cp_reset.hits[occ] == 0) return $urandom_range(199) == 0;
    return $urandom_range(1999) == 0;
  endfunction

  always @(negedge clk) if (!rst_n) begin
    if (rst_left > 0) begin
      rst_left--;
      if (rst_left == 0) rst_n = 1;
    end
  end else if (want_reset()) begin
    cov.cp_reset.sample(int'(v1) + int'(v2) + int'(v3));
    cov.prev_op = FREE;
    rst_n = 0; rst_left = $urandom_range(3, 1); resets++;
    in_valid = 0; cur = null; taken = 0; q_clr = 0;
    n_out = n_acc;                           // operations in the pipeline are gone, as they should be
    v1 = 0; v2 = 0; v3 = 0; xq = 0; idle = 0; stall_run = 0;
    model_reset();
    #1;                                      // asynchronous: must work without a clock edge
    if (!nocheck) begin
      checks += 3;
      if (out_valid !== 0) fail("out_valid is not cleared by reset");
      if (q !== 0)         fail("q is not cleared by reset");
      if (in_ready !== 1)  fail("in_ready is low after reset");
    end
  end else begin
    if (taken || cur == null) begin
      in_valid = 0; cur = null;
      if (!stop_drive) begin
        cur = exhaustive ? ex_next() : gen.next();
        gap_left = cur.gap;
      end
    end
    if (cur != null) begin
      if (gap_left > 0) begin
        gap_left--;
        in_op = 5'($urandom); in_a = W'(gen.rnd64()); in_b = W'(gen.rnd64()); in_use_acc = 1'($urandom);
      end else if (!in_valid) begin
        in_valid = 1; in_op = cur.op[4:0]; in_a = W'(cur.a); in_b = W'(cur.b);
        in_use_acc = cur.use_acc; in_tag = 4'($urandom);
      end
    end
    out_ready = next_out_ready();
    q_clr = exhaustive ? 0 : mode == UNIFORM ? 1'($urandom) : $urandom_range(9) == 0;
  end

  // ---------------------------------------------------------------- monitor and checkers (rising edge)
  always @(posedge clk) if (rst_n) begin
    bit x_hazard, x_ready, free3, free2, go1, go2, acc, out_fire;
    int occ;
    exp_t e;
    clocks++;
    // What the pipeline must do on this clock, from the shadow alone
    free3    = !v3 || out_ready;
    free2    = !v2 || free3;
    x_hazard = v1 && s1.use_acc && v2 && s2.wr_acc;
    go1      = v1 && !x_hazard && free2;
    go2      = v2 && free3;
    x_ready  = !v1 || go1;
    out_fire = v3 && out_ready;
    occ      = int'(v1) + int'(v2) + int'(v3);

    if (!nocheck) begin
      checks += 3;
      if (in_ready !== x_ready) fail($sformatf("in_ready is %b, expected %b", in_ready, x_ready));
      if (out_valid !== v3)     fail($sformatf("out_valid is %b, expected %b", out_valid, v3));
      if (q !== xq)             fail($sformatf("q is %b, expected %b", q, xq));
      if (v3) begin             // on every clock, so a value that changes during a stall is caught
        checks += 4;
        if (out_res !== W'(s3.res))        fail($sformatf("result is %h, expected %h", out_res, W'(s3.res)));
        if (out_flags !== s3.flags[3:0])   fail($sformatf("flags NZCV are %b, expected %b", out_flags, s3.flags[3:0]));
        if (out_err !== s3.err[0])         fail($sformatf("err is %b, expected %b", out_err, s3.err[0]));
        if (out_tag !== s3.tag)            fail($sformatf("tag is %h, expected %h", out_tag, s3.tag));
      end
    end

    if (!exhaustive) begin
      cov.cx_pipe.sample(occ, int'(in_valid), int'(out_ready));
      cov.cx_q.sample(int'(xq), int'(q_clr), int'(go2 && s2.sat != 0));
      if (x_hazard) cov.cp_hazard.sample(int'(!free2));
      if (occ == 3 && !out_ready) stall_run++;
      else begin
        if (stall_run > 0) cov.cp_stall.sample(stall_run < 4 ? stall_run - 1 : stall_run < 8 ? 3 : 4);
        stall_run = 0;
      end
    end

    // The accept decision uses the expected ready, so model and coverage do not depend on the DUT
    acc = in_valid && x_ready;
    if (acc) begin
      longint res, a_eff; int flags, err, sat, c_in;
      model_step(W, int'(in_op), longint'(64'(in_a)), longint'(64'(in_b)), int'(in_use_acc), res, flags, err, sat, a_eff, c_in);
      n_acc++;
      e.res = res; e.flags = flags; e.err = err; e.sat = sat; e.op = int'(in_op); e.tag = in_tag;
      e.use_acc = in_use_acc; e.wr_acc = err == 0 && int'(in_op) != CMP;
      e.a = a_eff; e.b = 64'(in_b); e.num = n_acc;
      if (!exhaustive) cov.sample_op(cur, a_eff, c_in, flags, idle);
      idle = 0;
    end else if (!in_valid) idle++;
    taken = acc;

    if (go2 && s2.sat != 0) xq = 1; else if (q_clr) xq = 0;
    if (out_fire) n_out++;
    if (free3) begin v3 = v2; s3 = s2; end
    if (free2) begin v2 = go1; s2 = s1; end
    if (x_ready) begin v1 = acc; s1 = e; end

    // ------------------------------------------------ progress and end of test
    if (acc && !exhaustive) begin
      if (curve && n_acc == next_mark) begin
        $display("CURVE %0d %0.3f", n_acc, cov.pct());
        next_mark = longint'(real'(next_mark) * 1.2589254 + 0.5);
      end
      if (closed_at < 0 && cov.hit() == cov.total()) closed_at = n_acc;
    end
    if (exhaustive ? ex_done : (n_acc >= n_ops || (close_run && closed_at >= 0))) stop_drive = 1;
    if (stop_first && errors > 0) begin
      $display("FIRST_ERROR operation %0d", n_acc);
      $finish;
    end
    if (stop_drive && cur == null && !v1 && !v2 && !v3) finish_run();
  end

  function automatic void finish_run();
    if (n_out != n_acc) fail("operations were lost");
    if (n_acc == 0) fail("nothing was tested");
    if (!exhaustive) begin
      if (cov.bad() != 0) fail("a bin marked impossible was hit");
      if (!stop_first) cov.report();
      if (closed_at >= 0) $display("CLOSED_AT %0d", closed_at);
      else                $display("CLOSED_AT never");
      if (cov_file != "") cov.save(cov_file);
      $display("COVERAGE %0d of %0d bins = %0.2f%%", cov.hit(), cov.total(), cov.pct());
    end
    $display("RESULT %s W=%0d mode=%s operations=%0d clocks=%0d resets=%0d checks=%0d errors=%0d",
             errors == 0 ? "PASS" : "FAIL", W, mode_s, n_acc, clocks, resets, checks, errors);
`ifdef CODECOV
    $c("Verilated::threadContextp()->coveragep()->write(\"build/codecov.dat\");");
`endif
    $finish;
  endfunction

  initial begin
    void'($value$plusargs("MODE=%s", mode_s));
    void'($value$plusargs("N=%d", n_ops));
    void'($value$plusargs("COV=%s", cov_file));
    close_run  = $test$plusargs("CLOSE") != 0;
    curve      = $test$plusargs("CURVE") != 0;
    stop_first = $test$plusargs("STOP_FIRST") != 0;
    nocheck    = $test$plusargs("NOCHECK") != 0;
    case (mode_s)
      "uniform":     mode = UNIFORM;
      "constrained": mode = CONSTRAINED;
      "feedback":    mode = FEEDBACK;
      "exhaustive":  begin mode = CONSTRAINED; exhaustive = 1; end
      default: $fatal(1, "unknown MODE");
    endcase
    if (exhaustive && W != 8) $fatal(1, "exhaustive mode needs W = 8");
    if ($test$plusargs("WAVE") != 0) begin
      $dumpfile("sim/tb_top.vcd");
      $dumpvars(1, dut);
    end
    model_reset();
    rst_left = 3;
    cov = new(W);
    gen = new(W, mode, cov);
  end

  initial begin                    // watchdog in simulated time
    #(64'd10_000_000_000);
    $display("RESULT FAIL W=%0d mode=%s watchdog", W, mode_s);
    $finish;
  end
endmodule
