// Operation item, constrained-random generator and coverage model.
`timescale 1ns/1ps
package alu_tb_pkg;
  import cov_pkg::*;

  import "DPI-C" function void model_reset();
  import "DPI-C" function void model_step(input int W, input int op, input longint a, input longint b,
      input int use_acc, output longint res, output int flags, output int err, output int sat,
      output longint a_eff, output int c_in);
  import "DPI-C" function int model_reach(input int op);

  typedef enum int { ADD, ADC, SUB, SBC, CMP, SADD, SSUB, UADD, USUB, AND_, OR_, XOR_, ANDN,
                     SLL, SRL, SRA, ROR, SLT, SLTU, MIN_, MAX_, MINU, MAXU, CLZ, POPC, ABS_,
                     MUL, MULH, MULHU, BAD29, BAD30, BAD31 } op_e;

  // Operand classes (values that matter) and shift amount classes
  typedef enum int { V_ZERO, V_ONE, V_ONES, V_SMAX, V_SMIN, V_POS, V_NEG } val_e;
  typedef enum int { S_0, S_1, S_MID, S_WM1, S_W, S_WP1, S_BIG } amt_e;
  // Relations between the operands
  typedef enum int { R_EQ, R_INV, R_NEG, R_PLUS1, R_MINUS1 } rel_e;
  // Position of the exact answer of a saturating operation
  typedef enum int { L_IN, L_AT_HI, L_OVER_HI, L_FAR_HI, L_AT_LO, L_UNDER_LO, L_FAR_LO } lim_e;

  // Size of the exact signed product of MUL. HI0 and HI1: it does not fit, although the
  // high half looks harmless (all zeros or all ones).
  typedef enum int { M_POS, M_NEG, M_OVER_HI0, M_OVER_HI1, M_FAR } mul_e;

  typedef enum int { UNIFORM, CONSTRAINED, FEEDBACK } mode_e;

  localparam int FREE = -1;

  function automatic bit is_shift(int op);  return op >= SLL && op <= ROR; endfunction
  function automatic bit is_unary(int op);  return op >= CLZ && op <= ABS_; endfunction
  function automatic bit is_legal(int op);  return op <= MULHU; endfunction
  function automatic bit is_binary(int op); return is_legal(op) && !is_shift(op) && !is_unary(op); endfunction
  function automatic bit is_arith(int op);  return op <= USUB || (op >= SLT && op <= MAXU); endfunction
  function automatic bit is_sat(int op);    return op >= SADD && op <= USUB; endfunction

  // Ten groups for the sequence coverage
  function automatic int group_of(int op);
    if (op == ADC || op == SBC) return 1;
    if (op == CMP)              return 2;
    if (op <= SUB)              return 0;
    if (op <= USUB)             return 3;
    if (op <= ANDN)             return 4;
    if (op <= ROR)              return 5;
    if (op <= MAXU)             return 6;
    if (op <= ABS_)             return 7;
    if (op <= MULHU)            return 8;
    return 9;
  endfunction
  function automatic int op_in_group(int g);
    int op;
    do op = $urandom_range(31); while (group_of(op) != g);
    return op;
  endfunction

  function automatic longint unsigned mask_of(int W);
    return W == 64 ? '1 : (64'd1 << W) - 1;
  endfunction
  function automatic int class_of(longint unsigned v, int W);
    longint unsigned m = mask_of(W);
    if (v == 0)            return V_ZERO;
    if (v == 1)            return V_ONE;
    if (v == m)            return V_ONES;
    if (v == m >> 1)       return V_SMAX;
    if (v == (m >> 1) + 1) return V_SMIN;
    return v[W-1] ? V_NEG : V_POS;
  endfunction
  function automatic int amt_class(int s, int W);
    if (s == 0)     return S_0;
    if (s == 1)     return S_1;
    if (s < W - 1)  return S_MID;
    if (s == W - 1) return S_WM1;
    if (s == W)     return S_W;
    if (s == W + 1) return S_WP1;
    return S_BIG;
  endfunction
  function automatic int limit_class(int op, longint unsigned a, longint unsigned b, int W);
    logic signed [66:0] ea, eb, r, hi, lo;
    longint unsigned m = mask_of(W);
    if (op == SADD || op == SSUB) begin
      ea = 67'(a); if (a[W-1]) ea = ea - 67'(m) - 67'd1;
      eb = 67'(b); if (b[W-1]) eb = eb - 67'(m) - 67'd1;
      hi = 67'(m >> 1); lo = -hi - 67'd1;
    end else begin
      ea = 67'(a); eb = 67'(b); hi = 67'(m); lo = 0;
    end
    r = (op == SADD || op == UADD) ? ea + eb : ea - eb;
    if (r == hi)         return L_AT_HI;
    if (r == hi + 67'd1) return L_OVER_HI;
    if (r >  hi)         return L_FAR_HI;
    if (r == lo)         return L_AT_LO;
    if (r == lo - 67'd1) return L_UNDER_LO;
    if (r <  lo)         return L_FAR_LO;
    return L_IN;
  endfunction

  function automatic int mul_class(longint unsigned a, longint unsigned b, int W);
    logic signed [130:0] ea, eb, r, lim;
    lim = 131'sd1 <<< (W - 1);
    ea = 131'(a); if (a[W-1]) ea = ea - 2 * lim;
    eb = 131'(b); if (b[W-1]) eb = eb - 2 * lim;
    r = ea * eb;
    if (r >= 0) return r < lim ? M_POS : r < 2 * lim ? M_OVER_HI0 : M_FAR;
    return r >= -lim ? M_NEG : r >= -2 * lim ? M_OVER_HI1 : M_FAR;
  endfunction

  // ------------------------------------------------------------------ item
  class alu_item;
    int              op;
    longint unsigned a, b;
    bit              use_acc;
    int              gap;            // idle clocks before this operation
  endclass

  // Wishes for the next item. FREE means "you choose".
  class goal;
    int op = FREE, a_cls = FREE, b_cls = FREE, amt = FREE, junk = FREE, rel = FREE, lim = FREE, mul = FREE;
    int clz = FREE, ones = FREE, use_acc = FREE, gap = FREE;
  endclass

  // ------------------------------------------------------------------ coverage model
  class alu_coverage;
    int W;
    cov_point cp_op, cx_ab, cx_unary, cx_shift, cx_amt, cx_rel, cx_flags, cx_chain, cx_seq,
              cp_clz, cp_ones, cx_limit, cx_pipe, cp_stall, cp_hazard, cx_q, cp_reset, cp_mul;
    cov_point all[$];
    int prev_op = FREE;

    function new(int W);
      this.W = W;
      cp_op     = new("cp_op", 32);              all.push_back(cp_op);
      cx_ab     = new("cx_op_a_b", 32, 7, 7);    all.push_back(cx_ab);
      cx_unary  = new("cx_unary_a", 32, 7);      all.push_back(cx_unary);
      cx_shift  = new("cx_shift_a_amt", 4, 7, 7); all.push_back(cx_shift);
      cx_amt    = new("cx_shift_exact_junk", 4, W + 1, 2); all.push_back(cx_amt);
      cx_rel    = new("cx_op_relation", 32, 5);  all.push_back(cx_rel);
      cx_flags  = new("cx_op_flags", 32, 16);    all.push_back(cx_flags);
      cx_chain  = new("cx_carry_chain", 2, 2, 4); all.push_back(cx_chain);
      cx_seq    = new("cx_sequence", 10, 10, 6); all.push_back(cx_seq);
      cp_clz    = new("cp_clz_result", W + 1);   all.push_back(cp_clz);
      cp_ones   = new("cp_popc_result", W + 1);  all.push_back(cp_ones);
      cx_limit  = new("cx_saturation_limit", 4, 7); all.push_back(cx_limit);
      cx_pipe   = new("cx_occupancy_in_out", 4, 2, 2); all.push_back(cx_pipe);
      cp_stall  = new("cp_full_stall_length", 5); all.push_back(cp_stall);
      cp_hazard = new("cp_hazard_out_stalled", 2); all.push_back(cp_hazard);
      cx_q      = new("cx_q_set_clear", 2, 2, 2); all.push_back(cx_q);
      cp_reset  = new("cp_reset_occupancy", 4);  all.push_back(cp_reset);
      cp_mul    = new("cp_mul_product_size", 5); all.push_back(cp_mul);

      for (int op = 0; op < 32; op++) begin
        int reach = model_reach(op);
        for (int i = 0; i < 7; i++) begin
          for (int j = 0; j < 7; j++) if (!is_binary(op)) cx_ab.ignore(op, i, j);
          if (!is_unary(op)) cx_unary.ignore(op, i);
        end
        for (int r = 0; r < 5; r++)  if (!is_arith(op)) cx_rel.ignore(op, r);
        for (int f = 0; f < 16; f++) if (!reach[f]) cx_flags.ignore(op, f);
      end
      if (W == 8)                       // b has no bits above the amount
        for (int s = 0; s < 4; s++) for (int n = 0; n <= W; n++) cx_amt.ignore(s, n, 1);
      // UADD can only pass the upper limit, USUB only the lower one
      for (int l = L_UNDER_LO; l <= L_FAR_LO; l++) cx_limit.ignore(UADD - SADD, l);
      for (int l = L_OVER_HI; l <= L_FAR_HI; l++)  cx_limit.ignore(USUB - SADD, l);
    endfunction

    // One accepted operation; a is the value after the accumulator choice
    function void sample_op(alu_item it, longint unsigned a, int c_in, int flags, int idle);
      longint unsigned m = mask_of(W);
      longint unsigned b = it.b & m;
      int op = it.op;
      int ac = class_of(a, W);
      int amt = int'(b[7:0]);
      cp_op.sample(op);
      cx_flags.sample(op, flags);
      if (is_binary(op)) cx_ab.sample(op, ac, class_of(b, W));
      if (is_unary(op))  cx_unary.sample(op, ac);
      if (is_shift(op)) begin
        cx_shift.sample(op - SLL, ac, amt_class(amt, W));
        if (amt <= W) cx_amt.sample(op - SLL, amt, int'((b >> 8) != 0));
      end
      if (is_arith(op)) begin
        if (a == b)              cx_rel.sample(op, R_EQ);
        if (a == (~b & m))       cx_rel.sample(op, R_INV);
        if (a == ((64'd0 - b) & m)) cx_rel.sample(op, R_NEG);
        if (a == ((b + 1) & m))  cx_rel.sample(op, R_PLUS1);
        if (a == ((b - 1) & m))  cx_rel.sample(op, R_MINUS1);
      end
      if (op == ADC || op == SBC) cx_chain.sample(int'(op == SBC), c_in, flags & 3);
      if (is_sat(op)) cx_limit.sample(op - SADD, limit_class(op, a, b, W));
      if (op == MUL) cp_mul.sample(mul_class(a, b, W));
      if (op == CLZ) begin
        int n = 0;
        while (n < W && !a[W-1-n]) n++;
        cp_clz.sample(n);
      end
      if (op == POPC) cp_ones.sample($countones(a));
      if (prev_op != FREE)
        cx_seq.sample(group_of(prev_op), group_of(op), (it.use_acc ? 3 : 0) + (idle > 2 ? 2 : idle));
      prev_op = op;
    endfunction

    function int total();  total = 0; foreach (all[i]) total += all[i].n_ok;  endfunction
    function int hit();    hit   = 0; foreach (all[i]) hit   += all[i].n_hit; endfunction
    function int bad();    bad   = 0; foreach (all[i]) bad   += all[i].n_bad; endfunction
    function real pct();   return 100.0 * hit() / total(); endfunction

    function void report();
      foreach (all[i])
        $display("  %-24s %5d of %5d bins  %6.2f%%", all[i].name, all[i].n_hit, all[i].n_ok,
                 100.0 * all[i].n_hit / all[i].n_ok);
    endfunction

    // One line per reachable bin, for merging and ranking of runs
    function void save(string file);
      int fd = $fopen(file, "w");
      foreach (all[i]) begin
        cov_point p = all[i];
        for (int x = 0; x < p.d0 * p.d1 * p.d2; x++)
          if (p.ok[x]) $fdisplay(fd, "%s:%0d %0d", p.name, x, p.hits[x]);
      end
      $fclose(fd);
    endfunction
  endclass

  // ------------------------------------------------------------------ generator
  class alu_generator;
    int          W;
    mode_e       mode;
    alu_coverage cov;
    goal         next_goal;             // second half of a two-operation goal
    longint      aimed;                 // operations made for one chosen open bin

    function new(int W, mode_e mode, alu_coverage cov);
      this.W = W; this.mode = mode; this.cov = cov; aimed = 0;
    endfunction

    function longint unsigned rnd64();
      return {$urandom, $urandom};
    endfunction

    // Index of a weighted choice, like "dist" in a constraint
    function int pick(int w[]);
      int sum = 0, r;
      foreach (w[i]) sum += w[i];
      r = $urandom_range(sum - 1);
      foreach (w[i]) begin
        if (r < w[i]) return i;
        r -= w[i];
      end
      return 0;
    endfunction

    // A value of the wanted class. "Other" values get several shapes, not only noise.
    function longint unsigned value(int cls);
      longint unsigned m = mask_of(W), v;
      case (cls)
        V_ZERO: return 0;
        V_ONE:  return 1;
        V_ONES: return m;
        V_SMAX: return m >> 1;
        V_SMIN: return (m >> 1) + 1;
        default: begin
          do begin
            case ($urandom_range(4))
              0: v = 64'd1 << $urandom_range(W - 1);                       // one bit set
              1: v = ~(64'd1 << $urandom_range(W - 1));                    // one bit clear
              2: v = rnd64() >> (64 - $urandom_range(W, 1));               // random length
              3: v = ~(rnd64() >> (64 - $urandom_range(W, 1)));            // near -1
              default: v = rnd64();
            endcase
            v &= m;
          end while (class_of(v, W) != cls);
          return v;
        end
      endcase
    endfunction

    function int amount(int cls);
      case (cls)
        S_0:   return 0;
        S_1:   return 1;
        S_MID: return $urandom_range(W - 2, 2);
        S_WM1: return W - 1;
        S_W:   return W;
        S_WP1: return W + 1;
        default: return $urandom_range(255, W + 2);
      endcase
    endfunction

    // Solve one item: operation first, then relation or classes, then the values.
    // Every wish that is not FREE is a hard constraint; the rest follows the weights.
    function alu_item make_item(goal g);
      alu_item it = new;
      longint unsigned m = mask_of(W);
      int ac, bc;
      it.op      = g.op      != FREE ? g.op : ($urandom_range(99) < 3 ? $urandom_range(31, 29) : $urandom_range(28));
      it.use_acc = g.use_acc != FREE ? g.use_acc[0] : ($urandom_range(99) < 20);
      it.gap     = g.gap     != FREE ? g.gap : pick('{75, 12, 8, 5});
      if (it.gap == 3) it.gap = $urandom_range(10, 3);   // long enough to empty the pipeline
      ac = g.a_cls != FREE ? g.a_cls : pick('{8, 8, 8, 8, 8, 30, 30});
      bc = g.b_cls != FREE ? g.b_cls : pick('{8, 8, 8, 8, 8, 30, 30});
      it.a = value(ac);
      it.b = value(bc);
      if (g.clz != FREE)
        it.a = g.clz == W ? 0 : ((64'd1 << (W-1-g.clz)) | (rnd64() & ((64'd1 << (W-1-g.clz)) - 1)));
      if (g.ones != FREE) begin
        it.a = 0;
        while ($countones(it.a) < g.ones) it.a[$urandom_range(W - 1)] = 1'b1;
      end
      if (is_shift(it.op)) begin
        int  s    = g.amt  != FREE ? g.amt : amount(g.b_cls != FREE ? g.b_cls : pick('{1, 1, 4, 1, 1, 1, 1}));
        bit  junk = g.junk != FREE ? g.junk[0] : $urandom_range(1);
        it.b = longint'(s);
        if (junk) it.b |= (rnd64() << 8) | 64'h100;
      end else if (g.b_cls == FREE) begin
        // A relation between a and b. Independent values would almost never have one.
        int rel = g.rel != FREE ? g.rel : (g.lim == FREE && $urandom_range(99) < 25 ? $urandom_range(4) : FREE);
        int lim = g.lim != FREE ? g.lim : (is_sat(it.op) && rel == FREE && $urandom_range(3) == 0 ? $urandom_range(6, 1) : FREE);
        case (rel)
          R_EQ:     it.b = it.a;
          R_INV:    it.b = ~it.a;
          R_NEG:    it.b = 0 - it.a;
          R_PLUS1:  it.b = it.a - 1;
          R_MINUS1: it.b = it.a + 1;
          default:  if (lim != FREE && is_sat(it.op)) to_limit(it, lim);
        endcase
      end
      if (it.op == MUL && (g.mul != FREE || (g.a_cls == FREE && g.b_cls == FREE && $urandom_range(3) == 0)))
        to_product(it, g.mul != FREE ? g.mul : $urandom_range(4));
      it.a &= m; it.b &= m;
      return it;
    endfunction

    // Choose b so that the exact answer is on the limit or one step past it
    function void to_limit(alu_item it, int lim);
      longint unsigned m = mask_of(W), target;
      bit hi  = lim == L_AT_HI || lim == L_OVER_HI || lim == L_FAR_HI;
      bit sgn = it.op == SADD || it.op == SSUB;
      if (sgn) begin
        it.a = value(hi ? V_POS : V_NEG);      // only operands of this sign reach this limit
        target = hi ? m >> 1 : (m >> 1) + 1;
      end else
        target = hi ? m : 0;
      if (lim == L_OVER_HI)  target += 1;
      if (lim == L_UNDER_LO) target -= 1;
      if (lim == L_FAR_HI)   target += 64'($urandom_range(20, 2));
      if (lim == L_FAR_LO)   target -= 64'($urandom_range(20, 2));
      it.b = (it.op == SADD || it.op == UADD) ? target - it.a : it.a - target;
    endfunction

    // Choose the product first, then divide: b = product / a
    function void to_product(alu_item it, int cls);
      longint unsigned half = 64'd1 << (W - 1), p, x, y;
      if (cls == M_FAR) return;
      x = (rnd64() & (half - 1)) >> $urandom_range(W - 3, 1);       // any length
      if (x < 2) x = 2;
      p = rnd64() & (half - 1);
      if (cls == M_OVER_HI0 || cls == M_OVER_HI1) p |= half;
      y = p / x;
      if (cls == M_NEG || cls == M_OVER_HI1) begin
        if ($urandom_range(1)) x = 0 - x; else y = 0 - y;
      end else if ($urandom_range(1)) begin x = 0 - x; y = 0 - y; end
      it.a = x; it.b = y;
    endfunction

    // Choose one open bin at random and turn it into a goal. Returns 0 if none can be aimed at.
    function bit aim(goal g);
      int n = 0, r, i, j, k;
      cov_point p;
      cov_point pts[$] = '{cov.cp_op, cov.cx_ab, cov.cx_unary, cov.cx_shift, cov.cx_amt, cov.cx_rel,
                            cov.cx_flags, cov.cx_chain, cov.cx_seq, cov.cp_clz, cov.cp_ones, cov.cx_limit, cov.cp_mul};
      foreach (pts[x]) n += pts[x].holes();
      if (n == 0) return 0;
      r = $urandom_range(n - 1);
      foreach (pts[x]) begin
        p = pts[x];
        if (r < p.holes()) break;
        r -= p.holes();
      end
      p.get_hole(r, i, j, k);
      g.use_acc = 0;                           // the operand must come from the generator
      case (p.name)
        "cp_op":               g.op = i;
        "cx_op_a_b":           begin g.op = i; g.a_cls = j; g.b_cls = k; end
        "cx_unary_a":          begin g.op = i; g.a_cls = j; end
        "cx_shift_a_amt":      begin g.op = SLL + i; g.a_cls = j; g.b_cls = k; end
        "cx_shift_exact_junk": begin g.op = SLL + i; g.amt = j; g.junk = k; end
        "cx_op_relation":      begin g.op = i; g.rel = j; end
        // For a result bin, only the operation is known. The operands stay random.
        "cx_op_flags":         begin g.op = i; g.use_acc = FREE; end
        "cx_carry_chain":      begin g.op = i == 0 ? ADC : SBC; g.use_acc = FREE; end
        "cp_clz_result":       begin g.op = CLZ;  g.clz = i; end
        "cp_popc_result":      begin g.op = POPC; g.ones = i; end
        "cx_saturation_limit": begin g.op = SADD + i; if (j != L_IN) g.lim = j; end
        "cp_mul_product_size": begin g.op = MUL; g.mul = i; end
        "cx_sequence": begin                   // two operations: this one and the next one
          g.op = op_in_group(i); g.use_acc = FREE;
          next_goal = new;
          next_goal.op = op_in_group(j);
          next_goal.use_acc = int'(k >= 3);
          next_goal.gap = k % 3;
        end
        default: ;
      endcase
      return 1;
    endfunction

    function alu_item next();
      alu_item it;
      goal g = new;
      if (mode == UNIFORM) begin
        it = new;
        it.op = $urandom_range(31);
        it.a = rnd64() & mask_of(W);
        it.b = rnd64() & mask_of(W);
        it.use_acc = $urandom_range(1);
        it.gap = 0;
        while ($urandom_range(1)) it.gap++;    // valid is a fair coin on every clock
        return it;
      end
      if (next_goal != null) begin
        g = next_goal; next_goal = null; aimed++;
      end else if (mode == FEEDBACK && $urandom_range(3) != 0) begin
        if (aim(g)) aimed++;
      end
      return make_item(g);
    endfunction
  endclass
endpackage
