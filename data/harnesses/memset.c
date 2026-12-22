#include <stdio.h>
extern void *memset(void *, int, unsigned long);
int main(){ unsigned char b[8]; for(int i=0;i<8;i++) b[i]=0;
  void *r = memset(b, 0xAB, 4);
  int body=1; for(int i=0;i<4;i++) if(b[i]!=0xAB) body=0; for(int i=4;i<8;i++) if(b[i]!=0) body=0;
  printf("body=%d ret=%d\n", body, r==(void*)b); return 0; }
