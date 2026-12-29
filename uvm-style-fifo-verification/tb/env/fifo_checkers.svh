// Checker 1: transaction scoreboard. Words must come out in the order they went in.
// It trusts the DUT's full, empty and rvalid to know what was accepted, so it
// checks the data path, not the flags.
class fifo_scoreboard extends mu_component;
  `mu_component_utils(fifo_scoreboard)
  fifo_cfg cfg;
  mu_analysis_fifo #(fifo_wr_item) wr_f;
  mu_analysis_fifo #(fifo_rd_item) rd_f;
  mu_analysis_fifo #(fifo_cycle)   cyc_f;
  logic [31:0] expected[$];
  int n_words;
  int n_dropped;                           // removed by a flush or a reset

  function new(string name, mu_component parent);
    super.new(name, parent);
  endfunction
  virtual function void build_phase();
    cfg = fifo_cfg::find(this);
    wr_f  = new("wr_f", this);
    rd_f  = new("rd_f", this);
    cyc_f = new("cyc_f", this);
  endfunction

  // The three monitors report in an unknown order within one clock edge. All
  // reports are in by the falling edge, and are then handled in a fixed order:
  // reads, flush or reset, writes.
  virtual task run_phase();
    fifo_wr_item w;
    fifo_rd_item r;
    fifo_cycle   c;
    forever begin
      @(negedge cfg.vif.clk);
      while (rd_f.try_get(r)) check_word(r.data);
      while (cyc_f.try_get(c))
        if (!c.rst_n || c.flush) begin
          n_dropped += expected.size();
          expected.delete();
        end
      while (wr_f.try_get(w)) expected.push_back(w.data);
    end
  endtask

  function void check_word(logic [31:0] got);
    logic [31:0] want;
    if (expected.size() == 0) begin
      `mu_error("SCOREBOARD", $sformatf("read %h, but nothing was stored", got))
      return;
    end
    want = expected.pop_front();
    n_words++;
    if (got !== want) `mu_error("SCOREBOARD", $sformatf("read %h, expected %h", got, want))
  endfunction

  virtual function void check_phase();
    if (expected.size() != 0)
      `mu_error("SCOREBOARD", $sformatf("%0d words went in and never came out", expected.size()))
    if (n_words == 0) `mu_error("SCOREBOARD", "no word was compared: the test did nothing")
  endfunction
endclass

// Checker 2: cycle-accurate reference model. It gets only the DUT's inputs,
// keeps its own queue, and predicts every output on every clock.
class fifo_model extends mu_subscriber #(fifo_cycle);
  `mu_component_utils(fifo_model)
  fifo_cfg     cfg;
  logic [31:0] q[$];
  bit          m_ovf, m_unf, m_rvalid;
  logic [31:0] m_rdata;
  bit          started;                    // the first reset has been seen
  int          n_checks, n_ovf, n_unf, n_wr, n_rd;

  function new(string name, mu_component parent);
    super.new(name, parent);
  endfunction
  virtual function void build_phase();
    cfg = fifo_cfg::find(this);
  endfunction

  function void cmp(int cyc, string what, logic [31:0] got, logic [31:0] want);
    n_checks++;
    if (got !== want)
      `mu_error("MODEL", $sformatf("clock %0d: %s is %h, expected %h", cyc, what, got, want))
  endfunction

  virtual function void write(fifo_cycle t);
    if (!t.rst_n) begin                    // reset is asynchronous: it has acted already
      q.delete();
      m_ovf = 0; m_unf = 0; m_rvalid = 0; m_rdata = 0;
      started = 1;
    end
    if (!started) return;
    check_outputs(t);
    if (t.rst_n) step(t);
  endfunction

  function void check_outputs(fifo_cycle t);
    cmp(t.cyc, "count",        t.count,             q.size());
    cmp(t.cyc, "full",         32'(t.full),         32'(q.size() == cfg.depth));
    cmp(t.cyc, "empty",        32'(t.empty),        32'(q.size() == 0));
    cmp(t.cyc, "almost_full",  32'(t.almost_full),  32'(q.size() >= cfg.af_level));
    cmp(t.cyc, "almost_empty", 32'(t.almost_empty), 32'(q.size() <= cfg.ae_level));
    cmp(t.cyc, "overflow",     32'(t.overflow),     32'(m_ovf));
    cmp(t.cyc, "underflow",    32'(t.underflow),    32'(m_unf));
    if (cfg.fwft) begin
      cmp(t.cyc, "rvalid", 32'(t.rvalid), 32'(q.size() != 0));
      if (q.size() != 0) cmp(t.cyc, "rdata", t.rdata, q[0]);
    end else begin
      cmp(t.cyc, "rvalid", 32'(t.rvalid), 32'(m_rvalid));
      cmp(t.cyc, "rdata",  t.rdata, m_rdata);          // rdata must also hold its value
    end
  endfunction

  function void step(fifo_cycle t);
    int n0;
    n0         = q.size();
    m_ovf    = 0;
    m_unf    = 0;
    m_rvalid = 0;
    if (t.flush) q.delete();
    else begin
      if (t.rd_en) begin
        if (n0 == 0) begin m_unf = 1; n_unf++; end
        else begin m_rdata = q.pop_front(); m_rvalid = 1; n_rd++; end
      end
      if (t.wr_en) begin
        if (n0 == cfg.depth) begin m_ovf = 1; n_ovf++; end
        else begin q.push_back(t.wdata); n_wr++; end
      end
    end
  endfunction
endclass

// Functional coverage: did the tests reach the interesting situations?
class fifo_coverage extends mu_subscriber #(fifo_cycle);
  `mu_component_utils(fifo_coverage)
  fifo_cfg      cfg;
  mu_coverpoint level_x_op, level_x_flush, reset_level, data_kind;
  mu_coverpoint wr_run, rd_run, err_run, threshold, wrap;
  mu_coverpoint all_cp[$];
  int           first_total[$], first_cycle[$];   // bins covered so far, and when
  string        first_bin[$];
  int           n_cov;
  // history
  int  prev_level, next_level, run_w, run_r, run_o, run_u, wr_idx, rd_idx, cycles;
  bit  prev_af, prev_ae, prev_rst_n, have_prev;

  function new(string name, mu_component parent);
    super.new(name, parent);
  endfunction

  function mu_coverpoint cp(string n);
    mu_coverpoint c;
    c = new(n);
    all_cp.push_back(c);
    return c;
  endfunction

  virtual function void build_phase();
    string lv[5];
    string op[4];
    bit    ign[5];
    cfg = fifo_cfg::find(this);
    lv[0] = "empty"; lv[1] = "one"; lv[2] = "middle"; lv[3] = "full-1"; lv[4] = "full";
    op[0] = "idle";  op[1] = "rd";  op[2] = "wr";     op[3] = "wr+rd";
    ign[1] = cfg.depth < 3;                // with 2 words, "one" is "full-1"
    ign[2] = cfg.depth < 4;
    level_x_op    = cp("level_x_op");
    level_x_flush = cp("level_x_flush");
    reset_level   = cp("reset_level");
    for (int l = 0; l < 5; l++) begin
      for (int o = 0; o < 4; o++) begin
        level_x_op.add_bin({lv[l], "/", op[o]}, ign[l]);
        level_x_flush.add_bin({lv[l], "/", op[o]}, ign[l]);
      end
      reset_level.add_bin(lv[l], ign[l]);
    end
    data_kind = cp("data_kind");
    data_kind.add_bin("all_zeros");
    data_kind.add_bin("all_ones");
    data_kind.add_bin("other", cfg.dw == 1);
    wr_run = cp("write_run");              // accepted writes in a row
    rd_run = cp("read_run");
    wr_run.add_bin("1");   rd_run.add_bin("1");
    wr_run.add_bin("2..DEPTH-1", cfg.depth < 3);
    rd_run.add_bin("2..DEPTH-1", cfg.depth < 3);
    wr_run.add_bin("DEPTH+"); rd_run.add_bin("DEPTH+");
    err_run = cp("error_run");
    err_run.add_bin("overflow_once");
    err_run.add_bin("overflow_again");
    err_run.add_bin("underflow_once");
    err_run.add_bin("underflow_again");
    threshold = cp("threshold");
    threshold.add_bin("almost_full_rises");
    threshold.add_bin("almost_full_falls");
    threshold.add_bin("almost_empty_rises");
    threshold.add_bin("almost_empty_falls");
    wrap = cp("wrap");
    wrap.add_bin("write_pointer");
    wrap.add_bin("read_pointer");
  endfunction

  function int level_of(int n);
    if (n == 0)             return 0;
    if (n >= cfg.depth)     return 4;
    if (n == cfg.depth - 1) return 3;
    if (n == 1)             return 1;
    return 2;
  endfunction

  function void hit(mu_coverpoint c, int b);
    if (c.sample(b)) begin
      n_cov++;
      first_total.push_back(n_cov);
      first_cycle.push_back(cycles);
      first_bin.push_back({c.name, ":", c.bin_name[b]});
    end
  endfunction

  virtual function void write(fifo_cycle t);
    int op, lv;
    cycles++;
    if (!t.rst_n) begin
      if (prev_rst_n && have_prev) hit(reset_level, level_of(next_level));
      run_w = 0; run_r = 0; run_o = 0; run_u = 0; wr_idx = 0; rd_idx = 0;
      prev_rst_n = 0; have_prev = 1;
      return;
    end
    lv = level_of(t.count);
    op = {30'd0, t.wr_en, t.rd_en};
    if (t.flush) hit(level_x_flush, lv * 4 + op);
    else         hit(level_x_op,    lv * 4 + op);

    if (prev_rst_n && have_prev) begin
      if (t.almost_full  && !prev_af) hit(threshold, 0);
      if (!t.almost_full  && prev_af) hit(threshold, 1);
      if (t.almost_empty && !prev_ae) hit(threshold, 2);
      if (!t.almost_empty && prev_ae) hit(threshold, 3);
    end
    prev_af = t.almost_full;
    prev_ae = t.almost_empty;

    if (t.do_wr()) begin
      hit(data_kind, (t.wdata == 0) ? 0 : (t.wdata == cfg.mask('1)) ? 1 : 2);
      run_w++;
      hit(wr_run, (run_w >= cfg.depth) ? 2 : (run_w >= 2) ? 1 : 0);
      if (wr_idx == cfg.depth - 1) begin hit(wrap, 0); wr_idx = 0; end
      else wr_idx++;
    end else run_w = 0;
    if (t.do_rd()) begin
      run_r++;
      hit(rd_run, (run_r >= cfg.depth) ? 2 : (run_r >= 2) ? 1 : 0);
      if (rd_idx == cfg.depth - 1) begin hit(wrap, 1); rd_idx = 0; end
      else rd_idx++;
    end else run_r = 0;
    if (t.wr_en && t.full && !t.flush) begin
      run_o++;
      hit(err_run, (run_o > 1) ? 1 : 0);
    end else run_o = 0;
    if (t.rd_en && t.empty && !t.flush) begin
      run_u++;
      hit(err_run, (run_u > 1) ? 3 : 2);
    end else run_u = 0;
    if (t.flush) begin wr_idx = 0; rd_idx = 0; end

    next_level = t.flush ? 0 : t.count + int'(t.do_wr()) - int'(t.do_rd());
    prev_rst_n = 1;
    have_prev  = 1;
  endfunction

  function int total();
    total = 0;
    for (int i = 0; i < all_cp.size(); i++) total += all_cp[i].total();
  endfunction

  virtual function void report_phase();
    int f;
    if (cfg.cov_file == "") return;
    f = $fopen(cfg.cov_file, "w");
    for (int i = 0; i < all_cp.size(); i++)
      for (int b = 0; b < all_cp[i].bin_name.size(); b++)
        if (!all_cp[i].ignored[b])
          $fdisplay(f, "bin %s %s %0d", all_cp[i].name, all_cp[i].bin_name[b], all_cp[i].hits[b]);
    for (int i = 0; i < first_total.size(); i++)
      $fdisplay(f, "new %0d %0d %s", first_cycle[i], first_total[i], first_bin[i]);
    $fdisplay(f, "end %0d %0d", cycles, total());
    $fclose(f);
  endfunction
endclass
