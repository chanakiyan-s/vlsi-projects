#!/bin/bash
# Compiles every C program for RV32IM (.hex) and also for this computer. The value that the
# native program returns is the expected result (expected.txt).
# Needs: apt-get install gcc-riscv64-unknown-elf
cd "$(dirname "$0")" || exit 1
set -e; W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
: > expected.txt
echo 'int main_(void); int printf(const char *, ...); int main(void) { printf("%08x\n", (unsigned)main_()); return 0; }' > "$W/host.c"
for f in *.c; do
    p=${f%.c}
    riscv64-unknown-elf-gcc -march=rv32im_zicsr_zifencei -mabi=ilp32 -O2 -ffreestanding -nostdlib -nostartfiles \
        -Dmain_=main -Wl,--no-warn-rwx-segments -T link.ld -o "$W/$p.elf" start.S "$f" -lgcc
    riscv64-unknown-elf-objcopy -O binary "$W/$p.elf" "$W/$p.bin"
    python3 -c "import sys, struct; b = open(sys.argv[1], 'rb').read(); b += bytes(-len(b) % 4); print('\n'.join('%08x' % w for w in struct.unpack('<%dI' % (len(b) // 4), b)))" "$W/$p.bin" > "$p.hex"
    gcc -O1 -fwrapv -o "$W/$p.host" "$f" "$W/host.c"
    echo "$p $("$W/$p.host")" >> expected.txt
done
cat expected.txt
