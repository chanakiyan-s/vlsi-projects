// Tests the mini-UVM library itself. A testbench can only be trusted if its
// own machinery works: a sequencer that loses items would hide DUT bugs.
`include "mini_uvm_macros.svh"
package selftest_pkg;
  import mini_uvm_pkg::*;

  int n_checks, n_bad;
  function automatic void check(string what, bit ok);
    n_checks++;
    if (!ok) begin
      n_bad++;
      $display("SELFTEST ERROR: %s", what);
    end
  endfunction

  string phase_log;                        // order in which the phases ran

  class item extends mu_sequence_item;
    `mu_object_utils(item)
    int tag;
    function new(string name = "item"); super.new(name); endfunction
  endclass

  class leaf extends mu_component;
    `mu_component_utils(leaf)
    function new(string name, mu_component parent); super.new(name, parent); endfunction
    virtual function void build_phase();   phase_log = {phase_log, "b(", m_name, ")"}; endfunction
    virtual function void connect_phase(); phase_log = {phase_log, "c(", m_name, ")"}; endfunction
  endclass
  class leaf2 extends leaf;
    `mu_component_utils(leaf2)
    function new(string name, mu_component parent); super.new(name, parent); endfunction
  endclass
  class leaf3 extends leaf2;
    `mu_component_utils(leaf3)
    function new(string name, mu_component parent); super.new(name, parent); endfunction
  endclass

  class branch extends mu_component;
    `mu_component_utils(branch)
    leaf x, y;
    function new(string name, mu_component parent); super.new(name, parent); endfunction
    virtual function void build_phase();
      phase_log = {phase_log, "b(", m_name, ")"};
      x = leaf::type_id::create("x", this);
      y = leaf::type_id::create("y", this);
    endfunction
    virtual function void connect_phase(); phase_log = {phase_log, "c(", m_name, ")"}; endfunction
  endclass

  class tag_seq extends mu_sequence #(item);
    int  first, n;
    bit  use_lock;
    time t_done;
    function new(string name = "tag_seq"); super.new(name); endfunction
    virtual task body();
      item it;
      if (use_lock) m_sequencer.lock(m_id);
      for (int i = 0; i < n; i++) begin
        it = new;
        start_item(it);
        it.tag = first + i;
        finish_item(it);
      end
      if (use_lock) m_sequencer.unlock(m_id);
      t_done = $time;
    endtask
  endclass

  class slow_driver extends mu_driver #(item);
    `mu_component_utils(slow_driver)
    int got[$];
    function new(string name, mu_component parent); super.new(name, parent); endfunction
    virtual task run_phase();
      item it;
      forever begin
        seq_item_port.get_next_item(it);
        got.push_back(it.tag);
        #10;                               // each item takes 10 ns
        seq_item_port.item_done();
      end
    endtask
  endclass

  class selftest extends mu_component;
    `mu_component_utils(selftest)
    branch               br;
    mu_sequencer #(item) sqr;
    slow_driver          drv;
    function new(string name, mu_component parent); super.new(name, parent); endfunction
    virtual function void build_phase();
      mu_factory::set_type_override("leaf", "leaf2");
      mu_factory::set_type_override("leaf2", "leaf3");
      mu_factory::set_inst_override("*.br.y", "leaf", "leaf2");
      br  = branch::type_id::create("br", this);
      sqr = new("sqr", this);
      drv = slow_driver::type_id::create("drv", this);
    endfunction
    virtual function void connect_phase();
      drv.seq_item_port = sqr;
    endfunction

    function void t_glob();
      check("glob exact",      mu_glob::match("a.b", "a.b"));
      check("glob star",       mu_glob::match("test.env*", "test.env.agt.drv"));
      check("glob star empty", mu_glob::match("test.env*", "test.env"));
      check("glob middle",     mu_glob::match("*.agt?.drv", "test.agt1.drv"));
      check("glob two stars",  mu_glob::match("*b*d", "abcbcd"));
      check("glob no",        !mu_glob::match("test.env", "test.env.agt"));
      check("glob no tail",   !mu_glob::match("*.drv", "test.drv.x"));
      check("glob empty",     !mu_glob::match("", "a"));
    endfunction

    function void t_config();
      int    v;
      string s;
      bit    ok;
      v  = -1;
      ok = mu_config_db #(int)::get(this, "", "n", v);
      check("config: nothing set", !ok && v == -1);
      mu_config_db #(int)::set(this, "*", "n", 1);
      mu_config_db #(int)::set(this, "br.x", "n", 2);
      mu_config_db #(string)::set(this, "*", "n", "text");
      ok = mu_config_db #(int)::get(br.x, "", "n", v);
      check("config: later set wins", ok && v == 2);
      ok = mu_config_db #(int)::get(br.y, "", "n", v);
      check("config: wildcard", ok && v == 1);
      ok = mu_config_db #(string)::get(br.y, "", "n", s);
      check("config: each type has its own table", ok && s == "text");
      ok = mu_config_db #(int)::get(null, "other", "n", v);
      check("config: wrong path", !ok);
      ok = mu_config_db #(int)::get(br.y, "", "m", v);
      check("config: wrong field", !ok);
    endfunction

    function void t_factory();
      check("factory: chained type override", br.x.get_type_name() == "leaf3");
      check("factory: instance override wins", br.y.get_type_name() == "leaf2");
      check("factory: unknown name",
            mu_factory::create_component_by_name("nothing", "n", null) == null);
      check("full name", br.x.get_full_name() == "test.br.x");
      check("build top-down, connect bottom-up",
            phase_log == "b(br)b(x)b(y)c(x)c(y)c(br)");
    endfunction

    function void t_tlm();
      mu_analysis_port #(item) ap;
      mu_analysis_fifo #(item) f1, f2;
      item it;
      ap = new;
      it = new; ap.write(it);              // nobody listens: allowed
      f1 = new("f1", this);
      f2 = new("f2", this);
      ap.connect(f1);
      ap.connect(f2);
      for (int i = 0; i < 3; i++) begin
        it = new; it.tag = i; ap.write(it);
      end
      check("analysis: both listeners got all", f1.q.size() == 3 && f2.q.size() == 3);
      for (int i = 0; i < 3; i++) check("analysis fifo order", f1.try_get(it) && it.tag == i);
      check("analysis fifo empty", !f1.try_get(it));
    endfunction

    function void t_coverpoint();
      mu_coverpoint c;
      c = new("c");
      c.add_bin("a"); c.add_bin("b"); c.add_bin("never", 1);
      check("cov: first hit is new",   c.sample(0));
      check("cov: second hit is not", !c.sample(0));
      check("cov: ignored bin",       !c.sample(2));
      check("cov: outside",           !c.sample(9));
      check("cov: 1 of 2",             c.covered() == 1 && c.total() == 2);
    endfunction

    function void t_report();
      mu_report::silent = 1;
      for (int i = 0; i < 20; i++) `mu_error("SELF", "on purpose")
      mu_report::silent = 0;
      check("report: counted", mu_report::n_error == 20 && mu_report::id_errors["SELF"] == 20);
      check("report: verbosity", mu_report::enabled(MU_LOW) && !mu_report::enabled(MU_HIGH));
      mu_report::n_error = 0;
    endfunction

    function bit got_is(int e[8], int n);
      if (drv.got.size() != n) return 0;
      for (int i = 0; i < n; i++) if (drv.got[i] != e[i]) return 0;
      return 1;
    endfunction

    task t_sequencer();
      tag_seq a, b;
      int     e[8];
      time    t0;
      // One sequence: items arrive in order, 10 ns each.
      a = new; a.first = 0; a.n = 4;
      t0 = $time;
      a.start(sqr);
      e[0]=0; e[1]=1; e[2]=2; e[3]=3;
      check("sequencer: one sequence", got_is(e, 4) && $time - t0 == 40);
      // Equal priority: they take turns.
      drv.got.delete();
      a = new; a.first = 10; a.n = 3;
      b = new; b.first = 20; b.n = 3;
      fork a.start(sqr); b.start(sqr); join
      e[0]=10; e[1]=20; e[2]=11; e[3]=21; e[4]=12; e[5]=22;
      check("sequencer: equal priority takes turns", got_is(e, 6));
      // Higher priority goes first, as soon as the current item is done.
      drv.got.delete();
      a = new; a.first = 30; a.n = 4;
      b = new; b.first = 40; b.n = 2;
      fork
        a.start(sqr, 100);
        begin #15; b.start(sqr, 200); end
      join
      e[0]=30; e[1]=31; e[2]=40; e[3]=41; e[4]=32; e[5]=33;
      check("sequencer: priority", got_is(e, 6));
      // A lock keeps others out, even if their priority is higher.
      drv.got.delete();
      a = new; a.first = 50; a.n = 3; a.use_lock = 1;
      b = new; b.first = 60; b.n = 2;
      fork
        a.start(sqr, 100);
        begin #5; b.start(sqr, 900); end
      join
      e[0]=50; e[1]=51; e[2]=52; e[3]=60; e[4]=61;
      check("sequencer: lock", got_is(e, 5));
    endtask

    virtual task run_phase();
      raise_objection();
      t_glob();
      t_config();
      t_factory();
      t_tlm();
      t_coverpoint();
      t_report();
      t_sequencer();
      drop_objection();
    endtask
    virtual function void report_phase();
      check("run phase ended with the last item", $time == 210);
      $display("LIBRARY %s errors=%0d checks=%0d", (n_bad == 0) ? "PASSED" : "FAILED", n_bad, n_checks);
    endfunction
  endclass
endpackage

module lib_selftest;
  import mini_uvm_pkg::*;
  import selftest_pkg::*;
  initial begin
    mu_root::run_test("selftest", 64'd10_000);
    $finish;
  end
endmodule
