#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(uintptr_t) __asm__("m_is_alpha.code");
int main(){ printf("a=%llu Z=%llu 0=%llu\n", (unsigned long long)f('a'), (unsigned long long)f('Z'), (unsigned long long)f('0')); return 0; }
