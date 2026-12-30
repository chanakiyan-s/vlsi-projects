#!/bin/bash
# Copies the RTL to a temporary folder, plants one bug at a time and checks that a testbench
# fails. Usage: make bugs   (your RTL is never touched)
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
TBC="tb/core_monitor.v tb/rv32_model.v tb/ahb_lite_checker.v"
bug() {   # number | description | file | original text | broken text
    local p="$W/$1" t; mkdir -p "$p"; cp -r rtl "$p/"
    python3 - "$p/rtl/$3" "$4" "$5" <<'P' || { echo "PATTERN NOT FOUND: $2" > "$p/res"; return; }
import sys
p, a, b = sys.argv[1:]
s = open(p).read()
if s.count(a) != 1: sys.exit(1)
open(p, "w").write(s.replace(a, b))
P
    if ! iverilog -g2012 -I"$p/rtl/core" -Itb -s tb_soc -o "$p/s.vvp" "$p"/rtl/*.v "$p"/rtl/*/*.v tb/tb_soc.v $TBC tb/apb_checker.v 2>/dev/null ||
       ! iverilog -g2012 -I"$p/rtl/core" -Itb -s tb_core -o "$p/c.vvp" "$p"/rtl/core/*.v tb/tb_core.v $TBC 2>/dev/null; then echo "DOES NOT COMPILE: $2" > "$p/res"; return; fi
    echo "MISSED  $2" > "$p/res"
    for t in "c.vvp +n=200" "s.vvp +only=0" "s.vvp +only=1" "s.vvp +only=4 +n=60" "s.vvp +only=3" "c.vvp +n=1000 +seed=5000"; do
        timeout 600 vvp "$p/"$t +stop 2>&1 | grep -m1 ERROR > "$p/out"
        if [ -s "$p/out" ]; then
            printf 'CAUGHT  %-60s | %-5s| %s\n' "$2" "$(case "$t" in c*) echo core;; *=0) echo isa;; *=1) echo peri;; *=3) echo boot;; *) echo rand;; esac)" \
                "$(sed 's/^ *ERROR *//; s/, instr.*//; s/ *(t = .*//' "$p/out")" > "$p/res"; break
        fi
    done
    rm -f "$p"/*.vvp
}
n=0
b() { n=$((n + 1)); bug "$(printf %02d $n)" "$@" & while [ "$(jobs -r | wc -l)" -ge "$(nproc)" ]; do wait -n; done; }
C=core/rv32_core.v; S=core/csr_file.v; D=core/decoder.v; R=bus/ahb_ram.v; F=bus/ahb_fabric.v; U=periph/apb_uart.v; T=mini_soc.v
b "pipeline: no load-use stall"                           $C "idex_valid && idex_load && (" "1'b0 && ("
b "pipeline: no forwarding from WB to operand B"          $C "fwd_b_wb ? memwb_val" "1'b0 ? memwb_val"
b "pipeline: older result wins over the newer one"        $C "fwd_a_mem ? exmem_res : fwd_a_wb ? memwb_val" "fwd_a_wb ? memwb_val : fwd_a_mem ? exmem_res"
b "pipeline: register x0 is forwarded"                    $C "exmem_rw && exmem_rd != 5'd0 && exmem_rd == idex_rs1" "exmem_rw && exmem_rd == idex_rs1"
b "pipeline: WB moves on during a bus wait"               $C "else if (go) begin
            memwb_rw" "else begin
            memwb_rw"
b "pipeline: jump taken before the bus wait ends"         $C "flush = mem_fault || (ex_done && ex_jump)" "flush = mem_fault || (ex_live && !ex_wait && ex_jump)"
b "bus error: the instruction in EX is not cancelled"     $C "ex_live = idex_valid && !mem_fault" "ex_live = idex_valid"
b "bus error: the load still writes its register"         $C "exmem_rw && !mem_fault;" "exmem_rw;"
b "bus error: mepc of the wrong instruction"              $C "mem_fault ? exmem_pc : idex_pc" "idex_pc"
b "bus error: store reported as load"                     $C "exmem_load ? \`EXC_LOAD_FAULT : \`EXC_STORE_FAULT" "\`EXC_LOAD_FAULT"
b "trap: misaligned access goes to the bus"               $C "ex_live && is_mem && !ex_trap" "ex_live && is_mem"
b "trap: jump writes its register before it traps"        $C "exmem_valid <= ex_done && !ex_trap" "exmem_valid <= ex_done && !(ex_trap && !idex_jal && !idex_jalr)"
b "trap: JALR does not clear bit 0"                       $C "{alu_y[31:1], 1'b0}" "alu_y"
b "interrupt: decision ignores a CSR write in EX"         $C "assign csr_wait = ifid_valid" "assign csr_wait = 1'b0 && ifid_valid"
b "interrupt: taken in EX, too late for the bus"          $C "if      (idex_irq) " "if      (idex_irq || irq_take) "
b "interrupt: timer before external"                      $S "assign irq_is_ext = ext_on" "assign irq_is_ext = ext_on && !tim_on"
b "interrupt: MPIE not saved"                             $S "mpie_bit <= mie_bit; mie_bit <= 1'b0;" "mie_bit <= 1'b0;"
b "interrupt: MRET does not restore MIE"                  $S "mie_bit <= mpie_bit;" ""
b "interrupt: exceptions vectored too"                    $S "(mtvec_vec && trap_irq)" "(mtvec_vec)"
b "WFI: does not wake up while MIE is 0"                  $S "assign irq_wake   = ext_on || tim_on" "assign irq_wake   = (ext_on || tim_on) && mie_bit"
b "WFI: is a NOP"                                         $C "(idex_wfi && !irq_wake)" "1'b0"
b "FENCE.I: does not wait for the store"                  $C "(idex_fencei && exmem_valid && (exmem_load || exmem_store))" "1'b0"
b "FENCE.I: does not wait for the write buffer"           $C "exmem_valid && (exmem_load || exmem_store))" "exmem_valid && exmem_store)"
b "FENCE.I: is a NOP"                                     $C "idex_mret || idex_fencei || taken" "idex_mret || taken"
b "counters: instruction in MEM not counted in a read"    $S "minstret + {63'd0, mem_valid && !skip}" "minstret"
b "counters: write to minstret also counts itself"        $S "else if (retire && !skip)" "else if (retire)"
b "counters: carry lost when mcycleh is written"          $S "mcycle[63:32] <= wdata" "mcycle <= {wdata, mcycle[31:0]}"
b "CSR: CSRRS with x0 writes"                             $C "ex_f3[1:0] == 2'd1 || idex_rs1 != 5'd0" "1'b1"
b "CSR: read-only CSR can be written without a trap"      $S "|| (wr_intent && addr[11:10] == 2'b11)" ""
b "decoder: MUL executed as ADD"                          $D "illegal = !(f7_zero || (f7_alt" "illegal = !(f7_zero || f7 == 7'd1 || (f7_alt"
b "decoder: SRAI executed as SRLI"                        $D "f7_alt ? \`ALU_SRA : \`ALU_SRL" "\`ALU_SRL"
b "RAM: load does not look into the write buffer"         $R "(pending && w_addr == haddr[AW+1:2]) ? w_strb : 4'd0" "4'd0"
b "RAM: buffer forwards the whole word"                   $R "? w_strb : 4'd0" "? 4'hF : 4'd0"
b "RAM: buffered write is dropped"                        $R "buf_valid <= pending && rd_now" "buf_valid <= 1'b0"
b "RAM: address phase taken while the bus is busy"        $R "accept = hsel && hready && htrans[1]" "accept = hsel && htrans[1]"
b "bus: answer selected by the current address"           $F "if (hready) sel_q <=" "sel_q <="
b "bus: ERROR lasts only one clock"                       $F "assign hready = !err1 && " "assign hready = "
b "bus: ROM writes ignored instead of refused"            $F "== 0) && !hwrite" "== 0)"
b "UART: reading STATUS removes a byte"                   $U "rd_en && idx == 2'd0" "rd_en"
b "UART: overrun flag missing"                            $U "|| (rx_valid && rx_full)" ""
b "UART: interrupt although switched off"                 $U "(ctrl[0] && !rx_empty)" "!rx_empty"
b "SoC: UART and GPIO interrupts swapped"                 $T "irq_gpio, irq_uart}" "irq_uart, irq_gpio}"
b "SoC: ext_irq level triggered"                          $T "1024'h8" "1024'h0"
b "SoC: timer registers selected for the UART"            $T "at_tg = paddr[12]" "at_tg = paddr[13]"
wait
cat "$W"/*/res
t=$(cat "$W"/*/res | wc -l); c=$(grep -c "^CAUGHT" <(cat "$W"/*/res))
echo "$c of $t bugs caught"; [ "$c" = "$t" ]
