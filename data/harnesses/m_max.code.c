#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(uintptr_t, uintptr_t) __asm__("m_max.code");
int main(){ printf("a=%llu b=%llu\n", (unsigned long long)f(10,3), (unsigned long long)f(3,10)); return 0; }
