#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(uintptr_t, uintptr_t) __asm__("m_%bitwise-shift.code");
int main(){ printf("a=%llu b=%llu c=%llu d=%llu\n", (unsigned long long)f(10,1), (unsigned long long)f(3,2), (unsigned long long)f(1,0), (unsigned long long)f(1,65)); return 0; }
