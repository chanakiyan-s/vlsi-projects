ENTRY(_start)
SECTIONS {
    . = 0;
    .text : { *(.text.start) *(.text*) }
    .data : { *(.rodata*) *(.srodata*) *(.data*) *(.sdata*) }
    .bss  : { *(.bss*) *(.sbss*) *(COMMON) }
}
