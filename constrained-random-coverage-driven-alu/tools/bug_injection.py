#!/usr/bin/env python3
"""Put one bug at a time into a copy of the RTL and count how many operations each kind
of stimulus needs to find it. Same checkers, same limit; only the stimulus differs."""
import os, re, shutil, statistics, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(ROOT)
P, S, C = "alu_pipe.v", "alu_shift.v", "alu_count.v"
SEEDS, LIMIT, CLOSE_SEEDS = 10, 200000, 20
MODES = ["uniform", "constrained", "feedback"]

BUGS = [
 # datapath corners
 ("ADC and SBC: carry-out forgets the carry-in", P, "assign {cout, sum} = {1'b0, x} + {1'b0, y} + {{W{1'b0}}, cin};",
  "wire [W:0] s0 = {1'b0, x} + {1'b0, y}; assign sum = s0[W-1:0] + {{(W-1){1'b0}}, cin}; assign cout = s0[W] | (sub & (r1_op != OP_SBC) & (&s0[W-1:0]));"),
 ("Signed less-than ignores overflow", P, "wire lt_s = sum[W-1] ^ ovf;", "wire lt_s = sum[W-1];"),
 ("SLTU gives 1 for equal operands", P, "wire lt_u = ~cout; ", "wire lt_u = ~cout | (sum == ZERO); "),
 ("ABS does not flag overflow for the most negative number", P, "res1 = a[W-1] ? sum : a; v1 = ovf;", "res1 = a[W-1] ? sum : a; v1 = 1'b0;"),
 ("SADD and SSUB saturate to the wrong side", P, "lim1 = a[W-1] ? SMIN : SMAX;", "lim1 = a[W-1] ? SMAX : SMIN;"),
 ("UADD reports saturation when the sum is exactly the maximum", P, "OP_UADD: begin sat1 = cout;  v1 = cout; ", "OP_UADD: begin sat1 = cout | (&sum);  v1 = cout | (&sum); "),
 ("USUB reports saturation when the result is exactly 0", P, "sat1 = ~cout; v1 = ~cout;", "sat1 = ~cout | (sum == ZERO); v1 = sat1;"),
 ("MUL: no overflow flag when the high half is all ones", P, "wire mul_ovf = (r2_prod[2*W-1:W] != {W{r2_prod[W-1]}});", "wire mul_ovf = (r2_prod[2*W-1:W] != {W{r2_prod[W-1]}}) & ~(&r2_prod[2*W-1:W]);"),
 ("MULH treats operand b as unsigned", P, "{mul_s & b[W-1], b}", "{1'b0, b}"),
 ("MULHU treats both operands as signed", P, "wire mul_s = (r1_op != OP_MULHU);", "wire mul_s = 1'b1;"),
 ("CLZ of 0 gives 0", C, "n_clz  = W[7:0]; ", "n_clz  = 8'd0; "),
 ("POPC counter is one bit too short", C, "wire [W+7:0] ones_x = {{W{1'b0}}, n_ones};", "wire [W+7:0] ones_x = {{(W+3){1'b0}}, n_ones[4:0]};"),
 ("MIN returns b if the operands have different signs", P, "OP_MIN:  res1 = lt_s ? a : b;", "OP_MIN:  res1 = (lt_s & (a[W-1] == b[W-1])) ? a : b;"),
 # shifter corners
 ("Shift by exactly W: wrong carry", S, ": at_w   ? x[W-1]", ": at_w   ? fill"),
 ("Shift by exactly W is treated as shift by 0", S, "wire all_out = (at_w | over_w)", "wire all_out = (over_w)"),
 ("SRA by more than W gives 0", S, "assign r     = all_out ? {W{fill}}", "assign r     = all_out ? {W{fill & ~over_w}}"),
 ("ROR by a multiple of W keeps the old carry", P, "if (b[7:0] != 8'd0) c1 = sh_c;", "if ((b[7:0] != 8'd0) & ~((r1_op == OP_ROR) & (b[$clog2(W)-1:0] == 0))) c1 = sh_c;"),
 ("Shift by 0 changes the carry", P, "if (b[7:0] != 8'd0) c1 = sh_c;", "c1 = sh_c;"),
 ("Shift amount also uses bit 8", P, ".amt(b[7:0])", ".amt(b[7:0] | {8{b[8]}})"),
 # sequences and flags
 ("CMP writes the accumulator", P, "r2_wr_acc <= legal & (r1_op != OP_CMP);", "r2_wr_acc <= legal;"),
 ("An illegal operation changes N and Z", P, "if (r2_legal) begin", "if (1'b1) begin"),
 ("Illegal operation 31 is not reported", P, "wire legal    = (r1_op <= OP_MULHU);", "wire legal    = (r1_op <= OP_MULHU) | (&r1_op);"),
 ("Logic operations clear the carry", P, "OP_ANDN: res1 = a & ~b;", "OP_ANDN: begin res1 = a & ~b; c1 = 1'b0; end"),
 ("SADD does not write V when it does not saturate", P, "sat1 = ovf; v1 = ovf; wr_v1 = 1'b1;", "sat1 = ovf; v1 = ovf; wr_v1 = ovf;"),
 # pipeline control
 ("Interlock missing: old accumulator is used", P, "wire hazard  = r1_use_acc & r2_v & r2_wr_acc;", "wire hazard  = 1'b0;"),
 ("Interlock missing only while the output is stalled", P, "wire hazard  = r1_use_acc & r2_v & r2_wr_acc;", "wire hazard  = r1_use_acc & r2_v & r2_wr_acc & (~r3_v | ~r3_free);"),
 ("Needless wait after CMP (only slower)", P, "wire hazard  = r1_use_acc & r2_v & r2_wr_acc;", "wire hazard  = r1_use_acc & r2_v;"),
 ("Pipeline does not close a bubble (only slower)", P, "wire r2_free = ~r2_v | r3_free;", "wire r2_free = r3_free;"),
 ("Result is overwritten during a stall", P, "wire          r2_go = r2_v & r3_free;", "wire          r2_go = r2_v;"),
 ("out_valid drops after a stall of 8 clocks", P, "assign out_valid = r3_v;", "reg [3:0] sc; always @(posedge clk) sc <= (r3_v & ~out_ready) ? sc + {3'd0, ~sc[3]} : 4'd0;\n    assign out_valid = r3_v & ~sc[3];"),
 ("q_clr wins against a new saturation", P, "else if (r2_go & r2_sat) q_r <= 1'b1;\n        else if (q_clr)          q_r <= 1'b0;", "else if (q_clr)          q_r <= 1'b0;\n        else if (r2_go & r2_sat) q_r <= 1'b1;"),
 ("Accumulator is not reset", P, "f_v <= 1'b0; acc <= ZERO;", "f_v <= 1'b0;"),
 ("Carry flag is not reset", P, "c_flag <= 1'b0;\n        end else if (r1_go)", "\n        end else if (r1_go)"),
]
# Nobody wrote a bin for these triggers. They are here to show the limit of the method.
HARD = [
 ("XOR is wrong for a = DEADBEEF only", P, "OP_XOR:  res1 = a ^ b;", "OP_XOR:  res1 = (a == 32'hDEADBEEF) ? a : a ^ b;"),
 ("ADD is wrong if three operations before were MULH, CLZ, ROR in this order", P, "// ---------------------------------------------------------------- EX2",
  "reg [14:0] hist; always @(posedge clk or negedge rst_n) if (!rst_n) hist <= 0; else if (r1_go) hist <= {hist[9:0], r1_op};\n"),
]

