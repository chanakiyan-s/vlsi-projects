// Three agents: write port, read port, and control (flush and reset).
// Agent = sequencer + driver + monitor.

// ---------------------------------------------------------------- write agent
class fifo_wr_driver extends mu_driver #(fifo_wr_item);
  `mu_component_utils(fifo_wr_driver)
  fifo_cfg cfg;
  function new(string name, mu_component parent);
    super.new(name, parent);
  endfunction
  virtual function void build_phase();
    cfg = fifo_cfg::find(this);
  endfunction
  // Free space once the write that is on the pins now has gone in.
  function bit room();
    return int'(cfg.vif.count) + int'(cfg.vif.wr_en && !cfg.vif.full) < cfg.depth;
  endfunction
  virtual task run_phase();
    fifo_wr_item it;
    cfg.vif.wr_en_drv <= 0;
    forever begin
      seq_item_port.get_next_item(it);
      drive(it);
      seq_item_port.item_done();
    end
  endtask
  // Always entered and left just after a rising edge. The last assignment in a
  // time step wins, so back-to-back items keep wr_en high without a gap.
  task drive(fifo_wr_item it);
    repeat (it.delay) @(posedge cfg.vif.clk);
    while (it.polite && !room()) @(posedge cfg.vif.clk);
    cfg.vif.wr_en_drv <= 1;
    cfg.vif.wdata_drv <= it.data;
    @(posedge cfg.vif.clk);
    cfg.vif.wr_en_drv <= 0;
  endtask
endclass

class fifo_wr_monitor extends mu_component;
  `mu_component_utils(fifo_wr_monitor)
  fifo_cfg cfg;
  mu_analysis_port #(fifo_wr_item) ap;     // accepted writes only
  function new(string name, mu_component parent);
    super.new(name, parent);
    ap = new;
  endfunction
  virtual function void build_phase();
    cfg = fifo_cfg::find(this);
  endfunction
  virtual task run_phase();
    fifo_wr_item it;
    forever begin
      @(posedge cfg.vif.clk);
      if (cfg.vif.rst_n && cfg.vif.wr_en && !cfg.vif.full && !cfg.vif.flush) begin
        it      = new("seen_wr");
        it.data = cfg.vif.wdata;
        ap.write(it);
      end
    end
  endtask
endclass

class fifo_wr_agent extends mu_component;
  `mu_component_utils(fifo_wr_agent)
  fifo_cfg                      cfg;
  mu_sequencer #(fifo_wr_item)  sqr;
  fifo_wr_driver                drv;
  fifo_wr_monitor               mon;
  function new(string name, mu_component parent);
    super.new(name, parent);
  endfunction
  virtual function void build_phase();
    cfg = fifo_cfg::find(this);
    mon = fifo_wr_monitor::type_id::create("mon", this);
    if (cfg.is_active) begin
      sqr = new("sqr", this);
      drv = fifo_wr_driver::type_id::create("drv", this);
    end
  endfunction
  virtual function void connect_phase();
    if (cfg.is_active) drv.seq_item_port = sqr;
  endfunction
endclass

// ----------------------------------------------------------------- read agent
class fifo_rd_driver extends mu_driver #(fifo_rd_item);
  `mu_component_utils(fifo_rd_driver)
  fifo_cfg cfg;
  function new(string name, mu_component parent);
    super.new(name, parent);
  endfunction
  virtual function void build_phase();
    cfg = fifo_cfg::find(this);
  endfunction
  function bit has_word();
    return int'(cfg.vif.count) - int'(cfg.vif.rd_en && !cfg.vif.empty) > 0;
  endfunction
  virtual task run_phase();
    fifo_rd_item it;
    cfg.vif.rd_en_drv <= 0;
    forever begin
      seq_item_port.get_next_item(it);
      drive(it);
      seq_item_port.item_done();
    end
  endtask
  task drive(fifo_rd_item it);
    repeat (it.delay) @(posedge cfg.vif.clk);
    while (it.polite && !has_word()) @(posedge cfg.vif.clk);
    cfg.vif.rd_en_drv <= 1;
    @(posedge cfg.vif.clk);
    cfg.vif.rd_en_drv <= 0;
  endtask
endclass

