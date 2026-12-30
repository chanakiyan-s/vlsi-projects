// Registers of the mini SoC and a few helpers
#ifndef SOC_H
#define SOC_H
#include <stdint.h>
#define REG(a)       (*(volatile uint32_t *)(a))

#define PLIC_PRIO(n) REG(0x0C000000 + 4 * (n))
#define PLIC_ENABLE  REG(0x0C002000)
#define PLIC_THRESH  REG(0x0C200000)
#define PLIC_CLAIM   REG(0x0C200004)
enum { IRQ_UART = 1, IRQ_GPIO = 2, IRQ_PIN = 3 };

#define UART_DATA    REG(0x40000000)
#define UART_STATUS  REG(0x40000004)      // 0 rx data, 1 tx full, 2 tx idle, 3 overrun, 4 frame, 5 parity
#define UART_CTRL    REG(0x40000008)
#define UART_BAUD    REG(0x4000000C)

#define TIMER_CTRL   REG(0x40001000)      // 0 enable, 1 periodic, 2 interrupt
#define TIMER_PRESC  REG(0x40001004)
#define TIMER_LOAD   REG(0x40001008)
#define TIMER_CMP    REG(0x4000100C)
#define TIMER_COUNT  REG(0x40001010)
#define TIMER_STATUS REG(0x40001014)

#define GPIO_DIR     REG(0x40001100)
#define GPIO_OUT     REG(0x40001104)
#define GPIO_IN      REG(0x40001108)
#define GPIO_SET     REG(0x4000110C)
#define GPIO_CLR     REG(0x40001110)
#define GPIO_IRQ_EN  REG(0x40001114)
#define GPIO_IRQ_TYP REG(0x40001118)
#define GPIO_IRQ_POL REG(0x4000111C)
#define GPIO_IRQ_ST  REG(0x40001120)

#define csr_read(r)     ({ uint32_t v_; __asm__ volatile("csrr %0, " #r : "=r"(v_)); v_; })
#define csr_write(r, v) __asm__ volatile("csrw " #r ", %0" :: "r"((uint32_t)(v)))
#define csr_set(r, v)   __asm__ volatile("csrs " #r ", %0" :: "r"((uint32_t)(v)))
#define csr_clear(r, v) __asm__ volatile("csrc " #r ", %0" :: "r"((uint32_t)(v)))
#define irq_on()        __asm__ volatile("csrsi mstatus, 8" ::: "memory")
#define irq_off()       __asm__ volatile("csrci mstatus, 8" ::: "memory")
#define wfi()           __asm__ volatile("wfi" ::: "memory")

static inline void putch(int c) { while (UART_STATUS & 2) ; UART_DATA = (uint8_t)c; }
static inline void puts_(const char *s) { while (*s) putch(*s++); }
static inline void puthex(uint32_t v, int digits)
{
    while (digits-- > 0) putch("0123456789abcdef"[(v >> (4 * digits)) & 15]);
}
#endif
