#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(uintptr_t) __asm__("m_zero?.code");
int main(){ printf("z=%llu n=%llu\n", (unsigned long long)f(0), (unsigned long long)f(1)); return 0; }