def prepare(n, bug):
    name, f, old, new = bug
    d = f"build/bugs/b{n}"
    shutil.rmtree(d, ignore_errors=True); os.makedirs(d)
    for v in (P, S, C):
        shutil.copy(f"rtl/{v}", d)
    src = open(f"{d}/{f}").read()
    assert src.count(old) == 1, f"pattern for bug '{name}' found {src.count(old)} times"
    src = src.replace(old, new)
    if "three operations" in name:
        src = src.replace("wire [W-1:0] res2 =", "wire [W-1:0] res2 = r2_odd ? ~r2_res :")
        src = src.replace("    reg  [W-1:0] acc;", "    reg  [W-1:0] acc;\n    reg r2_odd; always @(posedge clk) if (r1_go) r2_odd <= (r1_op == OP_ADD) & (hist == {OP_MULH, OP_CLZ, OP_ROR});")
    open(f"{d}/{f}", "w").write(src)
    subprocess.run(["tools/build.sh", f"{d}/obj", "32"] + [f"{d}/{v}" for v in (P, S, C)], check=True)
    return d

def first_error(d, mode, seed, *extra):
    r = subprocess.run([f"./{d}/obj/Vtb_top", f"+MODE={mode}", f"+N={LIMIT}", "+STOP_FIRST", f"+verilator+seed+{seed}", *extra],
                       capture_output=True, text=True)
    m = re.search(r"FIRST_ERROR operation (\d+)", r.stdout)
    if m: return int(m.group(1))
    assert "RESULT PASS" in r.stdout, r.stdout[-500:] + r.stderr[-500:]
    return None

