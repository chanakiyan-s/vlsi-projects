ENTRY(_start)
SECTIONS {
    . = 0x00000000;
    .text : { *(.text.start) *(.text*) *(.rodata*) *(.srodata*) . = ALIGN(4); }
    ASSERT(. <= 0x400, "boot code does not fit into the ROM")
}
