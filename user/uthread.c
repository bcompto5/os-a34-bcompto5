
#include "kernel/types.h"
#include "user/user.h"

#define MAX_THREADS 8
#define STACK_SIZE 8192

struct context {
  uint64 ra;
  uint64 sp;
  uint64 s0;
  uint64 s1;
  uint64 s2;
  uint64 s3;
  uint64 s4;
  uint64 s5;
  uint64 s6;
  uint64 s7;
  uint64 s8;
  uint64 s9;
  uint64 s10;
  uint64 s11;
};

struct thread {
  int state;
  int id;
  void *stack;
  struct context context;
  void (*fn)(void *);
  void *arg;
};

enum {
  UNUSED,
  RUNNABLE,
  RUNNING,
  EXITED
};

static struct thread threads[MAX_THREADS];
static int current_thread = 0;

extern void thread_switch(struct context *, struct context *);

static void
thread_start(void)
{
  int id = current_thread;

  threads[id].fn(threads[id].arg);
  thread_exit();
}

void
thread_init(void)
{
  for (int i = 0; i < MAX_THREADS; i++) {
    threads[i].state = UNUSED;
    threads[i].id = i;
    threads[i].stack = 0;
  }

  threads[0].state = RUNNING;
  current_thread = 0;
}

int
thread_create(void (*fn)(void *), void *arg)
{
  int id;

  for (id = 1; id < MAX_THREADS; id++) {
    if (threads[id].state == UNUSED) {
      break;
    }
  }

  if (id == MAX_THREADS) {
    return -1;
  }

  void *stack = malloc(STACK_SIZE);
  if (stack == 0) {
    return -1;
  }

  threads[id].stack = stack;
  threads[id].fn = fn;
  threads[id].arg = arg;
  threads[id].context.ra = (uint64)thread_start;
  threads[id].context.sp = (uint64)stack + STACK_SIZE;
  threads[id].state = RUNNABLE;

  return id;
}

void
thread_yield(void)
{
  int next = -1;

  for (int i = 1; i < MAX_THREADS; i++) {
    int id = (current_thread + i) % MAX_THREADS;

    if (threads[id].state == RUNNABLE) {
      next = id;
      break;
    }
  }

  if (next == -1) {
    return;
  }

  int old = current_thread;

  threads[old].state = RUNNABLE;
  threads[next].state = RUNNING;
  current_thread = next;

  thread_switch(&threads[old].context, &threads[next].context);
}

void
thread_exit(void)
{
  int old = current_thread;

  if (old == 0) {
    exit(0);
  }

  threads[old].state = EXITED;

  int next = -1;

  for (int i = 1; i < MAX_THREADS; i++) {
    int id = (old + i) % MAX_THREADS;

    if (threads[id].state == RUNNABLE) {
      next = id;
      break;
    }
  }

  if (next == -1) {
    exit(1);
  }

  threads[next].state = RUNNING;
  current_thread = next;

  thread_switch(&threads[old].context, &threads[next].context);

  exit(1);
}

int
thread_join(int tid)
{
  if (tid < 1 || tid >= MAX_THREADS || tid == current_thread ||
      threads[tid].state == UNUSED) {
    return -1;
  }

  while (threads[tid].state != EXITED) {
    thread_yield();
  }

  free(threads[tid].stack);
  threads[tid].stack = 0;
  threads[tid].state = UNUSED;

  return 0;
}

int
thread_self(void)
{
  return current_thread;
}

void
mutex_lock(struct mutex *m)
{
  while (__sync_lock_test_and_set(&m->locked, 1) != 0) {
    thread_yield();
  }
}

void
mutex_unlock(struct mutex *m)
{
  __sync_lock_release(&m->locked);
}

