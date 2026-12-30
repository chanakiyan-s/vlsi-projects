#!/bin/bash
# Compiles the firmware. Usage: make fw   (needs gcc-riscv64-unknown-elf)
# The hex files are part of the project, so the simulation works without the compiler.
cd "$(dirname "$0")/../fw" || exit 1
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
CC="riscv64-unknown-elf-gcc -march=rv32i_zicsr_zifencei -mabi=ilp32 -Wall -Wextra -O2 -ffreestanding -fno-builtin --param=min-pagesize=0 -fno-delete-null-pointer-checks -nostdlib -Wl,--build-id=none,--no-warn-rwx-segments"
set -e
build() {   # name | linker script | sources
    local n=$1 l=$2; shift 2
    $CC -T "$l" "$@" -lgcc -o "$T/$n.elf"
    riscv64-unknown-elf-objcopy -O binary "$T/$n.elf" "$T/$n.bin"
    python3 ../tools/bin2hex.py "$T/$n.bin" "$n.hex"
    printf '%-10s %5d bytes\n' "$n" "$(stat -c %s "$T/$n.bin")"
}
build boot    link_rom.ld boot.S
build kernel  link_ram.ld kernel.S
build isa     link_ram.ld isa.S
build periph  link_ram.ld crt0.S trap.S periph.c
build console link_ram.ld crt0.S trap.S console.c
build bench   link_ram.ld crt0.S bench.c
gcc -O2 -DHOST -o "$T/host" bench.c && "$T/host" > bench.expected    # the same functions on the PC
