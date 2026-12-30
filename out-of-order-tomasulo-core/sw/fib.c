/* recursion: calls, returns and stack traffic (loads soon after stores to the same address) */
static int fib(int n) { return n < 2 ? n : fib(n - 1) + fib(n - 2); }
int main_(void) { return fib(14); }     /* 377 */
