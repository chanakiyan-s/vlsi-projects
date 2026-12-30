// Demo application: a command line over the UART, everything interrupt driven.
//
//   ?            help                        r <addr>          read a word
//   t            ticks since start           w <addr> <data>   write a word
//   l <hex>      set the LEDs (GPIO 7..0)    b                 count of button edges (GPIO 8)
//
// The CPU sleeps in WFI unless there is something to do. An access to an address without a
// device does not crash the program: the trap handler skips the instruction and sets a flag.
#include "soc.h"

static volatile uint32_t ticks, buttons, pin_edges, fault;
static volatile uint8_t  ring[32];
static volatile uint32_t head, tail;                 // written by the handler, by main

uint32_t trap(uint32_t cause, uint32_t pc)
{
    if (cause == 0x80000007) {                       // timer
        TIMER_STATUS = 1;
        ticks++;
        return pc;
    }
    if (cause == 0x8000000B) {                       // external: serve all pending sources
        uint32_t id;
        while ((id = PLIC_CLAIM) != 0) {
            if (id == IRQ_UART) {
                uint32_t c;
                while (!((c = UART_DATA) >> 31))
                    if (head - tail < sizeof ring) { ring[head % sizeof ring] = (uint8_t)c; head++; }
            } else if (id == IRQ_GPIO) {
                GPIO_IRQ_ST = GPIO_IRQ_ST;
                buttons++;
            } else pin_edges++;
            PLIC_CLAIM = id;
        }
        return pc;
    }
    if (cause == 5 || cause == 7) { fault = 1; return pc + 4; }
    puts_("\r\nfatal trap "); puthex(cause, 8); puts_(" at "); puthex(pc, 8);
    for (;;) ;
}

static int getch(void)
{
    // Check and sleep with interrupts off. WFI wakes up anyway, and the handler runs after
    // irq_on. With interrupts on, a byte between the check and WFI would be slept over.
    irq_off();
    while (head == tail) { wfi(); irq_on(); irq_off(); }
    irq_on();
    int c = ring[tail % sizeof ring];
    tail++;
    return c;
}

static const char *hex(const char *s, uint32_t *v)
{
    *v = 0;
    while (*s == ' ') s++;
    for (;; s++) {
        uint32_t c = (uint8_t)*s, d;
        if (c - '0' < 10) d = c - '0'; else if (c - 'a' < 6) d = c - 'a' + 10; else return s;
        *v = (*v << 4) | d;
    }
}

int main(void)
{
    char line[32];
    uint32_t a, d;
    GPIO_DIR = 0x00FF;
    GPIO_IRQ_EN = 0x0100;                            // button on pin 8, rising edge
    TIMER_LOAD = 2500 - 1;                           // 50 us at 50 MHz, short for the simulation
    TIMER_CMP = 625;                                 // PWM 25 %
    TIMER_CTRL = 7;
    UART_CTRL = 1;
    PLIC_PRIO(IRQ_UART) = 2; PLIC_PRIO(IRQ_GPIO) = 1; PLIC_PRIO(IRQ_PIN) = 3;
    PLIC_ENABLE = 0xE;
    csr_write(mie, 0x880);
    irq_on();
    puts_("mini SoC\r\n");
    for (;;) {
        puts_("> ");
        uint32_t n = 0;
        for (int c; (c = getch()) != '\r'; ) {
            putch(c);
            if (n < sizeof line - 1) line[n++] = (char)c;
        }
        line[n] = 0;
        puts_("\r\n");
        const char *s = hex(line + 1, &a);
        hex(s, &d);
        fault = 0;
        switch (line[0]) {
        case '?': puts_("t, b, l <hex>, r <addr>, w <addr> <data>"); break;
        case 't': puthex(ticks, 8); break;
        case 'b': puthex(buttons, 4); putch(' '); puthex(pin_edges, 4); break;
        case 'l': GPIO_OUT = a; puts_("ok"); break;
        case 'r': d = REG(a & ~3u); __asm__ volatile("nop"); if (fault) puts_("bus error"); else puthex(d, 8); break;
        case 'w': REG(a & ~3u) = d; __asm__ volatile("nop"); puts_(fault ? "bus error" : "ok"); break;
        case 0:   continue;
        default:  puts_("unknown command");
        }
        puts_("\r\n");
    }
}
