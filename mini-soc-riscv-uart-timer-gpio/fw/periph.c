// Integration test: every peripheral together with the core, the bus and the interrupts.
// The testbench connects GPIO 7..0 to GPIO 15..8, GPIO 0 also to ext_irq, and txd to rxd.
// Results: 0x20003FF0 = 1 passed, or 0x100 + line number of the first failed check.
#include "soc.h"
#define RESULT REG(0x20003FF0)
#define NOTE   REG(0x20003FF4)                      // tells the testbench what to measure
#define CHECK(x) do { if (!(x)) { RESULT = 0x10000 + __LINE__; for (;;) ; } } while (0)

static volatile uint32_t ticks, t_first, t_last, order, got_ext, exc_cause, exc_val, nest;

uint32_t trap(uint32_t cause, uint32_t pc)
{
    if (cause == 0x80000007) {
        t_last = csr_read(mcycle);
        if (ticks++ == 0) t_first = t_last;
        TIMER_STATUS = 1;
    } else if (cause == 0x8000000B) {
        uint32_t id = PLIC_CLAIM;
        order = order << 4 | id;
        if (id == IRQ_UART) UART_CTRL = UART_CTRL & ~1u;
        if (id == IRQ_GPIO) {
            GPIO_IRQ_ST = 0xFFFF;
            if (nest) {                             // a nested interrupt with a higher priority
                uint32_t epc = csr_read(mepc), old = PLIC_THRESH;
                PLIC_THRESH = PLIC_PRIO(IRQ_GPIO);
                GPIO_OUT = 1;                       // ext_irq
                irq_on();
                for (int i = 0; i < 20; i++) __asm__ volatile("nop");
                irq_off();
                order = order << 4 | 0xF;           // must come after the inner one
                PLIC_THRESH = old;
                csr_write(mepc, epc);
            }
        }
        PLIC_CLAIM = id;
    } else { exc_cause = cause; exc_val = csr_read(mtval); return pc + 4; }
    return pc;
}
static void delay(int n) { while (n--) __asm__ volatile("nop"); }

int main(void)
{
    RESULT = 0; NOTE = 0;
    // ---------------------------------------------------- GPIO
    GPIO_DIR = 0x00FF;
    GPIO_OUT = 0x5A;  delay(3); CHECK(GPIO_IN == 0x5A5A);
    GPIO_SET = 0x05;  delay(3); CHECK(GPIO_IN == 0x5F5F);
    GPIO_CLR = 0x0F;  delay(3); CHECK(GPIO_IN == 0x5050);
    *(volatile uint8_t *)0x40001104 = 0xC3; delay(3); CHECK(GPIO_IN == 0xC3C3);      // byte access
    CHECK(*(volatile uint8_t *)0x40001109 == 0xC3);
    CHECK(*(volatile int8_t *)0x40001109 == -0x3D);
    GPIO_OUT = 0;

    // ---------------------------------------------------- bus errors from the peripherals
    exc_cause = 0; (void)TIMER_COUNT; CHECK(exc_cause == 0);
    TIMER_COUNT = 1;                 CHECK(exc_cause == 7 && exc_val == 0x40001010);
    exc_cause = 0; (void)REG(0x40001200); CHECK(exc_cause == 5 && exc_val == 0x40001200);
    exc_cause = 0; REG(0x40002000) = 0;   CHECK(exc_cause == 7 && exc_val == 0x40002000);
    exc_cause = 0; *(volatile uint8_t *)0x0C000004 = 1; CHECK(exc_cause == 7);        // PLIC: words only

    // ---------------------------------------------------- timer: 20 periods of 700 clocks
    csr_write(mie, 0x880); irq_on();
    TIMER_PRESC = 6; TIMER_LOAD = 99; TIMER_CMP = 25; TIMER_CTRL = 7;
    NOTE = 1;                                       // the testbench measures the PWM output
    while (ticks < 21) wfi();
    TIMER_CTRL = 0; NOTE = 0;
    // the first and the last interrupt both come out of WFI, so the latency cancels out
    CHECK(t_last - t_first == 20 * 700);

    // ---------------------------------------------------- UART, loopback
    CHECK(UART_STATUS == 4);
    for (int i = 0; i < 15; i++) UART_DATA = 0x41 + i;
    for (int i = 0; i < 15; i++) { uint32_t c; while ((c = UART_DATA) >> 31) ; CHECK(c == 0x41u + i); }
    UART_CTRL = 4 | 8 | 16;                         // odd parity, 2 stop bits
    UART_DATA = 0x37; while (!(UART_STATUS & 1)) ; CHECK(UART_DATA == 0x37); CHECK((UART_STATUS & 0x38) == 0);
    UART_CTRL = 0;
    for (int i = 0; i < 18; i++) putch(i);          // 18 bytes into a FIFO for 16
    while (!(UART_STATUS & 4)) ;
    delay(20);
    CHECK((UART_STATUS & 0x38) == 8);               // overrun
    UART_STATUS = 8; CHECK((UART_STATUS & 0x38) == 0);
    for (int i = 0; i < 16; i++) CHECK(UART_DATA == (uint32_t)i);
    CHECK(UART_DATA >> 31);
    uint32_t b = UART_BAUD;
    UART_BAUD = 2416; NOTE = 2;                     // 115200 baud: the testbench measures the bits
    UART_DATA = 0x55; while (!(UART_STATUS & 1)) ; CHECK(UART_DATA == 0x55);
    NOTE = 0; while (!(UART_STATUS & 4)) ;
    UART_BAUD = b;

    // ---------------------------------------------------- PLIC: order of three interrupts
    irq_off();
    PLIC_PRIO(IRQ_UART) = 5; PLIC_PRIO(IRQ_GPIO) = 2; PLIC_PRIO(IRQ_PIN) = 7; PLIC_ENABLE = 0xE;
    for (uint32_t id; (id = PLIC_CLAIM) != 0; ) PLIC_CLAIM = id;       // edges from the GPIO test
    GPIO_IRQ_ST = 0xFFFF; GPIO_IRQ_EN = 0x0100;     // GPIO 8 = GPIO 0, rising edge
    UART_DATA = 1; while (!(UART_STATUS & 1)) ; UART_CTRL = 1;
    GPIO_OUT = 1;                                   // GPIO interrupt and ext_irq at once
    delay(10);
    CHECK(csr_read(mip) == 0x800);
    CHECK(REG(0x0C001000) == 0xE);                  // all three pending
    irq_on(); delay(2); irq_off();
    CHECK(order == 0x312);
    CHECK(PLIC_CLAIM == 0);
    (void)UART_DATA;
    // threshold: priority 2 is blocked by threshold 2, priority 7 is not
    PLIC_THRESH = 2; order = 0; GPIO_OUT = 0; delay(5); GPIO_OUT = 1; delay(10);
    irq_on(); delay(5); irq_off(); CHECK(order == 3);
    PLIC_THRESH = 0; irq_on(); delay(5); irq_off(); CHECK(order == 0x32);
    // nested: ext_irq interrupts the handler of the GPIO
    GPIO_OUT = 0; delay(5); order = 0; nest = 1;
    GPIO_IRQ_EN = 0x0200;
    irq_on(); GPIO_OUT = 2; delay(20); irq_off();
    CHECK(order == 0x23F);

    // ---------------------------------------------------- code in RAM, data in ROM
    CHECK(REG(0x00000000) != 0);
    CHECK(*(volatile uint8_t *)0x00000001 == ((REG(0) >> 8) & 255));
    RESULT = 1;
    for (;;) ;
}
