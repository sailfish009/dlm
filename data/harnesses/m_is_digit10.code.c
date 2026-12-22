#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(uintptr_t) __asm__("m_is_digit10.code");
int main(){ printf("d0=%llu d9=%llu ca=%llu\n", (unsigned long long)f('0'), (unsigned long long)f('9'), (unsigned long long)f('a')); return 0; }
