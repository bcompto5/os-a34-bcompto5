#include "types.h"
#include "riscv.h"
#include "defs.h"
#include "param.h"
#include "memlayout.h"
#include "spinlock.h"
#include "proc.h"
#include "vm.h"
#include "vmstat.h"

uint64
sys_exit(void)
{
  int n;
  argint(0, &n);
  kexit(n);
  return 0; // not reached
}

uint64
sys_getpid(void)
{
  return myproc()->pid;
}

uint64
sys_fork(void)
{
  return kfork();
}

uint64
sys_wait(void)
{
  uint64 p;
  argaddr(0, &p);
  return kwait(p);
}

uint64
sys_sbrk(void)
{
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
  argint(1, &t);
  addr = myproc()->sz;

  if (t == SBRK_EAGER || n < 0) {
    if (growproc(n) < 0) {
      return -1;
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if (addr + n < addr)
      return -1;
    if (addr + n > TRAPFRAME)
      return -1;
    myproc()->sz += n;
  }
  return addr;
}

uint64
sys_pause(void)
{
  int n;
  uint ticks0;

  argint(0, &n);
  if (n < 0)
    n = 0;
  acquire(&tickslock);
  ticks0 = ticks;
  while (ticks - ticks0 < n) {
    if (killed(myproc())) {
      release(&tickslock);
      return -1;
    }
    sleep_prepare(&ticks);
    release(&tickslock);
    sleep();
    acquire(&tickslock);
  }
  release(&tickslock);
  return 0;
}

uint64
sys_kill(void)
{
  int pid;

  argint(0, &pid);
  return kkill(pid);
}

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
  uint xticks;

  acquire(&tickslock);
  xticks = ticks;
  release(&tickslock);
  return xticks;
}

uint64
sys_vmprint(void)
{
  vmprint(myproc()->pagetable);
  return 0;
}

static uint64
countptpages(pagetable_t pt, int level)
{
  uint64 count = 1;

  for (int i = 0; i < 512; i++) {
    pte_t pte = pt[i];

    if ((pte & PTE_V) &&
        (pte & (PTE_R | PTE_W | PTE_X)) == 0 &&
        level > 0) {
      count += countptpages((pagetable_t)PTE2PA(pte), level - 1);
    }
  }

  return count;
}

uint64
sys_vmstat(void)
{
  uint64 addr;
  struct proc *p = myproc();
  struct vmstat st;

  argaddr(0, &addr);

  st.sz = p->sz;
  st.resident = 0;
  st.lazy = 0;

  for (uint64 va = 0; va < PGROUNDUP(p->sz); va += PGSIZE) {
    pte_t *pte = walk(p->pagetable, va, 0);

    if (pte != 0 && (*pte & PTE_V) && (*pte & PTE_U)) {
      st.resident++;
    } else {
      st.lazy++;
    }
  }

  st.ptpages = countptpages(p->pagetable, 2);
  st.freepages = countfreepages();

  if (copyout(p->pagetable, p->sz, addr, (char *)&st, sizeof(st)) < 0) {
    return -1;
  }

  return 0;
}
