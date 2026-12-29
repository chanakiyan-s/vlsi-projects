// Transactions and configuration: the data that moves through the testbench.

class fifo_cfg extends mu_object;
  virtual fifo_if vif;
  int depth, dw, af_level, ae_level;
  bit fwft;
  bit is_active = 1;                       // 0 = monitors only, no drivers
  int n_items   = 2000;                    // length of the random tests
  string cov_file;
  function new(string name = "cfg");
    super.new(name);
  endfunction
  function logic [31:0] mask(logic [31:0] v);
    return (dw >= 32) ? v : v & ((32'd1 << dw) - 1);
  endfunction
  // Every component fetches its configuration with this one call.
  static function fifo_cfg find(mu_component who);
    fifo_cfg c;
    bit      ok;
    ok = mu_config_db #(fifo_cfg)::get(who, "", "cfg", c);
    if (!ok) mu_report::fatal("NOCFG", who.get_full_name(), "no cfg in the config db");
    return c;
  endfunction
  virtual function string convert2string();
    return $sformatf("DW=%0d DEPTH=%0d AF=%0d AE=%0d FWFT=%0d", dw, depth, af_level, ae_level, fwft);
  endfunction
endclass

function automatic int geometric(int idle_pct);     // idle clocks before a transfer
  geometric = 0;
  while (geometric < 30 && ($urandom % 100) < idle_pct) geometric++;
endfunction

class fifo_wr_item extends mu_sequence_item;
  `mu_object_utils(fifo_wr_item)
  logic [31:0] data;
  int          delay;                      // idle clocks before the write
  bit          polite;                     // wait for free space first
  function new(string name = "wr_item");
    super.new(name);
  endfunction
  // Constraint blocks are ignored by Verilator 5.020, so the distribution is written
  // out. In SystemVerilog: data dist {0 := 10, '1 := 10, [1:max-1] :/ 80};
  virtual function void do_randomize(fifo_cfg cfg, int idle_pct);
    int r;
    r     = $urandom % 100;
    data  = (r < 10) ? 0 : (r < 20) ? cfg.mask('1) : cfg.mask($urandom);
    delay = geometric(idle_pct);
  endfunction
  virtual function string convert2string();
    return $sformatf("write %h after %0d idle clocks", data, delay);
  endfunction
endclass

// Swapped in through the factory by override_test. Nothing else changes.
class corner_wr_item extends fifo_wr_item;
  `mu_object_utils(corner_wr_item)
  static int n_made;
  function new(string name = "corner_wr_item");
    super.new(name);
    n_made++;
  endfunction
  virtual function void do_randomize(fifo_cfg cfg, int idle_pct);
    super.do_randomize(cfg, idle_pct);
    case ($urandom % 5)
      0: data = 0;
      1: data = cfg.mask('1);
      2: data = cfg.mask(32'h5555_5555);
      3: data = cfg.mask(32'hAAAA_AAAA);
      default: data = 32'd1 << ($urandom % cfg.dw);
    endcase
  endfunction
endclass

class fifo_rd_item extends mu_sequence_item;
  `mu_object_utils(fifo_rd_item)
  logic [31:0] data;                       // filled in by the monitor
  int          delay;
  bit          polite;                     // only read when a word is there
  function new(string name = "rd_item");
    super.new(name);
  endfunction
  virtual function void do_randomize(fifo_cfg cfg, int idle_pct);
    delay = geometric(idle_pct);
  endfunction
endclass

typedef enum int { CTRL_FLUSH, CTRL_RESET } ctrl_kind_e;
class fifo_ctrl_item extends mu_sequence_item;
  `mu_object_utils(fifo_ctrl_item)
  ctrl_kind_e kind;
  int         delay;
  int         len = 1;                     // clocks the signal stays active
  function new(string name = "ctrl_item");
    super.new(name);
  endfunction
endclass

// All pins at one rising clock edge.
class fifo_cycle extends mu_sequence_item;
  `mu_object_utils(fifo_cycle)
  int          cyc;
  bit          rst_n, flush, wr_en, rd_en;
  bit          rvalid, full, empty, almost_full, almost_empty, overflow, underflow;
  logic [31:0] wdata, rdata;
  int          count;
  function new(string name = "cycle");
    super.new(name);
  endfunction
  function bit do_wr(); return rst_n && wr_en && !full  && !flush; endfunction
  function bit do_rd(); return rst_n && rd_en && !empty && !flush; endfunction
endclass
