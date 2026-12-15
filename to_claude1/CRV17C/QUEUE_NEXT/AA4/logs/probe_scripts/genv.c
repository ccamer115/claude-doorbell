#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
static char *(*r_getenv)(const char *) = 0;
#define N 512
static char names[N][64]; static unsigned long cnt[N]; static int used = 0;
char *getenv(const char *k) {
  if (!r_getenv) r_getenv = dlsym(RTLD_NEXT, "getenv");
  if (k && strncmp(k, "REACH_", 6) == 0) {
    int i; for (i = 0; i < used; i++) if (strncmp(names[i], k, 63) == 0) break;
    if (i == used && used < N) { strncpy(names[used], k, 63); used++; }
    if (i < N) cnt[i]++;
  }
  return r_getenv(k);
}
__attribute__((destructor)) static void rep(void) {
  for (int i = 0; i < used; i++) if (cnt[i] > 3600) fprintf(stderr, "GENV %lu %s\n", cnt[i], names[i]);
}
