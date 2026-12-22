#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(uintptr_t, uintptr_t) __asm__("m_set-car.code");
int main(){ uintptr_t buf[4]={0,0,0,0}; uintptr_t r=f((uintptr_t)buf,(uintptr_t)0x77); printf("r=%llu b0=%llu b1=%llu\n", (unsigned long long)r, (unsigned long long)buf[0], (unsigned long long)buf[1]); return 0; }
