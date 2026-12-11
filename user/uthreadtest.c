#include "kernel/types.h"
#include "user/user.h"

struct mutex lock;
int counter = 0;

void
worker(void *arg)
{
  int id = (int)(uint64)arg;

  for (int i = 0; i < 5; i++) {
    printf("Running thread ID: %d\n", thread_self());
    mutex_lock(&lock);
    counter++;
    printf("Thread %d: counter = %d\n", id, counter);
    mutex_unlock(&lock);
    thread_yield();
  }
}

int
main(void)
{
  thread_init();

  int ids[8];

  for (int i = 0; i < 8; i++) {
    ids[i] = thread_create(worker, (void *)(uint64)i);
    printf("Created thread: %d\n", ids[i]);
  }

  int extra = thread_create(worker, (void *)9);
  printf("Extra thread attempt: %d\n", extra);

  for (int i = 1; i < 8; i++) {
    thread_join(ids[i]);
  }

  printf("All threads joined\n");
 
  int reused = thread_create(worker, (void *)9);
  printf("Reused thread slot: %d\n", reused);

  thread_join(reused);

  printf("Reused thread joined\n");
  exit(0);
}