def show(v):
    found = [x for x in v if x is not None]
    if not found: return "never"
    med = sorted(x if x is not None else 10**9 for x in v)[len(v) // 2]
    t = f"{med:,}" if med < 10**9 else f">{LIMIT:,}"
    return t if len(found) == len(v) else f"{t} ({len(found)}/{len(v)})"

def one(args):
    n, bug = args
    d = prepare(n, bug)
    res = [[first_error(d, m, s) for s in range(1, SEEDS + 1)] for m in MODES]
    # Coverage-driven run that ends at 100% coverage, as a real project would: is the bug missed?
    escapes = sum(first_error(d, "feedback", s, "+CLOSE") is None for s in range(1, CLOSE_SEEDS + 1))
    line = f"{n:>3}  {bug[0]:<74}" + "".join(f"{show(v):>17}" for v in res) + f"{escapes:>9}/{CLOSE_SEEDS}"
    if not bug[0].startswith("ABS"):
        shutil.rmtree(d)
    print(line, flush=True)
    return res, escapes

if __name__ == "__main__":
    print(f"W = 32, {SEEDS} seeds, at most {LIMIT:,} operations per run.")
    print("Each number is the median operation count at the first error; (k/10) = found with only k seeds.")
    print(f"Escapes: feedback runs (of {CLOSE_SEEDS}) that reach 100% coverage, stop, and have not seen the bug.\n")
    print(f"{'':>3}  {'Bug':<74}" + "".join(f"{m:>17}" for m in MODES) + f"{'escapes':>12}")
    with ThreadPoolExecutor(2) as ex:
        both = list(ex.map(one, enumerate(BUGS, 1)))
    res = [b[0] for b in both]
    print("\nTriggers without a coverage bin (not counted below):")
    with ThreadPoolExecutor(2) as ex:
        list(ex.map(one, enumerate(HARD, 101)))
    print()
    ok = True
    for i, m in enumerate(MODES):
        always = sum(all(x is not None for x in r[i]) for r in res)
        never = sum(all(x is None for x in r[i]) for r in res)
        print(f"{m:<12} found by all {SEEDS} seeds: {always} of {len(BUGS)}, by no seed: {never}")
    print(f"escapes at 100% coverage: {sum(b[1] for b in both)} of {len(BUGS) * CLOSE_SEEDS} runs")
    ok = all(x is not None for r in res for i in (1, 2) for x in r[i])
    # Coverage without checking: the ABS bug is present, all checkers are off.
    r = subprocess.run(["./build/bugs/b4/obj/Vtb_top", "+MODE=feedback", "+N=200000", "+CLOSE", "+NOCHECK", "+verilator+seed+1"],
                       capture_output=True, text=True).stdout
    print("\nBug 4 in the design, all checkers switched off:")
    print("\n".join(l for l in r.splitlines() if re.match("COVERAGE|RESULT", l)))
    print("\nRESULT", "PASS: constrained and feedback find every listed bug with every seed" if ok else "CHECK: see the table")
    sys.exit(0 if ok else 1)
