#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(uintptr_t) __asm__("m_memory-block/length.code");
int main(){ uintptr_t buf[4]={0x12345678ULL,0,0,0}; printf("v=%llu\n", (unsigned long long)f((uintptr_t)buf)); return 0; }
