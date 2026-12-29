// ------------------------------------------------- sequences for one agent each
class fifo_wr_seq extends mu_sequence #(fifo_wr_item);
  `mu_object_utils(fifo_wr_seq)
  fifo_cfg cfg;
  int      n        = 1;
  int      idle_pct = 0;
  bit      polite   = 0;
  function new(string name = "wr_seq");
    super.new(name);
  endfunction
  virtual task body();
    fifo_wr_item it;
    for (int i = 0; i < n; i++) begin
      it = fifo_wr_item::type_id::create("it");
      start_item(it);
      it.do_randomize(cfg, idle_pct);
      it.polite = polite;
      finish_item(it);
    end
  endtask
endclass

class fifo_rd_seq extends mu_sequence #(fifo_rd_item);
  `mu_object_utils(fifo_rd_seq)
  fifo_cfg cfg;
  int      n        = 1;
  int      idle_pct = 0;
  bit      polite   = 0;
  function new(string name = "rd_seq");
    super.new(name);
  endfunction
  virtual task body();
    fifo_rd_item it;
    for (int i = 0; i < n; i++) begin
      it = fifo_rd_item::type_id::create("it");
      start_item(it);
      it.do_randomize(cfg, idle_pct);
      it.polite = polite;
      finish_item(it);
    end
  endtask
endclass

class fifo_ctrl_seq extends mu_sequence #(fifo_ctrl_item);
  `mu_object_utils(fifo_ctrl_seq)
  ctrl_kind_e kind;
  int         delay;
  int         len = 1;
  function new(string name = "ctrl_seq");
    super.new(name);
  endfunction
  virtual task body();
    fifo_ctrl_item it;
    it = fifo_ctrl_item::type_id::create("it");
    start_item(it);
    it.kind  = kind;
    it.delay = delay;
    it.len   = len;
    finish_item(it);
  endtask
endclass

// ------------------------- virtual sequences: coordinate the three agents
virtual class fifo_vseq extends mu_sequence #(mu_sequence_item);
  fifo_vsequencer vs;                      // "p_sequencer" in real UVM
  fifo_cfg        cfg;
  function new(string name = "vseq");
    super.new(name);
  endfunction
  function void attach(fifo_vsequencer s);
    vs  = s;
    cfg = s.cfg;
  endfunction

  task wr(int n, int idle_pct = 0, bit polite = 0);
    fifo_wr_seq s;
    s = fifo_wr_seq::type_id::create("s");
    s.cfg = cfg; s.n = n; s.idle_pct = idle_pct; s.polite = polite;
    s.start(vs.wr_sqr);
  endtask
  task rd(int n, int idle_pct = 0, bit polite = 0);
    fifo_rd_seq s;
    s = fifo_rd_seq::type_id::create("s");
    s.cfg = cfg; s.n = n; s.idle_pct = idle_pct; s.polite = polite;
    s.start(vs.rd_sqr);
  endtask
  task ctrl(ctrl_kind_e kind, int delay = 0, int len = 1);
    fifo_ctrl_seq s;
    s = fifo_ctrl_seq::type_id::create("s");
    s.kind = kind; s.delay = delay; s.len = len;
    s.start(vs.ctrl_sqr);
  endtask
  task clocks(int n);
    repeat (n) @(posedge cfg.vif.clk);
  endtask
  // Take out what is left, so the scoreboard can prove that nothing was lost.
  task drain();
    int tries;
    clocks(3);
    tries = 0;
    while (!cfg.vif.empty && tries < 4 * cfg.depth) begin
      rd(1, 0, 1);
      clocks(2);
      tries++;
    end
    clocks(3);
  endtask
endclass

// Fill and empty gently: no overflow or underflow may happen.
class smoke_vseq extends fifo_vseq;
  `mu_object_utils(smoke_vseq)
  function new(string name = "smoke_vseq");
    super.new(name);
  endfunction
  virtual task body();
    wr(cfg.depth, 0, 1);
    rd(cfg.depth, 0, 1);
    fork
      wr(4 * cfg.depth, 20, 1);
      rd(4 * cfg.depth, 20, 1);
    join
  endtask
endclass

