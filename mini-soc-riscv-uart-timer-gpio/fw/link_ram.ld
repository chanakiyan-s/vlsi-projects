ENTRY(_start)
SECTIONS {
    . = 0x20000000;
    .text : { *(.text.start) *(.text*) }
    .data : { . = ALIGN(4); *(.rodata*) *(.srodata*) *(.data*) *(.sdata*) . = ALIGN(4); }
    __bss_start = .;
    .bss  : { *(.bss*) *(.sbss*) *(COMMON) . = ALIGN(4); }
    __bss_end = .;
    __stack_top = 0x20003FF0;      /* the last 16 bytes report test results */
}