class fifo_rd_monitor extends mu_component;
  `mu_component_utils(fifo_rd_monitor)
  fifo_cfg cfg;
  mu_analysis_port #(fifo_rd_item) ap;     // words that came out
  function new(string name, mu_component parent);
    super.new(name, parent);
    ap = new;
  endfunction
  virtual function void build_phase();
    cfg = fifo_cfg::find(this);
  endfunction
  virtual task run_phase();
    fifo_rd_item it;
    bit          got;
    forever begin
      @(posedge cfg.vif.clk);
      if (cfg.fwft) got = cfg.vif.rst_n && cfg.vif.rd_en && !cfg.vif.empty && !cfg.vif.flush;
      else          got = cfg.vif.rst_n && cfg.vif.rvalid;
      if (got) begin
        it      = new("seen_rd");
        it.data = cfg.vif.rdata;
        ap.write(it);
      end
    end
  endtask
endclass

class fifo_rd_agent extends mu_component;
  `mu_component_utils(fifo_rd_agent)
  fifo_cfg                      cfg;
  mu_sequencer #(fifo_rd_item)  sqr;
  fifo_rd_driver                drv;
  fifo_rd_monitor               mon;
  function new(string name, mu_component parent);
    super.new(name, parent);
  endfunction
  virtual function void build_phase();
    cfg = fifo_cfg::find(this);
    mon = fifo_rd_monitor::type_id::create("mon", this);
    if (cfg.is_active) begin
      sqr = new("sqr", this);
      drv = fifo_rd_driver::type_id::create("drv", this);
    end
  endfunction
  virtual function void connect_phase();
    if (cfg.is_active) drv.seq_item_port = sqr;
  endfunction
endclass

// -------------------------------------------------------------- control agent
class fifo_ctrl_driver extends mu_driver #(fifo_ctrl_item);
  `mu_component_utils(fifo_ctrl_driver)
  fifo_cfg cfg;
  function new(string name, mu_component parent);
    super.new(name, parent);
  endfunction
  virtual function void build_phase();
    cfg = fifo_cfg::find(this);
  endfunction
  virtual task run_phase();
    fifo_ctrl_item it;
    cfg.vif.flush_drv <= 0;
    forever begin
      seq_item_port.get_next_item(it);
      repeat (it.delay) @(posedge cfg.vif.clk);
      if (it.kind == CTRL_FLUSH) cfg.vif.flush_drv <= 1;
      else                       cfg.vif.rst_n_drv <= 0;
      repeat (it.len) @(posedge cfg.vif.clk);
      cfg.vif.flush_drv <= 0;
      cfg.vif.rst_n_drv <= 1;
      seq_item_port.item_done();
    end
  endtask
endclass

// Publishes every pin on every clock.
class fifo_cycle_monitor extends mu_component;
  `mu_component_utils(fifo_cycle_monitor)
  fifo_cfg cfg;
  mu_analysis_port #(fifo_cycle) ap;
  int cyc;
  function new(string name, mu_component parent);
    super.new(name, parent);
    ap = new;
  endfunction
  virtual function void build_phase();
    cfg = fifo_cfg::find(this);
  endfunction
  virtual task run_phase();
    fifo_cycle c;
    forever begin
      @(posedge cfg.vif.clk);
      c              = new("cycle");
      c.cyc          = cyc;
      c.rst_n        = cfg.vif.rst_n;
      c.flush        = cfg.vif.flush;
      c.wr_en        = cfg.vif.wr_en;
      c.rd_en        = cfg.vif.rd_en;
      c.wdata        = cfg.vif.wdata;
      c.rdata        = cfg.vif.rdata;
      c.rvalid       = cfg.vif.rvalid;
      c.full         = cfg.vif.full;
      c.empty        = cfg.vif.empty;
      c.almost_full  = cfg.vif.almost_full;
      c.almost_empty = cfg.vif.almost_empty;
      c.overflow     = cfg.vif.overflow;
      c.underflow    = cfg.vif.underflow;
      c.count        = int'(cfg.vif.count);
      cyc++;
      ap.write(c);
    end
  endtask
endclass

class fifo_ctrl_agent extends mu_component;
  `mu_component_utils(fifo_ctrl_agent)
  fifo_cfg                        cfg;
  mu_sequencer #(fifo_ctrl_item)  sqr;
  fifo_ctrl_driver                drv;
  fifo_cycle_monitor              mon;
  function new(string name, mu_component parent);
    super.new(name, parent);
  endfunction
  virtual function void build_phase();
    cfg = fifo_cfg::find(this);
    mon = fifo_cycle_monitor::type_id::create("mon", this);
    if (cfg.is_active) begin
      sqr = new("sqr", this);
      drv = fifo_ctrl_driver::type_id::create("drv", this);
    end
  endfunction
  virtual function void connect_phase();
    if (cfg.is_active) drv.seq_item_port = sqr;
  endfunction
endclass
