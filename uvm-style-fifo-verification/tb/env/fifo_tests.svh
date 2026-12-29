// A test chooses a virtual sequence and may change the setup. The environment
// is the same for all of them. Pick one with +TEST=name.
class fifo_base_test extends mu_component;
  `mu_component_utils(fifo_base_test)
  fifo_env env;
  fifo_cfg cfg;
  function new(string name, mu_component parent);
    super.new(name, parent);
  endfunction
  virtual function string vseq_name(); return "smoke_vseq"; endfunction

  virtual function void build_phase();
    cfg = fifo_cfg::find(this);            // set by tb_top for "test"
    mu_config_db #(fifo_cfg)::set(this, "env*", "cfg", cfg);
    env = fifo_env::type_id::create("env", this);
  endfunction

  virtual function void end_of_elaboration_phase();
    if (mu_report::enabled(MU_MEDIUM)) print_topology();
  endfunction

  virtual task run_phase();
    fifo_vseq v;
    raise_objection();
    if ($cast(v, mu_factory::create_object_by_name(vseq_name(), "vseq")) == 0)
      `mu_fatal("NOSEQ", {"no virtual sequence ", vseq_name()})
    v.attach(env.vsqr);
    `mu_info("TEST", $sformatf("%s with %s", get_type_name(), cfg.convert2string()), MU_LOW)
    v.ctrl(CTRL_RESET, 2, 3);
    v.start(env.vsqr);
    v.drain();
    drop_objection();
  endtask

  virtual function void report_phase();
    int errs;
    errs = mu_report::n_error + mu_report::n_fatal;
    if (errs != 0) mu_report::summary("end of test");
    $display("RESULT %s %s errors=%0d clocks=%0d writes=%0d reads=%0d overflows=%0d underflows=%0d words=%0d checks=%0d cov=%0d/%0d",
             get_type_name(), (errs == 0) ? "PASSED" : "FAILED", errs, env.cov.cycles,
             env.model.n_wr, env.model.n_rd, env.model.n_ovf, env.model.n_unf,
             env.sb.n_words, env.model.n_checks + env.sb.n_words, env.cov.n_cov, env.cov.total());
  endfunction
endclass

class smoke_test extends fifo_base_test;
  `mu_component_utils(smoke_test)
  function new(string name, mu_component parent);
    super.new(name, parent);
  endfunction
  virtual function void check_phase();
    if (env.model.n_ovf != 0 || env.model.n_unf != 0)
      `mu_error("TEST", "polite traffic caused an overflow or underflow")
    if (env.model.n_wr != 5 * cfg.depth)
      `mu_error("TEST", "not all polite writes were accepted")
  endfunction
endclass

`define SIMPLE_TEST(T, V) \
class T extends fifo_base_test; \
  `mu_component_utils(T) \
  function new(string name, mu_component parent); \
    super.new(name, parent); \
  endfunction \
  virtual function string vseq_name(); return V; endfunction \
endclass

`SIMPLE_TEST(fill_drain_test, "fill_drain_vseq")
`SIMPLE_TEST(streaming_test,  "streaming_vseq")
`SIMPLE_TEST(boundary_test,   "boundary_vseq")
`SIMPLE_TEST(flush_test,      "clear_vseq")
`SIMPLE_TEST(reset_test,      "reset_vseq")
`SIMPLE_TEST(random_test,     "random_vseq")
`SIMPLE_TEST(uniform_test,    "uniform_vseq")

// Same as random_test, but the factory swaps the write item for another class.
class override_test extends random_test;
  `mu_component_utils(override_test)
  function new(string name, mu_component parent);
    super.new(name, parent);
  endfunction
  virtual function void build_phase();
    mu_factory::set_type_override("fifo_wr_item", "corner_wr_item");
    super.build_phase();
  endfunction
  virtual function void check_phase();
    if (corner_wr_item::n_made == 0) `mu_error("TEST", "the factory override had no effect")
  endfunction
endclass
