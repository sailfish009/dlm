#include <stdio.h>
extern unsigned long strlen(const char *);
int main(){ printf("hello=%lu empty=%lu\n", (unsigned long)strlen("hello"), (unsigned long)strlen("")); return 0; }
