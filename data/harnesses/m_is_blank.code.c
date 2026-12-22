#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(uintptr_t) __asm__("m_is_blank.code");
int main(){ printf("sp=%llu tab=%llu a=%llu\n", (unsigned long long)f(' '), (unsigned long long)f('\t'), (unsigned long long)f('a')); return 0; }
