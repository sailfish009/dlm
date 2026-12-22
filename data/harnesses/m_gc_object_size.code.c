#include <stdio.h>
#include <stdint.h>
#include <string.h>
extern uintptr_t f(uintptr_t) __asm__("m_gc/object-size.code");
int main(){ unsigned char buf[128]; memset(buf,0,sizeof(buf)); *(uintptr_t*)(buf+8)=0xABCD; printf("v=%llu\n", (unsigned long long)f((uintptr_t)(buf+32))); return 0; }
