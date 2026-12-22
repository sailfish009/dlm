#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(const char *) __asm__("m_C-string-length.code");
int main(){ printf("hello=%llu empty=%llu\n", (unsigned long long)f("hello"), (unsigned long long)f("")); return 0; }