// Past full, past empty, several laps, starting from different pointer values.
class fill_drain_vseq extends fifo_vseq;
  `mu_object_utils(fill_drain_vseq)
  function new(string name = "fill_drain_vseq");
    super.new(name);
  endfunction
  virtual task body();
    for (int k = 0; k < 5; k++) begin
      wr(cfg.depth + 3);
      clocks(2);
      rd(cfg.depth + 3);
      clocks(2);
      wr(1);
      rd(1);
    end
    wr(cfg.depth + 2, 60);
    rd(cfg.depth + 2, 60);
  endtask
endclass

// Read and write in the same clock, at every fill level.
class streaming_vseq extends fifo_vseq;
  `mu_object_utils(streaming_vseq)
  function new(string name = "streaming_vseq");
    super.new(name);
  endfunction
  virtual task body();
    for (int lv = 0; lv <= cfg.depth; lv++) begin
      drain();
      if (lv > 0) wr(lv, 0, 1);
      fork
        wr(2 * cfg.depth + 3);
        rd(2 * cfg.depth + 3);
      join
    end
  endtask
endclass

// Stay at full, then at empty, with read and write colliding there.
class boundary_vseq extends fifo_vseq;
  `mu_object_utils(boundary_vseq)
  function new(string name = "boundary_vseq");
    super.new(name);
  endfunction
  virtual task body();
    for (int k = 0; k < 4; k++) begin
      drain();                             // else the polite writer below could wait forever
      wr(cfg.depth, 0, 1);
      fork
        wr(60);
        rd(20, 60);
      join
      drain();
      fork
        wr(20, 60);
        rd(60);
      join
    end
  endtask
endclass

// Flush or reset at every fill level, with every mix of traffic around it.
class clear_vseq extends fifo_vseq;
  `mu_object_utils(clear_vseq)
  ctrl_kind_e kind = CTRL_FLUSH;
  function new(string name = "clear_vseq");
    super.new(name);
  endfunction
  virtual task body();
    int lv[5];
    lv[0] = 0; lv[1] = 1; lv[2] = cfg.depth / 2; lv[3] = cfg.depth - 1; lv[4] = cfg.depth;
    for (int l = 0; l < 5; l++)
      for (int mix = 0; mix < 4; mix++) begin
        drain();
        if (lv[l] > 0) wr(lv[l], 0, 1);
        clocks(2);
        fork                               // all start in the same clock
          begin if (mix >= 2)     wr(4); end
          begin if (mix % 2 == 1) rd(4); end
          ctrl(kind, 0, 1 + l % 3);
        join
        wr(2);                             // the FIFO must work right after it
        rd(1);
      end
  endtask
endclass

class reset_vseq extends clear_vseq;
  `mu_object_utils(reset_vseq)
  function new(string name = "reset_vseq");
    super.new(name);
    kind = CTRL_RESET;
  endfunction
endclass

// Random traffic in episodes. Each episode has its own mood (fast writer, slow
// reader, ...). This pushes the level to both ends.
class random_vseq extends fifo_vseq;
  `mu_object_utils(random_vseq)
  function new(string name = "random_vseq");
    super.new(name);
  endfunction
  function int mood();
    case ($urandom % 6)
      0, 1:    return 0;
      2:       return 20;
      3:       return 50;
      4:       return 80;
      default: return 95;
    endcase
  endfunction
  task maybe_clear(int span);
    if ($urandom % 100 < 40)
      ctrl(($urandom % 4 == 0) ? CTRL_RESET : CTRL_FLUSH, $urandom % span, 1 + $urandom % 2);
  endtask
  virtual task body();
    int left, nw, nr;
    left = cfg.n_items;
    while (left > 0) begin
      nw = $urandom % (2 * cfg.depth + 8);
      nr = $urandom % (2 * cfg.depth + 8);
      fork
        wr(nw, mood());
        rd(nr, mood());
        maybe_clear(2 * cfg.depth);
      join
      left -= nw + nr + 1;
    end
  endtask
endclass

// The naive way, for comparison: every signal is a fair coin on every clock.
class uniform_vseq extends fifo_vseq;
  `mu_object_utils(uniform_vseq)
  function new(string name = "uniform_vseq");
    super.new(name);
  endfunction
  task clears(int n);
    for (int i = 0; i < n; i++)
      ctrl(($urandom % 4 == 0) ? CTRL_RESET : CTRL_FLUSH, $urandom % 128);
  endtask
  virtual task body();
    fork
      wr(cfg.n_items / 2, 50);
      rd(cfg.n_items / 2, 50);
      clears(cfg.n_items / 64);            // one clear in about 64 clocks
    join
  endtask
endclass
