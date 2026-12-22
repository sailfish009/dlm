#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(uintptr_t) __asm__("m_digit->char.code");
int main(){ printf("0=%llu 9=%llu 10=%llu 15=%llu\n", (unsigned long long)f(0), (unsigned long long)f(9), (unsigned long long)f(10), (unsigned long long)f(15)); return 0; }
