# =============================================================================
# Boot ROM. Pin GPIO 15 low: start the program that is already in RAM.
# Pin GPIO 15 high: load a program over the UART first.
#
#   ROM sends  'B'
#   host sends number of words (4 bytes), the words, CRC-32 of the words (4 bytes)
#              every word lowest byte first
#   ROM sends  'K' and starts the program, or 'E' and waits for a new number
#
# No stack and no RAM variable is used, because the program may fill the whole RAM.
# =============================================================================
    .option norvc
    .section .text.start
    .globl _start
    .equ RAM_BASE,  0x20000000
    .equ RAM_WORDS, 4096
_start:
    la   t0, dead
    csrw mtvec, t0
    li   s0, 0x40000000             # UART
    li   s1, RAM_BASE
    lui  t0, 0x40001
    lw   t1, 0x108(t0)              # GPIO_IN
    lw   t1, 0x108(t0)              # again: the first read is too early for the synchroniser
    srli t1, t1, 15
    andi t1, t1, 1
    beqz t1, run

    li   a0, 'B'
    jal  ra, putc
again:
    jal  ra, getw
    mv   s2, a0                     # number of words
    li   t0, RAM_WORDS
    beqz s2, bad
    bgtu s2, t0, bad
    mv   s3, s1                     # address
    li   s4, -1                     # CRC
next:
    jal  ra, getw
    sw   a0, 0(s3)
    addi s3, s3, 4
    xor  s4, s4, a0                 # CRC-32, reflected, bit by bit
    li   t0, 32
    li   t2, 0xEDB88320
1:  andi t1, s4, 1
    srli s4, s4, 1
    neg  t1, t1
    and  t1, t1, t2
    xor  s4, s4, t1
    addi t0, t0, -1
    bnez t0, 1b
    addi s2, s2, -1
    bnez s2, next
    not  s4, s4
    jal  ra, getw
    bne  a0, s4, bad
    li   a0, 'K'
    jal  ra, putc
run:
    fence.i                         # the pipeline may hold old words from the RAM
    jr   s1
bad:
    li   a0, 'E'
    jal  ra, putc
    j    again

putc:                               # a0 = character
    lw   t0, 4(s0)
    andi t0, t0, 2
    bnez t0, putc
    sw   a0, 0(s0)
    ret
getw:                               # returns 4 received bytes in a0
    li   a0, 0
    li   t0, 4
2:  lw   t1, 0(s0)
    bltz t1, 2b                     # bit 31: nothing received
    srli a0, a0, 8
    slli t1, t1, 24
    or   a0, a0, t1
    addi t0, t0, -1
    bnez t0, 2b
    ret
    .balign 4
dead:
    j    dead
