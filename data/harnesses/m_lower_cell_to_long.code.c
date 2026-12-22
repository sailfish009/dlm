#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(uintptr_t) __asm__("m_lower-cell->long.code");
int main(){ printf("0=%llu 1=%llu 7=%llu\n", (unsigned long long)f(0), (unsigned long long)f(1), (unsigned long long)f(7)); return 0; }
