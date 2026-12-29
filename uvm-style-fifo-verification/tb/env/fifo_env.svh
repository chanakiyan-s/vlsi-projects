// Virtual sequencer: drives nothing itself, only holds the three real ones.
class fifo_vsequencer extends mu_sequencer #(mu_sequence_item);
  `mu_component_utils(fifo_vsequencer)
  fifo_cfg                       cfg;
  mu_sequencer #(fifo_wr_item)   wr_sqr;
  mu_sequencer #(fifo_rd_item)   rd_sqr;
  mu_sequencer #(fifo_ctrl_item) ctrl_sqr;
  function new(string name, mu_component parent);
    super.new(name, parent);
  endfunction
endclass

class fifo_env extends mu_component;
  `mu_component_utils(fifo_env)
  fifo_cfg        cfg;
  fifo_wr_agent   wr_agt;
  fifo_rd_agent   rd_agt;
  fifo_ctrl_agent ctrl_agt;
  fifo_scoreboard sb;
  fifo_model      model;
  fifo_coverage   cov;
  fifo_vsequencer vsqr;
  function new(string name, mu_component parent);
    super.new(name, parent);
  endfunction
  virtual function void build_phase();
    cfg = fifo_cfg::find(this);
    wr_agt   = fifo_wr_agent::type_id::create("wr_agt", this);
    rd_agt   = fifo_rd_agent::type_id::create("rd_agt", this);
    ctrl_agt = fifo_ctrl_agent::type_id::create("ctrl_agt", this);
    sb       = fifo_scoreboard::type_id::create("sb", this);
    model    = fifo_model::type_id::create("model", this);
    cov      = fifo_coverage::type_id::create("cov", this);
    vsqr     = fifo_vsequencer::type_id::create("vsqr", this);
  endfunction
  virtual function void connect_phase();
    wr_agt.mon.ap.connect(sb.wr_f);
    rd_agt.mon.ap.connect(sb.rd_f);
    ctrl_agt.mon.ap.connect(sb.cyc_f);
    ctrl_agt.mon.ap.connect(model);
    ctrl_agt.mon.ap.connect(cov);
    vsqr.cfg      = cfg;
    vsqr.wr_sqr   = wr_agt.sqr;
    vsqr.rd_sqr   = rd_agt.sqr;
    vsqr.ctrl_sqr = ctrl_agt.sqr;
  endfunction
endclass
