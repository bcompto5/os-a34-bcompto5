#include "kernel/types.h"
#include "kernel/vmstat.h"
#include "user/user.h"

int
main(void)
{
  struct vmstat st;

  if (vmstat(&st) < 0) {
    printf("vmstat failed\n");
    exit(1);
  }

  printf("Size: %ld\n", st.sz);
  printf("Resident pages: %ld\n", st.resident);
  printf("Lazy pages: %ld\n", st.lazy);
  printf("Page table pages: %ld\n", st.ptpages);
  printf("Free pages: %ld\n", st.freepages);

  exit(0);
}
