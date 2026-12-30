#!/usr/bin/env python3
"""
Second opinion on the core AND on the reference model: replays the instruction traces of
tb_core with Unicorn, the CPU emulator based on QEMU (pip install unicorn).

Every executed instruction is given to Unicorn, one at a time. Compared are the new value of
the destination register and the address of the next instruction. Unicorn keeps its own
registers and its own memory, so a wrong store shows up at the next load.
Not given to Unicorn: CSR instructions, MRET, WFI and loads from peripherals. Their results
are copied from the trace. Of a trap, only mepc is compared.
"""
import sys
from unicorn import Uc, UcError, UC_ERR_FETCH_UNMAPPED, UC_ARCH_RISCV, UC_MODE_RISCV32
from unicorn.riscv_const import UC_RISCV_REG_X0, UC_RISCV_REG_PC

ROM, RAM, RAM_SIZE = 0, 0x20000000, 0x4000
is_mem = lambda a: a < 0x1000 or RAM <= a < RAM + RAM_SIZE


def main(path):
    uc, expect, errors = None, None, 0
    n = dict(programs=0, instructions=0, copied=0, loads=0, stores=0, jumps=0)
    for line in open(path):
        f = line.split()
        if f[0] == "P":
            uc = Uc(UC_ARCH_RISCV, UC_MODE_RISCV32)
            uc.mem_map(ROM, 0x1000); uc.mem_map(RAM, RAM_SIZE)
            n["programs"] += 1; expect = None
            continue
        if f[0] == "M":
            uc.mem_write(int(f[1], 16), int(f[2], 16).to_bytes(4, "little"))
            continue
        if f[0] == "X":                      # value of a register after reset
            uc.reg_write(UC_RISCV_REG_X0 + int(f[1]), int(f[2], 16))
            continue
        if f[0] == "T":                      # trap at f[1], the handler starts at f[2]
            if expect is not None and int(f[1], 16) != expect:
                errors += 1; print(f"  ERROR trap at {f[1]}, Unicorn is at {expect:08x}")
            expect = int(f[2], 16)
            continue
        pc, ir, we, rd, val, ea = int(f[1], 16), int(f[2], 16), f[3] == "1", int(f[4]), int(f[5], 16), int(f[6], 16)
        op = ir & 0x7F
        if expect is not None and pc != expect:
            errors += 1; print(f"  ERROR program {n['programs'] - 1}: next pc {pc:08x}, Unicorn says {expect:08x}")
        if op == 0x73 or op == 0x0F or (op in (3, 0x23) and not is_mem(ea)):
            n["copied"] += 1
            if we: uc.reg_write(UC_RISCV_REG_X0 + rd, val)
            expect = None if ir == 0x30200073 else pc + 4
            continue
        uc.ctl_remove_cache(pc, pc + 4)      # the program may have changed itself
        try:
            uc.emu_start(pc, 0xFFFFFFFF, count=1)
        except UcError as e:
            target = uc.reg_read(UC_RISCV_REG_PC)
            if e.errno == UC_ERR_FETCH_UNMAPPED and op in (0x67, 0x6F) and not is_mem(target):
                n["jumps"] += 1; n["instructions"] += 1; expect = target     # jump to nowhere: the next line is the trap
                continue
            errors += 1; print(f"  ERROR Unicorn stops at {pc:08x} ({ir:08x}): {e}"); expect = None; continue
        n["instructions"] += 1
        n["loads"] += op == 3; n["stores"] += op == 0x23; n["jumps"] += op in (0x63, 0x67, 0x6F)
        expect = uc.reg_read(UC_RISCV_REG_PC)
        if we:
            got = uc.reg_read(UC_RISCV_REG_X0 + rd)
            if got != val:
                errors += 1
                print(f"  ERROR program {n['programs'] - 1} pc {pc:08x} ({ir:08x}): x{rd} = {val:08x}, Unicorn says {got:08x}")
        if errors > 10: break
    print("%(programs)d programs, %(instructions)d instructions executed by Unicorn: %(loads)d loads, %(stores)d stores, %(jumps)d jumps and branches; %(copied)d copied" % n)
    print(f"{errors} differences"); print("UNICORN TEST " + ("PASSED" if errors == 0 and n["instructions"] > 1000 else "FAILED"))
    return errors != 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
