// mini_uvm_pkg: a small class library that works like UVM.
//
// It is written from scratch to show what happens inside UVM. Names follow UVM
// with "mu_" in place of "uvm_". It is not the Accellera library and leaves many
// things out (RAL, field macros, response handling, phase jumping, ...).
`include "mini_uvm_macros.svh"
package mini_uvm_pkg;

  typedef enum int { MU_NONE = 0, MU_LOW = 100, MU_MEDIUM = 200, MU_HIGH = 300 } mu_verbosity;

  typedef class mu_component;
  typedef class mu_factory;

  // ------------------------------------------------------------------ reporting
  class mu_report;
    static int  n_info, n_warn, n_error, n_fatal;
    static int  id_errors[string];      // errors for each message ID
    static int  verbosity = 100;
    static int  max_quit  = 10;         // stop after this many errors
    static bit  stopped;
    static bit  silent;                 // count errors, but do not print or stop

    static function bit enabled(int v);
      return (v <= verbosity) && !stopped;
    endfunction

    static function void show(string sev, string id, string who, string msg);
      if (!stopped) $display("%-7s @%8t [%s] %s: %s", sev, $time, id, who, msg);
    endfunction

    static function void info(string id, string who, string msg);
      n_info++;
      show("INFO", id, who, msg);
    endfunction

    static function void warning(string id, string who, string msg);
      n_warn++;
      show("WARNING", id, who, msg);
    endfunction

    static function void error(string id, string who, string msg);
      if (stopped) return;
      n_error++;
      if (id_errors.exists(id) != 0) id_errors[id] = id_errors[id] + 1;
      else                           id_errors[id] = 1;
      if (!silent) begin
        show("ERROR", id, who, msg);
        if (n_error >= max_quit) begin
          summary("too many errors");
          stopped = 1;
          $finish;
        end
      end
    endfunction

    static function void fatal(string id, string who, string msg);
      if (stopped) return;
      n_fatal++;
      show("FATAL", id, who, msg);
      summary("fatal");
      stopped = 1;
      $finish;
    endfunction

    static function void summary(string why);
      string s;
      s = "";
      foreach (id_errors[k]) s = {s, $sformatf(" [%s]=%0d", k, id_errors[k])};
      $display("REPORT: %s: %0d warnings, %0d errors, %0d fatals%s",
               why, n_warn, n_error, n_fatal, s);
    endfunction
  endclass

  // --------------------------------------------------------------------- object
  class mu_object;
    string m_name;
    function new(string name = "obj");
      m_name = name;
    endfunction
    virtual function string get_type_name();  return "mu_object"; endfunction
    virtual function string get_name();       return m_name;      endfunction
    virtual function string get_full_name();  return m_name;      endfunction
    virtual function string convert2string(); return m_name;      endfunction
  endclass

  // Path matching with * and ?, as used by the config database and the factory.
  class mu_glob;
    static function bit match(string p, string s);
      int pi, si, star, mark;
      pi = 0; si = 0; star = -1; mark = 0;
      while (si < s.len()) begin
        if (pi < p.len() && p.getc(pi) == "*") begin
          star = pi; mark = si; pi++;
        end else if (pi < p.len() && (p.getc(pi) == "?" || p.getc(pi) == s.getc(si))) begin
          pi++; si++;
        end else if (star >= 0) begin
          pi = star + 1; mark++; si = mark;
        end else return 0;
      end
      while (pi < p.len() && p.getc(pi) == "*") pi++;
      return pi == p.len();
    endfunction
  endclass

  // ------------------------------------------------------------------ component
  // Every component knows its parent. That gives a tree, full path names and a
  // way to call the phases on everything.
  virtual class mu_component extends mu_object;
    mu_component m_parent;
    mu_component m_children[$];

    // Objections keep the run phase alive.
    static int objections;
    static bit objection_seen;

    function new(string name, mu_component parent);
      super.new(name);
      m_parent = parent;
      if (parent != null) parent.m_children.push_back(this);
    endfunction

    virtual function string get_full_name();
      if (m_parent == null) return m_name;
      return {m_parent.get_full_name(), ".", m_name};
    endfunction

    virtual function void build_phase();               endfunction
    virtual function void connect_phase();             endfunction
    virtual function void end_of_elaboration_phase();  endfunction
    virtual task          run_phase();                 endtask
    virtual function void check_phase();               endfunction
    virtual function void report_phase();              endfunction

    function void raise_objection();
      objections++;
      objection_seen = 1;
    endfunction
    function void drop_objection();
      if (objections == 0) mu_report::error("OBJTN", get_full_name(), "drop without raise");
      else objections--;
    endfunction

    // build runs top-down: a parent's build_phase creates its children,
    // and only then do they exist to be built.
    function void do_build();
      build_phase();
      for (int i = 0; i < m_children.size(); i++) m_children[i].do_build();
    endfunction
    // The other function phases run bottom-up.
    function void do_connect();
      for (int i = 0; i < m_children.size(); i++) m_children[i].do_connect();
      connect_phase();
    endfunction
    function void do_end_of_elaboration();
      for (int i = 0; i < m_children.size(); i++) m_children[i].do_end_of_elaboration();
      end_of_elaboration_phase();
    endfunction
    function void do_check();
      for (int i = 0; i < m_children.size(); i++) m_children[i].do_check();
      check_phase();
    endfunction
    function void do_report();
      for (int i = 0; i < m_children.size(); i++) m_children[i].do_report();
      report_phase();
    endfunction
    // run: every run_phase becomes its own parallel process.
    task do_run();
      fork
        run_phase();
      join_none
      for (int i = 0; i < m_children.size(); i++) m_children[i].do_run();
    endtask

    function void print_topology(int depth = 0);
      string pad;
      pad = "";
      for (int i = 0; i < depth; i++) pad = {pad, "  "};
      $display("  %s%s (%s)", pad, m_name, get_type_name());
      for (int i = 0; i < m_children.size(); i++) m_children[i].print_topology(depth + 1);
    endfunction
  endclass

  // -------------------------------------------------------------------- factory
  // Each registered class has one small proxy object that can create it.
  virtual class mu_object_wrapper;
    pure virtual function string       get_type_name();
    pure virtual function mu_object    create_object(string name);
    pure virtual function mu_component create_component(string name, mu_component parent);
  endclass

  class mu_factory;
    static mu_object_wrapper types[string];
    static string            type_ovr[string];
    static string            inst_path[$], inst_from[$], inst_to[$];

    static function void register(mu_object_wrapper w);
      types[w.get_type_name()] = w;
    endfunction
    static function void set_type_override(string from, string to);
      type_ovr[from] = to;
    endfunction
    static function void set_inst_override(string path, string from, string to);
      inst_path.push_back(path);
      inst_from.push_back(from);
      inst_to.push_back(to);
    endfunction

    // Which class is really built when "name" is asked for at "path"?
    static function mu_object_wrapper find(string name, string path);
      string n;
      bit    hit;
      n   = name;
      hit = 0;
      for (int i = inst_path.size() - 1; i >= 0 && !hit; i--)
        if (inst_from[i] == name && mu_glob::match(inst_path[i], path)) begin
          n   = inst_to[i];
          hit = 1;
        end
      for (int k = 0; k < 8; k++)          // overrides may be chained
        if (!hit && type_ovr.exists(n) != 0) n = type_ovr[n];
      if (types.exists(n) == 0) return null;
      return types[n];
    endfunction

    static function mu_component create_component_by_name(string t, string name, mu_component parent);
      mu_object_wrapper w;
      w = find(t, (parent == null) ? name : {parent.get_full_name(), ".", name});
      if (w == null) return null;
      return w.create_component(name, parent);
    endfunction
    static function mu_object create_object_by_name(string t, string name, string path = "");
      mu_object_wrapper w;
      w = find(t, {path, ".", name});
      if (w == null) return null;
      return w.create_object(name);
    endfunction
  endclass

  class mu_component_registry #(type T = mu_component, string TNAME = "?") extends mu_object_wrapper;
    typedef mu_component_registry #(T, TNAME) this_type;
    static this_type me = get();           // runs before time 0: self-registration
    static function this_type get();
      if (me == null) begin
        me = new;
        mu_factory::register(me);
      end
      return me;
    endfunction
    virtual function string get_type_name(); return TNAME; endfunction
    virtual function mu_object create_object(string name); return null; endfunction
    virtual function mu_component create_component(string name, mu_component parent);
      T t;
      t = new(name, parent);
      return t;
    endfunction
    static function T create(string name, mu_component parent);
      T            t;
      mu_component c;
      this_type    w;
      w = get();
      c = mu_factory::create_component_by_name(w.get_type_name(), name, parent);
      if ($cast(t, c) == 0) mu_report::fatal("FACTORY", name, "override is not a child class");
      return t;
    endfunction
  endclass

  class mu_object_registry #(type T = mu_object, string TNAME = "?") extends mu_object_wrapper;
    typedef mu_object_registry #(T, TNAME) this_type;
    static this_type me = get();
    static function this_type get();
      if (me == null) begin
        me = new;
        mu_factory::register(me);
      end
      return me;
    endfunction
    virtual function string get_type_name(); return TNAME; endfunction
    virtual function mu_component create_component(string name, mu_component parent); return null; endfunction
    virtual function mu_object create_object(string name);
      T t;
      t = new(name);
      return t;
    endfunction
    static function T create(string name, string path = "");
      T         t;
      mu_object o;
      this_type w;
      w = get();
      o = mu_factory::create_object_by_name(w.get_type_name(), name, path);
      if ($cast(t, o) == 0) mu_report::fatal("FACTORY", name, "override is not a child class");
      return t;
    endfunction
  endclass

  // ------------------------------------------------------- configuration database
  // One table for each data type T. The last matching set() wins.
  class mu_config_db #(type T = int);
    static string paths[$];
    static string fields[$];
    static T      values[$];

    static function string join_path(mu_component c, string inst);
      if (c == null)  return inst;
      if (inst == "") return c.get_full_name();
      return {c.get_full_name(), ".", inst};
    endfunction
    static function void set(mu_component c, string inst, string field, T value);
      paths.push_back(join_path(c, inst));
      fields.push_back(field);
      values.push_back(value);
    endfunction
    static function bit get(mu_component c, string inst, string field, ref T value);
      string who;
      who = join_path(c, inst);
      for (int i = paths.size() - 1; i >= 0; i--)
        if (fields[i] == field && mu_glob::match(paths[i], who)) begin
          value = values[i];
          return 1;
        end
      return 0;
    endfunction
  endclass

  // ------------------------------------------------------------------------ TLM
  // A monitor calls write() on its port and does not know who listens.
  virtual class mu_subscriber #(type T = mu_object) extends mu_component;
    function new(string name, mu_component parent);
      super.new(name, parent);
    endfunction
    pure virtual function void write(T t);
  endclass

  class mu_analysis_port #(type T = mu_object);
    mu_subscriber #(T) subs[$];
    function void connect(mu_subscriber #(T) s);
      subs.push_back(s);
    endfunction
    function void write(T t);
      for (int i = 0; i < subs.size(); i++) subs[i].write(t);
    endfunction
  endclass

  // Stores what it receives until somebody takes it.
  class mu_analysis_fifo #(type T = mu_object) extends mu_subscriber #(T);
    T q[$];
    function new(string name, mu_component parent);
      super.new(name, parent);
    endfunction
    virtual function string get_type_name(); return "mu_analysis_fifo"; endfunction
    virtual function void write(T t);
      q.push_back(t);
    endfunction
    function bit try_get(ref T t);
      if (q.size() == 0) return 0;
      t = q.pop_front();
      return 1;
    endfunction
  endclass

  // ---------------------------------------------- items, sequencer and sequences
  class mu_sequence_item extends mu_object;
    bit m_done;                            // set by the driver's item_done()
    function new(string name = "item");
      super.new(name);
    endfunction
  endclass

  class mu_seq_request;
    int seq_id, prio;
    bit granted;
  endclass

  // The sequencer is an arbiter between sequences, plus a handshake with the driver.
  class mu_sequencer #(type REQ = mu_sequence_item) extends mu_component;
    mu_seq_request pending[$];
    REQ            sent[$];
    REQ            current;
    int            lock_owner = -1;
    int            kick;                   // changes whenever arbitration may change

    function new(string name, mu_component parent);
      super.new(name, parent);
    endfunction
    virtual function string get_type_name(); return "mu_sequencer"; endfunction

    // --- sequence side
    task wait_for_grant(int seq_id, int prio);
      mu_seq_request r;
      r = new;
      r.seq_id = seq_id;
      r.prio   = prio;
      pending.push_back(r);
      kick++;
      wait (r.granted);
    endtask
    task send(REQ it);
      it.m_done = 0;
      sent.push_back(it);
      wait (it.m_done);
    endtask
    task lock(int seq_id);
      while (lock_owner != -1) wait (lock_owner == -1);
      lock_owner = seq_id;
    endtask
    function void unlock(int seq_id);
      if (lock_owner == seq_id) begin
        lock_owner = -1;
        kick++;
      end
    endfunction

    // Highest priority wins. Equal priority: first come, first served.
    function int choose();
      int best;
      best = -1;
      for (int i = 0; i < pending.size(); i++)
        if (lock_owner == -1 || lock_owner == pending[i].seq_id)
          if (best == -1 || pending[i].prio > pending[best].prio) best = i;
      return best;
    endfunction

    // --- driver side
    // After item_done() the finished sequence needs a moment to ask again. Without
    // this wait, a high-priority sequence loses its turn to any low-priority one
    // that is already waiting. UVM does the same in wait_for_sequences().
    // It takes no simulation time: a second process must answer three times, and
    // meanwhile the sequences get their turn. (#0 would be the usual way, but it
    // crashes Verilator 5.020 inside a class.)
    bit yield_req;
    virtual task run_phase();
      forever begin
        wait (yield_req);
        yield_req = 0;
      end
    endtask
    task wait_for_sequences();
      for (int i = 0; i < 3; i++) begin
        yield_req = 1;
        wait (!yield_req);
      end
    endtask
    task get_next_item(output REQ it);
      int n, seen;
      wait_for_sequences();
      seen = kick;
      n    = choose();
      while (n == -1) begin
        wait (kick != seen);
        seen = kick;
        n    = choose();
      end
      pending[n].granted = 1;
      pending.delete(n);
      wait (sent.size() > 0);              // the granted sequence fills in its item now
      current = sent.pop_front();
      it      = current;
    endtask
    function void item_done();
      current.m_done = 1;
      current        = null;
    endfunction
  endclass

  virtual class mu_driver #(type REQ = mu_sequence_item) extends mu_component;
    mu_sequencer #(REQ) seq_item_port;
    function new(string name, mu_component parent);
      super.new(name, parent);
    endfunction
  endclass

  virtual class mu_sequence #(type REQ = mu_sequence_item) extends mu_object;
    static int          next_id;
    int                 m_id;
    int                 m_prio = 100;
    mu_sequencer #(REQ) m_sequencer;
    function new(string name = "seq");
      super.new(name);
      m_id = next_id;
      next_id++;
    endfunction
    pure virtual task body();
    task start(mu_sequencer #(REQ) s, int prio = 100);
      m_sequencer = s;
      m_prio      = prio;
      body();
    endtask
    // start_item blocks until the driver is ready AND this sequence wins.
    // Randomise after it, so the values are chosen as late as possible.
    task start_item(REQ it);
      m_sequencer.wait_for_grant(m_id, m_prio);
    endtask
    task finish_item(REQ it);
      m_sequencer.send(it);
    endtask
  endclass

  // -------------------------------------------------------- functional coverage
  // A coverpoint with named bins. Verilator 5.020 has no covergroups; in a
  // commercial simulator this class would be a covergroup.
  class mu_coverpoint;
    string name;
    string bin_name[$];
    int    hits[$];
    bit    ignored[$];
    function new(string n);
      name = n;
    endfunction
    function void add_bin(string b, bit ign = 0);
      bin_name.push_back(b);
      hits.push_back(0);
      ignored.push_back(ign);
    endfunction
    // Returns 1 on the first hit of a bin that counts.
    function bit sample(int i);
      if (i < 0 || i >= bin_name.size()) return 0;
      hits[i] = hits[i] + 1;
      return hits[i] == 1 && !ignored[i];
    endfunction
    function int total();
      total = 0;
      for (int i = 0; i < bin_name.size(); i++) if (!ignored[i]) total++;
    endfunction
    function int covered();
      covered = 0;
      for (int i = 0; i < bin_name.size(); i++) if (!ignored[i] && hits[i] > 0) covered++;
    endfunction
  endclass

  // ----------------------------------------------------------------------- root
  class mu_root;
    static mu_component top;

    static task watchdog(longint unsigned limit);
      #(limit);
      mu_report::fatal("TIMEOUT", "root", "run phase did not end");
    endtask

    static task run_test(string name, longint unsigned limit);
      mu_component::objections     = 0;
      mu_component::objection_seen = 0;
      top = mu_factory::create_component_by_name(name, "test", null);
      if (top == null) begin
        mu_report::fatal("NOTEST", "root", {"no test called ", name, " in the factory"});
        return;
      end
      top.do_build();
      top.do_connect();
      top.do_end_of_elaboration();
      fork
        watchdog(limit);
      join_none
      top.do_run();
      wait (mu_component::objection_seen && mu_component::objections == 0);
      if (!mu_report::stopped) begin
        top.do_check();
        top.do_report();
      end
    endtask
  endclass
endpackage
