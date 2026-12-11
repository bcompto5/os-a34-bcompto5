
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
_entry:
        # set up a stack for C.
        # stack0 is declared in start.c,
        # with a 4096-byte stack per CPU.
        # sp = stack0 + ((hartid + 1) * 4096)
        la sp, stack0
    80000000:	00008117          	auipc	sp,0x8
    80000004:	8e010113          	addi	sp,sp,-1824 # 800078e0 <stack0>
        li a0, 1024*4
    80000008:	6505                	lui	a0,0x1
        csrr a1, mhartid
    8000000a:	f14025f3          	csrr	a1,mhartid
        addi a1, a1, 1
    8000000e:	0585                	addi	a1,a1,1
        mul a0, a0, a1
    80000010:	02b50533          	mul	a0,a0,a1
        add sp, sp, a0
    80000014:	912a                	add	sp,sp,a0
        # jump to start() in start.c
        call start
    80000016:	042000ef          	jal	80000058 <start>

000000008000001a <spin>:
spin:
        j spin
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <timerinit>:
}

// ask each hart to generate timer interrupts.
void
timerinit()
{
    8000001c:	1141                	addi	sp,sp,-16
    8000001e:	e406                	sd	ra,8(sp)
    80000020:	e022                	sd	s0,0(sp)
    80000022:	0800                	addi	s0,sp,16
static inline uint64
r_menvcfg()
{
  uint64 x;
  // asm volatile("csrr %0, menvcfg" : "=r" (x) );
  asm volatile("csrr %0, 0x30a" : "=r"(x));
    80000024:	30a027f3          	csrr	a5,0x30a
  // enable the sstc extension (i.e. stimecmp).
  w_menvcfg(r_menvcfg() | MENVCFG_STCE);
    80000028:	577d                	li	a4,-1
    8000002a:	177e                	slli	a4,a4,0x3f
    8000002c:	8fd9                	or	a5,a5,a4

static inline void
w_menvcfg(uint64 x)
{
  // asm volatile("csrw menvcfg, %0" : : "r" (x));
  asm volatile("csrw 0x30a, %0" : : "r"(x));
    8000002e:	30a79073          	csrw	0x30a,a5

static inline uint64
r_mcounteren()
{
  uint64 x;
  asm volatile("csrr %0, mcounteren" : "=r"(x));
    80000032:	306027f3          	csrr	a5,mcounteren

  // allow supervisor to use stimecmp and time.
  w_mcounteren(r_mcounteren() | 2);
    80000036:	0027e793          	ori	a5,a5,2
  asm volatile("csrw mcounteren, %0" : : "r"(x));
    8000003a:	30679073          	csrw	mcounteren,a5
// machine-mode cycle counter
static inline uint64
r_time()
{
  uint64 x;
  asm volatile("csrr %0, time" : "=r"(x));
    8000003e:	c01027f3          	rdtime	a5

  // ask for the very first timer interrupt.
  w_stimecmp(r_time() + 1000000);
    80000042:	000f4737          	lui	a4,0xf4
    80000046:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    8000004a:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r"(x));
    8000004c:	14d79073          	csrw	stimecmp,a5
}
    80000050:	60a2                	ld	ra,8(sp)
    80000052:	6402                	ld	s0,0(sp)
    80000054:	0141                	addi	sp,sp,16
    80000056:	8082                	ret

0000000080000058 <start>:
{
    80000058:	1141                	addi	sp,sp,-16
    8000005a:	e406                	sd	ra,8(sp)
    8000005c:	e022                	sd	s0,0(sp)
    8000005e:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r"(x));
    80000060:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    80000064:	7779                	lui	a4,0xffffe
    80000066:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffddbff>
    8000006a:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    8000006c:	6705                	lui	a4,0x1
    8000006e:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    80000072:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r"(x));
    80000074:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r"(x));
    80000078:	00001797          	auipc	a5,0x1
    8000007c:	e2c78793          	addi	a5,a5,-468 # 80000ea4 <main>
    80000080:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r"(x));
    80000084:	4781                	li	a5,0
    80000086:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r"(x));
    8000008a:	67c1                	lui	a5,0x10
    8000008c:	17fd                	addi	a5,a5,-1 # ffff <_entry-0x7fff0001>
    8000008e:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r"(x));
    80000092:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r"(x));
    80000096:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE);
    8000009a:	2207e793          	ori	a5,a5,544
  asm volatile("csrw sie, %0" : : "r"(x));
    8000009e:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r"(x));
    800000a2:	57fd                	li	a5,-1
    800000a4:	83a9                	srli	a5,a5,0xa
    800000a6:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r"(x));
    800000aa:	47bd                	li	a5,15
    800000ac:	3a079073          	csrw	pmpcfg0,a5
  asm volatile("csrr %0, 0x30a" : "=r"(x));
    800000b0:	30a027f3          	csrr	a5,0x30a
  w_menvcfg(r_menvcfg() | MENVCFG_ADUE);
    800000b4:	4705                	li	a4,1
    800000b6:	1776                	slli	a4,a4,0x3d
    800000b8:	8fd9                	or	a5,a5,a4
  asm volatile("csrw 0x30a, %0" : : "r"(x));
    800000ba:	30a79073          	csrw	0x30a,a5
  timerinit();
    800000be:	f5fff0ef          	jal	8000001c <timerinit>
  asm volatile("csrr %0, mhartid" : "=r"(x));
    800000c2:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    800000c6:	2781                	sext.w	a5,a5
}

static inline void
w_tp(uint64 x)
{
  asm volatile("mv tp, %0" : : "r"(x));
    800000c8:	823e                	mv	tp,a5
  asm volatile("mret");
    800000ca:	30200073          	mret
}
    800000ce:	60a2                	ld	ra,8(sp)
    800000d0:	6402                	ld	s0,0(sp)
    800000d2:	0141                	addi	sp,sp,16
    800000d4:	8082                	ret

00000000800000d6 <consolewrite>:
// user write() system calls to the console go here.
// uses sleep() and UART interrupts.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    800000d6:	7119                	addi	sp,sp,-128
    800000d8:	fc86                	sd	ra,120(sp)
    800000da:	f8a2                	sd	s0,112(sp)
    800000dc:	f4a6                	sd	s1,104(sp)
    800000de:	0100                	addi	s0,sp,128
  char buf[32]; // move batches from user space to uart.
  int i = 0;

  while (i < n) {
    800000e0:	06c05b63          	blez	a2,80000156 <consolewrite+0x80>
    800000e4:	f0ca                	sd	s2,96(sp)
    800000e6:	ecce                	sd	s3,88(sp)
    800000e8:	e8d2                	sd	s4,80(sp)
    800000ea:	e4d6                	sd	s5,72(sp)
    800000ec:	e0da                	sd	s6,64(sp)
    800000ee:	fc5e                	sd	s7,56(sp)
    800000f0:	f862                	sd	s8,48(sp)
    800000f2:	f466                	sd	s9,40(sp)
    800000f4:	f06a                	sd	s10,32(sp)
    800000f6:	8b2a                	mv	s6,a0
    800000f8:	8bae                	mv	s7,a1
    800000fa:	8a32                	mv	s4,a2
  int i = 0;
    800000fc:	4481                	li	s1,0
    int nn = sizeof(buf);
    if (nn > n - i)
    800000fe:	02000c93          	li	s9,32
    80000102:	02000d13          	li	s10,32
      nn = n - i;
    if (either_copyin(buf, user_src, src + i, nn) == -1)
    80000106:	f8040a93          	addi	s5,s0,-128
    8000010a:	5c7d                	li	s8,-1
    8000010c:	a025                	j	80000134 <consolewrite+0x5e>
    if (nn > n - i)
    8000010e:	0009099b          	sext.w	s3,s2
    if (either_copyin(buf, user_src, src + i, nn) == -1)
    80000112:	86ce                	mv	a3,s3
    80000114:	01748633          	add	a2,s1,s7
    80000118:	85da                	mv	a1,s6
    8000011a:	8556                	mv	a0,s5
    8000011c:	36a020ef          	jal	80002486 <either_copyin>
    80000120:	03850d63          	beq	a0,s8,8000015a <consolewrite+0x84>
      break;
    uartwrite(buf, nn);
    80000124:	85ce                	mv	a1,s3
    80000126:	8556                	mv	a0,s5
    80000128:	7d6000ef          	jal	800008fe <uartwrite>
    i += nn;
    8000012c:	009904bb          	addw	s1,s2,s1
  while (i < n) {
    80000130:	0144d963          	bge	s1,s4,80000142 <consolewrite+0x6c>
    if (nn > n - i)
    80000134:	409a07bb          	subw	a5,s4,s1
    80000138:	893e                	mv	s2,a5
    8000013a:	fcfcdae3          	bge	s9,a5,8000010e <consolewrite+0x38>
    8000013e:	896a                	mv	s2,s10
    80000140:	b7f9                	j	8000010e <consolewrite+0x38>
    80000142:	7906                	ld	s2,96(sp)
    80000144:	69e6                	ld	s3,88(sp)
    80000146:	6a46                	ld	s4,80(sp)
    80000148:	6aa6                	ld	s5,72(sp)
    8000014a:	6b06                	ld	s6,64(sp)
    8000014c:	7be2                	ld	s7,56(sp)
    8000014e:	7c42                	ld	s8,48(sp)
    80000150:	7ca2                	ld	s9,40(sp)
    80000152:	7d02                	ld	s10,32(sp)
    80000154:	a821                	j	8000016c <consolewrite+0x96>
  int i = 0;
    80000156:	4481                	li	s1,0
    80000158:	a811                	j	8000016c <consolewrite+0x96>
    8000015a:	7906                	ld	s2,96(sp)
    8000015c:	69e6                	ld	s3,88(sp)
    8000015e:	6a46                	ld	s4,80(sp)
    80000160:	6aa6                	ld	s5,72(sp)
    80000162:	6b06                	ld	s6,64(sp)
    80000164:	7be2                	ld	s7,56(sp)
    80000166:	7c42                	ld	s8,48(sp)
    80000168:	7ca2                	ld	s9,40(sp)
    8000016a:	7d02                	ld	s10,32(sp)
  }

  return i;
}
    8000016c:	8526                	mv	a0,s1
    8000016e:	70e6                	ld	ra,120(sp)
    80000170:	7446                	ld	s0,112(sp)
    80000172:	74a6                	ld	s1,104(sp)
    80000174:	6109                	addi	sp,sp,128
    80000176:	8082                	ret

0000000080000178 <consoleread>:
// user_dst indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    80000178:	711d                	addi	sp,sp,-96
    8000017a:	ec86                	sd	ra,88(sp)
    8000017c:	e8a2                	sd	s0,80(sp)
    8000017e:	e4a6                	sd	s1,72(sp)
    80000180:	e0ca                	sd	s2,64(sp)
    80000182:	fc4e                	sd	s3,56(sp)
    80000184:	f852                	sd	s4,48(sp)
    80000186:	f05a                	sd	s6,32(sp)
    80000188:	ec5e                	sd	s7,24(sp)
    8000018a:	1080                	addi	s0,sp,96
    8000018c:	8b2a                	mv	s6,a0
    8000018e:	8a2e                	mv	s4,a1
    80000190:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    80000192:	8bb2                	mv	s7,a2
  acquire(&cons.lock);
    80000194:	0000f517          	auipc	a0,0xf
    80000198:	74c50513          	addi	a0,a0,1868 # 8000f8e0 <cons>
    8000019c:	2a1000ef          	jal	80000c3c <acquire>
  while (n > 0) {
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while (cons.r == cons.w) {
    800001a0:	0000f497          	auipc	s1,0xf
    800001a4:	74048493          	addi	s1,s1,1856 # 8000f8e0 <cons>
      if (killed(myproc())) {
        release(&cons.lock);
        return -1;
      }
      sleep_prepare(&cons.r);
    800001a8:	0000f917          	auipc	s2,0xf
    800001ac:	7d090913          	addi	s2,s2,2000 # 8000f978 <cons+0x98>
  while (n > 0) {
    800001b0:	0d305263          	blez	s3,80000274 <consoleread+0xfc>
    while (cons.r == cons.w) {
    800001b4:	0984a783          	lw	a5,152(s1)
    800001b8:	09c4a703          	lw	a4,156(s1)
    800001bc:	0af71763          	bne	a4,a5,8000026a <consoleread+0xf2>
      if (killed(myproc())) {
    800001c0:	0f7010ef          	jal	80001ab6 <myproc>
    800001c4:	144020ef          	jal	80002308 <killed>
    800001c8:	e925                	bnez	a0,80000238 <consoleread+0xc0>
      sleep_prepare(&cons.r);
    800001ca:	854a                	mv	a0,s2
    800001cc:	6e3010ef          	jal	800020ae <sleep_prepare>
      release(&cons.lock);
    800001d0:	8526                	mv	a0,s1
    800001d2:	2ef000ef          	jal	80000cc0 <release>
      sleep();
    800001d6:	715010ef          	jal	800020ea <sleep>
      acquire(&cons.lock);
    800001da:	8526                	mv	a0,s1
    800001dc:	261000ef          	jal	80000c3c <acquire>
    while (cons.r == cons.w) {
    800001e0:	0984a783          	lw	a5,152(s1)
    800001e4:	09c4a703          	lw	a4,156(s1)
    800001e8:	fcf70ce3          	beq	a4,a5,800001c0 <consoleread+0x48>
    800001ec:	f456                	sd	s5,40(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    800001ee:	0000f717          	auipc	a4,0xf
    800001f2:	6f270713          	addi	a4,a4,1778 # 8000f8e0 <cons>
    800001f6:	0017869b          	addiw	a3,a5,1
    800001fa:	08d72c23          	sw	a3,152(a4)
    800001fe:	07f7f693          	andi	a3,a5,127
    80000202:	9736                	add	a4,a4,a3
    80000204:	01874703          	lbu	a4,24(a4)
    80000208:	00070a9b          	sext.w	s5,a4

    if (c == C('D')) { // end-of-file
    8000020c:	4691                	li	a3,4
    8000020e:	04da8663          	beq	s5,a3,8000025a <consoleread+0xe2>
      }
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    80000212:	fae407a3          	sb	a4,-81(s0)
    if (either_copyout(user_dst, dst, &cbuf, 1) == -1)
    80000216:	4685                	li	a3,1
    80000218:	faf40613          	addi	a2,s0,-81
    8000021c:	85d2                	mv	a1,s4
    8000021e:	855a                	mv	a0,s6
    80000220:	21a020ef          	jal	8000243a <either_copyout>
    80000224:	57fd                	li	a5,-1
    80000226:	04f50663          	beq	a0,a5,80000272 <consoleread+0xfa>
      break;

    dst++;
    8000022a:	0a05                	addi	s4,s4,1
    --n;
    8000022c:	39fd                	addiw	s3,s3,-1

    if (c == '\n') {
    8000022e:	47a9                	li	a5,10
    80000230:	04fa8b63          	beq	s5,a5,80000286 <consoleread+0x10e>
    80000234:	7aa2                	ld	s5,40(sp)
    80000236:	bfad                	j	800001b0 <consoleread+0x38>
        release(&cons.lock);
    80000238:	0000f517          	auipc	a0,0xf
    8000023c:	6a850513          	addi	a0,a0,1704 # 8000f8e0 <cons>
    80000240:	281000ef          	jal	80000cc0 <release>
        return -1;
    80000244:	557d                	li	a0,-1
    }
  }
  release(&cons.lock);

  return target - n;
}
    80000246:	60e6                	ld	ra,88(sp)
    80000248:	6446                	ld	s0,80(sp)
    8000024a:	64a6                	ld	s1,72(sp)
    8000024c:	6906                	ld	s2,64(sp)
    8000024e:	79e2                	ld	s3,56(sp)
    80000250:	7a42                	ld	s4,48(sp)
    80000252:	7b02                	ld	s6,32(sp)
    80000254:	6be2                	ld	s7,24(sp)
    80000256:	6125                	addi	sp,sp,96
    80000258:	8082                	ret
      if (n < target) {
    8000025a:	0179fa63          	bgeu	s3,s7,8000026e <consoleread+0xf6>
        cons.r--;
    8000025e:	0000f717          	auipc	a4,0xf
    80000262:	70f72d23          	sw	a5,1818(a4) # 8000f978 <cons+0x98>
    80000266:	7aa2                	ld	s5,40(sp)
    80000268:	a031                	j	80000274 <consoleread+0xfc>
    8000026a:	f456                	sd	s5,40(sp)
    8000026c:	b749                	j	800001ee <consoleread+0x76>
    8000026e:	7aa2                	ld	s5,40(sp)
    80000270:	a011                	j	80000274 <consoleread+0xfc>
    80000272:	7aa2                	ld	s5,40(sp)
  release(&cons.lock);
    80000274:	0000f517          	auipc	a0,0xf
    80000278:	66c50513          	addi	a0,a0,1644 # 8000f8e0 <cons>
    8000027c:	245000ef          	jal	80000cc0 <release>
  return target - n;
    80000280:	413b853b          	subw	a0,s7,s3
    80000284:	b7c9                	j	80000246 <consoleread+0xce>
    80000286:	7aa2                	ld	s5,40(sp)
    80000288:	b7f5                	j	80000274 <consoleread+0xfc>

000000008000028a <consputc>:
{
    8000028a:	1141                	addi	sp,sp,-16
    8000028c:	e406                	sd	ra,8(sp)
    8000028e:	e022                	sd	s0,0(sp)
    80000290:	0800                	addi	s0,sp,16
  if (c == BACKSPACE) {
    80000292:	10000793          	li	a5,256
    80000296:	00f50863          	beq	a0,a5,800002a6 <consputc+0x1c>
    uartputc_sync(c);
    8000029a:	6ea000ef          	jal	80000984 <uartputc_sync>
}
    8000029e:	60a2                	ld	ra,8(sp)
    800002a0:	6402                	ld	s0,0(sp)
    800002a2:	0141                	addi	sp,sp,16
    800002a4:	8082                	ret
    uartputc_sync('\b');
    800002a6:	4521                	li	a0,8
    800002a8:	6dc000ef          	jal	80000984 <uartputc_sync>
    uartputc_sync(' ');
    800002ac:	02000513          	li	a0,32
    800002b0:	6d4000ef          	jal	80000984 <uartputc_sync>
    uartputc_sync('\b');
    800002b4:	4521                	li	a0,8
    800002b6:	6ce000ef          	jal	80000984 <uartputc_sync>
    800002ba:	b7d5                	j	8000029e <consputc+0x14>

00000000800002bc <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    800002bc:	1101                	addi	sp,sp,-32
    800002be:	ec06                	sd	ra,24(sp)
    800002c0:	e822                	sd	s0,16(sp)
    800002c2:	e426                	sd	s1,8(sp)
    800002c4:	1000                	addi	s0,sp,32
    800002c6:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    800002c8:	0000f517          	auipc	a0,0xf
    800002cc:	61850513          	addi	a0,a0,1560 # 8000f8e0 <cons>
    800002d0:	16d000ef          	jal	80000c3c <acquire>

  switch (c) {
    800002d4:	47d5                	li	a5,21
    800002d6:	0af48163          	beq	s1,a5,80000378 <consoleintr+0xbc>
    800002da:	0297c563          	blt	a5,s1,80000304 <consoleintr+0x48>
    800002de:	47a1                	li	a5,8
    800002e0:	0ef48663          	beq	s1,a5,800003cc <consoleintr+0x110>
    800002e4:	47c1                	li	a5,16
    800002e6:	10f49763          	bne	s1,a5,800003f4 <consoleintr+0x138>
  case C('P'): // Print process list.
    procdump();
    800002ea:	1e8020ef          	jal	800024d2 <procdump>
      }
    }
    break;
  }

  release(&cons.lock);
    800002ee:	0000f517          	auipc	a0,0xf
    800002f2:	5f250513          	addi	a0,a0,1522 # 8000f8e0 <cons>
    800002f6:	1cb000ef          	jal	80000cc0 <release>
}
    800002fa:	60e2                	ld	ra,24(sp)
    800002fc:	6442                	ld	s0,16(sp)
    800002fe:	64a2                	ld	s1,8(sp)
    80000300:	6105                	addi	sp,sp,32
    80000302:	8082                	ret
  switch (c) {
    80000304:	07f00793          	li	a5,127
    80000308:	0cf48263          	beq	s1,a5,800003cc <consoleintr+0x110>
    if (c != 0 && cons.e - cons.r < INPUT_BUF_SIZE) {
    8000030c:	0000f717          	auipc	a4,0xf
    80000310:	5d470713          	addi	a4,a4,1492 # 8000f8e0 <cons>
    80000314:	0a072783          	lw	a5,160(a4)
    80000318:	09872703          	lw	a4,152(a4)
    8000031c:	9f99                	subw	a5,a5,a4
    8000031e:	07f00713          	li	a4,127
    80000322:	fcf766e3          	bltu	a4,a5,800002ee <consoleintr+0x32>
      c = (c == '\r') ? '\n' : c;
    80000326:	47b5                	li	a5,13
    80000328:	0cf48963          	beq	s1,a5,800003fa <consoleintr+0x13e>
      consputc(c);
    8000032c:	8526                	mv	a0,s1
    8000032e:	f5dff0ef          	jal	8000028a <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    80000332:	0000f717          	auipc	a4,0xf
    80000336:	5ae70713          	addi	a4,a4,1454 # 8000f8e0 <cons>
    8000033a:	0a072683          	lw	a3,160(a4)
    8000033e:	0016879b          	addiw	a5,a3,1
    80000342:	863e                	mv	a2,a5
    80000344:	0af72023          	sw	a5,160(a4)
    80000348:	07f6f693          	andi	a3,a3,127
    8000034c:	9736                	add	a4,a4,a3
    8000034e:	00970c23          	sb	s1,24(a4)
      if (c == '\n' || c == C('D') || cons.e - cons.r == INPUT_BUF_SIZE) {
    80000352:	ff648713          	addi	a4,s1,-10
    80000356:	00173713          	seqz	a4,a4
    8000035a:	14f1                	addi	s1,s1,-4
    8000035c:	0014b493          	seqz	s1,s1
    80000360:	8f45                	or	a4,a4,s1
    80000362:	e361                	bnez	a4,80000422 <consoleintr+0x166>
    80000364:	0000f717          	auipc	a4,0xf
    80000368:	61472703          	lw	a4,1556(a4) # 8000f978 <cons+0x98>
    8000036c:	9f99                	subw	a5,a5,a4
    8000036e:	08000713          	li	a4,128
    80000372:	f6e79ee3          	bne	a5,a4,800002ee <consoleintr+0x32>
    80000376:	a075                	j	80000422 <consoleintr+0x166>
    80000378:	e04a                	sd	s2,0(sp)
    while (cons.e != cons.w &&
    8000037a:	0000f717          	auipc	a4,0xf
    8000037e:	56670713          	addi	a4,a4,1382 # 8000f8e0 <cons>
    80000382:	0a072783          	lw	a5,160(a4)
    80000386:	09c72703          	lw	a4,156(a4)
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    8000038a:	0000f497          	auipc	s1,0xf
    8000038e:	55648493          	addi	s1,s1,1366 # 8000f8e0 <cons>
    while (cons.e != cons.w &&
    80000392:	4929                	li	s2,10
    80000394:	02f70863          	beq	a4,a5,800003c4 <consoleintr+0x108>
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    80000398:	37fd                	addiw	a5,a5,-1
    8000039a:	07f7f713          	andi	a4,a5,127
    8000039e:	9726                	add	a4,a4,s1
    while (cons.e != cons.w &&
    800003a0:	01874703          	lbu	a4,24(a4)
    800003a4:	03270263          	beq	a4,s2,800003c8 <consoleintr+0x10c>
      cons.e--;
    800003a8:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    800003ac:	10000513          	li	a0,256
    800003b0:	edbff0ef          	jal	8000028a <consputc>
    while (cons.e != cons.w &&
    800003b4:	0a04a783          	lw	a5,160(s1)
    800003b8:	09c4a703          	lw	a4,156(s1)
    800003bc:	fcf71ee3          	bne	a4,a5,80000398 <consoleintr+0xdc>
    800003c0:	6902                	ld	s2,0(sp)
    800003c2:	b735                	j	800002ee <consoleintr+0x32>
    800003c4:	6902                	ld	s2,0(sp)
    800003c6:	b725                	j	800002ee <consoleintr+0x32>
    800003c8:	6902                	ld	s2,0(sp)
    800003ca:	b715                	j	800002ee <consoleintr+0x32>
    if (cons.e != cons.w) {
    800003cc:	0000f717          	auipc	a4,0xf
    800003d0:	51470713          	addi	a4,a4,1300 # 8000f8e0 <cons>
    800003d4:	0a072783          	lw	a5,160(a4)
    800003d8:	09c72703          	lw	a4,156(a4)
    800003dc:	f0f709e3          	beq	a4,a5,800002ee <consoleintr+0x32>
      cons.e--;
    800003e0:	37fd                	addiw	a5,a5,-1
    800003e2:	0000f717          	auipc	a4,0xf
    800003e6:	58f72f23          	sw	a5,1438(a4) # 8000f980 <cons+0xa0>
      consputc(BACKSPACE);
    800003ea:	10000513          	li	a0,256
    800003ee:	e9dff0ef          	jal	8000028a <consputc>
    800003f2:	bdf5                	j	800002ee <consoleintr+0x32>
    if (c != 0 && cons.e - cons.r < INPUT_BUF_SIZE) {
    800003f4:	ee048de3          	beqz	s1,800002ee <consoleintr+0x32>
    800003f8:	bf11                	j	8000030c <consoleintr+0x50>
      consputc(c);
    800003fa:	4529                	li	a0,10
    800003fc:	e8fff0ef          	jal	8000028a <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    80000400:	0000f797          	auipc	a5,0xf
    80000404:	4e078793          	addi	a5,a5,1248 # 8000f8e0 <cons>
    80000408:	0a07a703          	lw	a4,160(a5)
    8000040c:	0017069b          	addiw	a3,a4,1
    80000410:	8636                	mv	a2,a3
    80000412:	0ad7a023          	sw	a3,160(a5)
    80000416:	07f77713          	andi	a4,a4,127
    8000041a:	97ba                	add	a5,a5,a4
    8000041c:	4729                	li	a4,10
    8000041e:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    80000422:	0000f797          	auipc	a5,0xf
    80000426:	54c7ad23          	sw	a2,1370(a5) # 8000f97c <cons+0x9c>
        wakeup(&cons.r);
    8000042a:	0000f517          	auipc	a0,0xf
    8000042e:	54e50513          	addi	a0,a0,1358 # 8000f978 <cons+0x98>
    80000432:	4e9010ef          	jal	8000211a <wakeup>
    80000436:	bd65                	j	800002ee <consoleintr+0x32>

0000000080000438 <consoleinit>:

void
consoleinit(void)
{
    80000438:	1141                	addi	sp,sp,-16
    8000043a:	e406                	sd	ra,8(sp)
    8000043c:	e022                	sd	s0,0(sp)
    8000043e:	0800                	addi	s0,sp,16
  initlock(&cons.lock, "cons");
    80000440:	00007597          	auipc	a1,0x7
    80000444:	bc058593          	addi	a1,a1,-1088 # 80007000 <etext>
    80000448:	0000f517          	auipc	a0,0xf
    8000044c:	49850513          	addi	a0,a0,1176 # 8000f8e0 <cons>
    80000450:	76c000ef          	jal	80000bbc <initlock>

  uartinit();
    80000454:	454000ef          	jal	800008a8 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000458:	0001f797          	auipc	a5,0x1f
    8000045c:	61078793          	addi	a5,a5,1552 # 8001fa68 <devsw>
    80000460:	00000717          	auipc	a4,0x0
    80000464:	d1870713          	addi	a4,a4,-744 # 80000178 <consoleread>
    80000468:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    8000046a:	00000717          	auipc	a4,0x0
    8000046e:	c6c70713          	addi	a4,a4,-916 # 800000d6 <consolewrite>
    80000472:	ef98                	sd	a4,24(a5)
}
    80000474:	60a2                	ld	ra,8(sp)
    80000476:	6402                	ld	s0,0(sp)
    80000478:	0141                	addi	sp,sp,16
    8000047a:	8082                	ret

000000008000047c <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(long long xx, int base, int sign)
{
    8000047c:	7139                	addi	sp,sp,-64
    8000047e:	fc06                	sd	ra,56(sp)
    80000480:	f822                	sd	s0,48(sp)
    80000482:	f04a                	sd	s2,32(sp)
    80000484:	0080                	addi	s0,sp,64
  char buf[20];
  int i;
  unsigned long long x;

  if (sign && (sign = (xx < 0)))
    80000486:	c219                	beqz	a2,8000048c <printint+0x10>
    80000488:	08054063          	bltz	a0,80000508 <printint+0x8c>
    x = -xx;
  else
    x = xx;
    8000048c:	4301                	li	t1,0

  i = 0;
    8000048e:	fc840913          	addi	s2,s0,-56
    x = xx;
    80000492:	86ca                	mv	a3,s2
  i = 0;
    80000494:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    80000496:	00007817          	auipc	a6,0x7
    8000049a:	2da80813          	addi	a6,a6,730 # 80007770 <digits>
    8000049e:	88ba                	mv	a7,a4
    800004a0:	0017061b          	addiw	a2,a4,1
    800004a4:	8732                	mv	a4,a2
    800004a6:	02b577b3          	remu	a5,a0,a1
    800004aa:	97c2                	add	a5,a5,a6
    800004ac:	0007c783          	lbu	a5,0(a5)
    800004b0:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
    800004b4:	87aa                	mv	a5,a0
    800004b6:	02b55533          	divu	a0,a0,a1
    800004ba:	0685                	addi	a3,a3,1
    800004bc:	feb7f1e3          	bgeu	a5,a1,8000049e <printint+0x22>

  if (sign)
    800004c0:	00030b63          	beqz	t1,800004d6 <printint+0x5a>
    buf[i++] = '-';
    800004c4:	fe040793          	addi	a5,s0,-32
    800004c8:	963e                	add	a2,a2,a5
    800004ca:	02d00793          	li	a5,45
    800004ce:	fef60423          	sb	a5,-24(a2)
    800004d2:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
    800004d6:	02e05463          	blez	a4,800004fe <printint+0x82>
    800004da:	f426                	sd	s1,40(sp)
    800004dc:	377d                	addiw	a4,a4,-1
    800004de:	00e904b3          	add	s1,s2,a4
    800004e2:	197d                	addi	s2,s2,-1
    800004e4:	993a                	add	s2,s2,a4
    800004e6:	1702                	slli	a4,a4,0x20
    800004e8:	9301                	srli	a4,a4,0x20
    800004ea:	40e90933          	sub	s2,s2,a4
    consputc(buf[i]);
    800004ee:	0004c503          	lbu	a0,0(s1)
    800004f2:	d99ff0ef          	jal	8000028a <consputc>
  while (--i >= 0)
    800004f6:	14fd                	addi	s1,s1,-1
    800004f8:	ff249be3          	bne	s1,s2,800004ee <printint+0x72>
    800004fc:	74a2                	ld	s1,40(sp)
}
    800004fe:	70e2                	ld	ra,56(sp)
    80000500:	7442                	ld	s0,48(sp)
    80000502:	7902                	ld	s2,32(sp)
    80000504:	6121                	addi	sp,sp,64
    80000506:	8082                	ret
    x = -xx;
    80000508:	40a00533          	neg	a0,a0
  if (sign && (sign = (xx < 0)))
    8000050c:	4305                	li	t1,1
    x = -xx;
    8000050e:	b741                	j	8000048e <printint+0x12>

0000000080000510 <printk>:
}

// Print to the console.
int
printk(char *fmt, ...)
{
    80000510:	7131                	addi	sp,sp,-192
    80000512:	fc86                	sd	ra,120(sp)
    80000514:	f8a2                	sd	s0,112(sp)
    80000516:	f4a6                	sd	s1,104(sp)
    80000518:	0100                	addi	s0,sp,128
    8000051a:	84aa                	mv	s1,a0
    8000051c:	e40c                	sd	a1,8(s0)
    8000051e:	e810                	sd	a2,16(s0)
    80000520:	ec14                	sd	a3,24(s0)
    80000522:	f018                	sd	a4,32(s0)
    80000524:	f41c                	sd	a5,40(s0)
    80000526:	03043823          	sd	a6,48(s0)
    8000052a:	03143c23          	sd	a7,56(s0)
  va_list ap;
  int i, cx, c0, c1, c2;
  char *s;

  if (panicking == 0)
    8000052e:	00007797          	auipc	a5,0x7
    80000532:	3867a783          	lw	a5,902(a5) # 800078b4 <panicking>
    80000536:	cf9d                	beqz	a5,80000574 <printk+0x64>
    acquire(&pr.lock);

  va_start(ap, fmt);
    80000538:	00840793          	addi	a5,s0,8
    8000053c:	f8f43423          	sd	a5,-120(s0)
  for (i = 0; (cx = fmt[i] & 0xff) != 0; i++) {
    80000540:	0004c503          	lbu	a0,0(s1)
    80000544:	22050363          	beqz	a0,8000076a <printk+0x25a>
    80000548:	f0ca                	sd	s2,96(sp)
    8000054a:	ecce                	sd	s3,88(sp)
    8000054c:	e8d2                	sd	s4,80(sp)
    8000054e:	e4d6                	sd	s5,72(sp)
    80000550:	e0da                	sd	s6,64(sp)
    80000552:	fc5e                	sd	s7,56(sp)
    80000554:	f862                	sd	s8,48(sp)
    80000556:	f06a                	sd	s10,32(sp)
    80000558:	ec6e                	sd	s11,24(sp)
    8000055a:	4a01                	li	s4,0
    if (cx != '%') {
    8000055c:	02500993          	li	s3,37
      printint(va_arg(ap, uint64), 10, 1);
      i += 1;
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
      printint(va_arg(ap, uint64), 10, 1);
      i += 2;
    } else if (c0 == 'u') {
    80000560:	07500c13          	li	s8,117
      printint(va_arg(ap, uint64), 10, 0);
      i += 1;
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
      printint(va_arg(ap, uint64), 10, 0);
      i += 2;
    } else if (c0 == 'x') {
    80000564:	07800d13          	li	s10,120
      printint(va_arg(ap, uint64), 16, 0);
      i += 1;
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
      printint(va_arg(ap, uint64), 16, 0);
      i += 2;
    } else if (c0 == 'p') {
    80000568:	07000d93          	li	s11,112
      printint(va_arg(ap, uint64), 10, 0);
    8000056c:	4b29                	li	s6,10
    if (c0 == 'd') {
    8000056e:	06400b93          	li	s7,100
    80000572:	a015                	j	80000596 <printk+0x86>
    acquire(&pr.lock);
    80000574:	0000f517          	auipc	a0,0xf
    80000578:	41450513          	addi	a0,a0,1044 # 8000f988 <pr>
    8000057c:	6c0000ef          	jal	80000c3c <acquire>
    80000580:	bf65                	j	80000538 <printk+0x28>
      consputc(cx);
    80000582:	d09ff0ef          	jal	8000028a <consputc>
  for (i = 0; (cx = fmt[i] & 0xff) != 0; i++) {
    80000586:	001a079b          	addiw	a5,s4,1
    8000058a:	8a3e                	mv	s4,a5
    8000058c:	97a6                	add	a5,a5,s1
    8000058e:	0007c503          	lbu	a0,0(a5)
    80000592:	1c050363          	beqz	a0,80000758 <printk+0x248>
    if (cx != '%') {
    80000596:	ff3516e3          	bne	a0,s3,80000582 <printk+0x72>
    i++;
    8000059a:	001a091b          	addiw	s2,s4,1
    c0 = fmt[i + 0] & 0xff;
    8000059e:	012487b3          	add	a5,s1,s2
    800005a2:	0007ca83          	lbu	s5,0(a5)
    if (c0)
    800005a6:	200a8763          	beqz	s5,800007b4 <printk+0x2a4>
      c1 = fmt[i + 1] & 0xff;
    800005aa:	0017c703          	lbu	a4,1(a5)
    if (c1)
    800005ae:	1e070a63          	beqz	a4,800007a2 <printk+0x292>
    if (c0 == 'd') {
    800005b2:	037a8963          	beq	s5,s7,800005e4 <printk+0xd4>
    } else if (c0 == 'l' && c1 == 'd') {
    800005b6:	f94a8793          	addi	a5,s5,-108
    800005ba:	0017b793          	seqz	a5,a5
    800005be:	f9c70693          	addi	a3,a4,-100
    800005c2:	0016b693          	seqz	a3,a3
    800005c6:	8efd                	and	a3,a3,a5
    800005c8:	ca9d                	beqz	a3,800005fe <printk+0xee>
      printint(va_arg(ap, uint64), 10, 1);
    800005ca:	f8843783          	ld	a5,-120(s0)
    800005ce:	00878713          	addi	a4,a5,8
    800005d2:	f8e43423          	sd	a4,-120(s0)
    800005d6:	4605                	li	a2,1
    800005d8:	85da                	mv	a1,s6
    800005da:	6388                	ld	a0,0(a5)
    800005dc:	ea1ff0ef          	jal	8000047c <printint>
      i += 1;
    800005e0:	2a09                	addiw	s4,s4,2
    800005e2:	b755                	j	80000586 <printk+0x76>
      printint(va_arg(ap, int), 10, 1);
    800005e4:	f8843783          	ld	a5,-120(s0)
    800005e8:	00878713          	addi	a4,a5,8
    800005ec:	f8e43423          	sd	a4,-120(s0)
    800005f0:	4605                	li	a2,1
    800005f2:	85da                	mv	a1,s6
    800005f4:	4388                	lw	a0,0(a5)
    800005f6:	e87ff0ef          	jal	8000047c <printint>
    i++;
    800005fa:	8a4a                	mv	s4,s2
    800005fc:	b769                	j	80000586 <printk+0x76>
      c2 = fmt[i + 2] & 0xff;
    800005fe:	012486b3          	add	a3,s1,s2
    80000602:	863a                	mv	a2,a4
    80000604:	0026c703          	lbu	a4,2(a3)
    80000608:	aa65                	j	800007c0 <printk+0x2b0>
      printint(va_arg(ap, uint64), 10, 1);
    8000060a:	f8843783          	ld	a5,-120(s0)
    8000060e:	00878713          	addi	a4,a5,8
    80000612:	f8e43423          	sd	a4,-120(s0)
    80000616:	4605                	li	a2,1
    80000618:	45a9                	li	a1,10
    8000061a:	6388                	ld	a0,0(a5)
    8000061c:	e61ff0ef          	jal	8000047c <printint>
      i += 2;
    80000620:	2a0d                	addiw	s4,s4,3
    80000622:	b795                	j	80000586 <printk+0x76>
      printint(va_arg(ap, uint32), 10, 0);
    80000624:	f8843783          	ld	a5,-120(s0)
    80000628:	00878713          	addi	a4,a5,8
    8000062c:	f8e43423          	sd	a4,-120(s0)
    80000630:	4601                	li	a2,0
    80000632:	85da                	mv	a1,s6
    80000634:	0007e503          	lwu	a0,0(a5)
    80000638:	e45ff0ef          	jal	8000047c <printint>
    8000063c:	bf7d                	j	800005fa <printk+0xea>
      printint(va_arg(ap, uint64), 10, 0);
    8000063e:	f8843783          	ld	a5,-120(s0)
    80000642:	00878713          	addi	a4,a5,8
    80000646:	f8e43423          	sd	a4,-120(s0)
    8000064a:	4601                	li	a2,0
    8000064c:	85da                	mv	a1,s6
    8000064e:	6388                	ld	a0,0(a5)
    80000650:	e2dff0ef          	jal	8000047c <printint>
      i += 1;
    80000654:	2a09                	addiw	s4,s4,2
    80000656:	bf05                	j	80000586 <printk+0x76>
      printint(va_arg(ap, uint64), 10, 0);
    80000658:	f8843783          	ld	a5,-120(s0)
    8000065c:	00878713          	addi	a4,a5,8
    80000660:	f8e43423          	sd	a4,-120(s0)
    80000664:	4601                	li	a2,0
    80000666:	45a9                	li	a1,10
    80000668:	6388                	ld	a0,0(a5)
    8000066a:	e13ff0ef          	jal	8000047c <printint>
      i += 2;
    8000066e:	2a0d                	addiw	s4,s4,3
    80000670:	bf19                	j	80000586 <printk+0x76>
      printint(va_arg(ap, uint32), 16, 0);
    80000672:	f8843783          	ld	a5,-120(s0)
    80000676:	00878713          	addi	a4,a5,8
    8000067a:	f8e43423          	sd	a4,-120(s0)
    8000067e:	4601                	li	a2,0
    80000680:	45c1                	li	a1,16
    80000682:	0007e503          	lwu	a0,0(a5)
    80000686:	df7ff0ef          	jal	8000047c <printint>
    8000068a:	bf85                	j	800005fa <printk+0xea>
      printint(va_arg(ap, uint64), 16, 0);
    8000068c:	f8843783          	ld	a5,-120(s0)
    80000690:	00878713          	addi	a4,a5,8
    80000694:	f8e43423          	sd	a4,-120(s0)
    80000698:	4601                	li	a2,0
    8000069a:	45c1                	li	a1,16
    8000069c:	6388                	ld	a0,0(a5)
    8000069e:	ddfff0ef          	jal	8000047c <printint>
      i += 1;
    800006a2:	2a09                	addiw	s4,s4,2
    800006a4:	b5cd                	j	80000586 <printk+0x76>
      printint(va_arg(ap, uint64), 16, 0);
    800006a6:	f8843783          	ld	a5,-120(s0)
    800006aa:	00878713          	addi	a4,a5,8
    800006ae:	f8e43423          	sd	a4,-120(s0)
    800006b2:	45c1                	li	a1,16
    800006b4:	6388                	ld	a0,0(a5)
    800006b6:	dc7ff0ef          	jal	8000047c <printint>
      i += 2;
    800006ba:	2a0d                	addiw	s4,s4,3
    800006bc:	b5e9                	j	80000586 <printk+0x76>
    800006be:	f466                	sd	s9,40(sp)
      printptr(va_arg(ap, uint64));
    800006c0:	f8843783          	ld	a5,-120(s0)
    800006c4:	00878713          	addi	a4,a5,8
    800006c8:	f8e43423          	sd	a4,-120(s0)
    800006cc:	0007ba83          	ld	s5,0(a5)
  consputc('0');
    800006d0:	03000513          	li	a0,48
    800006d4:	bb7ff0ef          	jal	8000028a <consputc>
  consputc('x');
    800006d8:	07800513          	li	a0,120
    800006dc:	bafff0ef          	jal	8000028a <consputc>
    800006e0:	4a41                	li	s4,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    800006e2:	00007c97          	auipc	s9,0x7
    800006e6:	08ec8c93          	addi	s9,s9,142 # 80007770 <digits>
    800006ea:	03cad793          	srli	a5,s5,0x3c
    800006ee:	97e6                	add	a5,a5,s9
    800006f0:	0007c503          	lbu	a0,0(a5)
    800006f4:	b97ff0ef          	jal	8000028a <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    800006f8:	0a92                	slli	s5,s5,0x4
    800006fa:	3a7d                	addiw	s4,s4,-1
    800006fc:	fe0a17e3          	bnez	s4,800006ea <printk+0x1da>
    80000700:	7ca2                	ld	s9,40(sp)
    80000702:	bde5                	j	800005fa <printk+0xea>
    } else if (c0 == 'c') {
      consputc(va_arg(ap, uint));
    80000704:	f8843783          	ld	a5,-120(s0)
    80000708:	00878713          	addi	a4,a5,8
    8000070c:	f8e43423          	sd	a4,-120(s0)
    80000710:	4388                	lw	a0,0(a5)
    80000712:	b79ff0ef          	jal	8000028a <consputc>
    80000716:	b5d5                	j	800005fa <printk+0xea>
    } else if (c0 == 's') {
      if ((s = va_arg(ap, char *)) == 0)
    80000718:	f8843783          	ld	a5,-120(s0)
    8000071c:	00878713          	addi	a4,a5,8
    80000720:	f8e43423          	sd	a4,-120(s0)
    80000724:	0007ba03          	ld	s4,0(a5)
    80000728:	000a0d63          	beqz	s4,80000742 <printk+0x232>
        s = "(null)";
      for (; *s; s++)
    8000072c:	000a4503          	lbu	a0,0(s4)
    80000730:	ec0505e3          	beqz	a0,800005fa <printk+0xea>
        consputc(*s);
    80000734:	b57ff0ef          	jal	8000028a <consputc>
      for (; *s; s++)
    80000738:	0a05                	addi	s4,s4,1
    8000073a:	000a4503          	lbu	a0,0(s4)
    8000073e:	f97d                	bnez	a0,80000734 <printk+0x224>
    80000740:	bd6d                	j	800005fa <printk+0xea>
        s = "(null)";
    80000742:	00007a17          	auipc	s4,0x7
    80000746:	8c6a0a13          	addi	s4,s4,-1850 # 80007008 <etext+0x8>
      for (; *s; s++)
    8000074a:	02800513          	li	a0,40
    8000074e:	b7dd                	j	80000734 <printk+0x224>
    } else if (c0 == '%') {
      consputc('%');
    80000750:	8556                	mv	a0,s5
    80000752:	b39ff0ef          	jal	8000028a <consputc>
    80000756:	b555                	j	800005fa <printk+0xea>
    80000758:	7906                	ld	s2,96(sp)
    8000075a:	69e6                	ld	s3,88(sp)
    8000075c:	6a46                	ld	s4,80(sp)
    8000075e:	6aa6                	ld	s5,72(sp)
    80000760:	6b06                	ld	s6,64(sp)
    80000762:	7be2                	ld	s7,56(sp)
    80000764:	7c42                	ld	s8,48(sp)
    80000766:	7d02                	ld	s10,32(sp)
    80000768:	6de2                	ld	s11,24(sp)
      consputc(c0);
    }
  }
  va_end(ap);

  if (panicking == 0)
    8000076a:	00007797          	auipc	a5,0x7
    8000076e:	14a7a783          	lw	a5,330(a5) # 800078b4 <panicking>
    80000772:	c38d                	beqz	a5,80000794 <printk+0x284>
    release(&pr.lock);

  return 0;
}
    80000774:	4501                	li	a0,0
    80000776:	70e6                	ld	ra,120(sp)
    80000778:	7446                	ld	s0,112(sp)
    8000077a:	74a6                	ld	s1,104(sp)
    8000077c:	6129                	addi	sp,sp,192
    8000077e:	8082                	ret
    80000780:	7906                	ld	s2,96(sp)
    80000782:	69e6                	ld	s3,88(sp)
    80000784:	6a46                	ld	s4,80(sp)
    80000786:	6aa6                	ld	s5,72(sp)
    80000788:	6b06                	ld	s6,64(sp)
    8000078a:	7be2                	ld	s7,56(sp)
    8000078c:	7c42                	ld	s8,48(sp)
    8000078e:	7d02                	ld	s10,32(sp)
    80000790:	6de2                	ld	s11,24(sp)
    80000792:	bfe1                	j	8000076a <printk+0x25a>
    release(&pr.lock);
    80000794:	0000f517          	auipc	a0,0xf
    80000798:	1f450513          	addi	a0,a0,500 # 8000f988 <pr>
    8000079c:	524000ef          	jal	80000cc0 <release>
  return 0;
    800007a0:	bfd1                	j	80000774 <printk+0x264>
    if (c0 == 'd') {
    800007a2:	e57a81e3          	beq	s5,s7,800005e4 <printk+0xd4>
    } else if (c0 == 'l' && c1 == 'd') {
    800007a6:	f94a8793          	addi	a5,s5,-108
    800007aa:	0017b793          	seqz	a5,a5
    800007ae:	863a                	mv	a2,a4
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    800007b0:	4681                	li	a3,0
    800007b2:	a01d                	j	800007d8 <printk+0x2c8>
    } else if (c0 == 'l' && c1 == 'd') {
    800007b4:	f94a8793          	addi	a5,s5,-108
    800007b8:	0017b793          	seqz	a5,a5
    c1 = c2 = 0;
    800007bc:	8656                	mv	a2,s5
    800007be:	8756                	mv	a4,s5
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    800007c0:	f9460693          	addi	a3,a2,-108
    800007c4:	0016b693          	seqz	a3,a3
    800007c8:	8efd                	and	a3,a3,a5
    800007ca:	f9c70593          	addi	a1,a4,-100
    800007ce:	0015b593          	seqz	a1,a1
    800007d2:	8df5                	and	a1,a1,a3
    800007d4:	e2059be3          	bnez	a1,8000060a <printk+0xfa>
    } else if (c0 == 'u') {
    800007d8:	e58a86e3          	beq	s5,s8,80000624 <printk+0x114>
    } else if (c0 == 'l' && c1 == 'u') {
    800007dc:	f8b60593          	addi	a1,a2,-117
    800007e0:	0015b593          	seqz	a1,a1
    800007e4:	8dfd                	and	a1,a1,a5
    800007e6:	e4059ce3          	bnez	a1,8000063e <printk+0x12e>
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    800007ea:	f8b70593          	addi	a1,a4,-117
    800007ee:	0015b593          	seqz	a1,a1
    800007f2:	8df5                	and	a1,a1,a3
    800007f4:	e60592e3          	bnez	a1,80000658 <printk+0x148>
    } else if (c0 == 'x') {
    800007f8:	e7aa8de3          	beq	s5,s10,80000672 <printk+0x162>
    } else if (c0 == 'l' && c1 == 'x') {
    800007fc:	f8860613          	addi	a2,a2,-120
    80000800:	00163613          	seqz	a2,a2
    80000804:	8e7d                	and	a2,a2,a5
    80000806:	e80613e3          	bnez	a2,8000068c <printk+0x17c>
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    8000080a:	f8870713          	addi	a4,a4,-120
    8000080e:	00173713          	seqz	a4,a4
    80000812:	8f75                	and	a4,a4,a3
    80000814:	e80719e3          	bnez	a4,800006a6 <printk+0x196>
    } else if (c0 == 'p') {
    80000818:	ebba83e3          	beq	s5,s11,800006be <printk+0x1ae>
    } else if (c0 == 'c') {
    8000081c:	06300793          	li	a5,99
    80000820:	eefa82e3          	beq	s5,a5,80000704 <printk+0x1f4>
    } else if (c0 == 's') {
    80000824:	07300793          	li	a5,115
    80000828:	eefa88e3          	beq	s5,a5,80000718 <printk+0x208>
    } else if (c0 == '%') {
    8000082c:	02500793          	li	a5,37
    80000830:	f2fa80e3          	beq	s5,a5,80000750 <printk+0x240>
    } else if (c0 == 0) {
    80000834:	f40a86e3          	beqz	s5,80000780 <printk+0x270>
      consputc('%');
    80000838:	02500513          	li	a0,37
    8000083c:	a4fff0ef          	jal	8000028a <consputc>
      consputc(c0);
    80000840:	8556                	mv	a0,s5
    80000842:	a49ff0ef          	jal	8000028a <consputc>
    80000846:	bb55                	j	800005fa <printk+0xea>

0000000080000848 <panic>:

void
panic(char *s)
{
    80000848:	1101                	addi	sp,sp,-32
    8000084a:	ec06                	sd	ra,24(sp)
    8000084c:	e822                	sd	s0,16(sp)
    8000084e:	e426                	sd	s1,8(sp)
    80000850:	e04a                	sd	s2,0(sp)
    80000852:	1000                	addi	s0,sp,32
    80000854:	892a                	mv	s2,a0
  panicking = 1;
    80000856:	4485                	li	s1,1
    80000858:	00007797          	auipc	a5,0x7
    8000085c:	0497ae23          	sw	s1,92(a5) # 800078b4 <panicking>
  printk("panic: ");
    80000860:	00006517          	auipc	a0,0x6
    80000864:	7b850513          	addi	a0,a0,1976 # 80007018 <etext+0x18>
    80000868:	ca9ff0ef          	jal	80000510 <printk>
  printk("%s\n", s);
    8000086c:	85ca                	mv	a1,s2
    8000086e:	00006517          	auipc	a0,0x6
    80000872:	7b250513          	addi	a0,a0,1970 # 80007020 <etext+0x20>
    80000876:	c9bff0ef          	jal	80000510 <printk>
  panicked = 1; // freeze uart output from other CPUs
    8000087a:	00007797          	auipc	a5,0x7
    8000087e:	0297ab23          	sw	s1,54(a5) # 800078b0 <panicked>
  for (;;)
    80000882:	a001                	j	80000882 <panic+0x3a>

0000000080000884 <printkinit>:
    ;
}

void
printkinit(void)
{
    80000884:	1141                	addi	sp,sp,-16
    80000886:	e406                	sd	ra,8(sp)
    80000888:	e022                	sd	s0,0(sp)
    8000088a:	0800                	addi	s0,sp,16
  initlock(&pr.lock, "pr");
    8000088c:	00006597          	auipc	a1,0x6
    80000890:	79c58593          	addi	a1,a1,1948 # 80007028 <etext+0x28>
    80000894:	0000f517          	auipc	a0,0xf
    80000898:	0f450513          	addi	a0,a0,244 # 8000f988 <pr>
    8000089c:	320000ef          	jal	80000bbc <initlock>
}
    800008a0:	60a2                	ld	ra,8(sp)
    800008a2:	6402                	ld	s0,0(sp)
    800008a4:	0141                	addi	sp,sp,16
    800008a6:	8082                	ret

00000000800008a8 <uartinit>:
extern volatile int panicking; // from printk.c
extern volatile int panicked;  // from printk.c

void
uartinit(void)
{
    800008a8:	1141                	addi	sp,sp,-16
    800008aa:	e406                	sd	ra,8(sp)
    800008ac:	e022                	sd	s0,0(sp)
    800008ae:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    800008b0:	100007b7          	lui	a5,0x10000
    800008b4:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    800008b8:	10000737          	lui	a4,0x10000
    800008bc:	f8000693          	li	a3,-128
    800008c0:	00d701a3          	sb	a3,3(a4) # 10000003 <_entry-0x6ffffffd>

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    800008c4:	468d                	li	a3,3
    800008c6:	10000637          	lui	a2,0x10000
    800008ca:	00d60023          	sb	a3,0(a2) # 10000000 <_entry-0x70000000>

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    800008ce:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    800008d2:	00d701a3          	sb	a3,3(a4)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    800008d6:	8732                	mv	a4,a2
    800008d8:	461d                	li	a2,7
    800008da:	00c70123          	sb	a2,2(a4)

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    800008de:	00d780a3          	sb	a3,1(a5)

  initsleeplock(&tx_lock, "uart");
    800008e2:	00006597          	auipc	a1,0x6
    800008e6:	74e58593          	addi	a1,a1,1870 # 80007030 <etext+0x30>
    800008ea:	0000f517          	auipc	a0,0xf
    800008ee:	0b650513          	addi	a0,a0,182 # 8000f9a0 <tx_lock>
    800008f2:	16b030ef          	jal	8000425c <initsleeplock>
}
    800008f6:	60a2                	ld	ra,8(sp)
    800008f8:	6402                	ld	s0,0(sp)
    800008fa:	0141                	addi	sp,sp,16
    800008fc:	8082                	ret

00000000800008fe <uartwrite>:
// transmit buf[] to the uart. it blocks if the
// uart is busy, so it cannot be called from
// interrupts, only from write() system calls.
void
uartwrite(char buf[], int n)
{
    800008fe:	7139                	addi	sp,sp,-64
    80000900:	fc06                	sd	ra,56(sp)
    80000902:	f822                	sd	s0,48(sp)
    80000904:	f04a                	sd	s2,32(sp)
    80000906:	e456                	sd	s5,8(sp)
    80000908:	0080                	addi	s0,sp,64
    8000090a:	8aaa                	mv	s5,a0
    8000090c:	892e                	mv	s2,a1
  acquiresleep(&tx_lock);
    8000090e:	0000f517          	auipc	a0,0xf
    80000912:	09250513          	addi	a0,a0,146 # 8000f9a0 <tx_lock>
    80000916:	17d030ef          	jal	80004292 <acquiresleep>

  int i = 0;
  while (i < n) {
    8000091a:	05205963          	blez	s2,8000096c <uartwrite+0x6e>
    8000091e:	f426                	sd	s1,40(sp)
    80000920:	ec4e                	sd	s3,24(sp)
    80000922:	e852                	sd	s4,16(sp)
    80000924:	e05a                	sd	s6,0(sp)
  int i = 0;
    80000926:	4481                	li	s1,0
    sleep_prepare(&tx_chan);
    80000928:	00007a17          	auipc	s4,0x7
    8000092c:	f90a0a13          	addi	s4,s4,-112 # 800078b8 <tx_chan>
    if (ReadReg(LSR) & LSR_TX_IDLE) {
    80000930:	100009b7          	lui	s3,0x10000
    80000934:	0995                	addi	s3,s3,5 # 10000005 <_entry-0x6ffffffb>
      WriteReg(THR, buf[i]);
    80000936:	10000b37          	lui	s6,0x10000
    8000093a:	a029                	j	80000944 <uartwrite+0x46>
      i += 1;
    } else {
      sleep();
    8000093c:	7ae010ef          	jal	800020ea <sleep>
  while (i < n) {
    80000940:	0324d263          	bge	s1,s2,80000964 <uartwrite+0x66>
    sleep_prepare(&tx_chan);
    80000944:	8552                	mv	a0,s4
    80000946:	768010ef          	jal	800020ae <sleep_prepare>
    if (ReadReg(LSR) & LSR_TX_IDLE) {
    8000094a:	0009c783          	lbu	a5,0(s3)
    8000094e:	0207f793          	andi	a5,a5,32
    80000952:	d7ed                	beqz	a5,8000093c <uartwrite+0x3e>
      WriteReg(THR, buf[i]);
    80000954:	009a87b3          	add	a5,s5,s1
    80000958:	0007c783          	lbu	a5,0(a5)
    8000095c:	00fb0023          	sb	a5,0(s6) # 10000000 <_entry-0x70000000>
      i += 1;
    80000960:	2485                	addiw	s1,s1,1
    80000962:	bff9                	j	80000940 <uartwrite+0x42>
    80000964:	74a2                	ld	s1,40(sp)
    80000966:	69e2                	ld	s3,24(sp)
    80000968:	6a42                	ld	s4,16(sp)
    8000096a:	6b02                	ld	s6,0(sp)
    }
  }

  releasesleep(&tx_lock);
    8000096c:	0000f517          	auipc	a0,0xf
    80000970:	03450513          	addi	a0,a0,52 # 8000f9a0 <tx_lock>
    80000974:	173030ef          	jal	800042e6 <releasesleep>
}
    80000978:	70e2                	ld	ra,56(sp)
    8000097a:	7442                	ld	s0,48(sp)
    8000097c:	7902                	ld	s2,32(sp)
    8000097e:	6aa2                	ld	s5,8(sp)
    80000980:	6121                	addi	sp,sp,64
    80000982:	8082                	ret

0000000080000984 <uartputc_sync>:
// interrupts, for use by kernel printk() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    80000984:	1101                	addi	sp,sp,-32
    80000986:	ec06                	sd	ra,24(sp)
    80000988:	e822                	sd	s0,16(sp)
    8000098a:	e426                	sd	s1,8(sp)
    8000098c:	1000                	addi	s0,sp,32
    8000098e:	84aa                	mv	s1,a0
  if (panicking == 0)
    80000990:	00007797          	auipc	a5,0x7
    80000994:	f247a783          	lw	a5,-220(a5) # 800078b4 <panicking>
    80000998:	cb91                	beqz	a5,800009ac <uartputc_sync+0x28>
    push_off();

  if (panicked) {
    8000099a:	00007797          	auipc	a5,0x7
    8000099e:	f167a783          	lw	a5,-234(a5) # 800078b0 <panicked>
    for (;;)
      ;
  }

  // wait for UART to set Transmit Holding Empty in LSR.
  while ((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    800009a2:	10000737          	lui	a4,0x10000
    800009a6:	0715                	addi	a4,a4,5 # 10000005 <_entry-0x6ffffffb>
  if (panicked) {
    800009a8:	c789                	beqz	a5,800009b2 <uartputc_sync+0x2e>
    for (;;)
    800009aa:	a001                	j	800009aa <uartputc_sync+0x26>
    push_off();
    800009ac:	256000ef          	jal	80000c02 <push_off>
    800009b0:	b7ed                	j	8000099a <uartputc_sync+0x16>
  while ((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    800009b2:	00074783          	lbu	a5,0(a4)
    800009b6:	0207f793          	andi	a5,a5,32
    800009ba:	dfe5                	beqz	a5,800009b2 <uartputc_sync+0x2e>
    ;
  WriteReg(THR, c);
    800009bc:	100007b7          	lui	a5,0x10000
    800009c0:	00978023          	sb	s1,0(a5) # 10000000 <_entry-0x70000000>

  if (panicking == 0)
    800009c4:	00007797          	auipc	a5,0x7
    800009c8:	ef07a783          	lw	a5,-272(a5) # 800078b4 <panicking>
    800009cc:	c791                	beqz	a5,800009d8 <uartputc_sync+0x54>
    pop_off();
}
    800009ce:	60e2                	ld	ra,24(sp)
    800009d0:	6442                	ld	s0,16(sp)
    800009d2:	64a2                	ld	s1,8(sp)
    800009d4:	6105                	addi	sp,sp,32
    800009d6:	8082                	ret
    pop_off();
    800009d8:	2a0000ef          	jal	80000c78 <pop_off>
}
    800009dc:	bfcd                	j	800009ce <uartputc_sync+0x4a>

00000000800009de <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from devintr().
void
uartintr(void)
{
    800009de:	1101                	addi	sp,sp,-32
    800009e0:	ec06                	sd	ra,24(sp)
    800009e2:	e822                	sd	s0,16(sp)
    800009e4:	e426                	sd	s1,8(sp)
    800009e6:	e04a                	sd	s2,0(sp)
    800009e8:	1000                	addi	s0,sp,32
  ReadReg(ISR); // acknowledge the interrupt
    800009ea:	100007b7          	lui	a5,0x10000
    800009ee:	0027c783          	lbu	a5,2(a5) # 10000002 <_entry-0x6ffffffe>

  if (ReadReg(LSR) & LSR_TX_IDLE) {
    800009f2:	100007b7          	lui	a5,0x10000
    800009f6:	0057c783          	lbu	a5,5(a5) # 10000005 <_entry-0x6ffffffb>
    800009fa:	0207f793          	andi	a5,a5,32
    800009fe:	ef99                	bnez	a5,80000a1c <uartintr+0x3e>
  if (ReadReg(LSR) & LSR_RX_READY) {
    80000a00:	100004b7          	lui	s1,0x10000
    80000a04:	0495                	addi	s1,s1,5 # 10000005 <_entry-0x6ffffffb>
    return ReadReg(RHR);
    80000a06:	10000937          	lui	s2,0x10000
  if (ReadReg(LSR) & LSR_RX_READY) {
    80000a0a:	0004c783          	lbu	a5,0(s1)
    80000a0e:	8b85                	andi	a5,a5,1
    80000a10:	cf89                	beqz	a5,80000a2a <uartintr+0x4c>
  // read and process incoming characters, if any.
  while (1) {
    int c = uartgetc();
    if (c == -1)
      break;
    consoleintr(c);
    80000a12:	00094503          	lbu	a0,0(s2) # 10000000 <_entry-0x70000000>
    80000a16:	8a7ff0ef          	jal	800002bc <consoleintr>
  while (1) {
    80000a1a:	bfc5                	j	80000a0a <uartintr+0x2c>
    wakeup(&tx_chan);
    80000a1c:	00007517          	auipc	a0,0x7
    80000a20:	e9c50513          	addi	a0,a0,-356 # 800078b8 <tx_chan>
    80000a24:	6f6010ef          	jal	8000211a <wakeup>
    80000a28:	bfe1                	j	80000a00 <uartintr+0x22>
  }
}
    80000a2a:	60e2                	ld	ra,24(sp)
    80000a2c:	6442                	ld	s0,16(sp)
    80000a2e:	64a2                	ld	s1,8(sp)
    80000a30:	6902                	ld	s2,0(sp)
    80000a32:	6105                	addi	sp,sp,32
    80000a34:	8082                	ret

0000000080000a36 <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    80000a36:	1101                	addi	sp,sp,-32
    80000a38:	ec06                	sd	ra,24(sp)
    80000a3a:	e822                	sd	s0,16(sp)
    80000a3c:	e426                	sd	s1,8(sp)
    80000a3e:	e04a                	sd	s2,0(sp)
    80000a40:	1000                	addi	s0,sp,32
  struct run *r;

  if (((uint64)pa % PGSIZE) != 0 || (char *)pa < end || (uint64)pa >= PHYSTOP)
    80000a42:	00020797          	auipc	a5,0x20
    80000a46:	1be78793          	addi	a5,a5,446 # 80020c00 <end>
    80000a4a:	00f53733          	sltu	a4,a0,a5
    80000a4e:	47c5                	li	a5,17
    80000a50:	07ee                	slli	a5,a5,0x1b
    80000a52:	17fd                	addi	a5,a5,-1
    80000a54:	00a7b7b3          	sltu	a5,a5,a0
    80000a58:	8fd9                	or	a5,a5,a4
    80000a5a:	03451713          	slli	a4,a0,0x34
    80000a5e:	8fd9                	or	a5,a5,a4
    80000a60:	eb9d                	bnez	a5,80000a96 <kfree+0x60>
    80000a62:	84aa                	mv	s1,a0
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    80000a64:	6605                	lui	a2,0x1
    80000a66:	4585                	li	a1,1
    80000a68:	290000ef          	jal	80000cf8 <memset>

  r = (struct run *)pa;

  acquire(&kmem.lock);
    80000a6c:	0000f917          	auipc	s2,0xf
    80000a70:	f6490913          	addi	s2,s2,-156 # 8000f9d0 <kmem>
    80000a74:	854a                	mv	a0,s2
    80000a76:	1c6000ef          	jal	80000c3c <acquire>
  r->next = kmem.freelist;
    80000a7a:	01893783          	ld	a5,24(s2)
    80000a7e:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000a80:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    80000a84:	854a                	mv	a0,s2
    80000a86:	23a000ef          	jal	80000cc0 <release>
}
    80000a8a:	60e2                	ld	ra,24(sp)
    80000a8c:	6442                	ld	s0,16(sp)
    80000a8e:	64a2                	ld	s1,8(sp)
    80000a90:	6902                	ld	s2,0(sp)
    80000a92:	6105                	addi	sp,sp,32
    80000a94:	8082                	ret
    panic("kfree");
    80000a96:	00006517          	auipc	a0,0x6
    80000a9a:	5a250513          	addi	a0,a0,1442 # 80007038 <etext+0x38>
    80000a9e:	dabff0ef          	jal	80000848 <panic>

0000000080000aa2 <freerange>:
{
    80000aa2:	7179                	addi	sp,sp,-48
    80000aa4:	f406                	sd	ra,40(sp)
    80000aa6:	f022                	sd	s0,32(sp)
    80000aa8:	ec26                	sd	s1,24(sp)
    80000aaa:	1800                	addi	s0,sp,48
  p = (char *)PGROUNDUP((uint64)pa_start);
    80000aac:	6785                	lui	a5,0x1
    80000aae:	fff78713          	addi	a4,a5,-1 # fff <_entry-0x7ffff001>
    80000ab2:	00e504b3          	add	s1,a0,a4
    80000ab6:	777d                	lui	a4,0xfffff
    80000ab8:	8cf9                	and	s1,s1,a4
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    80000aba:	94be                	add	s1,s1,a5
    80000abc:	0295e263          	bltu	a1,s1,80000ae0 <freerange+0x3e>
    80000ac0:	e84a                	sd	s2,16(sp)
    80000ac2:	e44e                	sd	s3,8(sp)
    80000ac4:	e052                	sd	s4,0(sp)
    80000ac6:	892e                	mv	s2,a1
    kfree(p);
    80000ac8:	8a3a                	mv	s4,a4
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    80000aca:	89be                	mv	s3,a5
    kfree(p);
    80000acc:	01448533          	add	a0,s1,s4
    80000ad0:	f67ff0ef          	jal	80000a36 <kfree>
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    80000ad4:	94ce                	add	s1,s1,s3
    80000ad6:	fe997be3          	bgeu	s2,s1,80000acc <freerange+0x2a>
    80000ada:	6942                	ld	s2,16(sp)
    80000adc:	69a2                	ld	s3,8(sp)
    80000ade:	6a02                	ld	s4,0(sp)
}
    80000ae0:	70a2                	ld	ra,40(sp)
    80000ae2:	7402                	ld	s0,32(sp)
    80000ae4:	64e2                	ld	s1,24(sp)
    80000ae6:	6145                	addi	sp,sp,48
    80000ae8:	8082                	ret

0000000080000aea <kinit>:
{
    80000aea:	1141                	addi	sp,sp,-16
    80000aec:	e406                	sd	ra,8(sp)
    80000aee:	e022                	sd	s0,0(sp)
    80000af0:	0800                	addi	s0,sp,16
  initlock(&kmem.lock, "kmem");
    80000af2:	00006597          	auipc	a1,0x6
    80000af6:	54e58593          	addi	a1,a1,1358 # 80007040 <etext+0x40>
    80000afa:	0000f517          	auipc	a0,0xf
    80000afe:	ed650513          	addi	a0,a0,-298 # 8000f9d0 <kmem>
    80000b02:	0ba000ef          	jal	80000bbc <initlock>
  freerange(end, (void *)PHYSTOP);
    80000b06:	45c5                	li	a1,17
    80000b08:	05ee                	slli	a1,a1,0x1b
    80000b0a:	00020517          	auipc	a0,0x20
    80000b0e:	0f650513          	addi	a0,a0,246 # 80020c00 <end>
    80000b12:	f91ff0ef          	jal	80000aa2 <freerange>
}
    80000b16:	60a2                	ld	ra,8(sp)
    80000b18:	6402                	ld	s0,0(sp)
    80000b1a:	0141                	addi	sp,sp,16
    80000b1c:	8082                	ret

0000000080000b1e <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000b1e:	1101                	addi	sp,sp,-32
    80000b20:	ec06                	sd	ra,24(sp)
    80000b22:	e822                	sd	s0,16(sp)
    80000b24:	e426                	sd	s1,8(sp)
    80000b26:	1000                	addi	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000b28:	0000f517          	auipc	a0,0xf
    80000b2c:	ea850513          	addi	a0,a0,-344 # 8000f9d0 <kmem>
    80000b30:	10c000ef          	jal	80000c3c <acquire>
  r = kmem.freelist;
    80000b34:	0000f497          	auipc	s1,0xf
    80000b38:	eb44b483          	ld	s1,-332(s1) # 8000f9e8 <kmem+0x18>
  if (r)
    80000b3c:	c49d                	beqz	s1,80000b6a <kalloc+0x4c>
    kmem.freelist = r->next;
    80000b3e:	609c                	ld	a5,0(s1)
    80000b40:	0000f717          	auipc	a4,0xf
    80000b44:	eaf73423          	sd	a5,-344(a4) # 8000f9e8 <kmem+0x18>
  release(&kmem.lock);
    80000b48:	0000f517          	auipc	a0,0xf
    80000b4c:	e8850513          	addi	a0,a0,-376 # 8000f9d0 <kmem>
    80000b50:	170000ef          	jal	80000cc0 <release>

  if (r)
    memset((char *)r, 5, PGSIZE); // fill with junk
    80000b54:	6605                	lui	a2,0x1
    80000b56:	4595                	li	a1,5
    80000b58:	8526                	mv	a0,s1
    80000b5a:	19e000ef          	jal	80000cf8 <memset>
  return (void *)r;
}
    80000b5e:	8526                	mv	a0,s1
    80000b60:	60e2                	ld	ra,24(sp)
    80000b62:	6442                	ld	s0,16(sp)
    80000b64:	64a2                	ld	s1,8(sp)
    80000b66:	6105                	addi	sp,sp,32
    80000b68:	8082                	ret
  release(&kmem.lock);
    80000b6a:	0000f517          	auipc	a0,0xf
    80000b6e:	e6650513          	addi	a0,a0,-410 # 8000f9d0 <kmem>
    80000b72:	14e000ef          	jal	80000cc0 <release>
  if (r)
    80000b76:	b7e5                	j	80000b5e <kalloc+0x40>

0000000080000b78 <countfreepages>:

uint64
countfreepages(void)
{
    80000b78:	1101                	addi	sp,sp,-32
    80000b7a:	ec06                	sd	ra,24(sp)
    80000b7c:	e822                	sd	s0,16(sp)
    80000b7e:	e426                	sd	s1,8(sp)
    80000b80:	1000                	addi	s0,sp,32
  uint64 count = 0;
  struct run *r;

  acquire(&kmem.lock);
    80000b82:	0000f517          	auipc	a0,0xf
    80000b86:	e4e50513          	addi	a0,a0,-434 # 8000f9d0 <kmem>
    80000b8a:	0b2000ef          	jal	80000c3c <acquire>

  r = kmem.freelist;
    80000b8e:	0000f797          	auipc	a5,0xf
    80000b92:	e5a7b783          	ld	a5,-422(a5) # 8000f9e8 <kmem+0x18>
  while (r != 0) {
    80000b96:	c38d                	beqz	a5,80000bb8 <countfreepages+0x40>
  uint64 count = 0;
    80000b98:	4481                	li	s1,0
    count++;
    80000b9a:	0485                	addi	s1,s1,1
    r = r->next;
    80000b9c:	639c                	ld	a5,0(a5)
  while (r != 0) {
    80000b9e:	fff5                	bnez	a5,80000b9a <countfreepages+0x22>
  }

  release(&kmem.lock);
    80000ba0:	0000f517          	auipc	a0,0xf
    80000ba4:	e3050513          	addi	a0,a0,-464 # 8000f9d0 <kmem>
    80000ba8:	118000ef          	jal	80000cc0 <release>

  return count;
}
    80000bac:	8526                	mv	a0,s1
    80000bae:	60e2                	ld	ra,24(sp)
    80000bb0:	6442                	ld	s0,16(sp)
    80000bb2:	64a2                	ld	s1,8(sp)
    80000bb4:	6105                	addi	sp,sp,32
    80000bb6:	8082                	ret
  uint64 count = 0;
    80000bb8:	4481                	li	s1,0
    80000bba:	b7dd                	j	80000ba0 <countfreepages+0x28>

0000000080000bbc <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80000bbc:	1141                	addi	sp,sp,-16
    80000bbe:	e406                	sd	ra,8(sp)
    80000bc0:	e022                	sd	s0,0(sp)
    80000bc2:	0800                	addi	s0,sp,16
  lk->name = name;
    80000bc4:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80000bc6:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80000bca:	00053823          	sd	zero,16(a0)
}
    80000bce:	60a2                	ld	ra,8(sp)
    80000bd0:	6402                	ld	s0,0(sp)
    80000bd2:	0141                	addi	sp,sp,16
    80000bd4:	8082                	ret

0000000080000bd6 <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000bd6:	411c                	lw	a5,0(a0)
    80000bd8:	e399                	bnez	a5,80000bde <holding+0x8>
    80000bda:	4501                	li	a0,0
  return r;
}
    80000bdc:	8082                	ret
{
    80000bde:	1101                	addi	sp,sp,-32
    80000be0:	ec06                	sd	ra,24(sp)
    80000be2:	e822                	sd	s0,16(sp)
    80000be4:	e426                	sd	s1,8(sp)
    80000be6:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000be8:	691c                	ld	a5,16(a0)
    80000bea:	84be                	mv	s1,a5
    80000bec:	6ab000ef          	jal	80001a96 <mycpu>
    80000bf0:	40a48533          	sub	a0,s1,a0
    80000bf4:	00153513          	seqz	a0,a0
}
    80000bf8:	60e2                	ld	ra,24(sp)
    80000bfa:	6442                	ld	s0,16(sp)
    80000bfc:	64a2                	ld	s1,8(sp)
    80000bfe:	6105                	addi	sp,sp,32
    80000c00:	8082                	ret

0000000080000c02 <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80000c02:	1101                	addi	sp,sp,-32
    80000c04:	ec06                	sd	ra,24(sp)
    80000c06:	e822                	sd	s0,16(sp)
    80000c08:	e426                	sd	s1,8(sp)
    80000c0a:	1000                	addi	s0,sp,32
  __asm__ __volatile__("csrrc %0, sstatus, %1" : "=r"(x) : "rK"(x) : "memory");
    80000c0c:	100177f3          	csrrci	a5,sstatus,2
    80000c10:	84be                	mv	s1,a5
  // disable interrupts to prevent an involuntary context
  // switch while using mycpu().
  uint64 flags = rc_sstatus(SSTATUS_SIE);
  int old = !!(flags & SSTATUS_SIE);

  if (mycpu()->noff == 0)
    80000c12:	685000ef          	jal	80001a96 <mycpu>
    80000c16:	5d3c                	lw	a5,120(a0)
    80000c18:	cb99                	beqz	a5,80000c2e <push_off+0x2c>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000c1a:	67d000ef          	jal	80001a96 <mycpu>
    80000c1e:	5d3c                	lw	a5,120(a0)
    80000c20:	2785                	addiw	a5,a5,1
    80000c22:	dd3c                	sw	a5,120(a0)
}
    80000c24:	60e2                	ld	ra,24(sp)
    80000c26:	6442                	ld	s0,16(sp)
    80000c28:	64a2                	ld	s1,8(sp)
    80000c2a:	6105                	addi	sp,sp,32
    80000c2c:	8082                	ret
    mycpu()->intena = old;
    80000c2e:	669000ef          	jal	80001a96 <mycpu>
  int old = !!(flags & SSTATUS_SIE);
    80000c32:	0014d793          	srli	a5,s1,0x1
    80000c36:	8b85                	andi	a5,a5,1
    mycpu()->intena = old;
    80000c38:	dd7c                	sw	a5,124(a0)
    80000c3a:	b7c5                	j	80000c1a <push_off+0x18>

0000000080000c3c <acquire>:
{
    80000c3c:	1101                	addi	sp,sp,-32
    80000c3e:	ec06                	sd	ra,24(sp)
    80000c40:	e822                	sd	s0,16(sp)
    80000c42:	e426                	sd	s1,8(sp)
    80000c44:	1000                	addi	s0,sp,32
    80000c46:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80000c48:	fbbff0ef          	jal	80000c02 <push_off>
  if (holding(lk))
    80000c4c:	8526                	mv	a0,s1
    80000c4e:	f89ff0ef          	jal	80000bd6 <holding>
  while (__atomic_exchange_n(&lk->locked, 1, __ATOMIC_ACQUIRE) != 0)
    80000c52:	4705                	li	a4,1
  if (holding(lk))
    80000c54:	ed01                	bnez	a0,80000c6c <acquire+0x30>
  while (__atomic_exchange_n(&lk->locked, 1, __ATOMIC_ACQUIRE) != 0)
    80000c56:	0ce4a7af          	amoswap.w.aq	a5,a4,(s1)
    80000c5a:	fff5                	bnez	a5,80000c56 <acquire+0x1a>
  lk->cpu = mycpu();
    80000c5c:	63b000ef          	jal	80001a96 <mycpu>
    80000c60:	e888                	sd	a0,16(s1)
}
    80000c62:	60e2                	ld	ra,24(sp)
    80000c64:	6442                	ld	s0,16(sp)
    80000c66:	64a2                	ld	s1,8(sp)
    80000c68:	6105                	addi	sp,sp,32
    80000c6a:	8082                	ret
    panic("acquire");
    80000c6c:	00006517          	auipc	a0,0x6
    80000c70:	3dc50513          	addi	a0,a0,988 # 80007048 <etext+0x48>
    80000c74:	bd5ff0ef          	jal	80000848 <panic>

0000000080000c78 <pop_off>:

void
pop_off(void)
{
    80000c78:	1141                	addi	sp,sp,-16
    80000c7a:	e406                	sd	ra,8(sp)
    80000c7c:	e022                	sd	s0,0(sp)
    80000c7e:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80000c80:	617000ef          	jal	80001a96 <mycpu>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80000c84:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000c88:	8b89                	andi	a5,a5,2
  if (intr_get())
    80000c8a:	ef99                	bnez	a5,80000ca8 <pop_off+0x30>
    panic("pop_off - interruptible");
  if (c->noff < 1)
    80000c8c:	5d3c                	lw	a5,120(a0)
    80000c8e:	02f05363          	blez	a5,80000cb4 <pop_off+0x3c>
    panic("pop_off");
  c->noff -= 1;
    80000c92:	37fd                	addiw	a5,a5,-1
    80000c94:	dd3c                	sw	a5,120(a0)
  if (c->noff == 0 && c->intena)
    80000c96:	e789                	bnez	a5,80000ca0 <pop_off+0x28>
    80000c98:	5d7c                	lw	a5,124(a0)
    80000c9a:	c399                	beqz	a5,80000ca0 <pop_off+0x28>
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80000c9c:	10016073          	csrsi	sstatus,2
    intr_on();
}
    80000ca0:	60a2                	ld	ra,8(sp)
    80000ca2:	6402                	ld	s0,0(sp)
    80000ca4:	0141                	addi	sp,sp,16
    80000ca6:	8082                	ret
    panic("pop_off - interruptible");
    80000ca8:	00006517          	auipc	a0,0x6
    80000cac:	3a850513          	addi	a0,a0,936 # 80007050 <etext+0x50>
    80000cb0:	b99ff0ef          	jal	80000848 <panic>
    panic("pop_off");
    80000cb4:	00006517          	auipc	a0,0x6
    80000cb8:	3b450513          	addi	a0,a0,948 # 80007068 <etext+0x68>
    80000cbc:	b8dff0ef          	jal	80000848 <panic>

0000000080000cc0 <release>:
{
    80000cc0:	1101                	addi	sp,sp,-32
    80000cc2:	ec06                	sd	ra,24(sp)
    80000cc4:	e822                	sd	s0,16(sp)
    80000cc6:	e426                	sd	s1,8(sp)
    80000cc8:	1000                	addi	s0,sp,32
    80000cca:	84aa                	mv	s1,a0
  if (!holding(lk))
    80000ccc:	f0bff0ef          	jal	80000bd6 <holding>
    80000cd0:	cd11                	beqz	a0,80000cec <release+0x2c>
  lk->cpu = 0;
    80000cd2:	0004b823          	sd	zero,16(s1)
  __atomic_store_n(&lk->locked, 0, __ATOMIC_RELEASE);
    80000cd6:	0310000f          	fence	rw,w
    80000cda:	0004a023          	sw	zero,0(s1)
  pop_off();
    80000cde:	f9bff0ef          	jal	80000c78 <pop_off>
}
    80000ce2:	60e2                	ld	ra,24(sp)
    80000ce4:	6442                	ld	s0,16(sp)
    80000ce6:	64a2                	ld	s1,8(sp)
    80000ce8:	6105                	addi	sp,sp,32
    80000cea:	8082                	ret
    panic("release");
    80000cec:	00006517          	auipc	a0,0x6
    80000cf0:	38450513          	addi	a0,a0,900 # 80007070 <etext+0x70>
    80000cf4:	b55ff0ef          	jal	80000848 <panic>

0000000080000cf8 <memset>:
#include "types.h"

void *
memset(void *dst, int c, uint n)
{
    80000cf8:	1141                	addi	sp,sp,-16
    80000cfa:	e406                	sd	ra,8(sp)
    80000cfc:	e022                	sd	s0,0(sp)
    80000cfe:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
    80000d00:	ca19                	beqz	a2,80000d16 <memset+0x1e>
    80000d02:	87aa                	mv	a5,a0
    80000d04:	1602                	slli	a2,a2,0x20
    80000d06:	9201                	srli	a2,a2,0x20
    80000d08:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    80000d0c:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
    80000d10:	0785                	addi	a5,a5,1
    80000d12:	fee79de3          	bne	a5,a4,80000d0c <memset+0x14>
  }
  return dst;
}
    80000d16:	60a2                	ld	ra,8(sp)
    80000d18:	6402                	ld	s0,0(sp)
    80000d1a:	0141                	addi	sp,sp,16
    80000d1c:	8082                	ret

0000000080000d1e <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000d1e:	1141                	addi	sp,sp,-16
    80000d20:	e406                	sd	ra,8(sp)
    80000d22:	e022                	sd	s0,0(sp)
    80000d24:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while (n-- > 0) {
    80000d26:	ce19                	beqz	a2,80000d44 <memcmp+0x26>
    80000d28:	1602                	slli	a2,a2,0x20
    80000d2a:	9201                	srli	a2,a2,0x20
    80000d2c:	00c506b3          	add	a3,a0,a2
    if (*s1 != *s2)
    80000d30:	00054783          	lbu	a5,0(a0)
    80000d34:	0005c703          	lbu	a4,0(a1)
    80000d38:	00e79b63          	bne	a5,a4,80000d4e <memcmp+0x30>
      return *s1 - *s2;
    s1++, s2++;
    80000d3c:	0505                	addi	a0,a0,1
    80000d3e:	0585                	addi	a1,a1,1
  while (n-- > 0) {
    80000d40:	fed518e3          	bne	a0,a3,80000d30 <memcmp+0x12>
  }

  return 0;
    80000d44:	4501                	li	a0,0
}
    80000d46:	60a2                	ld	ra,8(sp)
    80000d48:	6402                	ld	s0,0(sp)
    80000d4a:	0141                	addi	sp,sp,16
    80000d4c:	8082                	ret
      return *s1 - *s2;
    80000d4e:	40e7853b          	subw	a0,a5,a4
    80000d52:	bfd5                	j	80000d46 <memcmp+0x28>

0000000080000d54 <memmove>:

void *
memmove(void *dst, const void *src, uint n)
{
    80000d54:	1141                	addi	sp,sp,-16
    80000d56:	e406                	sd	ra,8(sp)
    80000d58:	e022                	sd	s0,0(sp)
    80000d5a:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  if (n == 0)
    80000d5c:	c61d                	beqz	a2,80000d8a <memmove+0x36>
    return dst;

  s = src;
  d = dst;
  if (s < d && s + n > d) {
    80000d5e:	00a5f963          	bgeu	a1,a0,80000d70 <memmove+0x1c>
    80000d62:	02061693          	slli	a3,a2,0x20
    80000d66:	9281                	srli	a3,a3,0x20
    80000d68:	00d58733          	add	a4,a1,a3
    80000d6c:	02e56363          	bltu	a0,a4,80000d92 <memmove+0x3e>
    s += n;
    d += n;
    while (n-- > 0)
      *--d = *--s;
  } else
    while (n-- > 0)
    80000d70:	1602                	slli	a2,a2,0x20
    80000d72:	9201                	srli	a2,a2,0x20
    80000d74:	00c587b3          	add	a5,a1,a2
{
    80000d78:	872a                	mv	a4,a0
      *d++ = *s++;
    80000d7a:	0585                	addi	a1,a1,1
    80000d7c:	0705                	addi	a4,a4,1
    80000d7e:	fff5c683          	lbu	a3,-1(a1)
    80000d82:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
    80000d86:	fef59ae3          	bne	a1,a5,80000d7a <memmove+0x26>

  return dst;
}
    80000d8a:	60a2                	ld	ra,8(sp)
    80000d8c:	6402                	ld	s0,0(sp)
    80000d8e:	0141                	addi	sp,sp,16
    80000d90:	8082                	ret
    d += n;
    80000d92:	96aa                	add	a3,a3,a0
    while (n-- > 0)
    80000d94:	fff6079b          	addiw	a5,a2,-1 # fff <_entry-0x7ffff001>
    80000d98:	1782                	slli	a5,a5,0x20
    80000d9a:	9381                	srli	a5,a5,0x20
    80000d9c:	fff7c793          	not	a5,a5
    80000da0:	97ba                	add	a5,a5,a4
      *--d = *--s;
    80000da2:	177d                	addi	a4,a4,-1
    80000da4:	16fd                	addi	a3,a3,-1
    80000da6:	00074603          	lbu	a2,0(a4)
    80000daa:	00c68023          	sb	a2,0(a3)
    while (n-- > 0)
    80000dae:	fee79ae3          	bne	a5,a4,80000da2 <memmove+0x4e>
    80000db2:	bfe1                	j	80000d8a <memmove+0x36>

0000000080000db4 <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void *
memcpy(void *dst, const void *src, uint n)
{
    80000db4:	1141                	addi	sp,sp,-16
    80000db6:	e406                	sd	ra,8(sp)
    80000db8:	e022                	sd	s0,0(sp)
    80000dba:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80000dbc:	f99ff0ef          	jal	80000d54 <memmove>
}
    80000dc0:	60a2                	ld	ra,8(sp)
    80000dc2:	6402                	ld	s0,0(sp)
    80000dc4:	0141                	addi	sp,sp,16
    80000dc6:	8082                	ret

0000000080000dc8 <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000dc8:	1141                	addi	sp,sp,-16
    80000dca:	e406                	sd	ra,8(sp)
    80000dcc:	e022                	sd	s0,0(sp)
    80000dce:	0800                	addi	s0,sp,16
  while (n > 0 && *p && *p == *q)
    80000dd0:	ce01                	beqz	a2,80000de8 <strncmp+0x20>
    80000dd2:	00054783          	lbu	a5,0(a0)
    80000dd6:	cb99                	beqz	a5,80000dec <strncmp+0x24>
    80000dd8:	0005c703          	lbu	a4,0(a1)
    80000ddc:	00f71863          	bne	a4,a5,80000dec <strncmp+0x24>
    n--, p++, q++;
    80000de0:	367d                	addiw	a2,a2,-1
    80000de2:	0505                	addi	a0,a0,1
    80000de4:	0585                	addi	a1,a1,1
  while (n > 0 && *p && *p == *q)
    80000de6:	f675                	bnez	a2,80000dd2 <strncmp+0xa>
  if (n == 0)
    return 0;
    80000de8:	4501                	li	a0,0
    80000dea:	a031                	j	80000df6 <strncmp+0x2e>
  return (uchar)*p - (uchar)*q;
    80000dec:	00054503          	lbu	a0,0(a0)
    80000df0:	0005c783          	lbu	a5,0(a1)
    80000df4:	9d1d                	subw	a0,a0,a5
}
    80000df6:	60a2                	ld	ra,8(sp)
    80000df8:	6402                	ld	s0,0(sp)
    80000dfa:	0141                	addi	sp,sp,16
    80000dfc:	8082                	ret

0000000080000dfe <strncpy>:

char *
strncpy(char *s, const char *t, int n)
{
    80000dfe:	1141                	addi	sp,sp,-16
    80000e00:	e406                	sd	ra,8(sp)
    80000e02:	e022                	sd	s0,0(sp)
    80000e04:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while (n-- > 0 && (*s++ = *t++) != 0)
    80000e06:	87aa                	mv	a5,a0
    80000e08:	a011                	j	80000e0c <strncpy+0xe>
    80000e0a:	8636                	mv	a2,a3
    80000e0c:	02c05763          	blez	a2,80000e3a <strncpy+0x3c>
    80000e10:	fff6069b          	addiw	a3,a2,-1
    80000e14:	0785                	addi	a5,a5,1
    80000e16:	0005c703          	lbu	a4,0(a1)
    80000e1a:	fee78fa3          	sb	a4,-1(a5)
    80000e1e:	0585                	addi	a1,a1,1
    80000e20:	f76d                	bnez	a4,80000e0a <strncpy+0xc>
    ;
  while (n-- > 0)
    80000e22:	873e                	mv	a4,a5
    80000e24:	00d05b63          	blez	a3,80000e3a <strncpy+0x3c>
    80000e28:	9fb1                	addw	a5,a5,a2
    80000e2a:	37fd                	addiw	a5,a5,-1
    *s++ = 0;
    80000e2c:	0705                	addi	a4,a4,1
    80000e2e:	fe070fa3          	sb	zero,-1(a4)
  while (n-- > 0)
    80000e32:	40e786bb          	subw	a3,a5,a4
    80000e36:	fed04be3          	bgtz	a3,80000e2c <strncpy+0x2e>
  return os;
}
    80000e3a:	60a2                	ld	ra,8(sp)
    80000e3c:	6402                	ld	s0,0(sp)
    80000e3e:	0141                	addi	sp,sp,16
    80000e40:	8082                	ret

0000000080000e42 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char *
safestrcpy(char *s, const char *t, int n)
{
    80000e42:	1141                	addi	sp,sp,-16
    80000e44:	e406                	sd	ra,8(sp)
    80000e46:	e022                	sd	s0,0(sp)
    80000e48:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if (n <= 0)
    80000e4a:	02c05363          	blez	a2,80000e70 <safestrcpy+0x2e>
    80000e4e:	fff6069b          	addiw	a3,a2,-1
    80000e52:	1682                	slli	a3,a3,0x20
    80000e54:	9281                	srli	a3,a3,0x20
    80000e56:	96ae                	add	a3,a3,a1
    80000e58:	87aa                	mv	a5,a0
    return os;
  while (--n > 0 && (*s++ = *t++) != 0)
    80000e5a:	00d58963          	beq	a1,a3,80000e6c <safestrcpy+0x2a>
    80000e5e:	0585                	addi	a1,a1,1
    80000e60:	0785                	addi	a5,a5,1
    80000e62:	fff5c703          	lbu	a4,-1(a1)
    80000e66:	fee78fa3          	sb	a4,-1(a5)
    80000e6a:	fb65                	bnez	a4,80000e5a <safestrcpy+0x18>
    ;
  *s = 0;
    80000e6c:	00078023          	sb	zero,0(a5)
  return os;
}
    80000e70:	60a2                	ld	ra,8(sp)
    80000e72:	6402                	ld	s0,0(sp)
    80000e74:	0141                	addi	sp,sp,16
    80000e76:	8082                	ret

0000000080000e78 <strlen>:

int
strlen(const char *s)
{
    80000e78:	1141                	addi	sp,sp,-16
    80000e7a:	e406                	sd	ra,8(sp)
    80000e7c:	e022                	sd	s0,0(sp)
    80000e7e:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
    80000e80:	00054783          	lbu	a5,0(a0)
    80000e84:	cf91                	beqz	a5,80000ea0 <strlen+0x28>
    80000e86:	00150793          	addi	a5,a0,1
    80000e8a:	86be                	mv	a3,a5
    80000e8c:	0785                	addi	a5,a5,1
    80000e8e:	fff7c703          	lbu	a4,-1(a5)
    80000e92:	ff65                	bnez	a4,80000e8a <strlen+0x12>
    80000e94:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
    80000e98:	60a2                	ld	ra,8(sp)
    80000e9a:	6402                	ld	s0,0(sp)
    80000e9c:	0141                	addi	sp,sp,16
    80000e9e:	8082                	ret
  for (n = 0; s[n]; n++)
    80000ea0:	4501                	li	a0,0
    80000ea2:	bfdd                	j	80000e98 <strlen+0x20>

0000000080000ea4 <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    80000ea4:	1141                	addi	sp,sp,-16
    80000ea6:	e406                	sd	ra,8(sp)
    80000ea8:	e022                	sd	s0,0(sp)
    80000eaa:	0800                	addi	s0,sp,16
  if (cpuid() == 0) {
    80000eac:	3d7000ef          	jal	80001a82 <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();         // first user process

    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
  } else {
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000eb0:	00007717          	auipc	a4,0x7
    80000eb4:	a0c70713          	addi	a4,a4,-1524 # 800078bc <started>
  if (cpuid() == 0) {
    80000eb8:	c51d                	beqz	a0,80000ee6 <main+0x42>
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000eba:	431c                	lw	a5,0(a4)
    80000ebc:	0230000f          	fence	r,rw
    80000ec0:	2781                	sext.w	a5,a5
    80000ec2:	dfe5                	beqz	a5,80000eba <main+0x16>
      ;

    printk("hart %d starting\n", cpuid());
    80000ec4:	3bf000ef          	jal	80001a82 <cpuid>
    80000ec8:	85aa                	mv	a1,a0
    80000eca:	00006517          	auipc	a0,0x6
    80000ece:	1ce50513          	addi	a0,a0,462 # 80007098 <etext+0x98>
    80000ed2:	e3eff0ef          	jal	80000510 <printk>
    kvminithart();  // turn on paging
    80000ed6:	1e2000ef          	jal	800010b8 <kvminithart>
    trapinithart(); // install kernel trap vector
    80000eda:	726010ef          	jal	80002600 <trapinithart>
    plicinithart(); // ask PLIC for device interrupts
    80000ede:	19b040ef          	jal	80005878 <plicinithart>
  }

  scheduler();
    80000ee2:	036010ef          	jal	80001f18 <scheduler>
    consoleinit();
    80000ee6:	d52ff0ef          	jal	80000438 <consoleinit>
    printkinit();
    80000eea:	99bff0ef          	jal	80000884 <printkinit>
    printk("\n");
    80000eee:	00006517          	auipc	a0,0x6
    80000ef2:	18a50513          	addi	a0,a0,394 # 80007078 <etext+0x78>
    80000ef6:	e1aff0ef          	jal	80000510 <printk>
    printk("xv6 kernel is booting\n");
    80000efa:	00006517          	auipc	a0,0x6
    80000efe:	18650513          	addi	a0,a0,390 # 80007080 <etext+0x80>
    80000f02:	e0eff0ef          	jal	80000510 <printk>
    printk("\n");
    80000f06:	00006517          	auipc	a0,0x6
    80000f0a:	17250513          	addi	a0,a0,370 # 80007078 <etext+0x78>
    80000f0e:	e02ff0ef          	jal	80000510 <printk>
    kinit();            // physical page allocator
    80000f12:	bd9ff0ef          	jal	80000aea <kinit>
    kvminit();          // create kernel page table
    80000f16:	422000ef          	jal	80001338 <kvminit>
    kvminithart();      // turn on paging
    80000f1a:	19e000ef          	jal	800010b8 <kvminithart>
    procinit();         // process table
    80000f1e:	2ad000ef          	jal	800019ca <procinit>
    trapinit();         // trap vectors
    80000f22:	6ba010ef          	jal	800025dc <trapinit>
    trapinithart();     // install kernel trap vector
    80000f26:	6da010ef          	jal	80002600 <trapinithart>
    plicinit();         // set up interrupt controller
    80000f2a:	135040ef          	jal	8000585e <plicinit>
    plicinithart();     // ask PLIC for device interrupts
    80000f2e:	14b040ef          	jal	80005878 <plicinithart>
    binit();            // buffer cache
    80000f32:	6b1010ef          	jal	80002de2 <binit>
    iinit();            // inode table
    80000f36:	40a020ef          	jal	80003340 <iinit>
    fileinit();         // file table
    80000f3a:	42e030ef          	jal	80004368 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000f3e:	22b040ef          	jal	80005968 <virtio_disk_init>
    userinit();         // first user process
    80000f42:	635000ef          	jal	80001d76 <userinit>
    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
    80000f46:	00007797          	auipc	a5,0x7
    80000f4a:	97678793          	addi	a5,a5,-1674 # 800078bc <started>
    80000f4e:	4705                	li	a4,1
    80000f50:	0310000f          	fence	rw,w
    80000f54:	c398                	sw	a4,0(a5)
    80000f56:	b771                	j	80000ee2 <main+0x3e>

0000000080000f58 <vmprintwalk>:
  return 0;
}

static void
vmprintwalk(pagetable_t pt, int level, uint64 base, int depth)
{
    80000f58:	7175                	addi	sp,sp,-144
    80000f5a:	e506                	sd	ra,136(sp)
    80000f5c:	e122                	sd	s0,128(sp)
    80000f5e:	fca6                	sd	s1,120(sp)
    80000f60:	f8ca                	sd	s2,112(sp)
    80000f62:	f4ce                	sd	s3,104(sp)
    80000f64:	f0d2                	sd	s4,96(sp)
    80000f66:	ecd6                	sd	s5,88(sp)
    80000f68:	e8da                	sd	s6,80(sp)
    80000f6a:	e4de                	sd	s7,72(sp)
    80000f6c:	e0e2                	sd	s8,64(sp)
    80000f6e:	fc66                	sd	s9,56(sp)
    80000f70:	f86a                	sd	s10,48(sp)
    80000f72:	f46e                	sd	s11,40(sp)
    80000f74:	0900                	addi	s0,sp,144
    80000f76:	f6b43823          	sd	a1,-144(s0)
    80000f7a:	8db2                	mv	s11,a2
    80000f7c:	8b36                	mv	s6,a3
  for (int i = 0; i < 512; i++) {
    pte_t pte = pt[i];

    if (pte & PTE_V) {
      uint64 va = base | ((uint64)i << PXSHIFT(level));
    80000f7e:	00359d1b          	slliw	s10,a1,0x3
    80000f82:	00bd0d3b          	addw	s10,s10,a1
    80000f86:	2d31                	addiw	s10,s10,12
    80000f88:	8a2a                	mv	s4,a0
    80000f8a:	4981                	li	s3,0

      // Do not print the trampoline or trapframe
      if (va >= MAXVA - 2 * PGSIZE) continue;
    80000f8c:	fdfffcb7          	lui	s9,0xfdfff
    80000f90:	0cba                	slli	s9,s9,0xe
    80000f92:	01acdc93          	srli	s9,s9,0x1a

      // Print indentation
      for (int j = 0; j < depth; j++) printk("| ");
    80000f96:	00006b97          	auipc	s7,0x6
    80000f9a:	11ab8b93          	addi	s7,s7,282 # 800070b0 <etext+0xb0>
  for (int i = 0; i < 512; i++) {
    80000f9e:	20000c13          	li	s8,512
    80000fa2:	a839                	j	80000fc0 <vmprintwalk+0x68>
        flags[3] = (pte & PTE_U) ? 'U' : '-';
        flags[4] = '\0';

        printk(" %s\n", flags);
      } else {
        printk("\n");
    80000fa4:	00006517          	auipc	a0,0x6
    80000fa8:	0d450513          	addi	a0,a0,212 # 80007078 <etext+0x78>
    80000fac:	d64ff0ef          	jal	80000510 <printk>

        if (level > 0) vmprintwalk((pagetable_t)pa, level - 1, va, depth + 1);
    80000fb0:	f7043783          	ld	a5,-144(s0)
    80000fb4:	0cf04a63          	bgtz	a5,80001088 <vmprintwalk+0x130>
  for (int i = 0; i < 512; i++) {
    80000fb8:	0985                	addi	s3,s3,1
    80000fba:	0a21                	addi	s4,s4,8
    80000fbc:	0d898f63          	beq	s3,s8,8000109a <vmprintwalk+0x142>
    pte_t pte = pt[i];
    80000fc0:	000a3903          	ld	s2,0(s4)
    if (pte & PTE_V) {
    80000fc4:	00197793          	andi	a5,s2,1
    80000fc8:	dbe5                	beqz	a5,80000fb8 <vmprintwalk+0x60>
      uint64 va = base | ((uint64)i << PXSHIFT(level));
    80000fca:	01a99ab3          	sll	s5,s3,s10
    80000fce:	01baeab3          	or	s5,s5,s11
      if (va >= MAXVA - 2 * PGSIZE) continue;
    80000fd2:	ff5ce3e3          	bltu	s9,s5,80000fb8 <vmprintwalk+0x60>
    80000fd6:	0009879b          	sext.w	a5,s3
    80000fda:	f6f43c23          	sd	a5,-136(s0)
      for (int j = 0; j < depth; j++) printk("| ");
    80000fde:	01605963          	blez	s6,80000ff0 <vmprintwalk+0x98>
    80000fe2:	4481                	li	s1,0
    80000fe4:	855e                	mv	a0,s7
    80000fe6:	d2aff0ef          	jal	80000510 <printk>
    80000fea:	2485                	addiw	s1,s1,1
    80000fec:	fe9b1ce3          	bne	s6,s1,80000fe4 <vmprintwalk+0x8c>
      uint64 pa = PTE2PA(pte);
    80000ff0:	00a95493          	srli	s1,s2,0xa
    80000ff4:	04b2                	slli	s1,s1,0xc
      printk("%d va=0x%lx pte=0x%lx pa=0x%lx", i, va, pte, pa);
    80000ff6:	8726                	mv	a4,s1
    80000ff8:	86ca                	mv	a3,s2
    80000ffa:	8656                	mv	a2,s5
    80000ffc:	f7843583          	ld	a1,-136(s0)
    80001000:	00006517          	auipc	a0,0x6
    80001004:	0b850513          	addi	a0,a0,184 # 800070b8 <etext+0xb8>
    80001008:	d08ff0ef          	jal	80000510 <printk>
      if (pte & (PTE_R | PTE_W | PTE_X)) {
    8000100c:	00e97793          	andi	a5,s2,14
    80001010:	dbd1                	beqz	a5,80000fa4 <vmprintwalk+0x4c>
        flags[0] = (pte & PTE_R) ? 'R' : '-';
    80001012:	00297793          	andi	a5,s2,2
    80001016:	0017b793          	seqz	a5,a5
    8000101a:	40f007b3          	neg	a5,a5
    8000101e:	fdb7f793          	andi	a5,a5,-37
    80001022:	05278793          	addi	a5,a5,82
    80001026:	f8f40423          	sb	a5,-120(s0)
        flags[1] = (pte & PTE_W) ? 'W' : '-';
    8000102a:	00497793          	andi	a5,s2,4
    8000102e:	0017b793          	seqz	a5,a5
    80001032:	40f007b3          	neg	a5,a5
    80001036:	fd67f793          	andi	a5,a5,-42
    8000103a:	05778793          	addi	a5,a5,87
    8000103e:	f8f404a3          	sb	a5,-119(s0)
        flags[2] = (pte & PTE_X) ? 'X' : '-';
    80001042:	00897793          	andi	a5,s2,8
    80001046:	0017b793          	seqz	a5,a5
    8000104a:	40f007b3          	neg	a5,a5
    8000104e:	fd57f793          	andi	a5,a5,-43
    80001052:	05878793          	addi	a5,a5,88
    80001056:	f8f40523          	sb	a5,-118(s0)
        flags[3] = (pte & PTE_U) ? 'U' : '-';
    8000105a:	01097913          	andi	s2,s2,16
    8000105e:	00193913          	seqz	s2,s2
    80001062:	41200933          	neg	s2,s2
    80001066:	fd897913          	andi	s2,s2,-40
    8000106a:	05590913          	addi	s2,s2,85
    8000106e:	f92405a3          	sb	s2,-117(s0)
        flags[4] = '\0';
    80001072:	f8040623          	sb	zero,-116(s0)
        printk(" %s\n", flags);
    80001076:	f8840593          	addi	a1,s0,-120
    8000107a:	00006517          	auipc	a0,0x6
    8000107e:	05e50513          	addi	a0,a0,94 # 800070d8 <etext+0xd8>
    80001082:	c8eff0ef          	jal	80000510 <printk>
    80001086:	bf0d                	j	80000fb8 <vmprintwalk+0x60>
        if (level > 0) vmprintwalk((pagetable_t)pa, level - 1, va, depth + 1);
    80001088:	001b069b          	addiw	a3,s6,1
    8000108c:	8656                	mv	a2,s5
    8000108e:	fff7859b          	addiw	a1,a5,-1
    80001092:	8526                	mv	a0,s1
    80001094:	ec5ff0ef          	jal	80000f58 <vmprintwalk>
    80001098:	b705                	j	80000fb8 <vmprintwalk+0x60>
      }
    }
  }
}
    8000109a:	60aa                	ld	ra,136(sp)
    8000109c:	640a                	ld	s0,128(sp)
    8000109e:	74e6                	ld	s1,120(sp)
    800010a0:	7946                	ld	s2,112(sp)
    800010a2:	79a6                	ld	s3,104(sp)
    800010a4:	7a06                	ld	s4,96(sp)
    800010a6:	6ae6                	ld	s5,88(sp)
    800010a8:	6b46                	ld	s6,80(sp)
    800010aa:	6ba6                	ld	s7,72(sp)
    800010ac:	6c06                	ld	s8,64(sp)
    800010ae:	7ce2                	ld	s9,56(sp)
    800010b0:	7d42                	ld	s10,48(sp)
    800010b2:	7da2                	ld	s11,40(sp)
    800010b4:	6149                	addi	sp,sp,144
    800010b6:	8082                	ret

00000000800010b8 <kvminithart>:
{
    800010b8:	1141                	addi	sp,sp,-16
    800010ba:	e406                	sd	ra,8(sp)
    800010bc:	e022                	sd	s0,0(sp)
    800010be:	0800                	addi	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero" ::: "memory");
    800010c0:	12000073          	sfence.vma
  w_satp(MAKE_SATP(kernel_pagetable));
    800010c4:	00006797          	auipc	a5,0x6
    800010c8:	7fc7b783          	ld	a5,2044(a5) # 800078c0 <kernel_pagetable>
    800010cc:	83b1                	srli	a5,a5,0xc
    800010ce:	577d                	li	a4,-1
    800010d0:	177e                	slli	a4,a4,0x3f
    800010d2:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r"(x));
    800010d4:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero" ::: "memory");
    800010d8:	12000073          	sfence.vma
}
    800010dc:	60a2                	ld	ra,8(sp)
    800010de:	6402                	ld	s0,0(sp)
    800010e0:	0141                	addi	sp,sp,16
    800010e2:	8082                	ret

00000000800010e4 <walk>:
{
    800010e4:	7139                	addi	sp,sp,-64
    800010e6:	fc06                	sd	ra,56(sp)
    800010e8:	f822                	sd	s0,48(sp)
    800010ea:	f426                	sd	s1,40(sp)
    800010ec:	f04a                	sd	s2,32(sp)
    800010ee:	ec4e                	sd	s3,24(sp)
    800010f0:	e852                	sd	s4,16(sp)
    800010f2:	e456                	sd	s5,8(sp)
    800010f4:	e05a                	sd	s6,0(sp)
    800010f6:	0080                	addi	s0,sp,64
    800010f8:	84aa                	mv	s1,a0
    800010fa:	89ae                	mv	s3,a1
    800010fc:	8b32                	mv	s6,a2
  if (va >= MAXVA)
    800010fe:	57fd                	li	a5,-1
    80001100:	83e9                	srli	a5,a5,0x1a
    80001102:	4a79                	li	s4,30
  for (int level = 2; level > 0; level--) {
    80001104:	4ab1                	li	s5,12
  if (va >= MAXVA)
    80001106:	06b7e363          	bltu	a5,a1,8000116c <walk+0x88>
    pte_t *pte = &pagetable[PX(level, va)];
    8000110a:	0149d933          	srl	s2,s3,s4
    8000110e:	1ff97913          	andi	s2,s2,511
    80001112:	090e                	slli	s2,s2,0x3
    80001114:	9926                	add	s2,s2,s1
    if (*pte & PTE_V) {
    80001116:	00093483          	ld	s1,0(s2)
    8000111a:	0014f793          	andi	a5,s1,1
      pagetable = (pagetable_t)PTE2PA(*pte);
    8000111e:	80a9                	srli	s1,s1,0xa
    80001120:	04b2                	slli	s1,s1,0xc
    if (*pte & PTE_V) {
    80001122:	e395                	bnez	a5,80001146 <walk+0x62>
      if (!alloc || (pagetable = (pde_t *)kalloc()) == 0)
    80001124:	040b0a63          	beqz	s6,80001178 <walk+0x94>
    80001128:	9f7ff0ef          	jal	80000b1e <kalloc>
    8000112c:	84aa                	mv	s1,a0
    8000112e:	c50d                	beqz	a0,80001158 <walk+0x74>
      memset(pagetable, 0, PGSIZE);
    80001130:	6605                	lui	a2,0x1
    80001132:	4581                	li	a1,0
    80001134:	bc5ff0ef          	jal	80000cf8 <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    80001138:	00c4d793          	srli	a5,s1,0xc
    8000113c:	07aa                	slli	a5,a5,0xa
    8000113e:	0017e793          	ori	a5,a5,1
    80001142:	00f93023          	sd	a5,0(s2)
  for (int level = 2; level > 0; level--) {
    80001146:	3a5d                	addiw	s4,s4,-9
    80001148:	fd5a11e3          	bne	s4,s5,8000110a <walk+0x26>
  return &pagetable[PX(0, va)];
    8000114c:	00c9d513          	srli	a0,s3,0xc
    80001150:	1ff57513          	andi	a0,a0,511
    80001154:	050e                	slli	a0,a0,0x3
    80001156:	9526                	add	a0,a0,s1
}
    80001158:	70e2                	ld	ra,56(sp)
    8000115a:	7442                	ld	s0,48(sp)
    8000115c:	74a2                	ld	s1,40(sp)
    8000115e:	7902                	ld	s2,32(sp)
    80001160:	69e2                	ld	s3,24(sp)
    80001162:	6a42                	ld	s4,16(sp)
    80001164:	6aa2                	ld	s5,8(sp)
    80001166:	6b02                	ld	s6,0(sp)
    80001168:	6121                	addi	sp,sp,64
    8000116a:	8082                	ret
    panic("walk");
    8000116c:	00006517          	auipc	a0,0x6
    80001170:	f7450513          	addi	a0,a0,-140 # 800070e0 <etext+0xe0>
    80001174:	ed4ff0ef          	jal	80000848 <panic>
        return 0;
    80001178:	4501                	li	a0,0
    8000117a:	bff9                	j	80001158 <walk+0x74>

000000008000117c <walkaddr>:
  if (va >= MAXVA)
    8000117c:	57fd                	li	a5,-1
    8000117e:	83e9                	srli	a5,a5,0x1a
    80001180:	00b7f463          	bgeu	a5,a1,80001188 <walkaddr+0xc>
    return 0;
    80001184:	4501                	li	a0,0
}
    80001186:	8082                	ret
{
    80001188:	1141                	addi	sp,sp,-16
    8000118a:	e406                	sd	ra,8(sp)
    8000118c:	e022                	sd	s0,0(sp)
    8000118e:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    80001190:	4601                	li	a2,0
    80001192:	f53ff0ef          	jal	800010e4 <walk>
  if (pte == 0)
    80001196:	c519                	beqz	a0,800011a4 <walkaddr+0x28>
  if ((*pte & PTE_V) == 0)
    80001198:	6108                	ld	a0,0(a0)
  if ((*pte & PTE_U) == 0)
    8000119a:	01157713          	andi	a4,a0,17
    8000119e:	47c5                	li	a5,17
    800011a0:	00f70763          	beq	a4,a5,800011ae <walkaddr+0x32>
    return 0;
    800011a4:	4501                	li	a0,0
}
    800011a6:	60a2                	ld	ra,8(sp)
    800011a8:	6402                	ld	s0,0(sp)
    800011aa:	0141                	addi	sp,sp,16
    800011ac:	8082                	ret
  pa = PTE2PA(*pte);
    800011ae:	8129                	srli	a0,a0,0xa
    800011b0:	0532                	slli	a0,a0,0xc
  return pa;
    800011b2:	bfd5                	j	800011a6 <walkaddr+0x2a>

00000000800011b4 <mappages>:
{
    800011b4:	715d                	addi	sp,sp,-80
    800011b6:	e486                	sd	ra,72(sp)
    800011b8:	e0a2                	sd	s0,64(sp)
    800011ba:	fc26                	sd	s1,56(sp)
    800011bc:	f84a                	sd	s2,48(sp)
    800011be:	f44e                	sd	s3,40(sp)
    800011c0:	f052                	sd	s4,32(sp)
    800011c2:	ec56                	sd	s5,24(sp)
    800011c4:	e85a                	sd	s6,16(sp)
    800011c6:	e45e                	sd	s7,8(sp)
    800011c8:	0880                	addi	s0,sp,80
  if ((va % PGSIZE) != 0)
    800011ca:	03459793          	slli	a5,a1,0x34
    800011ce:	e7b1                	bnez	a5,8000121a <mappages+0x66>
    800011d0:	8a2a                	mv	s4,a0
    800011d2:	8aba                	mv	s5,a4
  if ((size % PGSIZE) != 0)
    800011d4:	03461793          	slli	a5,a2,0x34
    800011d8:	e7b9                	bnez	a5,80001226 <mappages+0x72>
  if (size == 0)
    800011da:	ce21                	beqz	a2,80001232 <mappages+0x7e>
  last = va + size - PGSIZE;
    800011dc:	77fd                	lui	a5,0xfffff
    800011de:	963e                	add	a2,a2,a5
    800011e0:	00b60933          	add	s2,a2,a1
  a = va;
    800011e4:	84ae                	mv	s1,a1
    if ((pte = walk(pagetable, a, 1)) == 0)
    800011e6:	4b05                	li	s6,1
    800011e8:	40b689b3          	sub	s3,a3,a1
    a += PGSIZE;
    800011ec:	6b85                	lui	s7,0x1
    if ((pte = walk(pagetable, a, 1)) == 0)
    800011ee:	865a                	mv	a2,s6
    800011f0:	85a6                	mv	a1,s1
    800011f2:	8552                	mv	a0,s4
    800011f4:	ef1ff0ef          	jal	800010e4 <walk>
    800011f8:	c929                	beqz	a0,8000124a <mappages+0x96>
    if (*pte & PTE_V)
    800011fa:	611c                	ld	a5,0(a0)
    800011fc:	8b85                	andi	a5,a5,1
    800011fe:	e3a1                	bnez	a5,8000123e <mappages+0x8a>
    *pte = PA2PTE(pa) | perm | PTE_V;
    80001200:	013487b3          	add	a5,s1,s3
    80001204:	83b1                	srli	a5,a5,0xc
    80001206:	07aa                	slli	a5,a5,0xa
    80001208:	0157e7b3          	or	a5,a5,s5
    8000120c:	0017e793          	ori	a5,a5,1
    80001210:	e11c                	sd	a5,0(a0)
    if (a == last)
    80001212:	05248863          	beq	s1,s2,80001262 <mappages+0xae>
    a += PGSIZE;
    80001216:	94de                	add	s1,s1,s7
    if ((pte = walk(pagetable, a, 1)) == 0)
    80001218:	bfd9                	j	800011ee <mappages+0x3a>
    panic("mappages: va not aligned");
    8000121a:	00006517          	auipc	a0,0x6
    8000121e:	ece50513          	addi	a0,a0,-306 # 800070e8 <etext+0xe8>
    80001222:	e26ff0ef          	jal	80000848 <panic>
    panic("mappages: size not aligned");
    80001226:	00006517          	auipc	a0,0x6
    8000122a:	ee250513          	addi	a0,a0,-286 # 80007108 <etext+0x108>
    8000122e:	e1aff0ef          	jal	80000848 <panic>
    panic("mappages: size");
    80001232:	00006517          	auipc	a0,0x6
    80001236:	ef650513          	addi	a0,a0,-266 # 80007128 <etext+0x128>
    8000123a:	e0eff0ef          	jal	80000848 <panic>
      panic("mappages: remap");
    8000123e:	00006517          	auipc	a0,0x6
    80001242:	efa50513          	addi	a0,a0,-262 # 80007138 <etext+0x138>
    80001246:	e02ff0ef          	jal	80000848 <panic>
      return -1;
    8000124a:	557d                	li	a0,-1
}
    8000124c:	60a6                	ld	ra,72(sp)
    8000124e:	6406                	ld	s0,64(sp)
    80001250:	74e2                	ld	s1,56(sp)
    80001252:	7942                	ld	s2,48(sp)
    80001254:	79a2                	ld	s3,40(sp)
    80001256:	7a02                	ld	s4,32(sp)
    80001258:	6ae2                	ld	s5,24(sp)
    8000125a:	6b42                	ld	s6,16(sp)
    8000125c:	6ba2                	ld	s7,8(sp)
    8000125e:	6161                	addi	sp,sp,80
    80001260:	8082                	ret
  return 0;
    80001262:	4501                	li	a0,0
    80001264:	b7e5                	j	8000124c <mappages+0x98>

0000000080001266 <kvmmap>:
{
    80001266:	1141                	addi	sp,sp,-16
    80001268:	e406                	sd	ra,8(sp)
    8000126a:	e022                	sd	s0,0(sp)
    8000126c:	0800                	addi	s0,sp,16
    8000126e:	87b6                	mv	a5,a3
  if (mappages(kpgtbl, va, sz, pa, perm) != 0)
    80001270:	86b2                	mv	a3,a2
    80001272:	863e                	mv	a2,a5
    80001274:	f41ff0ef          	jal	800011b4 <mappages>
    80001278:	e509                	bnez	a0,80001282 <kvmmap+0x1c>
}
    8000127a:	60a2                	ld	ra,8(sp)
    8000127c:	6402                	ld	s0,0(sp)
    8000127e:	0141                	addi	sp,sp,16
    80001280:	8082                	ret
    panic("kvmmap");
    80001282:	00006517          	auipc	a0,0x6
    80001286:	ec650513          	addi	a0,a0,-314 # 80007148 <etext+0x148>
    8000128a:	dbeff0ef          	jal	80000848 <panic>

000000008000128e <kvmmake>:
{
    8000128e:	1101                	addi	sp,sp,-32
    80001290:	ec06                	sd	ra,24(sp)
    80001292:	e822                	sd	s0,16(sp)
    80001294:	e426                	sd	s1,8(sp)
    80001296:	e04a                	sd	s2,0(sp)
    80001298:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t)kalloc();
    8000129a:	885ff0ef          	jal	80000b1e <kalloc>
    8000129e:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    800012a0:	6605                	lui	a2,0x1
    800012a2:	4581                	li	a1,0
    800012a4:	a55ff0ef          	jal	80000cf8 <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    800012a8:	4719                	li	a4,6
    800012aa:	6685                	lui	a3,0x1
    800012ac:	10000637          	lui	a2,0x10000
    800012b0:	85b2                	mv	a1,a2
    800012b2:	8526                	mv	a0,s1
    800012b4:	fb3ff0ef          	jal	80001266 <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    800012b8:	4719                	li	a4,6
    800012ba:	6685                	lui	a3,0x1
    800012bc:	10001637          	lui	a2,0x10001
    800012c0:	85b2                	mv	a1,a2
    800012c2:	8526                	mv	a0,s1
    800012c4:	fa3ff0ef          	jal	80001266 <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    800012c8:	4719                	li	a4,6
    800012ca:	040006b7          	lui	a3,0x4000
    800012ce:	0c000637          	lui	a2,0xc000
    800012d2:	85b2                	mv	a1,a2
    800012d4:	8526                	mv	a0,s1
    800012d6:	f91ff0ef          	jal	80001266 <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext - KERNBASE, PTE_R | PTE_X);
    800012da:	00006917          	auipc	s2,0x6
    800012de:	d2690913          	addi	s2,s2,-730 # 80007000 <etext>
    800012e2:	4729                	li	a4,10
    800012e4:	800006b7          	lui	a3,0x80000
    800012e8:	96ca                	add	a3,a3,s2
    800012ea:	4605                	li	a2,1
    800012ec:	067e                	slli	a2,a2,0x1f
    800012ee:	85b2                	mv	a1,a2
    800012f0:	8526                	mv	a0,s1
    800012f2:	f75ff0ef          	jal	80001266 <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP - (uint64)etext,
    800012f6:	4719                	li	a4,6
    800012f8:	46c5                	li	a3,17
    800012fa:	06ee                	slli	a3,a3,0x1b
    800012fc:	412686b3          	sub	a3,a3,s2
    80001300:	864a                	mv	a2,s2
    80001302:	85ca                	mv	a1,s2
    80001304:	8526                	mv	a0,s1
    80001306:	f61ff0ef          	jal	80001266 <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    8000130a:	4729                	li	a4,10
    8000130c:	6685                	lui	a3,0x1
    8000130e:	00005617          	auipc	a2,0x5
    80001312:	cf260613          	addi	a2,a2,-782 # 80006000 <_trampoline>
    80001316:	040005b7          	lui	a1,0x4000
    8000131a:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    8000131c:	05b2                	slli	a1,a1,0xc
    8000131e:	8526                	mv	a0,s1
    80001320:	f47ff0ef          	jal	80001266 <kvmmap>
  proc_mapstacks(kpgtbl);
    80001324:	8526                	mv	a0,s1
    80001326:	610000ef          	jal	80001936 <proc_mapstacks>
}
    8000132a:	8526                	mv	a0,s1
    8000132c:	60e2                	ld	ra,24(sp)
    8000132e:	6442                	ld	s0,16(sp)
    80001330:	64a2                	ld	s1,8(sp)
    80001332:	6902                	ld	s2,0(sp)
    80001334:	6105                	addi	sp,sp,32
    80001336:	8082                	ret

0000000080001338 <kvminit>:
{
    80001338:	1141                	addi	sp,sp,-16
    8000133a:	e406                	sd	ra,8(sp)
    8000133c:	e022                	sd	s0,0(sp)
    8000133e:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    80001340:	f4fff0ef          	jal	8000128e <kvmmake>
    80001344:	00006797          	auipc	a5,0x6
    80001348:	56a7be23          	sd	a0,1404(a5) # 800078c0 <kernel_pagetable>
}
    8000134c:	60a2                	ld	ra,8(sp)
    8000134e:	6402                	ld	s0,0(sp)
    80001350:	0141                	addi	sp,sp,16
    80001352:	8082                	ret

0000000080001354 <uvmcreate>:
{
    80001354:	1101                	addi	sp,sp,-32
    80001356:	ec06                	sd	ra,24(sp)
    80001358:	e822                	sd	s0,16(sp)
    8000135a:	e426                	sd	s1,8(sp)
    8000135c:	1000                	addi	s0,sp,32
  pagetable = (pagetable_t)kalloc();
    8000135e:	fc0ff0ef          	jal	80000b1e <kalloc>
    80001362:	84aa                	mv	s1,a0
  if (pagetable == 0)
    80001364:	c509                	beqz	a0,8000136e <uvmcreate+0x1a>
  memset(pagetable, 0, PGSIZE);
    80001366:	6605                	lui	a2,0x1
    80001368:	4581                	li	a1,0
    8000136a:	98fff0ef          	jal	80000cf8 <memset>
}
    8000136e:	8526                	mv	a0,s1
    80001370:	60e2                	ld	ra,24(sp)
    80001372:	6442                	ld	s0,16(sp)
    80001374:	64a2                	ld	s1,8(sp)
    80001376:	6105                	addi	sp,sp,32
    80001378:	8082                	ret

000000008000137a <uvmunmap>:
{
    8000137a:	7139                	addi	sp,sp,-64
    8000137c:	fc06                	sd	ra,56(sp)
    8000137e:	f822                	sd	s0,48(sp)
    80001380:	0080                	addi	s0,sp,64
  if ((va % PGSIZE) != 0)
    80001382:	03459793          	slli	a5,a1,0x34
    80001386:	e38d                	bnez	a5,800013a8 <uvmunmap+0x2e>
    80001388:	f04a                	sd	s2,32(sp)
    8000138a:	ec4e                	sd	s3,24(sp)
    8000138c:	e852                	sd	s4,16(sp)
    8000138e:	e456                	sd	s5,8(sp)
    80001390:	e05a                	sd	s6,0(sp)
    80001392:	8a2a                	mv	s4,a0
    80001394:	892e                	mv	s2,a1
    80001396:	8ab6                	mv	s5,a3
  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    80001398:	0632                	slli	a2,a2,0xc
    8000139a:	00b609b3          	add	s3,a2,a1
    8000139e:	6b05                	lui	s6,0x1
    800013a0:	0535f963          	bgeu	a1,s3,800013f2 <uvmunmap+0x78>
    800013a4:	f426                	sd	s1,40(sp)
    800013a6:	a015                	j	800013ca <uvmunmap+0x50>
    800013a8:	f426                	sd	s1,40(sp)
    800013aa:	f04a                	sd	s2,32(sp)
    800013ac:	ec4e                	sd	s3,24(sp)
    800013ae:	e852                	sd	s4,16(sp)
    800013b0:	e456                	sd	s5,8(sp)
    800013b2:	e05a                	sd	s6,0(sp)
    panic("uvmunmap: not aligned");
    800013b4:	00006517          	auipc	a0,0x6
    800013b8:	d9c50513          	addi	a0,a0,-612 # 80007150 <etext+0x150>
    800013bc:	c8cff0ef          	jal	80000848 <panic>
    *pte = 0;
    800013c0:	0004b023          	sd	zero,0(s1)
  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    800013c4:	995a                	add	s2,s2,s6
    800013c6:	03397563          	bgeu	s2,s3,800013f0 <uvmunmap+0x76>
    if ((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
    800013ca:	4601                	li	a2,0
    800013cc:	85ca                	mv	a1,s2
    800013ce:	8552                	mv	a0,s4
    800013d0:	d15ff0ef          	jal	800010e4 <walk>
    800013d4:	84aa                	mv	s1,a0
    800013d6:	d57d                	beqz	a0,800013c4 <uvmunmap+0x4a>
    if ((*pte & PTE_V) == 0) // has physical page been allocated?
    800013d8:	611c                	ld	a5,0(a0)
    800013da:	0017f713          	andi	a4,a5,1
    800013de:	d37d                	beqz	a4,800013c4 <uvmunmap+0x4a>
    if (do_free) {
    800013e0:	fe0a80e3          	beqz	s5,800013c0 <uvmunmap+0x46>
      uint64 pa = PTE2PA(*pte);
    800013e4:	83a9                	srli	a5,a5,0xa
      kfree((void *)pa);
    800013e6:	00c79513          	slli	a0,a5,0xc
    800013ea:	e4cff0ef          	jal	80000a36 <kfree>
    800013ee:	bfc9                	j	800013c0 <uvmunmap+0x46>
    800013f0:	74a2                	ld	s1,40(sp)
    800013f2:	7902                	ld	s2,32(sp)
    800013f4:	69e2                	ld	s3,24(sp)
    800013f6:	6a42                	ld	s4,16(sp)
    800013f8:	6aa2                	ld	s5,8(sp)
    800013fa:	6b02                	ld	s6,0(sp)
}
    800013fc:	70e2                	ld	ra,56(sp)
    800013fe:	7442                	ld	s0,48(sp)
    80001400:	6121                	addi	sp,sp,64
    80001402:	8082                	ret

0000000080001404 <uvmdealloc>:
  if (newsz >= oldsz)
    80001404:	04b67163          	bgeu	a2,a1,80001446 <uvmdealloc+0x42>
{
    80001408:	1101                	addi	sp,sp,-32
    8000140a:	ec06                	sd	ra,24(sp)
    8000140c:	e822                	sd	s0,16(sp)
    8000140e:	e426                	sd	s1,8(sp)
    80001410:	1000                	addi	s0,sp,32
    80001412:	84b2                	mv	s1,a2
  if (PGROUNDUP(newsz) < PGROUNDUP(oldsz)) {
    80001414:	6785                	lui	a5,0x1
    80001416:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001418:	00f60733          	add	a4,a2,a5
    8000141c:	76fd                	lui	a3,0xfffff
    8000141e:	8f75                	and	a4,a4,a3
    80001420:	97ae                	add	a5,a5,a1
    80001422:	8ff5                	and	a5,a5,a3
    80001424:	00f76863          	bltu	a4,a5,80001434 <uvmdealloc+0x30>
  return newsz;
    80001428:	8526                	mv	a0,s1
}
    8000142a:	60e2                	ld	ra,24(sp)
    8000142c:	6442                	ld	s0,16(sp)
    8000142e:	64a2                	ld	s1,8(sp)
    80001430:	6105                	addi	sp,sp,32
    80001432:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    80001434:	8f99                	sub	a5,a5,a4
    80001436:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    80001438:	4685                	li	a3,1
    8000143a:	0007861b          	sext.w	a2,a5
    8000143e:	85ba                	mv	a1,a4
    80001440:	f3bff0ef          	jal	8000137a <uvmunmap>
    80001444:	b7d5                	j	80001428 <uvmdealloc+0x24>
    return oldsz;
    80001446:	852e                	mv	a0,a1
}
    80001448:	8082                	ret

000000008000144a <uvmalloc>:
  if (newsz < oldsz)
    8000144a:	08b66e63          	bltu	a2,a1,800014e6 <uvmalloc+0x9c>
{
    8000144e:	715d                	addi	sp,sp,-80
    80001450:	e486                	sd	ra,72(sp)
    80001452:	e0a2                	sd	s0,64(sp)
    80001454:	f052                	sd	s4,32(sp)
    80001456:	ec56                	sd	s5,24(sp)
    80001458:	e45e                	sd	s7,8(sp)
    8000145a:	0880                	addi	s0,sp,80
    8000145c:	8aaa                	mv	s5,a0
    8000145e:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    80001460:	6785                	lui	a5,0x1
    80001462:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001464:	95be                	add	a1,a1,a5
    80001466:	77fd                	lui	a5,0xfffff
    80001468:	8fed                	and	a5,a5,a1
    8000146a:	8bbe                	mv	s7,a5
  for (a = oldsz; a < newsz; a += PGSIZE) {
    8000146c:	04c7f163          	bgeu	a5,a2,800014ae <uvmalloc+0x64>
    80001470:	fc26                	sd	s1,56(sp)
    80001472:	f84a                	sd	s2,48(sp)
    80001474:	f44e                	sd	s3,40(sp)
    80001476:	e85a                	sd	s6,16(sp)
    80001478:	893e                	mv	s2,a5
    memset(mem, 0, PGSIZE);
    8000147a:	6985                	lui	s3,0x1
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    8000147c:	0126eb13          	ori	s6,a3,18
    mem = kalloc();
    80001480:	e9eff0ef          	jal	80000b1e <kalloc>
    80001484:	84aa                	mv	s1,a0
    if (mem == 0) {
    80001486:	c515                	beqz	a0,800014b2 <uvmalloc+0x68>
    memset(mem, 0, PGSIZE);
    80001488:	864e                	mv	a2,s3
    8000148a:	4581                	li	a1,0
    8000148c:	86dff0ef          	jal	80000cf8 <memset>
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    80001490:	875a                	mv	a4,s6
    80001492:	86a6                	mv	a3,s1
    80001494:	864e                	mv	a2,s3
    80001496:	85ca                	mv	a1,s2
    80001498:	8556                	mv	a0,s5
    8000149a:	d1bff0ef          	jal	800011b4 <mappages>
    8000149e:	e91d                	bnez	a0,800014d4 <uvmalloc+0x8a>
  for (a = oldsz; a < newsz; a += PGSIZE) {
    800014a0:	994e                	add	s2,s2,s3
    800014a2:	fd496fe3          	bltu	s2,s4,80001480 <uvmalloc+0x36>
    800014a6:	74e2                	ld	s1,56(sp)
    800014a8:	7942                	ld	s2,48(sp)
    800014aa:	79a2                	ld	s3,40(sp)
    800014ac:	6b42                	ld	s6,16(sp)
  return newsz;
    800014ae:	8552                	mv	a0,s4
    800014b0:	a819                	j	800014c6 <uvmalloc+0x7c>
      uvmdealloc(pagetable, a, oldsz);
    800014b2:	865e                	mv	a2,s7
    800014b4:	85ca                	mv	a1,s2
    800014b6:	8556                	mv	a0,s5
    800014b8:	f4dff0ef          	jal	80001404 <uvmdealloc>
      return 0;
    800014bc:	4501                	li	a0,0
    800014be:	74e2                	ld	s1,56(sp)
    800014c0:	7942                	ld	s2,48(sp)
    800014c2:	79a2                	ld	s3,40(sp)
    800014c4:	6b42                	ld	s6,16(sp)
}
    800014c6:	60a6                	ld	ra,72(sp)
    800014c8:	6406                	ld	s0,64(sp)
    800014ca:	7a02                	ld	s4,32(sp)
    800014cc:	6ae2                	ld	s5,24(sp)
    800014ce:	6ba2                	ld	s7,8(sp)
    800014d0:	6161                	addi	sp,sp,80
    800014d2:	8082                	ret
      kfree(mem);
    800014d4:	8526                	mv	a0,s1
    800014d6:	d60ff0ef          	jal	80000a36 <kfree>
      uvmdealloc(pagetable, a, oldsz);
    800014da:	865e                	mv	a2,s7
    800014dc:	85ca                	mv	a1,s2
    800014de:	8556                	mv	a0,s5
    800014e0:	f25ff0ef          	jal	80001404 <uvmdealloc>
      return 0;
    800014e4:	bfe1                	j	800014bc <uvmalloc+0x72>
    return oldsz;
    800014e6:	852e                	mv	a0,a1
}
    800014e8:	8082                	ret

00000000800014ea <freewalk>:
{
    800014ea:	7179                	addi	sp,sp,-48
    800014ec:	f406                	sd	ra,40(sp)
    800014ee:	f022                	sd	s0,32(sp)
    800014f0:	ec26                	sd	s1,24(sp)
    800014f2:	e84a                	sd	s2,16(sp)
    800014f4:	e44e                	sd	s3,8(sp)
    800014f6:	1800                	addi	s0,sp,48
    800014f8:	89aa                	mv	s3,a0
  for (int i = 0; i < 512; i++) {
    800014fa:	84aa                	mv	s1,a0
    800014fc:	6905                	lui	s2,0x1
    800014fe:	992a                	add	s2,s2,a0
    80001500:	a811                	j	80001514 <freewalk+0x2a>
      panic("freewalk: leaf");
    80001502:	00006517          	auipc	a0,0x6
    80001506:	c6650513          	addi	a0,a0,-922 # 80007168 <etext+0x168>
    8000150a:	b3eff0ef          	jal	80000848 <panic>
  for (int i = 0; i < 512; i++) {
    8000150e:	04a1                	addi	s1,s1,8
    80001510:	03248163          	beq	s1,s2,80001532 <freewalk+0x48>
    pte_t pte = pagetable[i];
    80001514:	609c                	ld	a5,0(s1)
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    80001516:	0017f713          	andi	a4,a5,1
    8000151a:	db75                	beqz	a4,8000150e <freewalk+0x24>
    8000151c:	00e7f713          	andi	a4,a5,14
    80001520:	f36d                	bnez	a4,80001502 <freewalk+0x18>
      uint64 child = PTE2PA(pte);
    80001522:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    80001524:	00c79513          	slli	a0,a5,0xc
    80001528:	fc3ff0ef          	jal	800014ea <freewalk>
      pagetable[i] = 0;
    8000152c:	0004b023          	sd	zero,0(s1)
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    80001530:	bff9                	j	8000150e <freewalk+0x24>
  kfree((void *)pagetable);
    80001532:	854e                	mv	a0,s3
    80001534:	d02ff0ef          	jal	80000a36 <kfree>
}
    80001538:	70a2                	ld	ra,40(sp)
    8000153a:	7402                	ld	s0,32(sp)
    8000153c:	64e2                	ld	s1,24(sp)
    8000153e:	6942                	ld	s2,16(sp)
    80001540:	69a2                	ld	s3,8(sp)
    80001542:	6145                	addi	sp,sp,48
    80001544:	8082                	ret

0000000080001546 <uvmfree>:
{
    80001546:	1101                	addi	sp,sp,-32
    80001548:	ec06                	sd	ra,24(sp)
    8000154a:	e822                	sd	s0,16(sp)
    8000154c:	e426                	sd	s1,8(sp)
    8000154e:	1000                	addi	s0,sp,32
    80001550:	84aa                	mv	s1,a0
  if (sz > 0)
    80001552:	e989                	bnez	a1,80001564 <uvmfree+0x1e>
  freewalk(pagetable);
    80001554:	8526                	mv	a0,s1
    80001556:	f95ff0ef          	jal	800014ea <freewalk>
}
    8000155a:	60e2                	ld	ra,24(sp)
    8000155c:	6442                	ld	s0,16(sp)
    8000155e:	64a2                	ld	s1,8(sp)
    80001560:	6105                	addi	sp,sp,32
    80001562:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
    80001564:	6785                	lui	a5,0x1
    80001566:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001568:	95be                	add	a1,a1,a5
    8000156a:	4685                	li	a3,1
    8000156c:	00c5d613          	srli	a2,a1,0xc
    80001570:	4581                	li	a1,0
    80001572:	e09ff0ef          	jal	8000137a <uvmunmap>
    80001576:	bff9                	j	80001554 <uvmfree+0xe>

0000000080001578 <uvmcopy>:
  for (i = 0; i < sz; i += PGSIZE) {
    80001578:	ca59                	beqz	a2,8000160e <uvmcopy+0x96>
{
    8000157a:	715d                	addi	sp,sp,-80
    8000157c:	e486                	sd	ra,72(sp)
    8000157e:	e0a2                	sd	s0,64(sp)
    80001580:	fc26                	sd	s1,56(sp)
    80001582:	f84a                	sd	s2,48(sp)
    80001584:	f44e                	sd	s3,40(sp)
    80001586:	f052                	sd	s4,32(sp)
    80001588:	ec56                	sd	s5,24(sp)
    8000158a:	e85a                	sd	s6,16(sp)
    8000158c:	e45e                	sd	s7,8(sp)
    8000158e:	0880                	addi	s0,sp,80
    80001590:	8b2a                	mv	s6,a0
    80001592:	8bae                	mv	s7,a1
    80001594:	8ab2                	mv	s5,a2
  for (i = 0; i < sz; i += PGSIZE) {
    80001596:	4481                	li	s1,0
    memmove(mem, (char *)pa, PGSIZE);
    80001598:	6a05                	lui	s4,0x1
    8000159a:	a021                	j	800015a2 <uvmcopy+0x2a>
  for (i = 0; i < sz; i += PGSIZE) {
    8000159c:	94d2                	add	s1,s1,s4
    8000159e:	0554fc63          	bgeu	s1,s5,800015f6 <uvmcopy+0x7e>
    if ((pte = walk(old, i, 0)) == 0)
    800015a2:	4601                	li	a2,0
    800015a4:	85a6                	mv	a1,s1
    800015a6:	855a                	mv	a0,s6
    800015a8:	b3dff0ef          	jal	800010e4 <walk>
    800015ac:	d965                	beqz	a0,8000159c <uvmcopy+0x24>
    if ((*pte & PTE_V) == 0)
    800015ae:	00053983          	ld	s3,0(a0)
    800015b2:	0019f793          	andi	a5,s3,1
    800015b6:	d3fd                	beqz	a5,8000159c <uvmcopy+0x24>
    if ((mem = kalloc()) == 0)
    800015b8:	d66ff0ef          	jal	80000b1e <kalloc>
    800015bc:	892a                	mv	s2,a0
    800015be:	c11d                	beqz	a0,800015e4 <uvmcopy+0x6c>
    pa = PTE2PA(*pte);
    800015c0:	00a9d593          	srli	a1,s3,0xa
    memmove(mem, (char *)pa, PGSIZE);
    800015c4:	8652                	mv	a2,s4
    800015c6:	05b2                	slli	a1,a1,0xc
    800015c8:	f8cff0ef          	jal	80000d54 <memmove>
    if (mappages(new, i, PGSIZE, (uint64)mem, flags) != 0) {
    800015cc:	3ff9f713          	andi	a4,s3,1023
    800015d0:	86ca                	mv	a3,s2
    800015d2:	8652                	mv	a2,s4
    800015d4:	85a6                	mv	a1,s1
    800015d6:	855e                	mv	a0,s7
    800015d8:	bddff0ef          	jal	800011b4 <mappages>
    800015dc:	d161                	beqz	a0,8000159c <uvmcopy+0x24>
      kfree(mem);
    800015de:	854a                	mv	a0,s2
    800015e0:	c56ff0ef          	jal	80000a36 <kfree>
  uvmunmap(new, 0, i / PGSIZE, 1);
    800015e4:	4685                	li	a3,1
    800015e6:	00c4d613          	srli	a2,s1,0xc
    800015ea:	4581                	li	a1,0
    800015ec:	855e                	mv	a0,s7
    800015ee:	d8dff0ef          	jal	8000137a <uvmunmap>
  return -1;
    800015f2:	557d                	li	a0,-1
    800015f4:	a011                	j	800015f8 <uvmcopy+0x80>
  return 0;
    800015f6:	4501                	li	a0,0
}
    800015f8:	60a6                	ld	ra,72(sp)
    800015fa:	6406                	ld	s0,64(sp)
    800015fc:	74e2                	ld	s1,56(sp)
    800015fe:	7942                	ld	s2,48(sp)
    80001600:	79a2                	ld	s3,40(sp)
    80001602:	7a02                	ld	s4,32(sp)
    80001604:	6ae2                	ld	s5,24(sp)
    80001606:	6b42                	ld	s6,16(sp)
    80001608:	6ba2                	ld	s7,8(sp)
    8000160a:	6161                	addi	sp,sp,80
    8000160c:	8082                	ret
  return 0;
    8000160e:	4501                	li	a0,0
}
    80001610:	8082                	ret

0000000080001612 <uvmclear>:
{
    80001612:	1141                	addi	sp,sp,-16
    80001614:	e406                	sd	ra,8(sp)
    80001616:	e022                	sd	s0,0(sp)
    80001618:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    8000161a:	4601                	li	a2,0
    8000161c:	ac9ff0ef          	jal	800010e4 <walk>
  if (pte == 0)
    80001620:	c901                	beqz	a0,80001630 <uvmclear+0x1e>
  *pte &= ~PTE_U;
    80001622:	611c                	ld	a5,0(a0)
    80001624:	9bbd                	andi	a5,a5,-17
    80001626:	e11c                	sd	a5,0(a0)
}
    80001628:	60a2                	ld	ra,8(sp)
    8000162a:	6402                	ld	s0,0(sp)
    8000162c:	0141                	addi	sp,sp,16
    8000162e:	8082                	ret
    panic("uvmclear");
    80001630:	00006517          	auipc	a0,0x6
    80001634:	b4850513          	addi	a0,a0,-1208 # 80007178 <etext+0x178>
    80001638:	a10ff0ef          	jal	80000848 <panic>

000000008000163c <ismapped>:
{
    8000163c:	1141                	addi	sp,sp,-16
    8000163e:	e406                	sd	ra,8(sp)
    80001640:	e022                	sd	s0,0(sp)
    80001642:	0800                	addi	s0,sp,16
  pte_t *pte = walk(pagetable, va, 0);
    80001644:	4601                	li	a2,0
    80001646:	a9fff0ef          	jal	800010e4 <walk>
  if (pte == 0) {
    8000164a:	c119                	beqz	a0,80001650 <ismapped+0x14>
  if (*pte & PTE_V) {
    8000164c:	6108                	ld	a0,0(a0)
    8000164e:	8905                	andi	a0,a0,1
}
    80001650:	60a2                	ld	ra,8(sp)
    80001652:	6402                	ld	s0,0(sp)
    80001654:	0141                	addi	sp,sp,16
    80001656:	8082                	ret

0000000080001658 <vmfault>:
{
    80001658:	7179                	addi	sp,sp,-48
    8000165a:	f406                	sd	ra,40(sp)
    8000165c:	f022                	sd	s0,32(sp)
    8000165e:	e052                	sd	s4,0(sp)
    80001660:	1800                	addi	s0,sp,48
  if (va >= psz)
    80001662:	00b66d63          	bltu	a2,a1,8000167c <vmfault+0x24>
    return 0;
    80001666:	4a01                	li	s4,0
}
    80001668:	8552                	mv	a0,s4
    8000166a:	70a2                	ld	ra,40(sp)
    8000166c:	7402                	ld	s0,32(sp)
    8000166e:	6a02                	ld	s4,0(sp)
    80001670:	6145                	addi	sp,sp,48
    80001672:	8082                	ret
    80001674:	64e2                	ld	s1,24(sp)
    80001676:	6942                	ld	s2,16(sp)
    80001678:	69a2                	ld	s3,8(sp)
    8000167a:	b7f5                	j	80001666 <vmfault+0xe>
    8000167c:	e84a                	sd	s2,16(sp)
    8000167e:	e44e                	sd	s3,8(sp)
  va = PGROUNDDOWN(va);
    80001680:	77fd                	lui	a5,0xfffff
    80001682:	00f67933          	and	s2,a2,a5
  if (ismapped(pagetable, va)) {
    80001686:	85ca                	mv	a1,s2
    80001688:	89aa                	mv	s3,a0
    8000168a:	fb3ff0ef          	jal	8000163c <ismapped>
    8000168e:	c501                	beqz	a0,80001696 <vmfault+0x3e>
    80001690:	6942                	ld	s2,16(sp)
    80001692:	69a2                	ld	s3,8(sp)
    80001694:	bfc9                	j	80001666 <vmfault+0xe>
    80001696:	ec26                	sd	s1,24(sp)
  mem = (uint64)kalloc();
    80001698:	c86ff0ef          	jal	80000b1e <kalloc>
    8000169c:	84aa                	mv	s1,a0
  if (mem == 0)
    8000169e:	d979                	beqz	a0,80001674 <vmfault+0x1c>
  mem = (uint64)kalloc();
    800016a0:	8a2a                	mv	s4,a0
  memset((void *)mem, 0, PGSIZE);
    800016a2:	6605                	lui	a2,0x1
    800016a4:	4581                	li	a1,0
    800016a6:	e52ff0ef          	jal	80000cf8 <memset>
  if (mappages(pagetable, va, PGSIZE, mem, PTE_W | PTE_U | PTE_R) != 0) {
    800016aa:	4759                	li	a4,22
    800016ac:	86a6                	mv	a3,s1
    800016ae:	6605                	lui	a2,0x1
    800016b0:	85ca                	mv	a1,s2
    800016b2:	854e                	mv	a0,s3
    800016b4:	b01ff0ef          	jal	800011b4 <mappages>
    800016b8:	e509                	bnez	a0,800016c2 <vmfault+0x6a>
    800016ba:	64e2                	ld	s1,24(sp)
    800016bc:	6942                	ld	s2,16(sp)
    800016be:	69a2                	ld	s3,8(sp)
    800016c0:	b765                	j	80001668 <vmfault+0x10>
    kfree((void *)mem);
    800016c2:	8526                	mv	a0,s1
    800016c4:	b72ff0ef          	jal	80000a36 <kfree>
    return 0;
    800016c8:	64e2                	ld	s1,24(sp)
    800016ca:	6942                	ld	s2,16(sp)
    800016cc:	69a2                	ld	s3,8(sp)
    800016ce:	bf61                	j	80001666 <vmfault+0xe>

00000000800016d0 <copyout>:
  while (len > 0) {
    800016d0:	cf55                	beqz	a4,8000178c <copyout+0xbc>
{
    800016d2:	7159                	addi	sp,sp,-112
    800016d4:	f486                	sd	ra,104(sp)
    800016d6:	f0a2                	sd	s0,96(sp)
    800016d8:	eca6                	sd	s1,88(sp)
    800016da:	e8ca                	sd	s2,80(sp)
    800016dc:	e4ce                	sd	s3,72(sp)
    800016de:	e0d2                	sd	s4,64(sp)
    800016e0:	fc56                	sd	s5,56(sp)
    800016e2:	f85a                	sd	s6,48(sp)
    800016e4:	f45e                	sd	s7,40(sp)
    800016e6:	f062                	sd	s8,32(sp)
    800016e8:	ec66                	sd	s9,24(sp)
    800016ea:	e86a                	sd	s10,16(sp)
    800016ec:	e46e                	sd	s11,8(sp)
    800016ee:	1880                	addi	s0,sp,112
    800016f0:	8baa                	mv	s7,a0
    800016f2:	8dae                	mv	s11,a1
    800016f4:	84b2                	mv	s1,a2
    800016f6:	8b36                	mv	s6,a3
    800016f8:	8aba                	mv	s5,a4
    va0 = PGROUNDDOWN(dstva);
    800016fa:	7d7d                	lui	s10,0xfffff
    if (va0 >= MAXVA)
    800016fc:	5cfd                	li	s9,-1
    800016fe:	01acdc93          	srli	s9,s9,0x1a
    n = PGSIZE - (dstva - va0);
    80001702:	6c05                	lui	s8,0x1
    80001704:	a089                	j	80001746 <copyout+0x76>
      return -1;
    80001706:	557d                	li	a0,-1
}
    80001708:	70a6                	ld	ra,104(sp)
    8000170a:	7406                	ld	s0,96(sp)
    8000170c:	64e6                	ld	s1,88(sp)
    8000170e:	6946                	ld	s2,80(sp)
    80001710:	69a6                	ld	s3,72(sp)
    80001712:	6a06                	ld	s4,64(sp)
    80001714:	7ae2                	ld	s5,56(sp)
    80001716:	7b42                	ld	s6,48(sp)
    80001718:	7ba2                	ld	s7,40(sp)
    8000171a:	7c02                	ld	s8,32(sp)
    8000171c:	6ce2                	ld	s9,24(sp)
    8000171e:	6d42                	ld	s10,16(sp)
    80001720:	6da2                	ld	s11,8(sp)
    80001722:	6165                	addi	sp,sp,112
    80001724:	8082                	ret
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    80001726:	03449513          	slli	a0,s1,0x34
    8000172a:	9151                	srli	a0,a0,0x34
    8000172c:	0009061b          	sext.w	a2,s2
    80001730:	85da                	mv	a1,s6
    80001732:	954e                	add	a0,a0,s3
    80001734:	e20ff0ef          	jal	80000d54 <memmove>
    len -= n;
    80001738:	412a8ab3          	sub	s5,s5,s2
    src += n;
    8000173c:	9b4a                	add	s6,s6,s2
    dstva = va0 + PGSIZE;
    8000173e:	018a04b3          	add	s1,s4,s8
  while (len > 0) {
    80001742:	040a8363          	beqz	s5,80001788 <copyout+0xb8>
    va0 = PGROUNDDOWN(dstva);
    80001746:	01a4fa33          	and	s4,s1,s10
    if (va0 >= MAXVA)
    8000174a:	fb4ceee3          	bltu	s9,s4,80001706 <copyout+0x36>
    pa0 = walkaddr(pagetable, va0);
    8000174e:	85d2                	mv	a1,s4
    80001750:	855e                	mv	a0,s7
    80001752:	a2bff0ef          	jal	8000117c <walkaddr>
    80001756:	89aa                	mv	s3,a0
    if (pa0 == 0) {
    80001758:	e909                	bnez	a0,8000176a <copyout+0x9a>
      if ((pa0 = vmfault(pagetable, psz, va0, 0)) == 0) {
    8000175a:	4681                	li	a3,0
    8000175c:	8652                	mv	a2,s4
    8000175e:	85ee                	mv	a1,s11
    80001760:	855e                	mv	a0,s7
    80001762:	ef7ff0ef          	jal	80001658 <vmfault>
    80001766:	89aa                	mv	s3,a0
    80001768:	dd59                	beqz	a0,80001706 <copyout+0x36>
    pte = walk(pagetable, va0, 0);
    8000176a:	4601                	li	a2,0
    8000176c:	85d2                	mv	a1,s4
    8000176e:	855e                	mv	a0,s7
    80001770:	975ff0ef          	jal	800010e4 <walk>
    if ((*pte & PTE_W) == 0)
    80001774:	611c                	ld	a5,0(a0)
    80001776:	8b91                	andi	a5,a5,4
    80001778:	d7d9                	beqz	a5,80001706 <copyout+0x36>
    n = PGSIZE - (dstva - va0);
    8000177a:	409a0933          	sub	s2,s4,s1
    8000177e:	9962                	add	s2,s2,s8
    if (n > len)
    80001780:	fb2af3e3          	bgeu	s5,s2,80001726 <copyout+0x56>
    80001784:	8956                	mv	s2,s5
    80001786:	b745                	j	80001726 <copyout+0x56>
  return 0;
    80001788:	4501                	li	a0,0
    8000178a:	bfbd                	j	80001708 <copyout+0x38>
    8000178c:	4501                	li	a0,0
}
    8000178e:	8082                	ret

0000000080001790 <copyin>:
  while (len > 0) {
    80001790:	cf49                	beqz	a4,8000182a <copyin+0x9a>
{
    80001792:	711d                	addi	sp,sp,-96
    80001794:	ec86                	sd	ra,88(sp)
    80001796:	e8a2                	sd	s0,80(sp)
    80001798:	e4a6                	sd	s1,72(sp)
    8000179a:	e0ca                	sd	s2,64(sp)
    8000179c:	fc4e                	sd	s3,56(sp)
    8000179e:	f852                	sd	s4,48(sp)
    800017a0:	f456                	sd	s5,40(sp)
    800017a2:	f05a                	sd	s6,32(sp)
    800017a4:	ec5e                	sd	s7,24(sp)
    800017a6:	e862                	sd	s8,16(sp)
    800017a8:	e466                	sd	s9,8(sp)
    800017aa:	e06a                	sd	s10,0(sp)
    800017ac:	1080                	addi	s0,sp,96
    800017ae:	8baa                	mv	s7,a0
    800017b0:	8cae                	mv	s9,a1
    800017b2:	8ab2                	mv	s5,a2
    800017b4:	84b6                	mv	s1,a3
    800017b6:	89ba                	mv	s3,a4
    va0 = PGROUNDDOWN(srcva);
    800017b8:	7c7d                	lui	s8,0xfffff
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    800017ba:	4d05                	li	s10,1
    n = PGSIZE - (srcva - va0);
    800017bc:	6b05                	lui	s6,0x1
    800017be:	a03d                	j	800017ec <copyin+0x5c>
    800017c0:	409a0933          	sub	s2,s4,s1
    800017c4:	995a                	add	s2,s2,s6
    if (n > len)
    800017c6:	0129f363          	bgeu	s3,s2,800017cc <copyin+0x3c>
    800017ca:	894e                	mv	s2,s3
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    800017cc:	03449593          	slli	a1,s1,0x34
    800017d0:	91d1                	srli	a1,a1,0x34
    800017d2:	0009061b          	sext.w	a2,s2
    800017d6:	95aa                	add	a1,a1,a0
    800017d8:	8556                	mv	a0,s5
    800017da:	d7aff0ef          	jal	80000d54 <memmove>
    len -= n;
    800017de:	412989b3          	sub	s3,s3,s2
    dst += n;
    800017e2:	9aca                	add	s5,s5,s2
    srcva = va0 + PGSIZE;
    800017e4:	016a04b3          	add	s1,s4,s6
  while (len > 0) {
    800017e8:	02098263          	beqz	s3,8000180c <copyin+0x7c>
    va0 = PGROUNDDOWN(srcva);
    800017ec:	0184fa33          	and	s4,s1,s8
    pa0 = walkaddr(pagetable, va0);
    800017f0:	85d2                	mv	a1,s4
    800017f2:	855e                	mv	a0,s7
    800017f4:	989ff0ef          	jal	8000117c <walkaddr>
    if (pa0 == 0) {
    800017f8:	f561                	bnez	a0,800017c0 <copyin+0x30>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    800017fa:	86ea                	mv	a3,s10
    800017fc:	8652                	mv	a2,s4
    800017fe:	85e6                	mv	a1,s9
    80001800:	855e                	mv	a0,s7
    80001802:	e57ff0ef          	jal	80001658 <vmfault>
    80001806:	fd4d                	bnez	a0,800017c0 <copyin+0x30>
        return -1;
    80001808:	557d                	li	a0,-1
    8000180a:	a011                	j	8000180e <copyin+0x7e>
  return 0;
    8000180c:	4501                	li	a0,0
}
    8000180e:	60e6                	ld	ra,88(sp)
    80001810:	6446                	ld	s0,80(sp)
    80001812:	64a6                	ld	s1,72(sp)
    80001814:	6906                	ld	s2,64(sp)
    80001816:	79e2                	ld	s3,56(sp)
    80001818:	7a42                	ld	s4,48(sp)
    8000181a:	7aa2                	ld	s5,40(sp)
    8000181c:	7b02                	ld	s6,32(sp)
    8000181e:	6be2                	ld	s7,24(sp)
    80001820:	6c42                	ld	s8,16(sp)
    80001822:	6ca2                	ld	s9,8(sp)
    80001824:	6d02                	ld	s10,0(sp)
    80001826:	6125                	addi	sp,sp,96
    80001828:	8082                	ret
  return 0;
    8000182a:	4501                	li	a0,0
}
    8000182c:	8082                	ret

000000008000182e <copyinstr>:
  while (got_null == 0 && max > 0) {
    8000182e:	c771                	beqz	a4,800018fa <copyinstr+0xcc>
{
    80001830:	711d                	addi	sp,sp,-96
    80001832:	ec86                	sd	ra,88(sp)
    80001834:	e8a2                	sd	s0,80(sp)
    80001836:	e4a6                	sd	s1,72(sp)
    80001838:	e0ca                	sd	s2,64(sp)
    8000183a:	fc4e                	sd	s3,56(sp)
    8000183c:	f852                	sd	s4,48(sp)
    8000183e:	f456                	sd	s5,40(sp)
    80001840:	f05a                	sd	s6,32(sp)
    80001842:	ec5e                	sd	s7,24(sp)
    80001844:	e862                	sd	s8,16(sp)
    80001846:	e466                	sd	s9,8(sp)
    80001848:	1080                	addi	s0,sp,96
    8000184a:	8b2a                	mv	s6,a0
    8000184c:	8c2e                	mv	s8,a1
    8000184e:	8932                	mv	s2,a2
    80001850:	84b6                	mv	s1,a3
    80001852:	8a3a                	mv	s4,a4
    va0 = PGROUNDDOWN(srcva);
    80001854:	7bfd                	lui	s7,0xfffff
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80001856:	4c85                	li	s9,1
    n = PGSIZE - (srcva - va0);
    80001858:	6a85                	lui	s5,0x1
    8000185a:	a881                	j	800018aa <copyinstr+0x7c>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    8000185c:	86e6                	mv	a3,s9
    8000185e:	864e                	mv	a2,s3
    80001860:	85e2                	mv	a1,s8
    80001862:	855a                	mv	a0,s6
    80001864:	df5ff0ef          	jal	80001658 <vmfault>
    80001868:	e921                	bnez	a0,800018b8 <copyinstr+0x8a>
        return -1;
    8000186a:	557d                	li	a0,-1
    8000186c:	a801                	j	8000187c <copyinstr+0x4e>
        *dst = '\0';
    8000186e:	00078023          	sb	zero,0(a5) # fffffffffffff000 <end+0xffffffff7ffde400>
        got_null = 1;
    80001872:	4785                	li	a5,1
  if (got_null) {
    80001874:	0017c793          	xori	a5,a5,1
    80001878:	40f0053b          	negw	a0,a5
}
    8000187c:	60e6                	ld	ra,88(sp)
    8000187e:	6446                	ld	s0,80(sp)
    80001880:	64a6                	ld	s1,72(sp)
    80001882:	6906                	ld	s2,64(sp)
    80001884:	79e2                	ld	s3,56(sp)
    80001886:	7a42                	ld	s4,48(sp)
    80001888:	7aa2                	ld	s5,40(sp)
    8000188a:	7b02                	ld	s6,32(sp)
    8000188c:	6be2                	ld	s7,24(sp)
    8000188e:	6c42                	ld	s8,16(sp)
    80001890:	6ca2                	ld	s9,8(sp)
    80001892:	6125                	addi	sp,sp,96
    80001894:	8082                	ret
    80001896:	fffa0713          	addi	a4,s4,-1 # fff <_entry-0x7ffff001>
    8000189a:	974a                	add	a4,a4,s2
      --max;
    8000189c:	40a70a33          	sub	s4,a4,a0
    srcva = va0 + PGSIZE;
    800018a0:	015984b3          	add	s1,s3,s5
  while (got_null == 0 && max > 0) {
    800018a4:	04e50563          	beq	a0,a4,800018ee <copyinstr+0xc0>
{
    800018a8:	893e                	mv	s2,a5
    va0 = PGROUNDDOWN(srcva);
    800018aa:	0174f9b3          	and	s3,s1,s7
    pa0 = walkaddr(pagetable, va0);
    800018ae:	85ce                	mv	a1,s3
    800018b0:	855a                	mv	a0,s6
    800018b2:	8cbff0ef          	jal	8000117c <walkaddr>
    if (pa0 == 0) {
    800018b6:	d15d                	beqz	a0,8000185c <copyinstr+0x2e>
    n = PGSIZE - (srcva - va0);
    800018b8:	40998633          	sub	a2,s3,s1
    800018bc:	9656                	add	a2,a2,s5
    if (n > max)
    800018be:	00ca7363          	bgeu	s4,a2,800018c4 <copyinstr+0x96>
    800018c2:	8652                	mv	a2,s4
    while (n > 0) {
    800018c4:	c61d                	beqz	a2,800018f2 <copyinstr+0xc4>
    char *p = (char *)(pa0 + (srcva - va0));
    800018c6:	03449593          	slli	a1,s1,0x34
    800018ca:	91d1                	srli	a1,a1,0x34
    800018cc:	95aa                	add	a1,a1,a0
    800018ce:	87ca                	mv	a5,s2
      if (*p == '\0') {
    800018d0:	412585b3          	sub	a1,a1,s2
    while (n > 0) {
    800018d4:	964a                	add	a2,a2,s2
    800018d6:	853e                	mv	a0,a5
      if (*p == '\0') {
    800018d8:	00f58733          	add	a4,a1,a5
    800018dc:	00074683          	lbu	a3,0(a4)
    800018e0:	d6d9                	beqz	a3,8000186e <copyinstr+0x40>
        *dst = *p;
    800018e2:	00d78023          	sb	a3,0(a5)
      dst++;
    800018e6:	0785                	addi	a5,a5,1
    while (n > 0) {
    800018e8:	fec797e3          	bne	a5,a2,800018d6 <copyinstr+0xa8>
    800018ec:	b76d                	j	80001896 <copyinstr+0x68>
    srcva = va0 + PGSIZE;
    800018ee:	4781                	li	a5,0
    800018f0:	b751                	j	80001874 <copyinstr+0x46>
    800018f2:	6485                	lui	s1,0x1
    800018f4:	94ce                	add	s1,s1,s3
    800018f6:	87ca                	mv	a5,s2
    800018f8:	bf45                	j	800018a8 <copyinstr+0x7a>
    800018fa:	4781                	li	a5,0
  if (got_null) {
    800018fc:	0017c793          	xori	a5,a5,1
    80001900:	40f0053b          	negw	a0,a5
}
    80001904:	8082                	ret

0000000080001906 <vmprint>:

void
vmprint(pagetable_t pt)
{
    80001906:	1101                	addi	sp,sp,-32
    80001908:	ec06                	sd	ra,24(sp)
    8000190a:	e822                	sd	s0,16(sp)
    8000190c:	e426                	sd	s1,8(sp)
    8000190e:	1000                	addi	s0,sp,32
    80001910:	84aa                	mv	s1,a0
  printk("root 0x%lx\n", (uint64)pt);
    80001912:	85aa                	mv	a1,a0
    80001914:	00006517          	auipc	a0,0x6
    80001918:	87450513          	addi	a0,a0,-1932 # 80007188 <etext+0x188>
    8000191c:	bf5fe0ef          	jal	80000510 <printk>
  vmprintwalk(pt, 2, 0, 1);
    80001920:	4685                	li	a3,1
    80001922:	4601                	li	a2,0
    80001924:	4589                	li	a1,2
    80001926:	8526                	mv	a0,s1
    80001928:	e30ff0ef          	jal	80000f58 <vmprintwalk>
}
    8000192c:	60e2                	ld	ra,24(sp)
    8000192e:	6442                	ld	s0,16(sp)
    80001930:	64a2                	ld	s1,8(sp)
    80001932:	6105                	addi	sp,sp,32
    80001934:	8082                	ret

0000000080001936 <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    80001936:	715d                	addi	sp,sp,-80
    80001938:	e486                	sd	ra,72(sp)
    8000193a:	e0a2                	sd	s0,64(sp)
    8000193c:	fc26                	sd	s1,56(sp)
    8000193e:	f84a                	sd	s2,48(sp)
    80001940:	f44e                	sd	s3,40(sp)
    80001942:	f052                	sd	s4,32(sp)
    80001944:	ec56                	sd	s5,24(sp)
    80001946:	e85a                	sd	s6,16(sp)
    80001948:	e45e                	sd	s7,8(sp)
    8000194a:	0880                	addi	s0,sp,80
    8000194c:	8aaa                	mv	s5,a0
    8000194e:	4481                	li	s1,0

  for (p = proc; p < &proc[NPROC]; p++) {
    char *pa = kalloc();
    if (pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int)(p - proc));
    80001950:	000a57b7          	lui	a5,0xa5
    80001954:	fa578793          	addi	a5,a5,-91 # a4fa5 <_entry-0x7ff5b05b>
    80001958:	07b2                	slli	a5,a5,0xc
    8000195a:	fa578793          	addi	a5,a5,-91
    8000195e:	4fa50937          	lui	s2,0x4fa50
    80001962:	a4f90913          	addi	s2,s2,-1457 # 4fa4fa4f <_entry-0x305b05b1>
    80001966:	1902                	slli	s2,s2,0x20
    80001968:	993e                	add	s2,s2,a5
    8000196a:	040009b7          	lui	s3,0x4000
    8000196e:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    80001970:	09b2                	slli	s3,s3,0xc
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80001972:	4b99                	li	s7,6
    80001974:	6b05                	lui	s6,0x1
  for (p = proc; p < &proc[NPROC]; p++) {
    80001976:	6a19                	lui	s4,0x6
    80001978:	a00a0a13          	addi	s4,s4,-1536 # 5a00 <_entry-0x7fffa600>
    char *pa = kalloc();
    8000197c:	9a2ff0ef          	jal	80000b1e <kalloc>
    80001980:	862a                	mv	a2,a0
    if (pa == 0)
    80001982:	cd15                	beqz	a0,800019be <proc_mapstacks+0x88>
    uint64 va = KSTACK((int)(p - proc));
    80001984:	4034d593          	srai	a1,s1,0x3
    80001988:	032585b3          	mul	a1,a1,s2
    8000198c:	05b6                	slli	a1,a1,0xd
    8000198e:	6789                	lui	a5,0x2
    80001990:	9dbd                	addw	a1,a1,a5
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80001992:	875e                	mv	a4,s7
    80001994:	86da                	mv	a3,s6
    80001996:	40b985b3          	sub	a1,s3,a1
    8000199a:	8556                	mv	a0,s5
    8000199c:	8cbff0ef          	jal	80001266 <kvmmap>
  for (p = proc; p < &proc[NPROC]; p++) {
    800019a0:	16848493          	addi	s1,s1,360 # 1168 <_entry-0x7fffee98>
    800019a4:	fd449ce3          	bne	s1,s4,8000197c <proc_mapstacks+0x46>
  }
}
    800019a8:	60a6                	ld	ra,72(sp)
    800019aa:	6406                	ld	s0,64(sp)
    800019ac:	74e2                	ld	s1,56(sp)
    800019ae:	7942                	ld	s2,48(sp)
    800019b0:	79a2                	ld	s3,40(sp)
    800019b2:	7a02                	ld	s4,32(sp)
    800019b4:	6ae2                	ld	s5,24(sp)
    800019b6:	6b42                	ld	s6,16(sp)
    800019b8:	6ba2                	ld	s7,8(sp)
    800019ba:	6161                	addi	sp,sp,80
    800019bc:	8082                	ret
      panic("kalloc");
    800019be:	00005517          	auipc	a0,0x5
    800019c2:	7da50513          	addi	a0,a0,2010 # 80007198 <etext+0x198>
    800019c6:	e83fe0ef          	jal	80000848 <panic>

00000000800019ca <procinit>:

// initialize the proc table.
void
procinit(void)
{
    800019ca:	7139                	addi	sp,sp,-64
    800019cc:	fc06                	sd	ra,56(sp)
    800019ce:	f822                	sd	s0,48(sp)
    800019d0:	f426                	sd	s1,40(sp)
    800019d2:	f04a                	sd	s2,32(sp)
    800019d4:	ec4e                	sd	s3,24(sp)
    800019d6:	e852                	sd	s4,16(sp)
    800019d8:	e456                	sd	s5,8(sp)
    800019da:	e05a                	sd	s6,0(sp)
    800019dc:	0080                	addi	s0,sp,64
  struct proc *p;

  initlock(&pid_lock, "nextpid");
    800019de:	00005597          	auipc	a1,0x5
    800019e2:	7c258593          	addi	a1,a1,1986 # 800071a0 <etext+0x1a0>
    800019e6:	0000e517          	auipc	a0,0xe
    800019ea:	00a50513          	addi	a0,a0,10 # 8000f9f0 <pid_lock>
    800019ee:	9ceff0ef          	jal	80000bbc <initlock>
  initlock(&wait_lock, "wait_lock");
    800019f2:	00005597          	auipc	a1,0x5
    800019f6:	7b658593          	addi	a1,a1,1974 # 800071a8 <etext+0x1a8>
    800019fa:	0000e517          	auipc	a0,0xe
    800019fe:	00e50513          	addi	a0,a0,14 # 8000fa08 <wait_lock>
    80001a02:	9baff0ef          	jal	80000bbc <initlock>
    80001a06:	4901                	li	s2,0
  for (p = proc; p < &proc[NPROC]; p++) {
    80001a08:	0000e497          	auipc	s1,0xe
    80001a0c:	41848493          	addi	s1,s1,1048 # 8000fe20 <proc>
    initlock(&p->lock, "proc");
    80001a10:	00005a97          	auipc	s5,0x5
    80001a14:	7a8a8a93          	addi	s5,s5,1960 # 800071b8 <etext+0x1b8>
    p->state = UNUSED;
    p->kstack = KSTACK((int)(p - proc));
    80001a18:	000a57b7          	lui	a5,0xa5
    80001a1c:	fa578793          	addi	a5,a5,-91 # a4fa5 <_entry-0x7ff5b05b>
    80001a20:	07b2                	slli	a5,a5,0xc
    80001a22:	fa578793          	addi	a5,a5,-91
    80001a26:	4fa509b7          	lui	s3,0x4fa50
    80001a2a:	a4f98993          	addi	s3,s3,-1457 # 4fa4fa4f <_entry-0x305b05b1>
    80001a2e:	1982                	slli	s3,s3,0x20
    80001a30:	99be                	add	s3,s3,a5
    80001a32:	04000a37          	lui	s4,0x4000
    80001a36:	1a7d                	addi	s4,s4,-1 # 3ffffff <_entry-0x7c000001>
    80001a38:	0a32                	slli	s4,s4,0xc
  for (p = proc; p < &proc[NPROC]; p++) {
    80001a3a:	00014b17          	auipc	s6,0x14
    80001a3e:	de6b0b13          	addi	s6,s6,-538 # 80015820 <tickslock>
    initlock(&p->lock, "proc");
    80001a42:	85d6                	mv	a1,s5
    80001a44:	8526                	mv	a0,s1
    80001a46:	976ff0ef          	jal	80000bbc <initlock>
    p->state = UNUSED;
    80001a4a:	0004ac23          	sw	zero,24(s1)
    p->kstack = KSTACK((int)(p - proc));
    80001a4e:	40395793          	srai	a5,s2,0x3
    80001a52:	033787b3          	mul	a5,a5,s3
    80001a56:	07b6                	slli	a5,a5,0xd
    80001a58:	6709                	lui	a4,0x2
    80001a5a:	9fb9                	addw	a5,a5,a4
    80001a5c:	40fa07b3          	sub	a5,s4,a5
    80001a60:	e0bc                	sd	a5,64(s1)
  for (p = proc; p < &proc[NPROC]; p++) {
    80001a62:	16848493          	addi	s1,s1,360
    80001a66:	16890913          	addi	s2,s2,360
    80001a6a:	fd649ce3          	bne	s1,s6,80001a42 <procinit+0x78>
  }
}
    80001a6e:	70e2                	ld	ra,56(sp)
    80001a70:	7442                	ld	s0,48(sp)
    80001a72:	74a2                	ld	s1,40(sp)
    80001a74:	7902                	ld	s2,32(sp)
    80001a76:	69e2                	ld	s3,24(sp)
    80001a78:	6a42                	ld	s4,16(sp)
    80001a7a:	6aa2                	ld	s5,8(sp)
    80001a7c:	6b02                	ld	s6,0(sp)
    80001a7e:	6121                	addi	sp,sp,64
    80001a80:	8082                	ret

0000000080001a82 <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    80001a82:	1141                	addi	sp,sp,-16
    80001a84:	e406                	sd	ra,8(sp)
    80001a86:	e022                	sd	s0,0(sp)
    80001a88:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r"(x));
    80001a8a:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    80001a8c:	2501                	sext.w	a0,a0
    80001a8e:	60a2                	ld	ra,8(sp)
    80001a90:	6402                	ld	s0,0(sp)
    80001a92:	0141                	addi	sp,sp,16
    80001a94:	8082                	ret

0000000080001a96 <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu *
mycpu(void)
{
    80001a96:	1141                	addi	sp,sp,-16
    80001a98:	e406                	sd	ra,8(sp)
    80001a9a:	e022                	sd	s0,0(sp)
    80001a9c:	0800                	addi	s0,sp,16
    80001a9e:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    80001aa0:	2781                	sext.w	a5,a5
    80001aa2:	079e                	slli	a5,a5,0x7
  return c;
}
    80001aa4:	0000e517          	auipc	a0,0xe
    80001aa8:	f7c50513          	addi	a0,a0,-132 # 8000fa20 <cpus>
    80001aac:	953e                	add	a0,a0,a5
    80001aae:	60a2                	ld	ra,8(sp)
    80001ab0:	6402                	ld	s0,0(sp)
    80001ab2:	0141                	addi	sp,sp,16
    80001ab4:	8082                	ret

0000000080001ab6 <myproc>:

// Return the current struct proc *, or zero if none.
struct proc *
myproc(void)
{
    80001ab6:	1101                	addi	sp,sp,-32
    80001ab8:	ec06                	sd	ra,24(sp)
    80001aba:	e822                	sd	s0,16(sp)
    80001abc:	e426                	sd	s1,8(sp)
    80001abe:	1000                	addi	s0,sp,32
  push_off();
    80001ac0:	942ff0ef          	jal	80000c02 <push_off>
    80001ac4:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    80001ac6:	2781                	sext.w	a5,a5
    80001ac8:	079e                	slli	a5,a5,0x7
    80001aca:	0000e717          	auipc	a4,0xe
    80001ace:	f2670713          	addi	a4,a4,-218 # 8000f9f0 <pid_lock>
    80001ad2:	97ba                	add	a5,a5,a4
    80001ad4:	7b9c                	ld	a5,48(a5)
    80001ad6:	84be                	mv	s1,a5
  pop_off();
    80001ad8:	9a0ff0ef          	jal	80000c78 <pop_off>
  return p;
}
    80001adc:	8526                	mv	a0,s1
    80001ade:	60e2                	ld	ra,24(sp)
    80001ae0:	6442                	ld	s0,16(sp)
    80001ae2:	64a2                	ld	s1,8(sp)
    80001ae4:	6105                	addi	sp,sp,32
    80001ae6:	8082                	ret

0000000080001ae8 <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    80001ae8:	7179                	addi	sp,sp,-48
    80001aea:	f406                	sd	ra,40(sp)
    80001aec:	f022                	sd	s0,32(sp)
    80001aee:	ec26                	sd	s1,24(sp)
    80001af0:	1800                	addi	s0,sp,48
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc();
    80001af2:	fc5ff0ef          	jal	80001ab6 <myproc>
    80001af6:	84aa                	mv	s1,a0

  // Still holding p->lock from scheduler.
  release(&p->lock);
    80001af8:	9c8ff0ef          	jal	80000cc0 <release>

  if (first) {
    80001afc:	00006797          	auipc	a5,0x6
    80001b00:	da47a783          	lw	a5,-604(a5) # 800078a0 <first.1>
    80001b04:	cf85                	beqz	a5,80001b3c <forkret+0x54>
    first = 0;
    80001b06:	00006797          	auipc	a5,0x6
    80001b0a:	d807ad23          	sw	zero,-614(a5) # 800078a0 <first.1>

    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    80001b0e:	4505                	li	a0,1
    80001b10:	535010ef          	jal	80003844 <fsinit>

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){"/init", 0});
    80001b14:	00005797          	auipc	a5,0x5
    80001b18:	6ac78793          	addi	a5,a5,1708 # 800071c0 <etext+0x1c0>
    80001b1c:	fcf43823          	sd	a5,-48(s0)
    80001b20:	fc043c23          	sd	zero,-40(s0)
    80001b24:	fd040593          	addi	a1,s0,-48
    80001b28:	853e                	mv	a0,a5
    80001b2a:	793020ef          	jal	80004abc <kexec>
    80001b2e:	6cbc                	ld	a5,88(s1)
    80001b30:	fba8                	sd	a0,112(a5)
    if (p->trapframe->a0 == -1) {
    80001b32:	6cbc                	ld	a5,88(s1)
    80001b34:	7bb8                	ld	a4,112(a5)
    80001b36:	57fd                	li	a5,-1
    80001b38:	02f70d63          	beq	a4,a5,80001b72 <forkret+0x8a>
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
  prepare_return();
    80001b3c:	2e1000ef          	jal	8000261c <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80001b40:	68a8                	ld	a0,80(s1)
    80001b42:	8131                	srli	a0,a0,0xc
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    80001b44:	04000737          	lui	a4,0x4000
    80001b48:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80001b4a:	0732                	slli	a4,a4,0xc
    80001b4c:	00004797          	auipc	a5,0x4
    80001b50:	55078793          	addi	a5,a5,1360 # 8000609c <userret>
    80001b54:	00004697          	auipc	a3,0x4
    80001b58:	4ac68693          	addi	a3,a3,1196 # 80006000 <_trampoline>
    80001b5c:	8f95                	sub	a5,a5,a3
    80001b5e:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    80001b60:	577d                	li	a4,-1
    80001b62:	177e                	slli	a4,a4,0x3f
    80001b64:	8d59                	or	a0,a0,a4
    80001b66:	9782                	jalr	a5
}
    80001b68:	70a2                	ld	ra,40(sp)
    80001b6a:	7402                	ld	s0,32(sp)
    80001b6c:	64e2                	ld	s1,24(sp)
    80001b6e:	6145                	addi	sp,sp,48
    80001b70:	8082                	ret
      panic("exec");
    80001b72:	00005517          	auipc	a0,0x5
    80001b76:	65650513          	addi	a0,a0,1622 # 800071c8 <etext+0x1c8>
    80001b7a:	ccffe0ef          	jal	80000848 <panic>

0000000080001b7e <allocpid>:
{
    80001b7e:	1101                	addi	sp,sp,-32
    80001b80:	ec06                	sd	ra,24(sp)
    80001b82:	e822                	sd	s0,16(sp)
    80001b84:	e426                	sd	s1,8(sp)
    80001b86:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80001b88:	0000e517          	auipc	a0,0xe
    80001b8c:	e6850513          	addi	a0,a0,-408 # 8000f9f0 <pid_lock>
    80001b90:	8acff0ef          	jal	80000c3c <acquire>
  pid = nextpid;
    80001b94:	00006797          	auipc	a5,0x6
    80001b98:	d1078793          	addi	a5,a5,-752 # 800078a4 <nextpid>
    80001b9c:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80001b9e:	0014871b          	addiw	a4,s1,1
    80001ba2:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80001ba4:	0000e517          	auipc	a0,0xe
    80001ba8:	e4c50513          	addi	a0,a0,-436 # 8000f9f0 <pid_lock>
    80001bac:	914ff0ef          	jal	80000cc0 <release>
}
    80001bb0:	8526                	mv	a0,s1
    80001bb2:	60e2                	ld	ra,24(sp)
    80001bb4:	6442                	ld	s0,16(sp)
    80001bb6:	64a2                	ld	s1,8(sp)
    80001bb8:	6105                	addi	sp,sp,32
    80001bba:	8082                	ret

0000000080001bbc <proc_pagetable>:
{
    80001bbc:	1101                	addi	sp,sp,-32
    80001bbe:	ec06                	sd	ra,24(sp)
    80001bc0:	e822                	sd	s0,16(sp)
    80001bc2:	e426                	sd	s1,8(sp)
    80001bc4:	e04a                	sd	s2,0(sp)
    80001bc6:	1000                	addi	s0,sp,32
    80001bc8:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80001bca:	f8aff0ef          	jal	80001354 <uvmcreate>
    80001bce:	84aa                	mv	s1,a0
  if (pagetable == 0)
    80001bd0:	cd05                	beqz	a0,80001c08 <proc_pagetable+0x4c>
  if (mappages(pagetable, TRAMPOLINE, PGSIZE, (uint64)trampoline,
    80001bd2:	4729                	li	a4,10
    80001bd4:	00004697          	auipc	a3,0x4
    80001bd8:	42c68693          	addi	a3,a3,1068 # 80006000 <_trampoline>
    80001bdc:	6605                	lui	a2,0x1
    80001bde:	040005b7          	lui	a1,0x4000
    80001be2:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001be4:	05b2                	slli	a1,a1,0xc
    80001be6:	dceff0ef          	jal	800011b4 <mappages>
    80001bea:	02054663          	bltz	a0,80001c16 <proc_pagetable+0x5a>
  if (mappages(pagetable, TRAPFRAME, PGSIZE, (uint64)(p->trapframe),
    80001bee:	4719                	li	a4,6
    80001bf0:	05893683          	ld	a3,88(s2)
    80001bf4:	6605                	lui	a2,0x1
    80001bf6:	020005b7          	lui	a1,0x2000
    80001bfa:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001bfc:	05b6                	slli	a1,a1,0xd
    80001bfe:	8526                	mv	a0,s1
    80001c00:	db4ff0ef          	jal	800011b4 <mappages>
    80001c04:	00054f63          	bltz	a0,80001c22 <proc_pagetable+0x66>
}
    80001c08:	8526                	mv	a0,s1
    80001c0a:	60e2                	ld	ra,24(sp)
    80001c0c:	6442                	ld	s0,16(sp)
    80001c0e:	64a2                	ld	s1,8(sp)
    80001c10:	6902                	ld	s2,0(sp)
    80001c12:	6105                	addi	sp,sp,32
    80001c14:	8082                	ret
    uvmfree(pagetable, 0);
    80001c16:	4581                	li	a1,0
    80001c18:	8526                	mv	a0,s1
    80001c1a:	92dff0ef          	jal	80001546 <uvmfree>
    return 0;
    80001c1e:	4481                	li	s1,0
    80001c20:	b7e5                	j	80001c08 <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001c22:	4681                	li	a3,0
    80001c24:	4605                	li	a2,1
    80001c26:	040005b7          	lui	a1,0x4000
    80001c2a:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001c2c:	05b2                	slli	a1,a1,0xc
    80001c2e:	8526                	mv	a0,s1
    80001c30:	f4aff0ef          	jal	8000137a <uvmunmap>
    uvmfree(pagetable, 0);
    80001c34:	4581                	li	a1,0
    80001c36:	8526                	mv	a0,s1
    80001c38:	90fff0ef          	jal	80001546 <uvmfree>
    return 0;
    80001c3c:	b7cd                	j	80001c1e <proc_pagetable+0x62>

0000000080001c3e <proc_freepagetable>:
{
    80001c3e:	1101                	addi	sp,sp,-32
    80001c40:	ec06                	sd	ra,24(sp)
    80001c42:	e822                	sd	s0,16(sp)
    80001c44:	e426                	sd	s1,8(sp)
    80001c46:	e04a                	sd	s2,0(sp)
    80001c48:	1000                	addi	s0,sp,32
    80001c4a:	84aa                	mv	s1,a0
    80001c4c:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001c4e:	4681                	li	a3,0
    80001c50:	4605                	li	a2,1
    80001c52:	040005b7          	lui	a1,0x4000
    80001c56:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001c58:	05b2                	slli	a1,a1,0xc
    80001c5a:	f20ff0ef          	jal	8000137a <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001c5e:	4681                	li	a3,0
    80001c60:	4605                	li	a2,1
    80001c62:	020005b7          	lui	a1,0x2000
    80001c66:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001c68:	05b6                	slli	a1,a1,0xd
    80001c6a:	8526                	mv	a0,s1
    80001c6c:	f0eff0ef          	jal	8000137a <uvmunmap>
  uvmfree(pagetable, sz);
    80001c70:	85ca                	mv	a1,s2
    80001c72:	8526                	mv	a0,s1
    80001c74:	8d3ff0ef          	jal	80001546 <uvmfree>
}
    80001c78:	60e2                	ld	ra,24(sp)
    80001c7a:	6442                	ld	s0,16(sp)
    80001c7c:	64a2                	ld	s1,8(sp)
    80001c7e:	6902                	ld	s2,0(sp)
    80001c80:	6105                	addi	sp,sp,32
    80001c82:	8082                	ret

0000000080001c84 <freeproc>:
{
    80001c84:	1101                	addi	sp,sp,-32
    80001c86:	ec06                	sd	ra,24(sp)
    80001c88:	e822                	sd	s0,16(sp)
    80001c8a:	e426                	sd	s1,8(sp)
    80001c8c:	1000                	addi	s0,sp,32
    80001c8e:	84aa                	mv	s1,a0
  if (p->trapframe)
    80001c90:	6d28                	ld	a0,88(a0)
    80001c92:	c119                	beqz	a0,80001c98 <freeproc+0x14>
    kfree((void *)p->trapframe);
    80001c94:	da3fe0ef          	jal	80000a36 <kfree>
  p->trapframe = 0;
    80001c98:	0404bc23          	sd	zero,88(s1)
  if (p->pagetable)
    80001c9c:	68a8                	ld	a0,80(s1)
    80001c9e:	c501                	beqz	a0,80001ca6 <freeproc+0x22>
    proc_freepagetable(p->pagetable, p->sz);
    80001ca0:	64ac                	ld	a1,72(s1)
    80001ca2:	f9dff0ef          	jal	80001c3e <proc_freepagetable>
  p->pagetable = 0;
    80001ca6:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80001caa:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80001cae:	0204a823          	sw	zero,48(s1)
  p->name[0] = 0;
    80001cb2:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80001cb6:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80001cba:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    80001cbe:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    80001cc2:	0004ac23          	sw	zero,24(s1)
}
    80001cc6:	60e2                	ld	ra,24(sp)
    80001cc8:	6442                	ld	s0,16(sp)
    80001cca:	64a2                	ld	s1,8(sp)
    80001ccc:	6105                	addi	sp,sp,32
    80001cce:	8082                	ret

0000000080001cd0 <allocproc>:
{
    80001cd0:	1101                	addi	sp,sp,-32
    80001cd2:	ec06                	sd	ra,24(sp)
    80001cd4:	e822                	sd	s0,16(sp)
    80001cd6:	e426                	sd	s1,8(sp)
    80001cd8:	e04a                	sd	s2,0(sp)
    80001cda:	1000                	addi	s0,sp,32
  for (p = proc; p < &proc[NPROC]; p++) {
    80001cdc:	0000e497          	auipc	s1,0xe
    80001ce0:	14448493          	addi	s1,s1,324 # 8000fe20 <proc>
    80001ce4:	00014917          	auipc	s2,0x14
    80001ce8:	b3c90913          	addi	s2,s2,-1220 # 80015820 <tickslock>
    acquire(&p->lock);
    80001cec:	8526                	mv	a0,s1
    80001cee:	f4ffe0ef          	jal	80000c3c <acquire>
    if (p->state == UNUSED) {
    80001cf2:	4c9c                	lw	a5,24(s1)
    80001cf4:	cb91                	beqz	a5,80001d08 <allocproc+0x38>
      release(&p->lock);
    80001cf6:	8526                	mv	a0,s1
    80001cf8:	fc9fe0ef          	jal	80000cc0 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001cfc:	16848493          	addi	s1,s1,360
    80001d00:	ff2496e3          	bne	s1,s2,80001cec <allocproc+0x1c>
  return 0;
    80001d04:	4481                	li	s1,0
    80001d06:	a089                	j	80001d48 <allocproc+0x78>
  p->pid = allocpid();
    80001d08:	e77ff0ef          	jal	80001b7e <allocpid>
    80001d0c:	d888                	sw	a0,48(s1)
  p->state = USED;
    80001d0e:	4785                	li	a5,1
    80001d10:	cc9c                	sw	a5,24(s1)
  if ((p->trapframe = (struct trapframe *)kalloc()) == 0) {
    80001d12:	e0dfe0ef          	jal	80000b1e <kalloc>
    80001d16:	892a                	mv	s2,a0
    80001d18:	eca8                	sd	a0,88(s1)
    80001d1a:	cd15                	beqz	a0,80001d56 <allocproc+0x86>
  p->pagetable = proc_pagetable(p);
    80001d1c:	8526                	mv	a0,s1
    80001d1e:	e9fff0ef          	jal	80001bbc <proc_pagetable>
    80001d22:	892a                	mv	s2,a0
    80001d24:	e8a8                	sd	a0,80(s1)
  if (p->pagetable == 0) {
    80001d26:	c121                	beqz	a0,80001d66 <allocproc+0x96>
  memset(&p->context, 0, sizeof(p->context));
    80001d28:	07000613          	li	a2,112
    80001d2c:	4581                	li	a1,0
    80001d2e:	06048513          	addi	a0,s1,96
    80001d32:	fc7fe0ef          	jal	80000cf8 <memset>
  p->context.ra = (uint64)forkret;
    80001d36:	00000797          	auipc	a5,0x0
    80001d3a:	db278793          	addi	a5,a5,-590 # 80001ae8 <forkret>
    80001d3e:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001d40:	60bc                	ld	a5,64(s1)
    80001d42:	6705                	lui	a4,0x1
    80001d44:	97ba                	add	a5,a5,a4
    80001d46:	f4bc                	sd	a5,104(s1)
}
    80001d48:	8526                	mv	a0,s1
    80001d4a:	60e2                	ld	ra,24(sp)
    80001d4c:	6442                	ld	s0,16(sp)
    80001d4e:	64a2                	ld	s1,8(sp)
    80001d50:	6902                	ld	s2,0(sp)
    80001d52:	6105                	addi	sp,sp,32
    80001d54:	8082                	ret
    freeproc(p);
    80001d56:	8526                	mv	a0,s1
    80001d58:	f2dff0ef          	jal	80001c84 <freeproc>
    release(&p->lock);
    80001d5c:	8526                	mv	a0,s1
    80001d5e:	f63fe0ef          	jal	80000cc0 <release>
    return 0;
    80001d62:	84ca                	mv	s1,s2
    80001d64:	b7d5                	j	80001d48 <allocproc+0x78>
    freeproc(p);
    80001d66:	8526                	mv	a0,s1
    80001d68:	f1dff0ef          	jal	80001c84 <freeproc>
    release(&p->lock);
    80001d6c:	8526                	mv	a0,s1
    80001d6e:	f53fe0ef          	jal	80000cc0 <release>
    return 0;
    80001d72:	84ca                	mv	s1,s2
    80001d74:	bfd1                	j	80001d48 <allocproc+0x78>

0000000080001d76 <userinit>:
{
    80001d76:	1101                	addi	sp,sp,-32
    80001d78:	ec06                	sd	ra,24(sp)
    80001d7a:	e822                	sd	s0,16(sp)
    80001d7c:	e426                	sd	s1,8(sp)
    80001d7e:	1000                	addi	s0,sp,32
  p = allocproc();
    80001d80:	f51ff0ef          	jal	80001cd0 <allocproc>
    80001d84:	84aa                	mv	s1,a0
  initproc = p;
    80001d86:	00006797          	auipc	a5,0x6
    80001d8a:	b4a7b123          	sd	a0,-1214(a5) # 800078c8 <initproc>
  p->cwd = namei("/");
    80001d8e:	00005517          	auipc	a0,0x5
    80001d92:	44250513          	addi	a0,a0,1090 # 800071d0 <etext+0x1d0>
    80001d96:	006020ef          	jal	80003d9c <namei>
    80001d9a:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001d9e:	478d                	li	a5,3
    80001da0:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001da2:	8526                	mv	a0,s1
    80001da4:	f1dfe0ef          	jal	80000cc0 <release>
}
    80001da8:	60e2                	ld	ra,24(sp)
    80001daa:	6442                	ld	s0,16(sp)
    80001dac:	64a2                	ld	s1,8(sp)
    80001dae:	6105                	addi	sp,sp,32
    80001db0:	8082                	ret

0000000080001db2 <growproc>:
{
    80001db2:	1101                	addi	sp,sp,-32
    80001db4:	ec06                	sd	ra,24(sp)
    80001db6:	e822                	sd	s0,16(sp)
    80001db8:	e426                	sd	s1,8(sp)
    80001dba:	e04a                	sd	s2,0(sp)
    80001dbc:	1000                	addi	s0,sp,32
    80001dbe:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001dc0:	cf7ff0ef          	jal	80001ab6 <myproc>
    80001dc4:	892a                	mv	s2,a0
  sz = p->sz;
    80001dc6:	652c                	ld	a1,72(a0)
  if (n > 0) {
    80001dc8:	02905b63          	blez	s1,80001dfe <growproc+0x4c>
    if (sz + n > TRAPFRAME) {
    80001dcc:	00b48633          	add	a2,s1,a1
    80001dd0:	020007b7          	lui	a5,0x2000
    80001dd4:	17fd                	addi	a5,a5,-1 # 1ffffff <_entry-0x7e000001>
    80001dd6:	07b6                	slli	a5,a5,0xd
    80001dd8:	02c7e163          	bltu	a5,a2,80001dfa <growproc+0x48>
    if ((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80001ddc:	4691                	li	a3,4
    80001dde:	6928                	ld	a0,80(a0)
    80001de0:	e6aff0ef          	jal	8000144a <uvmalloc>
    80001de4:	85aa                	mv	a1,a0
    80001de6:	c911                	beqz	a0,80001dfa <growproc+0x48>
  p->sz = sz;
    80001de8:	04b93423          	sd	a1,72(s2)
  return 0;
    80001dec:	4501                	li	a0,0
}
    80001dee:	60e2                	ld	ra,24(sp)
    80001df0:	6442                	ld	s0,16(sp)
    80001df2:	64a2                	ld	s1,8(sp)
    80001df4:	6902                	ld	s2,0(sp)
    80001df6:	6105                	addi	sp,sp,32
    80001df8:	8082                	ret
      return -1;
    80001dfa:	557d                	li	a0,-1
    80001dfc:	bfcd                	j	80001dee <growproc+0x3c>
  } else if (n < 0) {
    80001dfe:	fe04d5e3          	bgez	s1,80001de8 <growproc+0x36>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001e02:	00b48633          	add	a2,s1,a1
    80001e06:	6928                	ld	a0,80(a0)
    80001e08:	dfcff0ef          	jal	80001404 <uvmdealloc>
    80001e0c:	85aa                	mv	a1,a0
    80001e0e:	bfe9                	j	80001de8 <growproc+0x36>

0000000080001e10 <kfork>:
{
    80001e10:	7139                	addi	sp,sp,-64
    80001e12:	fc06                	sd	ra,56(sp)
    80001e14:	f822                	sd	s0,48(sp)
    80001e16:	f426                	sd	s1,40(sp)
    80001e18:	e456                	sd	s5,8(sp)
    80001e1a:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001e1c:	c9bff0ef          	jal	80001ab6 <myproc>
    80001e20:	8aaa                	mv	s5,a0
  if ((np = allocproc()) == 0) {
    80001e22:	eafff0ef          	jal	80001cd0 <allocproc>
    80001e26:	c92d                	beqz	a0,80001e98 <kfork+0x88>
    80001e28:	e852                	sd	s4,16(sp)
    80001e2a:	8a2a                	mv	s4,a0
  if (uvmcopy(p->pagetable, np->pagetable, p->sz) < 0) {
    80001e2c:	048ab603          	ld	a2,72(s5)
    80001e30:	692c                	ld	a1,80(a0)
    80001e32:	050ab503          	ld	a0,80(s5)
    80001e36:	f42ff0ef          	jal	80001578 <uvmcopy>
    80001e3a:	04054863          	bltz	a0,80001e8a <kfork+0x7a>
    80001e3e:	f04a                	sd	s2,32(sp)
    80001e40:	ec4e                	sd	s3,24(sp)
  np->sz = p->sz;
    80001e42:	048ab783          	ld	a5,72(s5)
    80001e46:	04fa3423          	sd	a5,72(s4)
  *(np->trapframe) = *(p->trapframe);
    80001e4a:	058ab683          	ld	a3,88(s5)
    80001e4e:	87b6                	mv	a5,a3
    80001e50:	058a3703          	ld	a4,88(s4)
    80001e54:	12068693          	addi	a3,a3,288
    80001e58:	6388                	ld	a0,0(a5)
    80001e5a:	678c                	ld	a1,8(a5)
    80001e5c:	6b90                	ld	a2,16(a5)
    80001e5e:	e308                	sd	a0,0(a4)
    80001e60:	e70c                	sd	a1,8(a4)
    80001e62:	eb10                	sd	a2,16(a4)
    80001e64:	6f90                	ld	a2,24(a5)
    80001e66:	ef10                	sd	a2,24(a4)
    80001e68:	02078793          	addi	a5,a5,32
    80001e6c:	02070713          	addi	a4,a4,32 # 1020 <_entry-0x7fffefe0>
    80001e70:	fed794e3          	bne	a5,a3,80001e58 <kfork+0x48>
  np->trapframe->a0 = 0;
    80001e74:	058a3783          	ld	a5,88(s4)
    80001e78:	0607b823          	sd	zero,112(a5)
  for (i = 0; i < NOFILE; i++)
    80001e7c:	0d0a8493          	addi	s1,s5,208
    80001e80:	0d0a0913          	addi	s2,s4,208
    80001e84:	150a8993          	addi	s3,s5,336
    80001e88:	a831                	j	80001ea4 <kfork+0x94>
    freeproc(np);
    80001e8a:	8552                	mv	a0,s4
    80001e8c:	df9ff0ef          	jal	80001c84 <freeproc>
    release(&np->lock);
    80001e90:	8552                	mv	a0,s4
    80001e92:	e2ffe0ef          	jal	80000cc0 <release>
    return -1;
    80001e96:	6a42                	ld	s4,16(sp)
    return -1;
    80001e98:	54fd                	li	s1,-1
    80001e9a:	a885                	j	80001f0a <kfork+0xfa>
  for (i = 0; i < NOFILE; i++)
    80001e9c:	04a1                	addi	s1,s1,8
    80001e9e:	0921                	addi	s2,s2,8
    80001ea0:	01348963          	beq	s1,s3,80001eb2 <kfork+0xa2>
    if (p->ofile[i])
    80001ea4:	6088                	ld	a0,0(s1)
    80001ea6:	d97d                	beqz	a0,80001e9c <kfork+0x8c>
      np->ofile[i] = filedup(p->ofile[i]);
    80001ea8:	542020ef          	jal	800043ea <filedup>
    80001eac:	00a93023          	sd	a0,0(s2)
    80001eb0:	b7f5                	j	80001e9c <kfork+0x8c>
  np->cwd = idup(p->cwd);
    80001eb2:	150ab503          	ld	a0,336(s5)
    80001eb6:	61c010ef          	jal	800034d2 <idup>
    80001eba:	14aa3823          	sd	a0,336(s4)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001ebe:	4641                	li	a2,16
    80001ec0:	158a8593          	addi	a1,s5,344
    80001ec4:	158a0513          	addi	a0,s4,344
    80001ec8:	f7bfe0ef          	jal	80000e42 <safestrcpy>
  pid = np->pid;
    80001ecc:	030a2483          	lw	s1,48(s4)
  release(&np->lock);
    80001ed0:	8552                	mv	a0,s4
    80001ed2:	deffe0ef          	jal	80000cc0 <release>
  acquire(&wait_lock);
    80001ed6:	0000e517          	auipc	a0,0xe
    80001eda:	b3250513          	addi	a0,a0,-1230 # 8000fa08 <wait_lock>
    80001ede:	d5ffe0ef          	jal	80000c3c <acquire>
  np->parent = p;
    80001ee2:	035a3c23          	sd	s5,56(s4)
  release(&wait_lock);
    80001ee6:	0000e517          	auipc	a0,0xe
    80001eea:	b2250513          	addi	a0,a0,-1246 # 8000fa08 <wait_lock>
    80001eee:	dd3fe0ef          	jal	80000cc0 <release>
  acquire(&np->lock);
    80001ef2:	8552                	mv	a0,s4
    80001ef4:	d49fe0ef          	jal	80000c3c <acquire>
  np->state = RUNNABLE;
    80001ef8:	478d                	li	a5,3
    80001efa:	00fa2c23          	sw	a5,24(s4)
  release(&np->lock);
    80001efe:	8552                	mv	a0,s4
    80001f00:	dc1fe0ef          	jal	80000cc0 <release>
    80001f04:	7902                	ld	s2,32(sp)
    80001f06:	69e2                	ld	s3,24(sp)
    80001f08:	6a42                	ld	s4,16(sp)
}
    80001f0a:	8526                	mv	a0,s1
    80001f0c:	70e2                	ld	ra,56(sp)
    80001f0e:	7442                	ld	s0,48(sp)
    80001f10:	74a2                	ld	s1,40(sp)
    80001f12:	6aa2                	ld	s5,8(sp)
    80001f14:	6121                	addi	sp,sp,64
    80001f16:	8082                	ret

0000000080001f18 <scheduler>:
{
    80001f18:	711d                	addi	sp,sp,-96
    80001f1a:	ec86                	sd	ra,88(sp)
    80001f1c:	e8a2                	sd	s0,80(sp)
    80001f1e:	e4a6                	sd	s1,72(sp)
    80001f20:	e0ca                	sd	s2,64(sp)
    80001f22:	fc4e                	sd	s3,56(sp)
    80001f24:	f852                	sd	s4,48(sp)
    80001f26:	f456                	sd	s5,40(sp)
    80001f28:	f05a                	sd	s6,32(sp)
    80001f2a:	ec5e                	sd	s7,24(sp)
    80001f2c:	e862                	sd	s8,16(sp)
    80001f2e:	e466                	sd	s9,8(sp)
    80001f30:	1080                	addi	s0,sp,96
    80001f32:	8792                	mv	a5,tp
  int id = r_tp();
    80001f34:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001f36:	00779693          	slli	a3,a5,0x7
    80001f3a:	0000e717          	auipc	a4,0xe
    80001f3e:	ab670713          	addi	a4,a4,-1354 # 8000f9f0 <pid_lock>
    80001f42:	9736                	add	a4,a4,a3
    80001f44:	02073823          	sd	zero,48(a4)
        swtch(&c->context, &p->context);
    80001f48:	0000ea97          	auipc	s5,0xe
    80001f4c:	ae0a8a93          	addi	s5,s5,-1312 # 8000fa28 <cpus+0x8>
    80001f50:	9ab6                	add	s5,s5,a3
        p->state = RUNNING;
    80001f52:	4c11                	li	s8,4
        c->proc = p;
    80001f54:	0000eb17          	auipc	s6,0xe
    80001f58:	a9cb0b13          	addi	s6,s6,-1380 # 8000f9f0 <pid_lock>
    80001f5c:	8a3a                	mv	s4,a4
        found = 1;
    80001f5e:	4b85                	li	s7,1
    80001f60:	a0a9                	j	80001faa <scheduler+0x92>
      release(&p->lock);
    80001f62:	8526                	mv	a0,s1
    80001f64:	d5dfe0ef          	jal	80000cc0 <release>
    for (p = proc; p < &proc[NPROC]; p++) {
    80001f68:	16848493          	addi	s1,s1,360
    80001f6c:	03248b63          	beq	s1,s2,80001fa2 <scheduler+0x8a>
      acquire(&p->lock);
    80001f70:	8526                	mv	a0,s1
    80001f72:	ccbfe0ef          	jal	80000c3c <acquire>
      if (p->state == RUNNABLE) {
    80001f76:	4c9c                	lw	a5,24(s1)
    80001f78:	ff3795e3          	bne	a5,s3,80001f62 <scheduler+0x4a>
        p->state = RUNNING;
    80001f7c:	0184ac23          	sw	s8,24(s1)
        c->proc = p;
    80001f80:	029a3823          	sd	s1,48(s4)
        swtch(&c->context, &p->context);
    80001f84:	06048593          	addi	a1,s1,96
    80001f88:	8556                	mv	a0,s5
    80001f8a:	5e8000ef          	jal	80002572 <swtch>
    80001f8e:	8792                	mv	a5,tp
        mycpu()->intena = 0;
    80001f90:	2781                	sext.w	a5,a5
    80001f92:	079e                	slli	a5,a5,0x7
    80001f94:	97da                	add	a5,a5,s6
    80001f96:	0a07a623          	sw	zero,172(a5)
        c->proc = 0;
    80001f9a:	020a3823          	sd	zero,48(s4)
        found = 1;
    80001f9e:	8cde                	mv	s9,s7
    80001fa0:	b7c9                	j	80001f62 <scheduler+0x4a>
    if (found == 0) {
    80001fa2:	000c9463          	bnez	s9,80001faa <scheduler+0x92>
      asm volatile("wfi");
    80001fa6:	10500073          	wfi
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80001faa:	10016073          	csrsi	sstatus,2
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    80001fae:	10017073          	csrci	sstatus,2
    int found = 0;
    80001fb2:	4c81                	li	s9,0
    for (p = proc; p < &proc[NPROC]; p++) {
    80001fb4:	0000e497          	auipc	s1,0xe
    80001fb8:	e6c48493          	addi	s1,s1,-404 # 8000fe20 <proc>
      if (p->state == RUNNABLE) {
    80001fbc:	498d                	li	s3,3
    for (p = proc; p < &proc[NPROC]; p++) {
    80001fbe:	00014917          	auipc	s2,0x14
    80001fc2:	86290913          	addi	s2,s2,-1950 # 80015820 <tickslock>
    80001fc6:	b76d                	j	80001f70 <scheduler+0x58>

0000000080001fc8 <sched>:
{
    80001fc8:	7179                	addi	sp,sp,-48
    80001fca:	f406                	sd	ra,40(sp)
    80001fcc:	f022                	sd	s0,32(sp)
    80001fce:	ec26                	sd	s1,24(sp)
    80001fd0:	e84a                	sd	s2,16(sp)
    80001fd2:	e44e                	sd	s3,8(sp)
    80001fd4:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80001fd6:	ae1ff0ef          	jal	80001ab6 <myproc>
    80001fda:	84aa                	mv	s1,a0
  if (!holding(&p->lock))
    80001fdc:	bfbfe0ef          	jal	80000bd6 <holding>
    80001fe0:	c92d                	beqz	a0,80002052 <sched+0x8a>
  asm volatile("mv %0, tp" : "=r"(x));
    80001fe2:	8792                	mv	a5,tp
  if (mycpu()->noff != 1)
    80001fe4:	2781                	sext.w	a5,a5
    80001fe6:	079e                	slli	a5,a5,0x7
    80001fe8:	0000e717          	auipc	a4,0xe
    80001fec:	a0870713          	addi	a4,a4,-1528 # 8000f9f0 <pid_lock>
    80001ff0:	97ba                	add	a5,a5,a4
    80001ff2:	0a87a703          	lw	a4,168(a5)
    80001ff6:	4785                	li	a5,1
    80001ff8:	06f71363          	bne	a4,a5,8000205e <sched+0x96>
  if (p->state == RUNNING)
    80001ffc:	4c98                	lw	a4,24(s1)
    80001ffe:	4791                	li	a5,4
    80002000:	06f70563          	beq	a4,a5,8000206a <sched+0xa2>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002004:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80002008:	8b89                	andi	a5,a5,2
  if (intr_get())
    8000200a:	e7b5                	bnez	a5,80002076 <sched+0xae>
  asm volatile("mv %0, tp" : "=r"(x));
    8000200c:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    8000200e:	0000e917          	auipc	s2,0xe
    80002012:	9e290913          	addi	s2,s2,-1566 # 8000f9f0 <pid_lock>
    80002016:	2781                	sext.w	a5,a5
    80002018:	079e                	slli	a5,a5,0x7
    8000201a:	97ca                	add	a5,a5,s2
    8000201c:	0ac7a983          	lw	s3,172(a5)
    80002020:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80002022:	2781                	sext.w	a5,a5
    80002024:	079e                	slli	a5,a5,0x7
    80002026:	0000e597          	auipc	a1,0xe
    8000202a:	a0258593          	addi	a1,a1,-1534 # 8000fa28 <cpus+0x8>
    8000202e:	95be                	add	a1,a1,a5
    80002030:	06048513          	addi	a0,s1,96
    80002034:	53e000ef          	jal	80002572 <swtch>
    80002038:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    8000203a:	2781                	sext.w	a5,a5
    8000203c:	079e                	slli	a5,a5,0x7
    8000203e:	993e                	add	s2,s2,a5
    80002040:	0b392623          	sw	s3,172(s2)
}
    80002044:	70a2                	ld	ra,40(sp)
    80002046:	7402                	ld	s0,32(sp)
    80002048:	64e2                	ld	s1,24(sp)
    8000204a:	6942                	ld	s2,16(sp)
    8000204c:	69a2                	ld	s3,8(sp)
    8000204e:	6145                	addi	sp,sp,48
    80002050:	8082                	ret
    panic("sched p->lock");
    80002052:	00005517          	auipc	a0,0x5
    80002056:	18650513          	addi	a0,a0,390 # 800071d8 <etext+0x1d8>
    8000205a:	feefe0ef          	jal	80000848 <panic>
    panic("sched locks");
    8000205e:	00005517          	auipc	a0,0x5
    80002062:	18a50513          	addi	a0,a0,394 # 800071e8 <etext+0x1e8>
    80002066:	fe2fe0ef          	jal	80000848 <panic>
    panic("sched RUNNING");
    8000206a:	00005517          	auipc	a0,0x5
    8000206e:	18e50513          	addi	a0,a0,398 # 800071f8 <etext+0x1f8>
    80002072:	fd6fe0ef          	jal	80000848 <panic>
    panic("sched interruptible");
    80002076:	00005517          	auipc	a0,0x5
    8000207a:	19250513          	addi	a0,a0,402 # 80007208 <etext+0x208>
    8000207e:	fcafe0ef          	jal	80000848 <panic>

0000000080002082 <yield>:
{
    80002082:	1101                	addi	sp,sp,-32
    80002084:	ec06                	sd	ra,24(sp)
    80002086:	e822                	sd	s0,16(sp)
    80002088:	e426                	sd	s1,8(sp)
    8000208a:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    8000208c:	a2bff0ef          	jal	80001ab6 <myproc>
    80002090:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80002092:	babfe0ef          	jal	80000c3c <acquire>
  p->state = RUNNABLE;
    80002096:	478d                	li	a5,3
    80002098:	cc9c                	sw	a5,24(s1)
  sched();
    8000209a:	f2fff0ef          	jal	80001fc8 <sched>
  release(&p->lock);
    8000209e:	8526                	mv	a0,s1
    800020a0:	c21fe0ef          	jal	80000cc0 <release>
}
    800020a4:	60e2                	ld	ra,24(sp)
    800020a6:	6442                	ld	s0,16(sp)
    800020a8:	64a2                	ld	s1,8(sp)
    800020aa:	6105                	addi	sp,sp,32
    800020ac:	8082                	ret

00000000800020ae <sleep_prepare>:

// Register current process as waiting for wakeups on chan.
void
sleep_prepare(void *chan)
{
    800020ae:	1101                	addi	sp,sp,-32
    800020b0:	ec06                	sd	ra,24(sp)
    800020b2:	e822                	sd	s0,16(sp)
    800020b4:	e426                	sd	s1,8(sp)
    800020b6:	e04a                	sd	s2,0(sp)
    800020b8:	1000                	addi	s0,sp,32
    800020ba:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    800020bc:	9fbff0ef          	jal	80001ab6 <myproc>
    800020c0:	892a                	mv	s2,a0

  acquire(&p->lock);
    800020c2:	b7bfe0ef          	jal	80000c3c <acquire>
  if (chan == 0)
    800020c6:	cc81                	beqz	s1,800020de <sleep_prepare+0x30>
    panic("sleep_prepare: zero chan");
  p->chan = chan;
    800020c8:	02993023          	sd	s1,32(s2)
  release(&p->lock);
    800020cc:	854a                	mv	a0,s2
    800020ce:	bf3fe0ef          	jal	80000cc0 <release>
}
    800020d2:	60e2                	ld	ra,24(sp)
    800020d4:	6442                	ld	s0,16(sp)
    800020d6:	64a2                	ld	s1,8(sp)
    800020d8:	6902                	ld	s2,0(sp)
    800020da:	6105                	addi	sp,sp,32
    800020dc:	8082                	ret
    panic("sleep_prepare: zero chan");
    800020de:	00005517          	auipc	a0,0x5
    800020e2:	14250513          	addi	a0,a0,322 # 80007220 <etext+0x220>
    800020e6:	f62fe0ef          	jal	80000848 <panic>

00000000800020ea <sleep>:
// Put the thread to sleep.  Assumes sleep_prepare() was called before.
// If the channel registered by sleep_prepare() has been woken up in
// the meantime, do not go to sleep, and instead return immediately.
void
sleep(void)
{
    800020ea:	1101                	addi	sp,sp,-32
    800020ec:	ec06                	sd	ra,24(sp)
    800020ee:	e822                	sd	s0,16(sp)
    800020f0:	e426                	sd	s1,8(sp)
    800020f2:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    800020f4:	9c3ff0ef          	jal	80001ab6 <myproc>
    800020f8:	84aa                	mv	s1,a0

  acquire(&p->lock);
    800020fa:	b43fe0ef          	jal	80000c3c <acquire>
  if (p->chan != 0) {
    800020fe:	709c                	ld	a5,32(s1)
    80002100:	c789                	beqz	a5,8000210a <sleep+0x20>
    p->state = SLEEPING;
    80002102:	4789                	li	a5,2
    80002104:	cc9c                	sw	a5,24(s1)
    sched();
    80002106:	ec3ff0ef          	jal	80001fc8 <sched>
  }
  release(&p->lock);
    8000210a:	8526                	mv	a0,s1
    8000210c:	bb5fe0ef          	jal	80000cc0 <release>
}
    80002110:	60e2                	ld	ra,24(sp)
    80002112:	6442                	ld	s0,16(sp)
    80002114:	64a2                	ld	s1,8(sp)
    80002116:	6105                	addi	sp,sp,32
    80002118:	8082                	ret

000000008000211a <wakeup>:

// Wake up all processes sleeping on channel chan.
void
wakeup(void *chan)
{
    8000211a:	7139                	addi	sp,sp,-64
    8000211c:	fc06                	sd	ra,56(sp)
    8000211e:	f822                	sd	s0,48(sp)
    80002120:	f426                	sd	s1,40(sp)
    80002122:	f04a                	sd	s2,32(sp)
    80002124:	ec4e                	sd	s3,24(sp)
    80002126:	e852                	sd	s4,16(sp)
    80002128:	e456                	sd	s5,8(sp)
    8000212a:	0080                	addi	s0,sp,64
    8000212c:	892a                	mv	s2,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    8000212e:	0000e497          	auipc	s1,0xe
    80002132:	cf248493          	addi	s1,s1,-782 # 8000fe20 <proc>
      // signal that the wakeup happened by clearing p->chan.
      p->chan = 0;

      // If this waiting process has gotten so far as to actually
      // go to sleep, also set it back to RUNNING.
      if (p->state == SLEEPING) {
    80002136:	4a09                	li	s4,2
        p->state = RUNNABLE;
    80002138:	4a8d                	li	s5,3
  for (p = proc; p < &proc[NPROC]; p++) {
    8000213a:	00013997          	auipc	s3,0x13
    8000213e:	6e698993          	addi	s3,s3,1766 # 80015820 <tickslock>
    80002142:	a801                	j	80002152 <wakeup+0x38>
      }
    }
    release(&p->lock);
    80002144:	8526                	mv	a0,s1
    80002146:	b7bfe0ef          	jal	80000cc0 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    8000214a:	16848493          	addi	s1,s1,360
    8000214e:	03348063          	beq	s1,s3,8000216e <wakeup+0x54>
    acquire(&p->lock);
    80002152:	8526                	mv	a0,s1
    80002154:	ae9fe0ef          	jal	80000c3c <acquire>
    if (p->chan == chan) {
    80002158:	709c                	ld	a5,32(s1)
    8000215a:	ff2795e3          	bne	a5,s2,80002144 <wakeup+0x2a>
      p->chan = 0;
    8000215e:	0204b023          	sd	zero,32(s1)
      if (p->state == SLEEPING) {
    80002162:	4c9c                	lw	a5,24(s1)
    80002164:	ff4790e3          	bne	a5,s4,80002144 <wakeup+0x2a>
        p->state = RUNNABLE;
    80002168:	0154ac23          	sw	s5,24(s1)
    8000216c:	bfe1                	j	80002144 <wakeup+0x2a>
  }
}
    8000216e:	70e2                	ld	ra,56(sp)
    80002170:	7442                	ld	s0,48(sp)
    80002172:	74a2                	ld	s1,40(sp)
    80002174:	7902                	ld	s2,32(sp)
    80002176:	69e2                	ld	s3,24(sp)
    80002178:	6a42                	ld	s4,16(sp)
    8000217a:	6aa2                	ld	s5,8(sp)
    8000217c:	6121                	addi	sp,sp,64
    8000217e:	8082                	ret

0000000080002180 <reparent>:
{
    80002180:	7179                	addi	sp,sp,-48
    80002182:	f406                	sd	ra,40(sp)
    80002184:	f022                	sd	s0,32(sp)
    80002186:	ec26                	sd	s1,24(sp)
    80002188:	e84a                	sd	s2,16(sp)
    8000218a:	e44e                	sd	s3,8(sp)
    8000218c:	e052                	sd	s4,0(sp)
    8000218e:	1800                	addi	s0,sp,48
    80002190:	892a                	mv	s2,a0
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    80002192:	0000e497          	auipc	s1,0xe
    80002196:	c8e48493          	addi	s1,s1,-882 # 8000fe20 <proc>
      pp->parent = initproc;
    8000219a:	00005a17          	auipc	s4,0x5
    8000219e:	72ea0a13          	addi	s4,s4,1838 # 800078c8 <initproc>
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    800021a2:	00013997          	auipc	s3,0x13
    800021a6:	67e98993          	addi	s3,s3,1662 # 80015820 <tickslock>
    800021aa:	a029                	j	800021b4 <reparent+0x34>
    800021ac:	16848493          	addi	s1,s1,360
    800021b0:	01348b63          	beq	s1,s3,800021c6 <reparent+0x46>
    if (pp->parent == p) {
    800021b4:	7c9c                	ld	a5,56(s1)
    800021b6:	ff279be3          	bne	a5,s2,800021ac <reparent+0x2c>
      pp->parent = initproc;
    800021ba:	000a3503          	ld	a0,0(s4)
    800021be:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    800021c0:	f5bff0ef          	jal	8000211a <wakeup>
    800021c4:	b7e5                	j	800021ac <reparent+0x2c>
}
    800021c6:	70a2                	ld	ra,40(sp)
    800021c8:	7402                	ld	s0,32(sp)
    800021ca:	64e2                	ld	s1,24(sp)
    800021cc:	6942                	ld	s2,16(sp)
    800021ce:	69a2                	ld	s3,8(sp)
    800021d0:	6a02                	ld	s4,0(sp)
    800021d2:	6145                	addi	sp,sp,48
    800021d4:	8082                	ret

00000000800021d6 <kexit>:
{
    800021d6:	7179                	addi	sp,sp,-48
    800021d8:	f406                	sd	ra,40(sp)
    800021da:	f022                	sd	s0,32(sp)
    800021dc:	ec26                	sd	s1,24(sp)
    800021de:	e84a                	sd	s2,16(sp)
    800021e0:	e44e                	sd	s3,8(sp)
    800021e2:	e052                	sd	s4,0(sp)
    800021e4:	1800                	addi	s0,sp,48
    800021e6:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    800021e8:	8cfff0ef          	jal	80001ab6 <myproc>
    800021ec:	89aa                	mv	s3,a0
  if (p == initproc)
    800021ee:	00005797          	auipc	a5,0x5
    800021f2:	6da7b783          	ld	a5,1754(a5) # 800078c8 <initproc>
    800021f6:	0d050493          	addi	s1,a0,208
    800021fa:	15050913          	addi	s2,a0,336
    800021fe:	00a79b63          	bne	a5,a0,80002214 <kexit+0x3e>
    panic("init exiting");
    80002202:	00005517          	auipc	a0,0x5
    80002206:	03e50513          	addi	a0,a0,62 # 80007240 <etext+0x240>
    8000220a:	e3efe0ef          	jal	80000848 <panic>
  for (int fd = 0; fd < NOFILE; fd++) {
    8000220e:	04a1                	addi	s1,s1,8
    80002210:	01248963          	beq	s1,s2,80002222 <kexit+0x4c>
    if (p->ofile[fd]) {
    80002214:	6088                	ld	a0,0(s1)
    80002216:	dd65                	beqz	a0,8000220e <kexit+0x38>
      fileclose(f);
    80002218:	218020ef          	jal	80004430 <fileclose>
      p->ofile[fd] = 0;
    8000221c:	0004b023          	sd	zero,0(s1)
    80002220:	b7fd                	j	8000220e <kexit+0x38>
  begin_op();
    80002222:	559010ef          	jal	80003f7a <begin_op>
  iput(p->cwd);
    80002226:	1509b503          	ld	a0,336(s3)
    8000222a:	460010ef          	jal	8000368a <iput>
  end_op();
    8000222e:	5d9010ef          	jal	80004006 <end_op>
  p->cwd = 0;
    80002232:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    80002236:	0000d517          	auipc	a0,0xd
    8000223a:	7d250513          	addi	a0,a0,2002 # 8000fa08 <wait_lock>
    8000223e:	9fffe0ef          	jal	80000c3c <acquire>
  reparent(p);
    80002242:	854e                	mv	a0,s3
    80002244:	f3dff0ef          	jal	80002180 <reparent>
  wakeup(p->parent);
    80002248:	0389b503          	ld	a0,56(s3)
    8000224c:	ecfff0ef          	jal	8000211a <wakeup>
  acquire(&p->lock);
    80002250:	854e                	mv	a0,s3
    80002252:	9ebfe0ef          	jal	80000c3c <acquire>
  p->xstate = status;
    80002256:	0349a623          	sw	s4,44(s3)
  p->state = ZOMBIE;
    8000225a:	4795                	li	a5,5
    8000225c:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    80002260:	0000d517          	auipc	a0,0xd
    80002264:	7a850513          	addi	a0,a0,1960 # 8000fa08 <wait_lock>
    80002268:	a59fe0ef          	jal	80000cc0 <release>
  sched();
    8000226c:	d5dff0ef          	jal	80001fc8 <sched>
  panic("zombie exit");
    80002270:	00005517          	auipc	a0,0x5
    80002274:	fe050513          	addi	a0,a0,-32 # 80007250 <etext+0x250>
    80002278:	dd0fe0ef          	jal	80000848 <panic>

000000008000227c <kkill>:
// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kkill(int pid)
{
    8000227c:	7179                	addi	sp,sp,-48
    8000227e:	f406                	sd	ra,40(sp)
    80002280:	f022                	sd	s0,32(sp)
    80002282:	ec26                	sd	s1,24(sp)
    80002284:	e84a                	sd	s2,16(sp)
    80002286:	e44e                	sd	s3,8(sp)
    80002288:	1800                	addi	s0,sp,48
    8000228a:	892a                	mv	s2,a0
  struct proc *p;

  if (pid == 0)
    return -1;

  for (p = proc; p < &proc[NPROC]; p++) {
    8000228c:	0000e497          	auipc	s1,0xe
    80002290:	b9448493          	addi	s1,s1,-1132 # 8000fe20 <proc>
    80002294:	00013997          	auipc	s3,0x13
    80002298:	58c98993          	addi	s3,s3,1420 # 80015820 <tickslock>
  if (pid == 0)
    8000229c:	cd11                	beqz	a0,800022b8 <kkill+0x3c>
    acquire(&p->lock);
    8000229e:	8526                	mv	a0,s1
    800022a0:	99dfe0ef          	jal	80000c3c <acquire>
    if (p->pid == pid) {
    800022a4:	589c                	lw	a5,48(s1)
    800022a6:	01278b63          	beq	a5,s2,800022bc <kkill+0x40>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    800022aa:	8526                	mv	a0,s1
    800022ac:	a15fe0ef          	jal	80000cc0 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    800022b0:	16848493          	addi	s1,s1,360
    800022b4:	ff3495e3          	bne	s1,s3,8000229e <kkill+0x22>
    return -1;
    800022b8:	557d                	li	a0,-1
    800022ba:	a819                	j	800022d0 <kkill+0x54>
      p->killed = 1;
    800022bc:	4785                	li	a5,1
    800022be:	d49c                	sw	a5,40(s1)
      if (p->state == SLEEPING) {
    800022c0:	4c98                	lw	a4,24(s1)
    800022c2:	4789                	li	a5,2
    800022c4:	00f70d63          	beq	a4,a5,800022de <kkill+0x62>
      release(&p->lock);
    800022c8:	8526                	mv	a0,s1
    800022ca:	9f7fe0ef          	jal	80000cc0 <release>
      return 0;
    800022ce:	4501                	li	a0,0
  }
  return -1;
}
    800022d0:	70a2                	ld	ra,40(sp)
    800022d2:	7402                	ld	s0,32(sp)
    800022d4:	64e2                	ld	s1,24(sp)
    800022d6:	6942                	ld	s2,16(sp)
    800022d8:	69a2                	ld	s3,8(sp)
    800022da:	6145                	addi	sp,sp,48
    800022dc:	8082                	ret
        p->state = RUNNABLE;
    800022de:	478d                	li	a5,3
    800022e0:	cc9c                	sw	a5,24(s1)
    800022e2:	b7dd                	j	800022c8 <kkill+0x4c>

00000000800022e4 <setkilled>:

void
setkilled(struct proc *p)
{
    800022e4:	1101                	addi	sp,sp,-32
    800022e6:	ec06                	sd	ra,24(sp)
    800022e8:	e822                	sd	s0,16(sp)
    800022ea:	e426                	sd	s1,8(sp)
    800022ec:	1000                	addi	s0,sp,32
    800022ee:	84aa                	mv	s1,a0
  acquire(&p->lock);
    800022f0:	94dfe0ef          	jal	80000c3c <acquire>
  p->killed = 1;
    800022f4:	4785                	li	a5,1
    800022f6:	d49c                	sw	a5,40(s1)
  release(&p->lock);
    800022f8:	8526                	mv	a0,s1
    800022fa:	9c7fe0ef          	jal	80000cc0 <release>
}
    800022fe:	60e2                	ld	ra,24(sp)
    80002300:	6442                	ld	s0,16(sp)
    80002302:	64a2                	ld	s1,8(sp)
    80002304:	6105                	addi	sp,sp,32
    80002306:	8082                	ret

0000000080002308 <killed>:

int
killed(struct proc *p)
{
    80002308:	1101                	addi	sp,sp,-32
    8000230a:	ec06                	sd	ra,24(sp)
    8000230c:	e822                	sd	s0,16(sp)
    8000230e:	e426                	sd	s1,8(sp)
    80002310:	e04a                	sd	s2,0(sp)
    80002312:	1000                	addi	s0,sp,32
    80002314:	84aa                	mv	s1,a0
  int k;

  acquire(&p->lock);
    80002316:	927fe0ef          	jal	80000c3c <acquire>
  k = p->killed;
    8000231a:	549c                	lw	a5,40(s1)
    8000231c:	893e                	mv	s2,a5
  release(&p->lock);
    8000231e:	8526                	mv	a0,s1
    80002320:	9a1fe0ef          	jal	80000cc0 <release>
  return k;
}
    80002324:	854a                	mv	a0,s2
    80002326:	60e2                	ld	ra,24(sp)
    80002328:	6442                	ld	s0,16(sp)
    8000232a:	64a2                	ld	s1,8(sp)
    8000232c:	6902                	ld	s2,0(sp)
    8000232e:	6105                	addi	sp,sp,32
    80002330:	8082                	ret

0000000080002332 <kwait>:
{
    80002332:	715d                	addi	sp,sp,-80
    80002334:	e486                	sd	ra,72(sp)
    80002336:	e0a2                	sd	s0,64(sp)
    80002338:	fc26                	sd	s1,56(sp)
    8000233a:	f84a                	sd	s2,48(sp)
    8000233c:	f44e                	sd	s3,40(sp)
    8000233e:	f052                	sd	s4,32(sp)
    80002340:	ec56                	sd	s5,24(sp)
    80002342:	e85a                	sd	s6,16(sp)
    80002344:	e45e                	sd	s7,8(sp)
    80002346:	0880                	addi	s0,sp,80
    80002348:	8baa                	mv	s7,a0
  struct proc *p = myproc();
    8000234a:	f6cff0ef          	jal	80001ab6 <myproc>
    8000234e:	892a                	mv	s2,a0
  acquire(&wait_lock);
    80002350:	0000d517          	auipc	a0,0xd
    80002354:	6b850513          	addi	a0,a0,1720 # 8000fa08 <wait_lock>
    80002358:	8e5fe0ef          	jal	80000c3c <acquire>
        if (pp->state == ZOMBIE) {
    8000235c:	4a15                	li	s4,5
        havekids = 1;
    8000235e:	4a85                	li	s5,1
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    80002360:	00013997          	auipc	s3,0x13
    80002364:	4c098993          	addi	s3,s3,1216 # 80015820 <tickslock>
    release(&wait_lock);
    80002368:	0000db17          	auipc	s6,0xd
    8000236c:	6a0b0b13          	addi	s6,s6,1696 # 8000fa08 <wait_lock>
    80002370:	a07d                	j	8000241e <kwait+0xec>
          pid = pp->pid;
    80002372:	0304a983          	lw	s3,48(s1)
          if (addr != 0 &&
    80002376:	000b8e63          	beqz	s7,80002392 <kwait+0x60>
              copyout(p->pagetable, p->sz, addr, (char *)&pp->xstate,
    8000237a:	4711                	li	a4,4
    8000237c:	02c48693          	addi	a3,s1,44
    80002380:	865e                	mv	a2,s7
    80002382:	04893583          	ld	a1,72(s2)
    80002386:	05093503          	ld	a0,80(s2)
    8000238a:	b46ff0ef          	jal	800016d0 <copyout>
          if (addr != 0 &&
    8000238e:	02054c63          	bltz	a0,800023c6 <kwait+0x94>
          pp->parent = 0;
    80002392:	0204bc23          	sd	zero,56(s1)
          freeproc(pp);
    80002396:	8526                	mv	a0,s1
    80002398:	8edff0ef          	jal	80001c84 <freeproc>
          release(&pp->lock);
    8000239c:	8526                	mv	a0,s1
    8000239e:	923fe0ef          	jal	80000cc0 <release>
          release(&wait_lock);
    800023a2:	0000d517          	auipc	a0,0xd
    800023a6:	66650513          	addi	a0,a0,1638 # 8000fa08 <wait_lock>
    800023aa:	917fe0ef          	jal	80000cc0 <release>
}
    800023ae:	854e                	mv	a0,s3
    800023b0:	60a6                	ld	ra,72(sp)
    800023b2:	6406                	ld	s0,64(sp)
    800023b4:	74e2                	ld	s1,56(sp)
    800023b6:	7942                	ld	s2,48(sp)
    800023b8:	79a2                	ld	s3,40(sp)
    800023ba:	7a02                	ld	s4,32(sp)
    800023bc:	6ae2                	ld	s5,24(sp)
    800023be:	6b42                	ld	s6,16(sp)
    800023c0:	6ba2                	ld	s7,8(sp)
    800023c2:	6161                	addi	sp,sp,80
    800023c4:	8082                	ret
            release(&pp->lock);
    800023c6:	8526                	mv	a0,s1
    800023c8:	8f9fe0ef          	jal	80000cc0 <release>
            release(&wait_lock);
    800023cc:	0000d517          	auipc	a0,0xd
    800023d0:	63c50513          	addi	a0,a0,1596 # 8000fa08 <wait_lock>
    800023d4:	8edfe0ef          	jal	80000cc0 <release>
            return -1;
    800023d8:	a8b9                	j	80002436 <kwait+0x104>
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    800023da:	16848493          	addi	s1,s1,360
    800023de:	03348063          	beq	s1,s3,800023fe <kwait+0xcc>
      if (pp->parent == p) {
    800023e2:	7c9c                	ld	a5,56(s1)
    800023e4:	ff279be3          	bne	a5,s2,800023da <kwait+0xa8>
        acquire(&pp->lock);
    800023e8:	8526                	mv	a0,s1
    800023ea:	853fe0ef          	jal	80000c3c <acquire>
        if (pp->state == ZOMBIE) {
    800023ee:	4c9c                	lw	a5,24(s1)
    800023f0:	f94781e3          	beq	a5,s4,80002372 <kwait+0x40>
        release(&pp->lock);
    800023f4:	8526                	mv	a0,s1
    800023f6:	8cbfe0ef          	jal	80000cc0 <release>
        havekids = 1;
    800023fa:	8756                	mv	a4,s5
    800023fc:	bff9                	j	800023da <kwait+0xa8>
    if (!havekids || killed(p)) {
    800023fe:	c715                	beqz	a4,8000242a <kwait+0xf8>
    80002400:	854a                	mv	a0,s2
    80002402:	f07ff0ef          	jal	80002308 <killed>
    80002406:	e115                	bnez	a0,8000242a <kwait+0xf8>
    sleep_prepare(p); //DOC: wait-sleep
    80002408:	854a                	mv	a0,s2
    8000240a:	ca5ff0ef          	jal	800020ae <sleep_prepare>
    release(&wait_lock);
    8000240e:	855a                	mv	a0,s6
    80002410:	8b1fe0ef          	jal	80000cc0 <release>
    sleep();
    80002414:	cd7ff0ef          	jal	800020ea <sleep>
    acquire(&wait_lock);
    80002418:	855a                	mv	a0,s6
    8000241a:	823fe0ef          	jal	80000c3c <acquire>
    havekids = 0;
    8000241e:	4701                	li	a4,0
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    80002420:	0000e497          	auipc	s1,0xe
    80002424:	a0048493          	addi	s1,s1,-1536 # 8000fe20 <proc>
    80002428:	bf6d                	j	800023e2 <kwait+0xb0>
      release(&wait_lock);
    8000242a:	0000d517          	auipc	a0,0xd
    8000242e:	5de50513          	addi	a0,a0,1502 # 8000fa08 <wait_lock>
    80002432:	88ffe0ef          	jal	80000cc0 <release>
            return -1;
    80002436:	59fd                	li	s3,-1
    80002438:	bf9d                	j	800023ae <kwait+0x7c>

000000008000243a <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    8000243a:	7179                	addi	sp,sp,-48
    8000243c:	f406                	sd	ra,40(sp)
    8000243e:	f022                	sd	s0,32(sp)
    80002440:	ec26                	sd	s1,24(sp)
    80002442:	e84a                	sd	s2,16(sp)
    80002444:	e44e                	sd	s3,8(sp)
    80002446:	e052                	sd	s4,0(sp)
    80002448:	1800                	addi	s0,sp,48
    8000244a:	84aa                	mv	s1,a0
    8000244c:	8a2e                	mv	s4,a1
    8000244e:	89b2                	mv	s3,a2
    80002450:	8936                	mv	s2,a3
  struct proc *p = myproc();
    80002452:	e64ff0ef          	jal	80001ab6 <myproc>
  if (user_dst) {
    80002456:	c085                	beqz	s1,80002476 <either_copyout+0x3c>
    return copyout(p->pagetable, p->sz, dst, src, len);
    80002458:	874a                	mv	a4,s2
    8000245a:	86ce                	mv	a3,s3
    8000245c:	8652                	mv	a2,s4
    8000245e:	652c                	ld	a1,72(a0)
    80002460:	6928                	ld	a0,80(a0)
    80002462:	a6eff0ef          	jal	800016d0 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    80002466:	70a2                	ld	ra,40(sp)
    80002468:	7402                	ld	s0,32(sp)
    8000246a:	64e2                	ld	s1,24(sp)
    8000246c:	6942                	ld	s2,16(sp)
    8000246e:	69a2                	ld	s3,8(sp)
    80002470:	6a02                	ld	s4,0(sp)
    80002472:	6145                	addi	sp,sp,48
    80002474:	8082                	ret
    memmove((char *)dst, src, len);
    80002476:	0009061b          	sext.w	a2,s2
    8000247a:	85ce                	mv	a1,s3
    8000247c:	8552                	mv	a0,s4
    8000247e:	8d7fe0ef          	jal	80000d54 <memmove>
    return 0;
    80002482:	8526                	mv	a0,s1
    80002484:	b7cd                	j	80002466 <either_copyout+0x2c>

0000000080002486 <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    80002486:	7179                	addi	sp,sp,-48
    80002488:	f406                	sd	ra,40(sp)
    8000248a:	f022                	sd	s0,32(sp)
    8000248c:	ec26                	sd	s1,24(sp)
    8000248e:	e84a                	sd	s2,16(sp)
    80002490:	e44e                	sd	s3,8(sp)
    80002492:	e052                	sd	s4,0(sp)
    80002494:	1800                	addi	s0,sp,48
    80002496:	8a2a                	mv	s4,a0
    80002498:	84ae                	mv	s1,a1
    8000249a:	89b2                	mv	s3,a2
    8000249c:	8936                	mv	s2,a3
  struct proc *p = myproc();
    8000249e:	e18ff0ef          	jal	80001ab6 <myproc>
  if (user_src) {
    800024a2:	c085                	beqz	s1,800024c2 <either_copyin+0x3c>
    return copyin(p->pagetable, p->sz, dst, src, len);
    800024a4:	874a                	mv	a4,s2
    800024a6:	86ce                	mv	a3,s3
    800024a8:	8652                	mv	a2,s4
    800024aa:	652c                	ld	a1,72(a0)
    800024ac:	6928                	ld	a0,80(a0)
    800024ae:	ae2ff0ef          	jal	80001790 <copyin>
  } else {
    memmove(dst, (char *)src, len);
    return 0;
  }
}
    800024b2:	70a2                	ld	ra,40(sp)
    800024b4:	7402                	ld	s0,32(sp)
    800024b6:	64e2                	ld	s1,24(sp)
    800024b8:	6942                	ld	s2,16(sp)
    800024ba:	69a2                	ld	s3,8(sp)
    800024bc:	6a02                	ld	s4,0(sp)
    800024be:	6145                	addi	sp,sp,48
    800024c0:	8082                	ret
    memmove(dst, (char *)src, len);
    800024c2:	0009061b          	sext.w	a2,s2
    800024c6:	85ce                	mv	a1,s3
    800024c8:	8552                	mv	a0,s4
    800024ca:	88bfe0ef          	jal	80000d54 <memmove>
    return 0;
    800024ce:	8526                	mv	a0,s1
    800024d0:	b7cd                	j	800024b2 <either_copyin+0x2c>

00000000800024d2 <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    800024d2:	715d                	addi	sp,sp,-80
    800024d4:	e486                	sd	ra,72(sp)
    800024d6:	e0a2                	sd	s0,64(sp)
    800024d8:	fc26                	sd	s1,56(sp)
    800024da:	f84a                	sd	s2,48(sp)
    800024dc:	f44e                	sd	s3,40(sp)
    800024de:	f052                	sd	s4,32(sp)
    800024e0:	ec56                	sd	s5,24(sp)
    800024e2:	e85a                	sd	s6,16(sp)
    800024e4:	e45e                	sd	s7,8(sp)
    800024e6:	0880                	addi	s0,sp,80
    // clang-format on
  };
  struct proc *p;
  char *state;

  printk("\n");
    800024e8:	00005517          	auipc	a0,0x5
    800024ec:	b9050513          	addi	a0,a0,-1136 # 80007078 <etext+0x78>
    800024f0:	820fe0ef          	jal	80000510 <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    800024f4:	0000e497          	auipc	s1,0xe
    800024f8:	a8448493          	addi	s1,s1,-1404 # 8000ff78 <proc+0x158>
    800024fc:	00013917          	auipc	s2,0x13
    80002500:	47c90913          	addi	s2,s2,1148 # 80015978 <bcache+0x140>
    if (p->state == UNUSED)
      continue;
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002504:	4b15                	li	s6,5
      state = states[p->state];
    else
      state = "???";
    80002506:	00005a97          	auipc	s5,0x5
    8000250a:	d5aa8a93          	addi	s5,s5,-678 # 80007260 <etext+0x260>
    printk("%d %s %s", p->pid, state, p->name);
    8000250e:	00005a17          	auipc	s4,0x5
    80002512:	d5aa0a13          	addi	s4,s4,-678 # 80007268 <etext+0x268>
    printk("\n");
    80002516:	00005997          	auipc	s3,0x5
    8000251a:	b6298993          	addi	s3,s3,-1182 # 80007078 <etext+0x78>
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    8000251e:	00005b97          	auipc	s7,0x5
    80002522:	26ab8b93          	addi	s7,s7,618 # 80007788 <states.0>
    80002526:	a829                	j	80002540 <procdump+0x6e>
    printk("%d %s %s", p->pid, state, p->name);
    80002528:	ed86a583          	lw	a1,-296(a3)
    8000252c:	8552                	mv	a0,s4
    8000252e:	fe3fd0ef          	jal	80000510 <printk>
    printk("\n");
    80002532:	854e                	mv	a0,s3
    80002534:	fddfd0ef          	jal	80000510 <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002538:	16848493          	addi	s1,s1,360
    8000253c:	03248063          	beq	s1,s2,8000255c <procdump+0x8a>
    if (p->state == UNUSED)
    80002540:	86a6                	mv	a3,s1
    80002542:	ec04a783          	lw	a5,-320(s1)
    80002546:	dbed                	beqz	a5,80002538 <procdump+0x66>
      state = "???";
    80002548:	8656                	mv	a2,s5
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    8000254a:	fcfb6fe3          	bltu	s6,a5,80002528 <procdump+0x56>
    8000254e:	02079713          	slli	a4,a5,0x20
    80002552:	01d75793          	srli	a5,a4,0x1d
    80002556:	97de                	add	a5,a5,s7
    80002558:	6390                	ld	a2,0(a5)
      state = states[p->state];
    8000255a:	b7f9                	j	80002528 <procdump+0x56>
  }
}
    8000255c:	60a6                	ld	ra,72(sp)
    8000255e:	6406                	ld	s0,64(sp)
    80002560:	74e2                	ld	s1,56(sp)
    80002562:	7942                	ld	s2,48(sp)
    80002564:	79a2                	ld	s3,40(sp)
    80002566:	7a02                	ld	s4,32(sp)
    80002568:	6ae2                	ld	s5,24(sp)
    8000256a:	6b42                	ld	s6,16(sp)
    8000256c:	6ba2                	ld	s7,8(sp)
    8000256e:	6161                	addi	sp,sp,80
    80002570:	8082                	ret

0000000080002572 <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    80002572:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    80002576:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    8000257a:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    8000257c:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    8000257e:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    80002582:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    80002586:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    8000258a:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    8000258e:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    80002592:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    80002596:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    8000259a:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    8000259e:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    800025a2:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    800025a6:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    800025aa:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    800025ae:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    800025b0:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    800025b2:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    800025b6:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    800025ba:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    800025be:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    800025c2:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    800025c6:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    800025ca:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    800025ce:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    800025d2:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    800025d6:	0685bd83          	ld	s11,104(a1)
        
        ret
    800025da:	8082                	ret

00000000800025dc <trapinit>:

extern int devintr();

void
trapinit(void)
{
    800025dc:	1141                	addi	sp,sp,-16
    800025de:	e406                	sd	ra,8(sp)
    800025e0:	e022                	sd	s0,0(sp)
    800025e2:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    800025e4:	00005597          	auipc	a1,0x5
    800025e8:	cc458593          	addi	a1,a1,-828 # 800072a8 <etext+0x2a8>
    800025ec:	00013517          	auipc	a0,0x13
    800025f0:	23450513          	addi	a0,a0,564 # 80015820 <tickslock>
    800025f4:	dc8fe0ef          	jal	80000bbc <initlock>
}
    800025f8:	60a2                	ld	ra,8(sp)
    800025fa:	6402                	ld	s0,0(sp)
    800025fc:	0141                	addi	sp,sp,16
    800025fe:	8082                	ret

0000000080002600 <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    80002600:	1141                	addi	sp,sp,-16
    80002602:	e406                	sd	ra,8(sp)
    80002604:	e022                	sd	s0,0(sp)
    80002606:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r"(x));
    80002608:	00003797          	auipc	a5,0x3
    8000260c:	1f878793          	addi	a5,a5,504 # 80005800 <kernelvec>
    80002610:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    80002614:	60a2                	ld	ra,8(sp)
    80002616:	6402                	ld	s0,0(sp)
    80002618:	0141                	addi	sp,sp,16
    8000261a:	8082                	ret

000000008000261c <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    8000261c:	1141                	addi	sp,sp,-16
    8000261e:	e406                	sd	ra,8(sp)
    80002620:	e022                	sd	s0,0(sp)
    80002622:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    80002624:	c92ff0ef          	jal	80001ab6 <myproc>
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    80002628:	10017073          	csrci	sstatus,2
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    8000262c:	04000737          	lui	a4,0x4000
    80002630:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80002632:	0732                	slli	a4,a4,0xc
    80002634:	00004797          	auipc	a5,0x4
    80002638:	9cc78793          	addi	a5,a5,-1588 # 80006000 <_trampoline>
    8000263c:	00004697          	auipc	a3,0x4
    80002640:	9c468693          	addi	a3,a3,-1596 # 80006000 <_trampoline>
    80002644:	8f95                	sub	a5,a5,a3
    80002646:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r"(x));
    80002648:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    8000264c:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, satp" : "=r"(x));
    8000264e:	18002773          	csrr	a4,satp
    80002652:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    80002654:	6d38                	ld	a4,88(a0)
    80002656:	613c                	ld	a5,64(a0)
    80002658:	6685                	lui	a3,0x1
    8000265a:	97b6                	add	a5,a5,a3
    8000265c:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    8000265e:	6d3c                	ld	a5,88(a0)
    80002660:	00000717          	auipc	a4,0x0
    80002664:	0f470713          	addi	a4,a4,244 # 80002754 <usertrap>
    80002668:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp(); // hartid for cpuid()
    8000266a:	6d3c                	ld	a5,88(a0)
  asm volatile("mv %0, tp" : "=r"(x));
    8000266c:	8712                	mv	a4,tp
    8000266e:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002670:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.

  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    80002674:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    80002678:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r"(x));
    8000267c:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    80002680:	6d3c                	ld	a5,88(a0)
  asm volatile("csrw sepc, %0" : : "r"(x));
    80002682:	6f9c                	ld	a5,24(a5)
    80002684:	14179073          	csrw	sepc,a5
}
    80002688:	60a2                	ld	ra,8(sp)
    8000268a:	6402                	ld	s0,0(sp)
    8000268c:	0141                	addi	sp,sp,16
    8000268e:	8082                	ret

0000000080002690 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    80002690:	1141                	addi	sp,sp,-16
    80002692:	e406                	sd	ra,8(sp)
    80002694:	e022                	sd	s0,0(sp)
    80002696:	0800                	addi	s0,sp,16
  if (cpuid() == 0) {
    80002698:	beaff0ef          	jal	80001a82 <cpuid>
    8000269c:	cd11                	beqz	a0,800026b8 <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r"(x));
    8000269e:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    800026a2:	000f4737          	lui	a4,0xf4
    800026a6:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    800026aa:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r"(x));
    800026ac:	14d79073          	csrw	stimecmp,a5
}
    800026b0:	60a2                	ld	ra,8(sp)
    800026b2:	6402                	ld	s0,0(sp)
    800026b4:	0141                	addi	sp,sp,16
    800026b6:	8082                	ret
    acquire(&tickslock);
    800026b8:	00013517          	auipc	a0,0x13
    800026bc:	16850513          	addi	a0,a0,360 # 80015820 <tickslock>
    800026c0:	d7cfe0ef          	jal	80000c3c <acquire>
    ticks++;
    800026c4:	00005717          	auipc	a4,0x5
    800026c8:	20c70713          	addi	a4,a4,524 # 800078d0 <ticks>
    800026cc:	431c                	lw	a5,0(a4)
    800026ce:	2785                	addiw	a5,a5,1
    800026d0:	c31c                	sw	a5,0(a4)
    wakeup(&ticks);
    800026d2:	853a                	mv	a0,a4
    800026d4:	a47ff0ef          	jal	8000211a <wakeup>
    release(&tickslock);
    800026d8:	00013517          	auipc	a0,0x13
    800026dc:	14850513          	addi	a0,a0,328 # 80015820 <tickslock>
    800026e0:	de0fe0ef          	jal	80000cc0 <release>
    800026e4:	bf6d                	j	8000269e <clockintr+0xe>

00000000800026e6 <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    800026e6:	1101                	addi	sp,sp,-32
    800026e8:	ec06                	sd	ra,24(sp)
    800026ea:	e822                	sd	s0,16(sp)
    800026ec:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r"(x));
    800026ee:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if (scause == 0x8000000000000009L) {
    800026f2:	57fd                	li	a5,-1
    800026f4:	17fe                	slli	a5,a5,0x3f
    800026f6:	07a5                	addi	a5,a5,9
    800026f8:	00f70c63          	beq	a4,a5,80002710 <devintr+0x2a>
    // now allowed to interrupt again.
    if (irq)
      plic_complete(irq);

    return 1;
  } else if (scause == 0x8000000000000005L) {
    800026fc:	57fd                	li	a5,-1
    800026fe:	17fe                	slli	a5,a5,0x3f
    80002700:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    80002702:	4501                	li	a0,0
  } else if (scause == 0x8000000000000005L) {
    80002704:	04f70463          	beq	a4,a5,8000274c <devintr+0x66>
  }
}
    80002708:	60e2                	ld	ra,24(sp)
    8000270a:	6442                	ld	s0,16(sp)
    8000270c:	6105                	addi	sp,sp,32
    8000270e:	8082                	ret
    80002710:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    80002712:	19a030ef          	jal	800058ac <plic_claim>
    80002716:	84aa                	mv	s1,a0
    if (irq == UART0_IRQ) {
    80002718:	47a9                	li	a5,10
    8000271a:	02f50363          	beq	a0,a5,80002740 <devintr+0x5a>
    } else if (irq == VIRTIO0_IRQ) {
    8000271e:	4785                	li	a5,1
    80002720:	02f50363          	beq	a0,a5,80002746 <devintr+0x60>
    } else if (irq) {
    80002724:	c919                	beqz	a0,8000273a <devintr+0x54>
      printk("unexpected interrupt irq=%d\n", irq);
    80002726:	85aa                	mv	a1,a0
    80002728:	00005517          	auipc	a0,0x5
    8000272c:	b8850513          	addi	a0,a0,-1144 # 800072b0 <etext+0x2b0>
    80002730:	de1fd0ef          	jal	80000510 <printk>
      plic_complete(irq);
    80002734:	8526                	mv	a0,s1
    80002736:	196030ef          	jal	800058cc <plic_complete>
    return 1;
    8000273a:	4505                	li	a0,1
    8000273c:	64a2                	ld	s1,8(sp)
    8000273e:	b7e9                	j	80002708 <devintr+0x22>
      uartintr();
    80002740:	a9efe0ef          	jal	800009de <uartintr>
    if (irq)
    80002744:	bfc5                	j	80002734 <devintr+0x4e>
      virtio_disk_intr();
    80002746:	60c030ef          	jal	80005d52 <virtio_disk_intr>
    if (irq)
    8000274a:	b7ed                	j	80002734 <devintr+0x4e>
    clockintr();
    8000274c:	f45ff0ef          	jal	80002690 <clockintr>
    return 2;
    80002750:	4509                	li	a0,2
    80002752:	bf5d                	j	80002708 <devintr+0x22>

0000000080002754 <usertrap>:
{
    80002754:	1101                	addi	sp,sp,-32
    80002756:	ec06                	sd	ra,24(sp)
    80002758:	e822                	sd	s0,16(sp)
    8000275a:	e426                	sd	s1,8(sp)
    8000275c:	e04a                	sd	s2,0(sp)
    8000275e:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002760:	100027f3          	csrr	a5,sstatus
  if ((r_sstatus() & SSTATUS_SPP) != 0)
    80002764:	1007f793          	andi	a5,a5,256
    80002768:	eba5                	bnez	a5,800027d8 <usertrap+0x84>
  asm volatile("csrw stvec, %0" : : "r"(x));
    8000276a:	00003797          	auipc	a5,0x3
    8000276e:	09678793          	addi	a5,a5,150 # 80005800 <kernelvec>
    80002772:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    80002776:	b40ff0ef          	jal	80001ab6 <myproc>
    8000277a:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    8000277c:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r"(x));
    8000277e:	14102773          	csrr	a4,sepc
    80002782:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r"(x));
    80002784:	14202773          	csrr	a4,scause
  if (r_scause() == 8) {
    80002788:	47a1                	li	a5,8
    8000278a:	04f70d63          	beq	a4,a5,800027e4 <usertrap+0x90>
  } else if ((which_dev = devintr()) != 0) {
    8000278e:	f59ff0ef          	jal	800026e6 <devintr>
    80002792:	892a                	mv	s2,a0
    80002794:	e54d                	bnez	a0,8000283e <usertrap+0xea>
    80002796:	14202773          	csrr	a4,scause
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    8000279a:	47bd                	li	a5,15
    8000279c:	08f70463          	beq	a4,a5,80002824 <usertrap+0xd0>
    800027a0:	14202773          	csrr	a4,scause
    800027a4:	47b5                	li	a5,13
    800027a6:	06f70f63          	beq	a4,a5,80002824 <usertrap+0xd0>
    800027aa:	142025f3          	csrr	a1,scause
    printk("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    800027ae:	5890                	lw	a2,48(s1)
    800027b0:	00005517          	auipc	a0,0x5
    800027b4:	b4050513          	addi	a0,a0,-1216 # 800072f0 <etext+0x2f0>
    800027b8:	d59fd0ef          	jal	80000510 <printk>
  asm volatile("csrr %0, sepc" : "=r"(x));
    800027bc:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    800027c0:	14302673          	csrr	a2,stval
    printk("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    800027c4:	00005517          	auipc	a0,0x5
    800027c8:	b5c50513          	addi	a0,a0,-1188 # 80007320 <etext+0x320>
    800027cc:	d45fd0ef          	jal	80000510 <printk>
    setkilled(p);
    800027d0:	8526                	mv	a0,s1
    800027d2:	b13ff0ef          	jal	800022e4 <setkilled>
    800027d6:	a015                	j	800027fa <usertrap+0xa6>
    panic("usertrap: not from user mode");
    800027d8:	00005517          	auipc	a0,0x5
    800027dc:	af850513          	addi	a0,a0,-1288 # 800072d0 <etext+0x2d0>
    800027e0:	868fe0ef          	jal	80000848 <panic>
    if (killed(p))
    800027e4:	b25ff0ef          	jal	80002308 <killed>
    800027e8:	e915                	bnez	a0,8000281c <usertrap+0xc8>
    p->trapframe->epc += 4;
    800027ea:	6cb8                	ld	a4,88(s1)
    800027ec:	6f1c                	ld	a5,24(a4)
    800027ee:	0791                	addi	a5,a5,4
    800027f0:	ef1c                	sd	a5,24(a4)
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    800027f2:	10016073          	csrsi	sstatus,2
    syscall();
    800027f6:	240000ef          	jal	80002a36 <syscall>
  if (killed(p))
    800027fa:	8526                	mv	a0,s1
    800027fc:	b0dff0ef          	jal	80002308 <killed>
    80002800:	e521                	bnez	a0,80002848 <usertrap+0xf4>
  prepare_return();
    80002802:	e1bff0ef          	jal	8000261c <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80002806:	68a8                	ld	a0,80(s1)
    80002808:	8131                	srli	a0,a0,0xc
    8000280a:	57fd                	li	a5,-1
    8000280c:	17fe                	slli	a5,a5,0x3f
    8000280e:	8d5d                	or	a0,a0,a5
}
    80002810:	60e2                	ld	ra,24(sp)
    80002812:	6442                	ld	s0,16(sp)
    80002814:	64a2                	ld	s1,8(sp)
    80002816:	6902                	ld	s2,0(sp)
    80002818:	6105                	addi	sp,sp,32
    8000281a:	8082                	ret
      kexit(-1);
    8000281c:	557d                	li	a0,-1
    8000281e:	9b9ff0ef          	jal	800021d6 <kexit>
    80002822:	b7e1                	j	800027ea <usertrap+0x96>
  asm volatile("csrr %0, stval" : "=r"(x));
    80002824:	14302673          	csrr	a2,stval
  asm volatile("csrr %0, scause" : "=r"(x));
    80002828:	142026f3          	csrr	a3,scause
             vmfault(p->pagetable, p->sz, r_stval(),
    8000282c:	16cd                	addi	a3,a3,-13 # ff3 <_entry-0x7ffff00d>
    8000282e:	0016b693          	seqz	a3,a3
    80002832:	64ac                	ld	a1,72(s1)
    80002834:	68a8                	ld	a0,80(s1)
    80002836:	e23fe0ef          	jal	80001658 <vmfault>
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    8000283a:	f161                	bnez	a0,800027fa <usertrap+0xa6>
    8000283c:	b7bd                	j	800027aa <usertrap+0x56>
  if (killed(p))
    8000283e:	8526                	mv	a0,s1
    80002840:	ac9ff0ef          	jal	80002308 <killed>
    80002844:	c511                	beqz	a0,80002850 <usertrap+0xfc>
    80002846:	a011                	j	8000284a <usertrap+0xf6>
    80002848:	4901                	li	s2,0
    kexit(-1);
    8000284a:	557d                	li	a0,-1
    8000284c:	98bff0ef          	jal	800021d6 <kexit>
  if (which_dev == 2)
    80002850:	4789                	li	a5,2
    80002852:	faf918e3          	bne	s2,a5,80002802 <usertrap+0xae>
    yield();
    80002856:	82dff0ef          	jal	80002082 <yield>
    8000285a:	b765                	j	80002802 <usertrap+0xae>

000000008000285c <kerneltrap>:
{
    8000285c:	7179                	addi	sp,sp,-48
    8000285e:	f406                	sd	ra,40(sp)
    80002860:	f022                	sd	s0,32(sp)
    80002862:	ec26                	sd	s1,24(sp)
    80002864:	e84a                	sd	s2,16(sp)
    80002866:	e44e                	sd	s3,8(sp)
    80002868:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r"(x));
    8000286a:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r"(x));
    8000286e:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r"(x));
    80002872:	142027f3          	csrr	a5,scause
    80002876:	89be                	mv	s3,a5
  if ((sstatus & SSTATUS_SPP) == 0)
    80002878:	1004f793          	andi	a5,s1,256
    8000287c:	c795                	beqz	a5,800028a8 <kerneltrap+0x4c>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    8000287e:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80002882:	8b89                	andi	a5,a5,2
  if (intr_get() != 0)
    80002884:	eb85                	bnez	a5,800028b4 <kerneltrap+0x58>
  if ((which_dev = devintr()) == 0) {
    80002886:	e61ff0ef          	jal	800026e6 <devintr>
    8000288a:	c91d                	beqz	a0,800028c0 <kerneltrap+0x64>
  if (which_dev == 2 && myproc() != 0)
    8000288c:	4789                	li	a5,2
    8000288e:	04f50a63          	beq	a0,a5,800028e2 <kerneltrap+0x86>
  asm volatile("csrw sepc, %0" : : "r"(x));
    80002892:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r"(x));
    80002896:	10049073          	csrw	sstatus,s1
}
    8000289a:	70a2                	ld	ra,40(sp)
    8000289c:	7402                	ld	s0,32(sp)
    8000289e:	64e2                	ld	s1,24(sp)
    800028a0:	6942                	ld	s2,16(sp)
    800028a2:	69a2                	ld	s3,8(sp)
    800028a4:	6145                	addi	sp,sp,48
    800028a6:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    800028a8:	00005517          	auipc	a0,0x5
    800028ac:	aa050513          	addi	a0,a0,-1376 # 80007348 <etext+0x348>
    800028b0:	f99fd0ef          	jal	80000848 <panic>
    panic("kerneltrap: interrupts enabled");
    800028b4:	00005517          	auipc	a0,0x5
    800028b8:	abc50513          	addi	a0,a0,-1348 # 80007370 <etext+0x370>
    800028bc:	f8dfd0ef          	jal	80000848 <panic>
  asm volatile("csrr %0, sepc" : "=r"(x));
    800028c0:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    800028c4:	143026f3          	csrr	a3,stval
    printk("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(),
    800028c8:	85ce                	mv	a1,s3
    800028ca:	00005517          	auipc	a0,0x5
    800028ce:	ac650513          	addi	a0,a0,-1338 # 80007390 <etext+0x390>
    800028d2:	c3ffd0ef          	jal	80000510 <printk>
    panic("kerneltrap");
    800028d6:	00005517          	auipc	a0,0x5
    800028da:	ae250513          	addi	a0,a0,-1310 # 800073b8 <etext+0x3b8>
    800028de:	f6bfd0ef          	jal	80000848 <panic>
  if (which_dev == 2 && myproc() != 0)
    800028e2:	9d4ff0ef          	jal	80001ab6 <myproc>
    800028e6:	d555                	beqz	a0,80002892 <kerneltrap+0x36>
    yield();
    800028e8:	f9aff0ef          	jal	80002082 <yield>
    800028ec:	b75d                	j	80002892 <kerneltrap+0x36>

00000000800028ee <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    800028ee:	1101                	addi	sp,sp,-32
    800028f0:	ec06                	sd	ra,24(sp)
    800028f2:	e822                	sd	s0,16(sp)
    800028f4:	e426                	sd	s1,8(sp)
    800028f6:	1000                	addi	s0,sp,32
    800028f8:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    800028fa:	9bcff0ef          	jal	80001ab6 <myproc>
  switch (n) {
    800028fe:	4795                	li	a5,5
    80002900:	0497e163          	bltu	a5,s1,80002942 <argraw+0x54>
    80002904:	048a                	slli	s1,s1,0x2
    80002906:	00005717          	auipc	a4,0x5
    8000290a:	eb270713          	addi	a4,a4,-334 # 800077b8 <states.0+0x30>
    8000290e:	94ba                	add	s1,s1,a4
    80002910:	409c                	lw	a5,0(s1)
    80002912:	97ba                	add	a5,a5,a4
    80002914:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80002916:	6d3c                	ld	a5,88(a0)
    80002918:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    8000291a:	60e2                	ld	ra,24(sp)
    8000291c:	6442                	ld	s0,16(sp)
    8000291e:	64a2                	ld	s1,8(sp)
    80002920:	6105                	addi	sp,sp,32
    80002922:	8082                	ret
    return p->trapframe->a1;
    80002924:	6d3c                	ld	a5,88(a0)
    80002926:	7fa8                	ld	a0,120(a5)
    80002928:	bfcd                	j	8000291a <argraw+0x2c>
    return p->trapframe->a2;
    8000292a:	6d3c                	ld	a5,88(a0)
    8000292c:	63c8                	ld	a0,128(a5)
    8000292e:	b7f5                	j	8000291a <argraw+0x2c>
    return p->trapframe->a3;
    80002930:	6d3c                	ld	a5,88(a0)
    80002932:	67c8                	ld	a0,136(a5)
    80002934:	b7dd                	j	8000291a <argraw+0x2c>
    return p->trapframe->a4;
    80002936:	6d3c                	ld	a5,88(a0)
    80002938:	6bc8                	ld	a0,144(a5)
    8000293a:	b7c5                	j	8000291a <argraw+0x2c>
    return p->trapframe->a5;
    8000293c:	6d3c                	ld	a5,88(a0)
    8000293e:	6fc8                	ld	a0,152(a5)
    80002940:	bfe9                	j	8000291a <argraw+0x2c>
  panic("argraw");
    80002942:	00005517          	auipc	a0,0x5
    80002946:	a8650513          	addi	a0,a0,-1402 # 800073c8 <etext+0x3c8>
    8000294a:	efffd0ef          	jal	80000848 <panic>

000000008000294e <fetchaddr>:
{
    8000294e:	1101                	addi	sp,sp,-32
    80002950:	ec06                	sd	ra,24(sp)
    80002952:	e822                	sd	s0,16(sp)
    80002954:	e426                	sd	s1,8(sp)
    80002956:	e04a                	sd	s2,0(sp)
    80002958:	1000                	addi	s0,sp,32
    8000295a:	84aa                	mv	s1,a0
    8000295c:	892e                	mv	s2,a1
  struct proc *p = myproc();
    8000295e:	958ff0ef          	jal	80001ab6 <myproc>
  if (addr >= p->sz ||
    80002962:	652c                	ld	a1,72(a0)
    80002964:	02b4f663          	bgeu	s1,a1,80002990 <fetchaddr+0x42>
      addr + sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    80002968:	00848793          	addi	a5,s1,8
  if (addr >= p->sz ||
    8000296c:	02f5e263          	bltu	a1,a5,80002990 <fetchaddr+0x42>
  if (copyin(p->pagetable, p->sz, (char *)ip, addr, sizeof(*ip)) != 0)
    80002970:	4721                	li	a4,8
    80002972:	86a6                	mv	a3,s1
    80002974:	864a                	mv	a2,s2
    80002976:	6928                	ld	a0,80(a0)
    80002978:	e19fe0ef          	jal	80001790 <copyin>
    8000297c:	00a03533          	snez	a0,a0
    80002980:	40a0053b          	negw	a0,a0
}
    80002984:	60e2                	ld	ra,24(sp)
    80002986:	6442                	ld	s0,16(sp)
    80002988:	64a2                	ld	s1,8(sp)
    8000298a:	6902                	ld	s2,0(sp)
    8000298c:	6105                	addi	sp,sp,32
    8000298e:	8082                	ret
    return -1;
    80002990:	557d                	li	a0,-1
    80002992:	bfcd                	j	80002984 <fetchaddr+0x36>

0000000080002994 <fetchstr>:
{
    80002994:	7179                	addi	sp,sp,-48
    80002996:	f406                	sd	ra,40(sp)
    80002998:	f022                	sd	s0,32(sp)
    8000299a:	ec26                	sd	s1,24(sp)
    8000299c:	e84a                	sd	s2,16(sp)
    8000299e:	e44e                	sd	s3,8(sp)
    800029a0:	1800                	addi	s0,sp,48
    800029a2:	89aa                	mv	s3,a0
    800029a4:	84ae                	mv	s1,a1
    800029a6:	8932                	mv	s2,a2
  struct proc *p = myproc();
    800029a8:	90eff0ef          	jal	80001ab6 <myproc>
  if (copyinstr(p->pagetable, p->sz, buf, addr, max) < 0)
    800029ac:	874a                	mv	a4,s2
    800029ae:	86ce                	mv	a3,s3
    800029b0:	8626                	mv	a2,s1
    800029b2:	652c                	ld	a1,72(a0)
    800029b4:	6928                	ld	a0,80(a0)
    800029b6:	e79fe0ef          	jal	8000182e <copyinstr>
    800029ba:	00054c63          	bltz	a0,800029d2 <fetchstr+0x3e>
  return strlen(buf);
    800029be:	8526                	mv	a0,s1
    800029c0:	cb8fe0ef          	jal	80000e78 <strlen>
}
    800029c4:	70a2                	ld	ra,40(sp)
    800029c6:	7402                	ld	s0,32(sp)
    800029c8:	64e2                	ld	s1,24(sp)
    800029ca:	6942                	ld	s2,16(sp)
    800029cc:	69a2                	ld	s3,8(sp)
    800029ce:	6145                	addi	sp,sp,48
    800029d0:	8082                	ret
    return -1;
    800029d2:	557d                	li	a0,-1
    800029d4:	bfc5                	j	800029c4 <fetchstr+0x30>

00000000800029d6 <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    800029d6:	1101                	addi	sp,sp,-32
    800029d8:	ec06                	sd	ra,24(sp)
    800029da:	e822                	sd	s0,16(sp)
    800029dc:	e426                	sd	s1,8(sp)
    800029de:	1000                	addi	s0,sp,32
    800029e0:	84ae                	mv	s1,a1
  *ip = argraw(n);
    800029e2:	f0dff0ef          	jal	800028ee <argraw>
    800029e6:	c088                	sw	a0,0(s1)
}
    800029e8:	60e2                	ld	ra,24(sp)
    800029ea:	6442                	ld	s0,16(sp)
    800029ec:	64a2                	ld	s1,8(sp)
    800029ee:	6105                	addi	sp,sp,32
    800029f0:	8082                	ret

00000000800029f2 <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    800029f2:	1101                	addi	sp,sp,-32
    800029f4:	ec06                	sd	ra,24(sp)
    800029f6:	e822                	sd	s0,16(sp)
    800029f8:	e426                	sd	s1,8(sp)
    800029fa:	1000                	addi	s0,sp,32
    800029fc:	84ae                	mv	s1,a1
  *ip = argraw(n);
    800029fe:	ef1ff0ef          	jal	800028ee <argraw>
    80002a02:	e088                	sd	a0,0(s1)
}
    80002a04:	60e2                	ld	ra,24(sp)
    80002a06:	6442                	ld	s0,16(sp)
    80002a08:	64a2                	ld	s1,8(sp)
    80002a0a:	6105                	addi	sp,sp,32
    80002a0c:	8082                	ret

0000000080002a0e <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (not including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80002a0e:	1101                	addi	sp,sp,-32
    80002a10:	ec06                	sd	ra,24(sp)
    80002a12:	e822                	sd	s0,16(sp)
    80002a14:	e426                	sd	s1,8(sp)
    80002a16:	e04a                	sd	s2,0(sp)
    80002a18:	1000                	addi	s0,sp,32
    80002a1a:	892e                	mv	s2,a1
    80002a1c:	84b2                	mv	s1,a2
  *ip = argraw(n);
    80002a1e:	ed1ff0ef          	jal	800028ee <argraw>
  uint64 addr;
  argaddr(n, &addr);
  return fetchstr(addr, buf, max);
    80002a22:	8626                	mv	a2,s1
    80002a24:	85ca                	mv	a1,s2
    80002a26:	f6fff0ef          	jal	80002994 <fetchstr>
}
    80002a2a:	60e2                	ld	ra,24(sp)
    80002a2c:	6442                	ld	s0,16(sp)
    80002a2e:	64a2                	ld	s1,8(sp)
    80002a30:	6902                	ld	s2,0(sp)
    80002a32:	6105                	addi	sp,sp,32
    80002a34:	8082                	ret

0000000080002a36 <syscall>:
  // clang-format on
};

void
syscall(void)
{
    80002a36:	1101                	addi	sp,sp,-32
    80002a38:	ec06                	sd	ra,24(sp)
    80002a3a:	e822                	sd	s0,16(sp)
    80002a3c:	e426                	sd	s1,8(sp)
    80002a3e:	e04a                	sd	s2,0(sp)
    80002a40:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80002a42:	874ff0ef          	jal	80001ab6 <myproc>
    80002a46:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002a48:	05853903          	ld	s2,88(a0)
    80002a4c:	0a893783          	ld	a5,168(s2)
    80002a50:	0007869b          	sext.w	a3,a5
  if (num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80002a54:	37fd                	addiw	a5,a5,-1
    80002a56:	475d                	li	a4,23
    80002a58:	00f76f63          	bltu	a4,a5,80002a76 <syscall+0x40>
    80002a5c:	00369713          	slli	a4,a3,0x3
    80002a60:	00005797          	auipc	a5,0x5
    80002a64:	d7078793          	addi	a5,a5,-656 # 800077d0 <syscalls>
    80002a68:	97ba                	add	a5,a5,a4
    80002a6a:	639c                	ld	a5,0(a5)
    80002a6c:	c789                	beqz	a5,80002a76 <syscall+0x40>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    80002a6e:	9782                	jalr	a5
    80002a70:	06a93823          	sd	a0,112(s2)
    80002a74:	a829                	j	80002a8e <syscall+0x58>
  } else {
    printk("%d %s: unknown sys call %d\n", p->pid, p->name, num);
    80002a76:	15848613          	addi	a2,s1,344
    80002a7a:	588c                	lw	a1,48(s1)
    80002a7c:	00005517          	auipc	a0,0x5
    80002a80:	95450513          	addi	a0,a0,-1708 # 800073d0 <etext+0x3d0>
    80002a84:	a8dfd0ef          	jal	80000510 <printk>
    p->trapframe->a0 = -1;
    80002a88:	6cbc                	ld	a5,88(s1)
    80002a8a:	577d                	li	a4,-1
    80002a8c:	fbb8                	sd	a4,112(a5)
  }
}
    80002a8e:	60e2                	ld	ra,24(sp)
    80002a90:	6442                	ld	s0,16(sp)
    80002a92:	64a2                	ld	s1,8(sp)
    80002a94:	6902                	ld	s2,0(sp)
    80002a96:	6105                	addi	sp,sp,32
    80002a98:	8082                	ret

0000000080002a9a <countptpages>:
  return 0;
}

static uint64
countptpages(pagetable_t pt, int level)
{
    80002a9a:	7139                	addi	sp,sp,-64
    80002a9c:	fc06                	sd	ra,56(sp)
    80002a9e:	f822                	sd	s0,48(sp)
    80002aa0:	f426                	sd	s1,40(sp)
    80002aa2:	f04a                	sd	s2,32(sp)
    80002aa4:	ec4e                	sd	s3,24(sp)
    80002aa6:	e852                	sd	s4,16(sp)
    80002aa8:	e456                	sd	s5,8(sp)
    80002aaa:	0080                	addi	s0,sp,64
    80002aac:	8a2e                	mv	s4,a1

  for (int i = 0; i < 512; i++) {
    pte_t pte = pt[i];

    if ((pte & PTE_V) &&
        (pte & (PTE_R | PTE_W | PTE_X)) == 0 &&
    80002aae:	00b029b3          	sgtz	s3,a1
    80002ab2:	84aa                	mv	s1,a0
    80002ab4:	6785                	lui	a5,0x1
    80002ab6:	00f50933          	add	s2,a0,a5
  uint64 count = 1;
    80002aba:	4a85                	li	s5,1
    80002abc:	a021                	j	80002ac4 <countptpages+0x2a>
  for (int i = 0; i < 512; i++) {
    80002abe:	04a1                	addi	s1,s1,8
    80002ac0:	02990463          	beq	s2,s1,80002ae8 <countptpages+0x4e>
    pte_t pte = pt[i];
    80002ac4:	6098                	ld	a4,0(s1)
    if ((pte & PTE_V) &&
    80002ac6:	00f77793          	andi	a5,a4,15
    80002aca:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80002acc:	0017b793          	seqz	a5,a5
        (pte & (PTE_R | PTE_W | PTE_X)) == 0 &&
    80002ad0:	00f9f7b3          	and	a5,s3,a5
    80002ad4:	d7ed                	beqz	a5,80002abe <countptpages+0x24>
        level > 0) {
      count += countptpages((pagetable_t)PTE2PA(pte), level - 1);
    80002ad6:	8329                	srli	a4,a4,0xa
    80002ad8:	fffa059b          	addiw	a1,s4,-1
    80002adc:	00c71513          	slli	a0,a4,0xc
    80002ae0:	fbbff0ef          	jal	80002a9a <countptpages>
    80002ae4:	9aaa                	add	s5,s5,a0
    80002ae6:	bfe1                	j	80002abe <countptpages+0x24>
    }
  }

  return count;
}
    80002ae8:	8556                	mv	a0,s5
    80002aea:	70e2                	ld	ra,56(sp)
    80002aec:	7442                	ld	s0,48(sp)
    80002aee:	74a2                	ld	s1,40(sp)
    80002af0:	7902                	ld	s2,32(sp)
    80002af2:	69e2                	ld	s3,24(sp)
    80002af4:	6a42                	ld	s4,16(sp)
    80002af6:	6aa2                	ld	s5,8(sp)
    80002af8:	6121                	addi	sp,sp,64
    80002afa:	8082                	ret

0000000080002afc <sys_exit>:
{
    80002afc:	1101                	addi	sp,sp,-32
    80002afe:	ec06                	sd	ra,24(sp)
    80002b00:	e822                	sd	s0,16(sp)
    80002b02:	1000                	addi	s0,sp,32
  argint(0, &n);
    80002b04:	fec40593          	addi	a1,s0,-20
    80002b08:	4501                	li	a0,0
    80002b0a:	ecdff0ef          	jal	800029d6 <argint>
  kexit(n);
    80002b0e:	fec42503          	lw	a0,-20(s0)
    80002b12:	ec4ff0ef          	jal	800021d6 <kexit>
}
    80002b16:	4501                	li	a0,0
    80002b18:	60e2                	ld	ra,24(sp)
    80002b1a:	6442                	ld	s0,16(sp)
    80002b1c:	6105                	addi	sp,sp,32
    80002b1e:	8082                	ret

0000000080002b20 <sys_getpid>:
{
    80002b20:	1141                	addi	sp,sp,-16
    80002b22:	e406                	sd	ra,8(sp)
    80002b24:	e022                	sd	s0,0(sp)
    80002b26:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002b28:	f8ffe0ef          	jal	80001ab6 <myproc>
}
    80002b2c:	5908                	lw	a0,48(a0)
    80002b2e:	60a2                	ld	ra,8(sp)
    80002b30:	6402                	ld	s0,0(sp)
    80002b32:	0141                	addi	sp,sp,16
    80002b34:	8082                	ret

0000000080002b36 <sys_fork>:
{
    80002b36:	1141                	addi	sp,sp,-16
    80002b38:	e406                	sd	ra,8(sp)
    80002b3a:	e022                	sd	s0,0(sp)
    80002b3c:	0800                	addi	s0,sp,16
  return kfork();
    80002b3e:	ad2ff0ef          	jal	80001e10 <kfork>
}
    80002b42:	60a2                	ld	ra,8(sp)
    80002b44:	6402                	ld	s0,0(sp)
    80002b46:	0141                	addi	sp,sp,16
    80002b48:	8082                	ret

0000000080002b4a <sys_wait>:
{
    80002b4a:	1101                	addi	sp,sp,-32
    80002b4c:	ec06                	sd	ra,24(sp)
    80002b4e:	e822                	sd	s0,16(sp)
    80002b50:	1000                	addi	s0,sp,32
  argaddr(0, &p);
    80002b52:	fe840593          	addi	a1,s0,-24
    80002b56:	4501                	li	a0,0
    80002b58:	e9bff0ef          	jal	800029f2 <argaddr>
  return kwait(p);
    80002b5c:	fe843503          	ld	a0,-24(s0)
    80002b60:	fd2ff0ef          	jal	80002332 <kwait>
}
    80002b64:	60e2                	ld	ra,24(sp)
    80002b66:	6442                	ld	s0,16(sp)
    80002b68:	6105                	addi	sp,sp,32
    80002b6a:	8082                	ret

0000000080002b6c <sys_sbrk>:
{
    80002b6c:	7179                	addi	sp,sp,-48
    80002b6e:	f406                	sd	ra,40(sp)
    80002b70:	f022                	sd	s0,32(sp)
    80002b72:	ec26                	sd	s1,24(sp)
    80002b74:	1800                	addi	s0,sp,48
  argint(0, &n);
    80002b76:	fd840593          	addi	a1,s0,-40
    80002b7a:	4501                	li	a0,0
    80002b7c:	e5bff0ef          	jal	800029d6 <argint>
  argint(1, &t);
    80002b80:	fdc40593          	addi	a1,s0,-36
    80002b84:	4505                	li	a0,1
    80002b86:	e51ff0ef          	jal	800029d6 <argint>
  addr = myproc()->sz;
    80002b8a:	f2dfe0ef          	jal	80001ab6 <myproc>
    80002b8e:	6524                	ld	s1,72(a0)
  if (t == SBRK_EAGER || n < 0) {
    80002b90:	fdc42703          	lw	a4,-36(s0)
    80002b94:	4785                	li	a5,1
    80002b96:	02f70a63          	beq	a4,a5,80002bca <sys_sbrk+0x5e>
    80002b9a:	fd842783          	lw	a5,-40(s0)
    80002b9e:	0207c663          	bltz	a5,80002bca <sys_sbrk+0x5e>
    if (addr + n < addr)
    80002ba2:	00978733          	add	a4,a5,s1
    if (addr + n > TRAPFRAME)
    80002ba6:	020007b7          	lui	a5,0x2000
    80002baa:	17fd                	addi	a5,a5,-1 # 1ffffff <_entry-0x7e000001>
    80002bac:	07b6                	slli	a5,a5,0xd
    80002bae:	00e7b7b3          	sltu	a5,a5,a4
    if (addr + n < addr)
    80002bb2:	00973733          	sltu	a4,a4,s1
    if (addr + n > TRAPFRAME)
    80002bb6:	8fd9                	or	a5,a5,a4
    80002bb8:	e79d                	bnez	a5,80002be6 <sys_sbrk+0x7a>
    myproc()->sz += n;
    80002bba:	efdfe0ef          	jal	80001ab6 <myproc>
    80002bbe:	fd842703          	lw	a4,-40(s0)
    80002bc2:	653c                	ld	a5,72(a0)
    80002bc4:	97ba                	add	a5,a5,a4
    80002bc6:	e53c                	sd	a5,72(a0)
    80002bc8:	a039                	j	80002bd6 <sys_sbrk+0x6a>
    if (growproc(n) < 0) {
    80002bca:	fd842503          	lw	a0,-40(s0)
    80002bce:	9e4ff0ef          	jal	80001db2 <growproc>
    80002bd2:	00054863          	bltz	a0,80002be2 <sys_sbrk+0x76>
}
    80002bd6:	8526                	mv	a0,s1
    80002bd8:	70a2                	ld	ra,40(sp)
    80002bda:	7402                	ld	s0,32(sp)
    80002bdc:	64e2                	ld	s1,24(sp)
    80002bde:	6145                	addi	sp,sp,48
    80002be0:	8082                	ret
      return -1;
    80002be2:	54fd                	li	s1,-1
    80002be4:	bfcd                	j	80002bd6 <sys_sbrk+0x6a>
      return -1;
    80002be6:	54fd                	li	s1,-1
    80002be8:	b7fd                	j	80002bd6 <sys_sbrk+0x6a>

0000000080002bea <sys_pause>:
{
    80002bea:	7139                	addi	sp,sp,-64
    80002bec:	fc06                	sd	ra,56(sp)
    80002bee:	f822                	sd	s0,48(sp)
    80002bf0:	0080                	addi	s0,sp,64
  argint(0, &n);
    80002bf2:	fcc40593          	addi	a1,s0,-52
    80002bf6:	4501                	li	a0,0
    80002bf8:	ddfff0ef          	jal	800029d6 <argint>
  if (n < 0)
    80002bfc:	fcc42783          	lw	a5,-52(s0)
    80002c00:	0807c063          	bltz	a5,80002c80 <sys_pause+0x96>
  acquire(&tickslock);
    80002c04:	00013517          	auipc	a0,0x13
    80002c08:	c1c50513          	addi	a0,a0,-996 # 80015820 <tickslock>
    80002c0c:	830fe0ef          	jal	80000c3c <acquire>
  while (ticks - ticks0 < n) {
    80002c10:	fcc42783          	lw	a5,-52(s0)
    80002c14:	cbb9                	beqz	a5,80002c6a <sys_pause+0x80>
    80002c16:	f426                	sd	s1,40(sp)
    80002c18:	f04a                	sd	s2,32(sp)
    80002c1a:	ec4e                	sd	s3,24(sp)
  ticks0 = ticks;
    80002c1c:	00005997          	auipc	s3,0x5
    80002c20:	cb49a983          	lw	s3,-844(s3) # 800078d0 <ticks>
    sleep_prepare(&ticks);
    80002c24:	00005917          	auipc	s2,0x5
    80002c28:	cac90913          	addi	s2,s2,-852 # 800078d0 <ticks>
    release(&tickslock);
    80002c2c:	00013497          	auipc	s1,0x13
    80002c30:	bf448493          	addi	s1,s1,-1036 # 80015820 <tickslock>
    if (killed(myproc())) {
    80002c34:	e83fe0ef          	jal	80001ab6 <myproc>
    80002c38:	ed0ff0ef          	jal	80002308 <killed>
    80002c3c:	e529                	bnez	a0,80002c86 <sys_pause+0x9c>
    sleep_prepare(&ticks);
    80002c3e:	854a                	mv	a0,s2
    80002c40:	c6eff0ef          	jal	800020ae <sleep_prepare>
    release(&tickslock);
    80002c44:	8526                	mv	a0,s1
    80002c46:	87afe0ef          	jal	80000cc0 <release>
    sleep();
    80002c4a:	ca0ff0ef          	jal	800020ea <sleep>
    acquire(&tickslock);
    80002c4e:	8526                	mv	a0,s1
    80002c50:	fedfd0ef          	jal	80000c3c <acquire>
  while (ticks - ticks0 < n) {
    80002c54:	00092783          	lw	a5,0(s2)
    80002c58:	413787bb          	subw	a5,a5,s3
    80002c5c:	fcc42703          	lw	a4,-52(s0)
    80002c60:	fce7eae3          	bltu	a5,a4,80002c34 <sys_pause+0x4a>
    80002c64:	74a2                	ld	s1,40(sp)
    80002c66:	7902                	ld	s2,32(sp)
    80002c68:	69e2                	ld	s3,24(sp)
  release(&tickslock);
    80002c6a:	00013517          	auipc	a0,0x13
    80002c6e:	bb650513          	addi	a0,a0,-1098 # 80015820 <tickslock>
    80002c72:	84efe0ef          	jal	80000cc0 <release>
  return 0;
    80002c76:	4501                	li	a0,0
}
    80002c78:	70e2                	ld	ra,56(sp)
    80002c7a:	7442                	ld	s0,48(sp)
    80002c7c:	6121                	addi	sp,sp,64
    80002c7e:	8082                	ret
    n = 0;
    80002c80:	fc042623          	sw	zero,-52(s0)
    80002c84:	b741                	j	80002c04 <sys_pause+0x1a>
      release(&tickslock);
    80002c86:	00013517          	auipc	a0,0x13
    80002c8a:	b9a50513          	addi	a0,a0,-1126 # 80015820 <tickslock>
    80002c8e:	832fe0ef          	jal	80000cc0 <release>
      return -1;
    80002c92:	557d                	li	a0,-1
    80002c94:	74a2                	ld	s1,40(sp)
    80002c96:	7902                	ld	s2,32(sp)
    80002c98:	69e2                	ld	s3,24(sp)
    80002c9a:	bff9                	j	80002c78 <sys_pause+0x8e>

0000000080002c9c <sys_kill>:
{
    80002c9c:	1101                	addi	sp,sp,-32
    80002c9e:	ec06                	sd	ra,24(sp)
    80002ca0:	e822                	sd	s0,16(sp)
    80002ca2:	1000                	addi	s0,sp,32
  argint(0, &pid);
    80002ca4:	fec40593          	addi	a1,s0,-20
    80002ca8:	4501                	li	a0,0
    80002caa:	d2dff0ef          	jal	800029d6 <argint>
  return kkill(pid);
    80002cae:	fec42503          	lw	a0,-20(s0)
    80002cb2:	dcaff0ef          	jal	8000227c <kkill>
}
    80002cb6:	60e2                	ld	ra,24(sp)
    80002cb8:	6442                	ld	s0,16(sp)
    80002cba:	6105                	addi	sp,sp,32
    80002cbc:	8082                	ret

0000000080002cbe <sys_uptime>:
{
    80002cbe:	1101                	addi	sp,sp,-32
    80002cc0:	ec06                	sd	ra,24(sp)
    80002cc2:	e822                	sd	s0,16(sp)
    80002cc4:	e426                	sd	s1,8(sp)
    80002cc6:	1000                	addi	s0,sp,32
  acquire(&tickslock);
    80002cc8:	00013517          	auipc	a0,0x13
    80002ccc:	b5850513          	addi	a0,a0,-1192 # 80015820 <tickslock>
    80002cd0:	f6dfd0ef          	jal	80000c3c <acquire>
  xticks = ticks;
    80002cd4:	00005797          	auipc	a5,0x5
    80002cd8:	bfc7a783          	lw	a5,-1028(a5) # 800078d0 <ticks>
    80002cdc:	84be                	mv	s1,a5
  release(&tickslock);
    80002cde:	00013517          	auipc	a0,0x13
    80002ce2:	b4250513          	addi	a0,a0,-1214 # 80015820 <tickslock>
    80002ce6:	fdbfd0ef          	jal	80000cc0 <release>
}
    80002cea:	02049513          	slli	a0,s1,0x20
    80002cee:	9101                	srli	a0,a0,0x20
    80002cf0:	60e2                	ld	ra,24(sp)
    80002cf2:	6442                	ld	s0,16(sp)
    80002cf4:	64a2                	ld	s1,8(sp)
    80002cf6:	6105                	addi	sp,sp,32
    80002cf8:	8082                	ret

0000000080002cfa <sys_vmprint>:
{
    80002cfa:	1141                	addi	sp,sp,-16
    80002cfc:	e406                	sd	ra,8(sp)
    80002cfe:	e022                	sd	s0,0(sp)
    80002d00:	0800                	addi	s0,sp,16
  vmprint(myproc()->pagetable);
    80002d02:	db5fe0ef          	jal	80001ab6 <myproc>
    80002d06:	6928                	ld	a0,80(a0)
    80002d08:	bfffe0ef          	jal	80001906 <vmprint>
}
    80002d0c:	4501                	li	a0,0
    80002d0e:	60a2                	ld	ra,8(sp)
    80002d10:	6402                	ld	s0,0(sp)
    80002d12:	0141                	addi	sp,sp,16
    80002d14:	8082                	ret

0000000080002d16 <sys_vmstat>:

uint64
sys_vmstat(void)
{
    80002d16:	7159                	addi	sp,sp,-112
    80002d18:	f486                	sd	ra,104(sp)
    80002d1a:	f0a2                	sd	s0,96(sp)
    80002d1c:	e8ca                	sd	s2,80(sp)
    80002d1e:	1880                	addi	s0,sp,112
  uint64 addr;
  struct proc *p = myproc();
    80002d20:	d97fe0ef          	jal	80001ab6 <myproc>
    80002d24:	892a                	mv	s2,a0
  struct vmstat st;

  argaddr(0, &addr);
    80002d26:	fb840593          	addi	a1,s0,-72
    80002d2a:	4501                	li	a0,0
    80002d2c:	cc7ff0ef          	jal	800029f2 <argaddr>

  st.sz = p->sz;
    80002d30:	04893783          	ld	a5,72(s2)
    80002d34:	f8f43823          	sd	a5,-112(s0)
  st.resident = 0;
    80002d38:	f8043c23          	sd	zero,-104(s0)
  st.lazy = 0;
    80002d3c:	fa043023          	sd	zero,-96(s0)

  for (uint64 va = 0; va < PGROUNDUP(p->sz); va += PGSIZE) {
    80002d40:	6705                	lui	a4,0x1
    80002d42:	fff70693          	addi	a3,a4,-1 # fff <_entry-0x7ffff001>
    80002d46:	97b6                	add	a5,a5,a3
    80002d48:	06e7e063          	bltu	a5,a4,80002da8 <sys_vmstat+0x92>
    80002d4c:	eca6                	sd	s1,88(sp)
    80002d4e:	e4ce                	sd	s3,72(sp)
    80002d50:	e0d2                	sd	s4,64(sp)
    80002d52:	fc56                	sd	s5,56(sp)
    80002d54:	f85a                	sd	s6,48(sp)
    80002d56:	4481                	li	s1,0
    pte_t *pte = walk(p->pagetable, va, 0);

    if (pte != 0 && (*pte & PTE_V) && (*pte & PTE_U)) {
    80002d58:	4b45                	li	s6,17
  for (uint64 va = 0; va < PGROUNDUP(p->sz); va += PGSIZE) {
    80002d5a:	89ba                	mv	s3,a4
    80002d5c:	8ab6                	mv	s5,a3
    80002d5e:	7a7d                	lui	s4,0xfffff
    80002d60:	a831                	j	80002d7c <sys_vmstat+0x66>
      st.resident++;
    } else {
      st.lazy++;
    80002d62:	fa043783          	ld	a5,-96(s0)
    80002d66:	0785                	addi	a5,a5,1
    80002d68:	faf43023          	sd	a5,-96(s0)
  for (uint64 va = 0; va < PGROUNDUP(p->sz); va += PGSIZE) {
    80002d6c:	94ce                	add	s1,s1,s3
    80002d6e:	04893783          	ld	a5,72(s2)
    80002d72:	97d6                	add	a5,a5,s5
    80002d74:	0147f7b3          	and	a5,a5,s4
    80002d78:	02f4f363          	bgeu	s1,a5,80002d9e <sys_vmstat+0x88>
    pte_t *pte = walk(p->pagetable, va, 0);
    80002d7c:	4601                	li	a2,0
    80002d7e:	85a6                	mv	a1,s1
    80002d80:	05093503          	ld	a0,80(s2)
    80002d84:	b60fe0ef          	jal	800010e4 <walk>
    if (pte != 0 && (*pte & PTE_V) && (*pte & PTE_U)) {
    80002d88:	dd69                	beqz	a0,80002d62 <sys_vmstat+0x4c>
    80002d8a:	611c                	ld	a5,0(a0)
    80002d8c:	8bc5                	andi	a5,a5,17
    80002d8e:	fd679ae3          	bne	a5,s6,80002d62 <sys_vmstat+0x4c>
      st.resident++;
    80002d92:	f9843783          	ld	a5,-104(s0)
    80002d96:	0785                	addi	a5,a5,1
    80002d98:	f8f43c23          	sd	a5,-104(s0)
    80002d9c:	bfc1                	j	80002d6c <sys_vmstat+0x56>
    80002d9e:	64e6                	ld	s1,88(sp)
    80002da0:	69a6                	ld	s3,72(sp)
    80002da2:	6a06                	ld	s4,64(sp)
    80002da4:	7ae2                	ld	s5,56(sp)
    80002da6:	7b42                	ld	s6,48(sp)
    }
  }

  st.ptpages = countptpages(p->pagetable, 2);
    80002da8:	4589                	li	a1,2
    80002daa:	05093503          	ld	a0,80(s2)
    80002dae:	cedff0ef          	jal	80002a9a <countptpages>
    80002db2:	faa43423          	sd	a0,-88(s0)
  st.freepages = countfreepages();
    80002db6:	dc3fd0ef          	jal	80000b78 <countfreepages>
    80002dba:	faa43823          	sd	a0,-80(s0)

  if (copyout(p->pagetable, p->sz, addr, (char *)&st, sizeof(st)) < 0) {
    80002dbe:	02800713          	li	a4,40
    80002dc2:	f9040693          	addi	a3,s0,-112
    80002dc6:	fb843603          	ld	a2,-72(s0)
    80002dca:	04893583          	ld	a1,72(s2)
    80002dce:	05093503          	ld	a0,80(s2)
    80002dd2:	8fffe0ef          	jal	800016d0 <copyout>
    return -1;
  }

  return 0;
}
    80002dd6:	957d                	srai	a0,a0,0x3f
    80002dd8:	70a6                	ld	ra,104(sp)
    80002dda:	7406                	ld	s0,96(sp)
    80002ddc:	6946                	ld	s2,80(sp)
    80002dde:	6165                	addi	sp,sp,112
    80002de0:	8082                	ret

0000000080002de2 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80002de2:	7179                	addi	sp,sp,-48
    80002de4:	f406                	sd	ra,40(sp)
    80002de6:	f022                	sd	s0,32(sp)
    80002de8:	ec26                	sd	s1,24(sp)
    80002dea:	e84a                	sd	s2,16(sp)
    80002dec:	e44e                	sd	s3,8(sp)
    80002dee:	e052                	sd	s4,0(sp)
    80002df0:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80002df2:	00004597          	auipc	a1,0x4
    80002df6:	5fe58593          	addi	a1,a1,1534 # 800073f0 <etext+0x3f0>
    80002dfa:	00013517          	auipc	a0,0x13
    80002dfe:	a3e50513          	addi	a0,a0,-1474 # 80015838 <bcache>
    80002e02:	dbbfd0ef          	jal	80000bbc <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002e06:	0001b797          	auipc	a5,0x1b
    80002e0a:	a3278793          	addi	a5,a5,-1486 # 8001d838 <bcache+0x8000>
    80002e0e:	0001b717          	auipc	a4,0x1b
    80002e12:	c9270713          	addi	a4,a4,-878 # 8001daa0 <bcache+0x8268>
    80002e16:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002e1a:	2ae7bc23          	sd	a4,696(a5)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    80002e1e:	00013497          	auipc	s1,0x13
    80002e22:	a3248493          	addi	s1,s1,-1486 # 80015850 <bcache+0x18>
    b->next = bcache.head.next;
    80002e26:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002e28:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002e2a:	00004a17          	auipc	s4,0x4
    80002e2e:	5cea0a13          	addi	s4,s4,1486 # 800073f8 <etext+0x3f8>
    b->next = bcache.head.next;
    80002e32:	2b893783          	ld	a5,696(s2)
    80002e36:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002e38:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002e3c:	85d2                	mv	a1,s4
    80002e3e:	01048513          	addi	a0,s1,16
    80002e42:	41a010ef          	jal	8000425c <initsleeplock>
    bcache.head.next->prev = b;
    80002e46:	2b893783          	ld	a5,696(s2)
    80002e4a:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002e4c:	2a993c23          	sd	s1,696(s2)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    80002e50:	45848493          	addi	s1,s1,1112
    80002e54:	fd349fe3          	bne	s1,s3,80002e32 <binit+0x50>
  }
}
    80002e58:	70a2                	ld	ra,40(sp)
    80002e5a:	7402                	ld	s0,32(sp)
    80002e5c:	64e2                	ld	s1,24(sp)
    80002e5e:	6942                	ld	s2,16(sp)
    80002e60:	69a2                	ld	s3,8(sp)
    80002e62:	6a02                	ld	s4,0(sp)
    80002e64:	6145                	addi	sp,sp,48
    80002e66:	8082                	ret

0000000080002e68 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf *
bread(uint dev, uint blockno)
{
    80002e68:	7179                	addi	sp,sp,-48
    80002e6a:	f406                	sd	ra,40(sp)
    80002e6c:	f022                	sd	s0,32(sp)
    80002e6e:	ec26                	sd	s1,24(sp)
    80002e70:	e84a                	sd	s2,16(sp)
    80002e72:	e44e                	sd	s3,8(sp)
    80002e74:	1800                	addi	s0,sp,48
    80002e76:	892a                	mv	s2,a0
    80002e78:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002e7a:	00013517          	auipc	a0,0x13
    80002e7e:	9be50513          	addi	a0,a0,-1602 # 80015838 <bcache>
    80002e82:	dbbfd0ef          	jal	80000c3c <acquire>
  for (b = bcache.head.next; b != &bcache.head; b = b->next) {
    80002e86:	0001b497          	auipc	s1,0x1b
    80002e8a:	c6a4b483          	ld	s1,-918(s1) # 8001daf0 <bcache+0x82b8>
    80002e8e:	0001b797          	auipc	a5,0x1b
    80002e92:	c1278793          	addi	a5,a5,-1006 # 8001daa0 <bcache+0x8268>
    80002e96:	02f48b63          	beq	s1,a5,80002ecc <bread+0x64>
    80002e9a:	873e                	mv	a4,a5
    80002e9c:	a021                	j	80002ea4 <bread+0x3c>
    80002e9e:	68a4                	ld	s1,80(s1)
    80002ea0:	02e48663          	beq	s1,a4,80002ecc <bread+0x64>
    if (b->dev == dev && b->blockno == blockno) {
    80002ea4:	449c                	lw	a5,8(s1)
    80002ea6:	ff279ce3          	bne	a5,s2,80002e9e <bread+0x36>
    80002eaa:	44dc                	lw	a5,12(s1)
    80002eac:	ff3799e3          	bne	a5,s3,80002e9e <bread+0x36>
      b->refcnt++;
    80002eb0:	40bc                	lw	a5,64(s1)
    80002eb2:	2785                	addiw	a5,a5,1
    80002eb4:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002eb6:	00013517          	auipc	a0,0x13
    80002eba:	98250513          	addi	a0,a0,-1662 # 80015838 <bcache>
    80002ebe:	e03fd0ef          	jal	80000cc0 <release>
      acquiresleep(&b->lock);
    80002ec2:	01048513          	addi	a0,s1,16
    80002ec6:	3cc010ef          	jal	80004292 <acquiresleep>
      return b;
    80002eca:	a889                	j	80002f1c <bread+0xb4>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    80002ecc:	0001b497          	auipc	s1,0x1b
    80002ed0:	c1c4b483          	ld	s1,-996(s1) # 8001dae8 <bcache+0x82b0>
    80002ed4:	0001b797          	auipc	a5,0x1b
    80002ed8:	bcc78793          	addi	a5,a5,-1076 # 8001daa0 <bcache+0x8268>
    80002edc:	00f48863          	beq	s1,a5,80002eec <bread+0x84>
    80002ee0:	873e                	mv	a4,a5
    if (b->refcnt == 0) {
    80002ee2:	40bc                	lw	a5,64(s1)
    80002ee4:	cb91                	beqz	a5,80002ef8 <bread+0x90>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    80002ee6:	64a4                	ld	s1,72(s1)
    80002ee8:	fee49de3          	bne	s1,a4,80002ee2 <bread+0x7a>
  panic("bget: no buffers");
    80002eec:	00004517          	auipc	a0,0x4
    80002ef0:	51450513          	addi	a0,a0,1300 # 80007400 <etext+0x400>
    80002ef4:	955fd0ef          	jal	80000848 <panic>
      b->dev = dev;
    80002ef8:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    80002efc:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    80002f00:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80002f04:	4785                	li	a5,1
    80002f06:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002f08:	00013517          	auipc	a0,0x13
    80002f0c:	93050513          	addi	a0,a0,-1744 # 80015838 <bcache>
    80002f10:	db1fd0ef          	jal	80000cc0 <release>
      acquiresleep(&b->lock);
    80002f14:	01048513          	addi	a0,s1,16
    80002f18:	37a010ef          	jal	80004292 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if (!b->valid) {
    80002f1c:	409c                	lw	a5,0(s1)
    80002f1e:	cb89                	beqz	a5,80002f30 <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80002f20:	8526                	mv	a0,s1
    80002f22:	70a2                	ld	ra,40(sp)
    80002f24:	7402                	ld	s0,32(sp)
    80002f26:	64e2                	ld	s1,24(sp)
    80002f28:	6942                	ld	s2,16(sp)
    80002f2a:	69a2                	ld	s3,8(sp)
    80002f2c:	6145                	addi	sp,sp,48
    80002f2e:	8082                	ret
    virtio_disk_rw(b, 0);
    80002f30:	4581                	li	a1,0
    80002f32:	8526                	mv	a0,s1
    80002f34:	3ef020ef          	jal	80005b22 <virtio_disk_rw>
    b->valid = 1;
    80002f38:	4785                	li	a5,1
    80002f3a:	c09c                	sw	a5,0(s1)
  return b;
    80002f3c:	b7d5                	j	80002f20 <bread+0xb8>

0000000080002f3e <bwrite>:

// Write b's contents to disk.  Must be locked.
// Only the log calls bwrite.
void
bwrite(struct buf *b)
{
    80002f3e:	1101                	addi	sp,sp,-32
    80002f40:	ec06                	sd	ra,24(sp)
    80002f42:	e822                	sd	s0,16(sp)
    80002f44:	e426                	sd	s1,8(sp)
    80002f46:	1000                	addi	s0,sp,32
    80002f48:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    80002f4a:	0541                	addi	a0,a0,16
    80002f4c:	3d2010ef          	jal	8000431e <holdingsleep>
    80002f50:	c911                	beqz	a0,80002f64 <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80002f52:	4585                	li	a1,1
    80002f54:	8526                	mv	a0,s1
    80002f56:	3cd020ef          	jal	80005b22 <virtio_disk_rw>
}
    80002f5a:	60e2                	ld	ra,24(sp)
    80002f5c:	6442                	ld	s0,16(sp)
    80002f5e:	64a2                	ld	s1,8(sp)
    80002f60:	6105                	addi	sp,sp,32
    80002f62:	8082                	ret
    panic("bwrite");
    80002f64:	00004517          	auipc	a0,0x4
    80002f68:	4b450513          	addi	a0,a0,1204 # 80007418 <etext+0x418>
    80002f6c:	8ddfd0ef          	jal	80000848 <panic>

0000000080002f70 <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80002f70:	1101                	addi	sp,sp,-32
    80002f72:	ec06                	sd	ra,24(sp)
    80002f74:	e822                	sd	s0,16(sp)
    80002f76:	e426                	sd	s1,8(sp)
    80002f78:	e04a                	sd	s2,0(sp)
    80002f7a:	1000                	addi	s0,sp,32
    80002f7c:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    80002f7e:	01050913          	addi	s2,a0,16
    80002f82:	854a                	mv	a0,s2
    80002f84:	39a010ef          	jal	8000431e <holdingsleep>
    80002f88:	c125                	beqz	a0,80002fe8 <brelse+0x78>
    panic("brelse");

  releasesleep(&b->lock);
    80002f8a:	854a                	mv	a0,s2
    80002f8c:	35a010ef          	jal	800042e6 <releasesleep>

  acquire(&bcache.lock);
    80002f90:	00013517          	auipc	a0,0x13
    80002f94:	8a850513          	addi	a0,a0,-1880 # 80015838 <bcache>
    80002f98:	ca5fd0ef          	jal	80000c3c <acquire>
  b->refcnt--;
    80002f9c:	40bc                	lw	a5,64(s1)
    80002f9e:	37fd                	addiw	a5,a5,-1
    80002fa0:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    80002fa2:	e79d                	bnez	a5,80002fd0 <brelse+0x60>
    // no one is waiting for it.
    b->next->prev = b->prev;
    80002fa4:	68b8                	ld	a4,80(s1)
    80002fa6:	64bc                	ld	a5,72(s1)
    80002fa8:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    80002faa:	68b8                	ld	a4,80(s1)
    80002fac:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    80002fae:	0001b797          	auipc	a5,0x1b
    80002fb2:	88a78793          	addi	a5,a5,-1910 # 8001d838 <bcache+0x8000>
    80002fb6:	2b87b703          	ld	a4,696(a5)
    80002fba:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    80002fbc:	0001b717          	auipc	a4,0x1b
    80002fc0:	ae470713          	addi	a4,a4,-1308 # 8001daa0 <bcache+0x8268>
    80002fc4:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80002fc6:	2b87b703          	ld	a4,696(a5)
    80002fca:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    80002fcc:	2a97bc23          	sd	s1,696(a5)
  }

  release(&bcache.lock);
    80002fd0:	00013517          	auipc	a0,0x13
    80002fd4:	86850513          	addi	a0,a0,-1944 # 80015838 <bcache>
    80002fd8:	ce9fd0ef          	jal	80000cc0 <release>
}
    80002fdc:	60e2                	ld	ra,24(sp)
    80002fde:	6442                	ld	s0,16(sp)
    80002fe0:	64a2                	ld	s1,8(sp)
    80002fe2:	6902                	ld	s2,0(sp)
    80002fe4:	6105                	addi	sp,sp,32
    80002fe6:	8082                	ret
    panic("brelse");
    80002fe8:	00004517          	auipc	a0,0x4
    80002fec:	43850513          	addi	a0,a0,1080 # 80007420 <etext+0x420>
    80002ff0:	859fd0ef          	jal	80000848 <panic>

0000000080002ff4 <bpin>:

void
bpin(struct buf *b)
{
    80002ff4:	1101                	addi	sp,sp,-32
    80002ff6:	ec06                	sd	ra,24(sp)
    80002ff8:	e822                	sd	s0,16(sp)
    80002ffa:	e426                	sd	s1,8(sp)
    80002ffc:	1000                	addi	s0,sp,32
    80002ffe:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80003000:	00013517          	auipc	a0,0x13
    80003004:	83850513          	addi	a0,a0,-1992 # 80015838 <bcache>
    80003008:	c35fd0ef          	jal	80000c3c <acquire>
  b->refcnt++;
    8000300c:	40bc                	lw	a5,64(s1)
    8000300e:	2785                	addiw	a5,a5,1
    80003010:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80003012:	00013517          	auipc	a0,0x13
    80003016:	82650513          	addi	a0,a0,-2010 # 80015838 <bcache>
    8000301a:	ca7fd0ef          	jal	80000cc0 <release>
}
    8000301e:	60e2                	ld	ra,24(sp)
    80003020:	6442                	ld	s0,16(sp)
    80003022:	64a2                	ld	s1,8(sp)
    80003024:	6105                	addi	sp,sp,32
    80003026:	8082                	ret

0000000080003028 <bunpin>:

void
bunpin(struct buf *b)
{
    80003028:	1101                	addi	sp,sp,-32
    8000302a:	ec06                	sd	ra,24(sp)
    8000302c:	e822                	sd	s0,16(sp)
    8000302e:	e426                	sd	s1,8(sp)
    80003030:	1000                	addi	s0,sp,32
    80003032:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80003034:	00013517          	auipc	a0,0x13
    80003038:	80450513          	addi	a0,a0,-2044 # 80015838 <bcache>
    8000303c:	c01fd0ef          	jal	80000c3c <acquire>
  b->refcnt--;
    80003040:	40bc                	lw	a5,64(s1)
    80003042:	37fd                	addiw	a5,a5,-1
    80003044:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80003046:	00012517          	auipc	a0,0x12
    8000304a:	7f250513          	addi	a0,a0,2034 # 80015838 <bcache>
    8000304e:	c73fd0ef          	jal	80000cc0 <release>
}
    80003052:	60e2                	ld	ra,24(sp)
    80003054:	6442                	ld	s0,16(sp)
    80003056:	64a2                	ld	s1,8(sp)
    80003058:	6105                	addi	sp,sp,32
    8000305a:	8082                	ret

000000008000305c <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    8000305c:	1101                	addi	sp,sp,-32
    8000305e:	ec06                	sd	ra,24(sp)
    80003060:	e822                	sd	s0,16(sp)
    80003062:	e426                	sd	s1,8(sp)
    80003064:	e04a                	sd	s2,0(sp)
    80003066:	1000                	addi	s0,sp,32
    80003068:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    8000306a:	00d5d79b          	srliw	a5,a1,0xd
    8000306e:	0001b597          	auipc	a1,0x1b
    80003072:	ea65a583          	lw	a1,-346(a1) # 8001df14 <sb+0x1c>
    80003076:	9dbd                	addw	a1,a1,a5
    80003078:	df1ff0ef          	jal	80002e68 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    8000307c:	0074f713          	andi	a4,s1,7
    80003080:	4785                	li	a5,1
    80003082:	00e797bb          	sllw	a5,a5,a4
  bi = b % BPB;
    80003086:	14ce                	slli	s1,s1,0x33
  if ((bp->data[bi / 8] & m) == 0)
    80003088:	90d9                	srli	s1,s1,0x36
    8000308a:	00950733          	add	a4,a0,s1
    8000308e:	05874703          	lbu	a4,88(a4)
    80003092:	00e7f6b3          	and	a3,a5,a4
    80003096:	c29d                	beqz	a3,800030bc <bfree+0x60>
    80003098:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi / 8] &= ~m;
    8000309a:	94aa                	add	s1,s1,a0
    8000309c:	fff7c793          	not	a5,a5
    800030a0:	8f7d                	and	a4,a4,a5
    800030a2:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    800030a6:	082010ef          	jal	80004128 <log_write>
  brelse(bp);
    800030aa:	854a                	mv	a0,s2
    800030ac:	ec5ff0ef          	jal	80002f70 <brelse>
}
    800030b0:	60e2                	ld	ra,24(sp)
    800030b2:	6442                	ld	s0,16(sp)
    800030b4:	64a2                	ld	s1,8(sp)
    800030b6:	6902                	ld	s2,0(sp)
    800030b8:	6105                	addi	sp,sp,32
    800030ba:	8082                	ret
    panic("freeing free block");
    800030bc:	00004517          	auipc	a0,0x4
    800030c0:	36c50513          	addi	a0,a0,876 # 80007428 <etext+0x428>
    800030c4:	f84fd0ef          	jal	80000848 <panic>

00000000800030c8 <balloc>:
{
    800030c8:	715d                	addi	sp,sp,-80
    800030ca:	e486                	sd	ra,72(sp)
    800030cc:	e0a2                	sd	s0,64(sp)
    800030ce:	fc26                	sd	s1,56(sp)
    800030d0:	0880                	addi	s0,sp,80
  for (b = 0; b < sb.size; b += BPB) {
    800030d2:	0001b797          	auipc	a5,0x1b
    800030d6:	e2a7a783          	lw	a5,-470(a5) # 8001defc <sb+0x4>
    800030da:	0e078263          	beqz	a5,800031be <balloc+0xf6>
    800030de:	f84a                	sd	s2,48(sp)
    800030e0:	f44e                	sd	s3,40(sp)
    800030e2:	f052                	sd	s4,32(sp)
    800030e4:	ec56                	sd	s5,24(sp)
    800030e6:	e85a                	sd	s6,16(sp)
    800030e8:	e45e                	sd	s7,8(sp)
    800030ea:	e062                	sd	s8,0(sp)
    800030ec:	8baa                	mv	s7,a0
    800030ee:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    800030f0:	0001bb17          	auipc	s6,0x1b
    800030f4:	e08b0b13          	addi	s6,s6,-504 # 8001def8 <sb>
      m = 1 << (bi % 8);
    800030f8:	4985                	li	s3,1
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    800030fa:	6a09                	lui	s4,0x2
  for (b = 0; b < sb.size; b += BPB) {
    800030fc:	6c09                	lui	s8,0x2
    800030fe:	a09d                	j	80003164 <balloc+0x9c>
        bp->data[bi / 8] |= m;           // Mark block in use.
    80003100:	97ca                	add	a5,a5,s2
    80003102:	8e55                	or	a2,a2,a3
    80003104:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    80003108:	854a                	mv	a0,s2
    8000310a:	01e010ef          	jal	80004128 <log_write>
        brelse(bp);
    8000310e:	854a                	mv	a0,s2
    80003110:	e61ff0ef          	jal	80002f70 <brelse>
  bp = bread(dev, bno);
    80003114:	85a6                	mv	a1,s1
    80003116:	855e                	mv	a0,s7
    80003118:	d51ff0ef          	jal	80002e68 <bread>
    8000311c:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    8000311e:	40000613          	li	a2,1024
    80003122:	4581                	li	a1,0
    80003124:	05850513          	addi	a0,a0,88
    80003128:	bd1fd0ef          	jal	80000cf8 <memset>
  log_write(bp);
    8000312c:	854a                	mv	a0,s2
    8000312e:	7fb000ef          	jal	80004128 <log_write>
  brelse(bp);
    80003132:	854a                	mv	a0,s2
    80003134:	e3dff0ef          	jal	80002f70 <brelse>
        return b + bi;
    80003138:	7942                	ld	s2,48(sp)
    8000313a:	79a2                	ld	s3,40(sp)
    8000313c:	7a02                	ld	s4,32(sp)
    8000313e:	6ae2                	ld	s5,24(sp)
    80003140:	6b42                	ld	s6,16(sp)
    80003142:	6ba2                	ld	s7,8(sp)
    80003144:	6c02                	ld	s8,0(sp)
}
    80003146:	8526                	mv	a0,s1
    80003148:	60a6                	ld	ra,72(sp)
    8000314a:	6406                	ld	s0,64(sp)
    8000314c:	74e2                	ld	s1,56(sp)
    8000314e:	6161                	addi	sp,sp,80
    80003150:	8082                	ret
    brelse(bp);
    80003152:	854a                	mv	a0,s2
    80003154:	e1dff0ef          	jal	80002f70 <brelse>
  for (b = 0; b < sb.size; b += BPB) {
    80003158:	015c0abb          	addw	s5,s8,s5
    8000315c:	004b2783          	lw	a5,4(s6)
    80003160:	04faf863          	bgeu	s5,a5,800031b0 <balloc+0xe8>
    bp = bread(dev, BBLOCK(b, sb));
    80003164:	40dad59b          	sraiw	a1,s5,0xd
    80003168:	01cb2783          	lw	a5,28(s6)
    8000316c:	9dbd                	addw	a1,a1,a5
    8000316e:	855e                	mv	a0,s7
    80003170:	cf9ff0ef          	jal	80002e68 <bread>
    80003174:	892a                	mv	s2,a0
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80003176:	004b2503          	lw	a0,4(s6)
    8000317a:	84d6                	mv	s1,s5
    8000317c:	4701                	li	a4,0
    8000317e:	fca4fae3          	bgeu	s1,a0,80003152 <balloc+0x8a>
      m = 1 << (bi % 8);
    80003182:	00777693          	andi	a3,a4,7
    80003186:	00d996bb          	sllw	a3,s3,a3
      if ((bp->data[bi / 8] & m) == 0) { // Is block free?
    8000318a:	41f7579b          	sraiw	a5,a4,0x1f
    8000318e:	01d7d79b          	srliw	a5,a5,0x1d
    80003192:	9fb9                	addw	a5,a5,a4
    80003194:	4037d79b          	sraiw	a5,a5,0x3
    80003198:	00f90633          	add	a2,s2,a5
    8000319c:	05864603          	lbu	a2,88(a2) # 1058 <_entry-0x7fffefa8>
    800031a0:	00c6f5b3          	and	a1,a3,a2
    800031a4:	ddb1                	beqz	a1,80003100 <balloc+0x38>
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    800031a6:	2705                	addiw	a4,a4,1
    800031a8:	2485                	addiw	s1,s1,1
    800031aa:	fd471ae3          	bne	a4,s4,8000317e <balloc+0xb6>
    800031ae:	b755                	j	80003152 <balloc+0x8a>
    800031b0:	7942                	ld	s2,48(sp)
    800031b2:	79a2                	ld	s3,40(sp)
    800031b4:	7a02                	ld	s4,32(sp)
    800031b6:	6ae2                	ld	s5,24(sp)
    800031b8:	6b42                	ld	s6,16(sp)
    800031ba:	6ba2                	ld	s7,8(sp)
    800031bc:	6c02                	ld	s8,0(sp)
  printk("balloc: out of blocks\n");
    800031be:	00004517          	auipc	a0,0x4
    800031c2:	28250513          	addi	a0,a0,642 # 80007440 <etext+0x440>
    800031c6:	b4afd0ef          	jal	80000510 <printk>
  return 0;
    800031ca:	4481                	li	s1,0
    800031cc:	bfad                	j	80003146 <balloc+0x7e>

00000000800031ce <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    800031ce:	7179                	addi	sp,sp,-48
    800031d0:	f406                	sd	ra,40(sp)
    800031d2:	f022                	sd	s0,32(sp)
    800031d4:	ec26                	sd	s1,24(sp)
    800031d6:	e84a                	sd	s2,16(sp)
    800031d8:	e44e                	sd	s3,8(sp)
    800031da:	1800                	addi	s0,sp,48
    800031dc:	892a                	mv	s2,a0
  uint addr, *a;
  struct buf *bp;

  if (bn < NDIRECT) {
    800031de:	47ad                	li	a5,11
    800031e0:	02b7e363          	bltu	a5,a1,80003206 <bmap+0x38>
    if ((addr = ip->addrs[bn]) == 0) {
    800031e4:	02059793          	slli	a5,a1,0x20
    800031e8:	01e7d593          	srli	a1,a5,0x1e
    800031ec:	00b509b3          	add	s3,a0,a1
    800031f0:	0509a483          	lw	s1,80(s3)
    800031f4:	e0b5                	bnez	s1,80003258 <bmap+0x8a>
      addr = balloc(ip->dev);
    800031f6:	4108                	lw	a0,0(a0)
    800031f8:	ed1ff0ef          	jal	800030c8 <balloc>
    800031fc:	84aa                	mv	s1,a0
      if (addr == 0)
    800031fe:	cd29                	beqz	a0,80003258 <bmap+0x8a>
        return 0;
      ip->addrs[bn] = addr;
    80003200:	04a9a823          	sw	a0,80(s3)
    80003204:	a891                	j	80003258 <bmap+0x8a>
    }
    return addr;
  }
  bn -= NDIRECT;
    80003206:	ff45879b          	addiw	a5,a1,-12
    8000320a:	873e                	mv	a4,a5
    8000320c:	89be                	mv	s3,a5

  if (bn < NINDIRECT) {
    8000320e:	0ff00793          	li	a5,255
    80003212:	06e7e763          	bltu	a5,a4,80003280 <bmap+0xb2>
    // Load indirect block, allocating if necessary.
    if ((addr = ip->addrs[NDIRECT]) == 0) {
    80003216:	08052483          	lw	s1,128(a0)
    8000321a:	e891                	bnez	s1,8000322e <bmap+0x60>
      addr = balloc(ip->dev);
    8000321c:	4108                	lw	a0,0(a0)
    8000321e:	eabff0ef          	jal	800030c8 <balloc>
    80003222:	84aa                	mv	s1,a0
      if (addr == 0)
    80003224:	c915                	beqz	a0,80003258 <bmap+0x8a>
    80003226:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    80003228:	08a92023          	sw	a0,128(s2)
    8000322c:	a011                	j	80003230 <bmap+0x62>
    8000322e:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    80003230:	85a6                	mv	a1,s1
    80003232:	00092503          	lw	a0,0(s2)
    80003236:	c33ff0ef          	jal	80002e68 <bread>
    8000323a:	8a2a                	mv	s4,a0
    a = (uint *)bp->data;
    8000323c:	05850793          	addi	a5,a0,88
    if ((addr = a[bn]) == 0) {
    80003240:	02099713          	slli	a4,s3,0x20
    80003244:	01e75593          	srli	a1,a4,0x1e
    80003248:	97ae                	add	a5,a5,a1
    8000324a:	89be                	mv	s3,a5
    8000324c:	4384                	lw	s1,0(a5)
    8000324e:	cc89                	beqz	s1,80003268 <bmap+0x9a>
      if (addr) {
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    80003250:	8552                	mv	a0,s4
    80003252:	d1fff0ef          	jal	80002f70 <brelse>
    return addr;
    80003256:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    80003258:	8526                	mv	a0,s1
    8000325a:	70a2                	ld	ra,40(sp)
    8000325c:	7402                	ld	s0,32(sp)
    8000325e:	64e2                	ld	s1,24(sp)
    80003260:	6942                	ld	s2,16(sp)
    80003262:	69a2                	ld	s3,8(sp)
    80003264:	6145                	addi	sp,sp,48
    80003266:	8082                	ret
      addr = balloc(ip->dev);
    80003268:	00092503          	lw	a0,0(s2)
    8000326c:	e5dff0ef          	jal	800030c8 <balloc>
    80003270:	84aa                	mv	s1,a0
      if (addr) {
    80003272:	dd79                	beqz	a0,80003250 <bmap+0x82>
        a[bn] = addr;
    80003274:	00a9a023          	sw	a0,0(s3)
        log_write(bp);
    80003278:	8552                	mv	a0,s4
    8000327a:	6af000ef          	jal	80004128 <log_write>
    8000327e:	bfc9                	j	80003250 <bmap+0x82>
    80003280:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    80003282:	00004517          	auipc	a0,0x4
    80003286:	1d650513          	addi	a0,a0,470 # 80007458 <etext+0x458>
    8000328a:	dbefd0ef          	jal	80000848 <panic>

000000008000328e <iget>:
{
    8000328e:	7179                	addi	sp,sp,-48
    80003290:	f406                	sd	ra,40(sp)
    80003292:	f022                	sd	s0,32(sp)
    80003294:	ec26                	sd	s1,24(sp)
    80003296:	e84a                	sd	s2,16(sp)
    80003298:	e44e                	sd	s3,8(sp)
    8000329a:	e052                	sd	s4,0(sp)
    8000329c:	1800                	addi	s0,sp,48
    8000329e:	89aa                	mv	s3,a0
    800032a0:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    800032a2:	0001b517          	auipc	a0,0x1b
    800032a6:	c7650513          	addi	a0,a0,-906 # 8001df18 <itable>
    800032aa:	993fd0ef          	jal	80000c3c <acquire>
  empty = 0;
    800032ae:	4901                	li	s2,0
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    800032b0:	0001b497          	auipc	s1,0x1b
    800032b4:	c8048493          	addi	s1,s1,-896 # 8001df30 <itable+0x18>
    800032b8:	0001c697          	auipc	a3,0x1c
    800032bc:	70868693          	addi	a3,a3,1800 # 8001f9c0 <log>
    800032c0:	a819                	j	800032d6 <iget+0x48>
    if (empty == 0 && ip->ref == 0) // Remember empty slot.
    800032c2:	0017b793          	seqz	a5,a5
    800032c6:	00193713          	seqz	a4,s2
    800032ca:	8ff9                	and	a5,a5,a4
    800032cc:	eb85                	bnez	a5,800032fc <iget+0x6e>
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    800032ce:	08848493          	addi	s1,s1,136
    800032d2:	02d48763          	beq	s1,a3,80003300 <iget+0x72>
    if (ip->ref > 0 && ip->dev == dev && ip->inum == inum) {
    800032d6:	449c                	lw	a5,8(s1)
    800032d8:	fef055e3          	blez	a5,800032c2 <iget+0x34>
    800032dc:	4098                	lw	a4,0(s1)
    800032de:	ff3718e3          	bne	a4,s3,800032ce <iget+0x40>
    800032e2:	40d8                	lw	a4,4(s1)
    800032e4:	ff4715e3          	bne	a4,s4,800032ce <iget+0x40>
      ip->ref++;
    800032e8:	2785                	addiw	a5,a5,1
    800032ea:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    800032ec:	0001b517          	auipc	a0,0x1b
    800032f0:	c2c50513          	addi	a0,a0,-980 # 8001df18 <itable>
    800032f4:	9cdfd0ef          	jal	80000cc0 <release>
      return ip;
    800032f8:	8926                	mv	s2,s1
    800032fa:	a025                	j	80003322 <iget+0x94>
      empty = ip;
    800032fc:	8926                	mv	s2,s1
    800032fe:	bfc1                	j	800032ce <iget+0x40>
  if (empty == 0)
    80003300:	02090a63          	beqz	s2,80003334 <iget+0xa6>
  ip->dev = dev;
    80003304:	01392023          	sw	s3,0(s2)
  ip->inum = inum;
    80003308:	01492223          	sw	s4,4(s2)
  ip->ref = 1;
    8000330c:	4785                	li	a5,1
    8000330e:	00f92423          	sw	a5,8(s2)
  ip->valid = 0;
    80003312:	04092023          	sw	zero,64(s2)
  release(&itable.lock);
    80003316:	0001b517          	auipc	a0,0x1b
    8000331a:	c0250513          	addi	a0,a0,-1022 # 8001df18 <itable>
    8000331e:	9a3fd0ef          	jal	80000cc0 <release>
}
    80003322:	854a                	mv	a0,s2
    80003324:	70a2                	ld	ra,40(sp)
    80003326:	7402                	ld	s0,32(sp)
    80003328:	64e2                	ld	s1,24(sp)
    8000332a:	6942                	ld	s2,16(sp)
    8000332c:	69a2                	ld	s3,8(sp)
    8000332e:	6a02                	ld	s4,0(sp)
    80003330:	6145                	addi	sp,sp,48
    80003332:	8082                	ret
    panic("iget: no inodes");
    80003334:	00004517          	auipc	a0,0x4
    80003338:	13c50513          	addi	a0,a0,316 # 80007470 <etext+0x470>
    8000333c:	d0cfd0ef          	jal	80000848 <panic>

0000000080003340 <iinit>:
{
    80003340:	7179                	addi	sp,sp,-48
    80003342:	f406                	sd	ra,40(sp)
    80003344:	f022                	sd	s0,32(sp)
    80003346:	ec26                	sd	s1,24(sp)
    80003348:	e84a                	sd	s2,16(sp)
    8000334a:	e44e                	sd	s3,8(sp)
    8000334c:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    8000334e:	00004597          	auipc	a1,0x4
    80003352:	13258593          	addi	a1,a1,306 # 80007480 <etext+0x480>
    80003356:	0001b517          	auipc	a0,0x1b
    8000335a:	bc250513          	addi	a0,a0,-1086 # 8001df18 <itable>
    8000335e:	85ffd0ef          	jal	80000bbc <initlock>
  for (i = 0; i < NINODE; i++) {
    80003362:	0001b497          	auipc	s1,0x1b
    80003366:	bde48493          	addi	s1,s1,-1058 # 8001df40 <itable+0x28>
    8000336a:	0001c997          	auipc	s3,0x1c
    8000336e:	66698993          	addi	s3,s3,1638 # 8001f9d0 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    80003372:	00004917          	auipc	s2,0x4
    80003376:	11690913          	addi	s2,s2,278 # 80007488 <etext+0x488>
    8000337a:	85ca                	mv	a1,s2
    8000337c:	8526                	mv	a0,s1
    8000337e:	6df000ef          	jal	8000425c <initsleeplock>
  for (i = 0; i < NINODE; i++) {
    80003382:	08848493          	addi	s1,s1,136
    80003386:	ff349ae3          	bne	s1,s3,8000337a <iinit+0x3a>
}
    8000338a:	70a2                	ld	ra,40(sp)
    8000338c:	7402                	ld	s0,32(sp)
    8000338e:	64e2                	ld	s1,24(sp)
    80003390:	6942                	ld	s2,16(sp)
    80003392:	69a2                	ld	s3,8(sp)
    80003394:	6145                	addi	sp,sp,48
    80003396:	8082                	ret

0000000080003398 <ialloc>:
{
    80003398:	7139                	addi	sp,sp,-64
    8000339a:	fc06                	sd	ra,56(sp)
    8000339c:	f822                	sd	s0,48(sp)
    8000339e:	0080                	addi	s0,sp,64
  for (inum = 1; inum < sb.ninodes; inum++) {
    800033a0:	0001b717          	auipc	a4,0x1b
    800033a4:	b6472703          	lw	a4,-1180(a4) # 8001df04 <sb+0xc>
    800033a8:	4785                	li	a5,1
    800033aa:	06e7f063          	bgeu	a5,a4,8000340a <ialloc+0x72>
    800033ae:	f426                	sd	s1,40(sp)
    800033b0:	f04a                	sd	s2,32(sp)
    800033b2:	ec4e                	sd	s3,24(sp)
    800033b4:	e852                	sd	s4,16(sp)
    800033b6:	e456                	sd	s5,8(sp)
    800033b8:	e05a                	sd	s6,0(sp)
    800033ba:	8aaa                	mv	s5,a0
    800033bc:	8b2e                	mv	s6,a1
    800033be:	893e                	mv	s2,a5
    bp = bread(dev, IBLOCK(inum, sb));
    800033c0:	0001ba17          	auipc	s4,0x1b
    800033c4:	b38a0a13          	addi	s4,s4,-1224 # 8001def8 <sb>
    800033c8:	00495593          	srli	a1,s2,0x4
    800033cc:	018a2783          	lw	a5,24(s4)
    800033d0:	9dbd                	addw	a1,a1,a5
    800033d2:	8556                	mv	a0,s5
    800033d4:	a95ff0ef          	jal	80002e68 <bread>
    800033d8:	84aa                	mv	s1,a0
    dip = (struct dinode *)bp->data + inum % IPB;
    800033da:	05850993          	addi	s3,a0,88
    800033de:	00f97793          	andi	a5,s2,15
    800033e2:	079a                	slli	a5,a5,0x6
    800033e4:	99be                	add	s3,s3,a5
    if (dip->type == 0) { // a free inode
    800033e6:	00099783          	lh	a5,0(s3)
    800033ea:	cb9d                	beqz	a5,80003420 <ialloc+0x88>
    brelse(bp);
    800033ec:	b85ff0ef          	jal	80002f70 <brelse>
  for (inum = 1; inum < sb.ninodes; inum++) {
    800033f0:	0905                	addi	s2,s2,1
    800033f2:	00ca2703          	lw	a4,12(s4)
    800033f6:	0009079b          	sext.w	a5,s2
    800033fa:	fce7e7e3          	bltu	a5,a4,800033c8 <ialloc+0x30>
    800033fe:	74a2                	ld	s1,40(sp)
    80003400:	7902                	ld	s2,32(sp)
    80003402:	69e2                	ld	s3,24(sp)
    80003404:	6a42                	ld	s4,16(sp)
    80003406:	6aa2                	ld	s5,8(sp)
    80003408:	6b02                	ld	s6,0(sp)
  printk("ialloc: no inodes\n");
    8000340a:	00004517          	auipc	a0,0x4
    8000340e:	08650513          	addi	a0,a0,134 # 80007490 <etext+0x490>
    80003412:	8fefd0ef          	jal	80000510 <printk>
  return 0;
    80003416:	4501                	li	a0,0
}
    80003418:	70e2                	ld	ra,56(sp)
    8000341a:	7442                	ld	s0,48(sp)
    8000341c:	6121                	addi	sp,sp,64
    8000341e:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    80003420:	04000613          	li	a2,64
    80003424:	4581                	li	a1,0
    80003426:	854e                	mv	a0,s3
    80003428:	8d1fd0ef          	jal	80000cf8 <memset>
      dip->type = type;
    8000342c:	01699023          	sh	s6,0(s3)
      log_write(bp); // mark it allocated on the disk
    80003430:	8526                	mv	a0,s1
    80003432:	4f7000ef          	jal	80004128 <log_write>
      brelse(bp);
    80003436:	8526                	mv	a0,s1
    80003438:	b39ff0ef          	jal	80002f70 <brelse>
      return iget(dev, inum);
    8000343c:	0009059b          	sext.w	a1,s2
    80003440:	8556                	mv	a0,s5
    80003442:	e4dff0ef          	jal	8000328e <iget>
    80003446:	74a2                	ld	s1,40(sp)
    80003448:	7902                	ld	s2,32(sp)
    8000344a:	69e2                	ld	s3,24(sp)
    8000344c:	6a42                	ld	s4,16(sp)
    8000344e:	6aa2                	ld	s5,8(sp)
    80003450:	6b02                	ld	s6,0(sp)
    80003452:	b7d9                	j	80003418 <ialloc+0x80>

0000000080003454 <iupdate>:
{
    80003454:	1101                	addi	sp,sp,-32
    80003456:	ec06                	sd	ra,24(sp)
    80003458:	e822                	sd	s0,16(sp)
    8000345a:	e426                	sd	s1,8(sp)
    8000345c:	e04a                	sd	s2,0(sp)
    8000345e:	1000                	addi	s0,sp,32
    80003460:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003462:	415c                	lw	a5,4(a0)
    80003464:	0047d79b          	srliw	a5,a5,0x4
    80003468:	0001b597          	auipc	a1,0x1b
    8000346c:	aa85a583          	lw	a1,-1368(a1) # 8001df10 <sb+0x18>
    80003470:	9dbd                	addw	a1,a1,a5
    80003472:	4108                	lw	a0,0(a0)
    80003474:	9f5ff0ef          	jal	80002e68 <bread>
    80003478:	892a                	mv	s2,a0
  dip = (struct dinode *)bp->data + ip->inum % IPB;
    8000347a:	05850793          	addi	a5,a0,88
    8000347e:	40d8                	lw	a4,4(s1)
    80003480:	8b3d                	andi	a4,a4,15
    80003482:	071a                	slli	a4,a4,0x6
    80003484:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    80003486:	04449703          	lh	a4,68(s1)
    8000348a:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    8000348e:	04649703          	lh	a4,70(s1)
    80003492:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    80003496:	04849703          	lh	a4,72(s1)
    8000349a:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    8000349e:	04a49703          	lh	a4,74(s1)
    800034a2:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    800034a6:	44f8                	lw	a4,76(s1)
    800034a8:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    800034aa:	03400613          	li	a2,52
    800034ae:	05048593          	addi	a1,s1,80
    800034b2:	00c78513          	addi	a0,a5,12
    800034b6:	89ffd0ef          	jal	80000d54 <memmove>
  log_write(bp);
    800034ba:	854a                	mv	a0,s2
    800034bc:	46d000ef          	jal	80004128 <log_write>
  brelse(bp);
    800034c0:	854a                	mv	a0,s2
    800034c2:	aafff0ef          	jal	80002f70 <brelse>
}
    800034c6:	60e2                	ld	ra,24(sp)
    800034c8:	6442                	ld	s0,16(sp)
    800034ca:	64a2                	ld	s1,8(sp)
    800034cc:	6902                	ld	s2,0(sp)
    800034ce:	6105                	addi	sp,sp,32
    800034d0:	8082                	ret

00000000800034d2 <idup>:
{
    800034d2:	1101                	addi	sp,sp,-32
    800034d4:	ec06                	sd	ra,24(sp)
    800034d6:	e822                	sd	s0,16(sp)
    800034d8:	e426                	sd	s1,8(sp)
    800034da:	1000                	addi	s0,sp,32
    800034dc:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800034de:	0001b517          	auipc	a0,0x1b
    800034e2:	a3a50513          	addi	a0,a0,-1478 # 8001df18 <itable>
    800034e6:	f56fd0ef          	jal	80000c3c <acquire>
  ip->ref++;
    800034ea:	449c                	lw	a5,8(s1)
    800034ec:	2785                	addiw	a5,a5,1
    800034ee:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800034f0:	0001b517          	auipc	a0,0x1b
    800034f4:	a2850513          	addi	a0,a0,-1496 # 8001df18 <itable>
    800034f8:	fc8fd0ef          	jal	80000cc0 <release>
}
    800034fc:	8526                	mv	a0,s1
    800034fe:	60e2                	ld	ra,24(sp)
    80003500:	6442                	ld	s0,16(sp)
    80003502:	64a2                	ld	s1,8(sp)
    80003504:	6105                	addi	sp,sp,32
    80003506:	8082                	ret

0000000080003508 <ilock>:
{
    80003508:	1101                	addi	sp,sp,-32
    8000350a:	ec06                	sd	ra,24(sp)
    8000350c:	e822                	sd	s0,16(sp)
    8000350e:	e426                	sd	s1,8(sp)
    80003510:	1000                	addi	s0,sp,32
  if (ip == 0 || ip->ref < 1)
    80003512:	cd19                	beqz	a0,80003530 <ilock+0x28>
    80003514:	84aa                	mv	s1,a0
    80003516:	451c                	lw	a5,8(a0)
    80003518:	00f05c63          	blez	a5,80003530 <ilock+0x28>
  acquiresleep(&ip->lock);
    8000351c:	0541                	addi	a0,a0,16
    8000351e:	575000ef          	jal	80004292 <acquiresleep>
  if (ip->valid == 0) {
    80003522:	40bc                	lw	a5,64(s1)
    80003524:	cf89                	beqz	a5,8000353e <ilock+0x36>
}
    80003526:	60e2                	ld	ra,24(sp)
    80003528:	6442                	ld	s0,16(sp)
    8000352a:	64a2                	ld	s1,8(sp)
    8000352c:	6105                	addi	sp,sp,32
    8000352e:	8082                	ret
    80003530:	e04a                	sd	s2,0(sp)
    panic("ilock");
    80003532:	00004517          	auipc	a0,0x4
    80003536:	f7650513          	addi	a0,a0,-138 # 800074a8 <etext+0x4a8>
    8000353a:	b0efd0ef          	jal	80000848 <panic>
    8000353e:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003540:	40dc                	lw	a5,4(s1)
    80003542:	0047d79b          	srliw	a5,a5,0x4
    80003546:	0001b597          	auipc	a1,0x1b
    8000354a:	9ca5a583          	lw	a1,-1590(a1) # 8001df10 <sb+0x18>
    8000354e:	9dbd                	addw	a1,a1,a5
    80003550:	4088                	lw	a0,0(s1)
    80003552:	917ff0ef          	jal	80002e68 <bread>
    80003556:	892a                	mv	s2,a0
    dip = (struct dinode *)bp->data + ip->inum % IPB;
    80003558:	05850593          	addi	a1,a0,88
    8000355c:	40dc                	lw	a5,4(s1)
    8000355e:	8bbd                	andi	a5,a5,15
    80003560:	079a                	slli	a5,a5,0x6
    80003562:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    80003564:	00059783          	lh	a5,0(a1)
    80003568:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    8000356c:	00259783          	lh	a5,2(a1)
    80003570:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    80003574:	00459783          	lh	a5,4(a1)
    80003578:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    8000357c:	00659783          	lh	a5,6(a1)
    80003580:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    80003584:	459c                	lw	a5,8(a1)
    80003586:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    80003588:	03400613          	li	a2,52
    8000358c:	05b1                	addi	a1,a1,12
    8000358e:	05048513          	addi	a0,s1,80
    80003592:	fc2fd0ef          	jal	80000d54 <memmove>
    brelse(bp);
    80003596:	854a                	mv	a0,s2
    80003598:	9d9ff0ef          	jal	80002f70 <brelse>
    ip->valid = 1;
    8000359c:	4785                	li	a5,1
    8000359e:	c0bc                	sw	a5,64(s1)
    if (ip->type == 0)
    800035a0:	04449783          	lh	a5,68(s1)
    800035a4:	c399                	beqz	a5,800035aa <ilock+0xa2>
    800035a6:	6902                	ld	s2,0(sp)
    800035a8:	bfbd                	j	80003526 <ilock+0x1e>
      panic("ilock: no type");
    800035aa:	00004517          	auipc	a0,0x4
    800035ae:	f0650513          	addi	a0,a0,-250 # 800074b0 <etext+0x4b0>
    800035b2:	a96fd0ef          	jal	80000848 <panic>

00000000800035b6 <iunlock>:
{
    800035b6:	1101                	addi	sp,sp,-32
    800035b8:	ec06                	sd	ra,24(sp)
    800035ba:	e822                	sd	s0,16(sp)
    800035bc:	e426                	sd	s1,8(sp)
    800035be:	e04a                	sd	s2,0(sp)
    800035c0:	1000                	addi	s0,sp,32
  if (ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    800035c2:	c505                	beqz	a0,800035ea <iunlock+0x34>
    800035c4:	84aa                	mv	s1,a0
    800035c6:	01050913          	addi	s2,a0,16
    800035ca:	854a                	mv	a0,s2
    800035cc:	553000ef          	jal	8000431e <holdingsleep>
    800035d0:	cd09                	beqz	a0,800035ea <iunlock+0x34>
    800035d2:	449c                	lw	a5,8(s1)
    800035d4:	00f05b63          	blez	a5,800035ea <iunlock+0x34>
  releasesleep(&ip->lock);
    800035d8:	854a                	mv	a0,s2
    800035da:	50d000ef          	jal	800042e6 <releasesleep>
}
    800035de:	60e2                	ld	ra,24(sp)
    800035e0:	6442                	ld	s0,16(sp)
    800035e2:	64a2                	ld	s1,8(sp)
    800035e4:	6902                	ld	s2,0(sp)
    800035e6:	6105                	addi	sp,sp,32
    800035e8:	8082                	ret
    panic("iunlock");
    800035ea:	00004517          	auipc	a0,0x4
    800035ee:	ed650513          	addi	a0,a0,-298 # 800074c0 <etext+0x4c0>
    800035f2:	a56fd0ef          	jal	80000848 <panic>

00000000800035f6 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    800035f6:	7179                	addi	sp,sp,-48
    800035f8:	f406                	sd	ra,40(sp)
    800035fa:	f022                	sd	s0,32(sp)
    800035fc:	ec26                	sd	s1,24(sp)
    800035fe:	e84a                	sd	s2,16(sp)
    80003600:	e44e                	sd	s3,8(sp)
    80003602:	1800                	addi	s0,sp,48
    80003604:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for (i = 0; i < NDIRECT; i++) {
    80003606:	05050493          	addi	s1,a0,80
    8000360a:	08050913          	addi	s2,a0,128
    8000360e:	a021                	j	80003616 <itrunc+0x20>
    80003610:	0491                	addi	s1,s1,4
    80003612:	01248b63          	beq	s1,s2,80003628 <itrunc+0x32>
    if (ip->addrs[i]) {
    80003616:	408c                	lw	a1,0(s1)
    80003618:	dde5                	beqz	a1,80003610 <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    8000361a:	0009a503          	lw	a0,0(s3)
    8000361e:	a3fff0ef          	jal	8000305c <bfree>
      ip->addrs[i] = 0;
    80003622:	0004a023          	sw	zero,0(s1)
    80003626:	b7ed                	j	80003610 <itrunc+0x1a>
    }
  }

  if (ip->addrs[NDIRECT]) {
    80003628:	0809a583          	lw	a1,128(s3)
    8000362c:	ed89                	bnez	a1,80003646 <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    8000362e:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    80003632:	854e                	mv	a0,s3
    80003634:	e21ff0ef          	jal	80003454 <iupdate>
}
    80003638:	70a2                	ld	ra,40(sp)
    8000363a:	7402                	ld	s0,32(sp)
    8000363c:	64e2                	ld	s1,24(sp)
    8000363e:	6942                	ld	s2,16(sp)
    80003640:	69a2                	ld	s3,8(sp)
    80003642:	6145                	addi	sp,sp,48
    80003644:	8082                	ret
    80003646:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    80003648:	0009a503          	lw	a0,0(s3)
    8000364c:	81dff0ef          	jal	80002e68 <bread>
    80003650:	8a2a                	mv	s4,a0
    for (j = 0; j < NINDIRECT; j++) {
    80003652:	05850493          	addi	s1,a0,88
    80003656:	45850913          	addi	s2,a0,1112
    8000365a:	a021                	j	80003662 <itrunc+0x6c>
    8000365c:	0491                	addi	s1,s1,4
    8000365e:	01248963          	beq	s1,s2,80003670 <itrunc+0x7a>
      if (a[j])
    80003662:	408c                	lw	a1,0(s1)
    80003664:	dde5                	beqz	a1,8000365c <itrunc+0x66>
        bfree(ip->dev, a[j]);
    80003666:	0009a503          	lw	a0,0(s3)
    8000366a:	9f3ff0ef          	jal	8000305c <bfree>
    8000366e:	b7fd                	j	8000365c <itrunc+0x66>
    brelse(bp);
    80003670:	8552                	mv	a0,s4
    80003672:	8ffff0ef          	jal	80002f70 <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80003676:	0809a583          	lw	a1,128(s3)
    8000367a:	0009a503          	lw	a0,0(s3)
    8000367e:	9dfff0ef          	jal	8000305c <bfree>
    ip->addrs[NDIRECT] = 0;
    80003682:	0809a023          	sw	zero,128(s3)
    80003686:	6a02                	ld	s4,0(sp)
    80003688:	b75d                	j	8000362e <itrunc+0x38>

000000008000368a <iput>:
{
    8000368a:	7179                	addi	sp,sp,-48
    8000368c:	f406                	sd	ra,40(sp)
    8000368e:	f022                	sd	s0,32(sp)
    80003690:	ec26                	sd	s1,24(sp)
    80003692:	1800                	addi	s0,sp,48
    80003694:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003696:	0001b517          	auipc	a0,0x1b
    8000369a:	88250513          	addi	a0,a0,-1918 # 8001df18 <itable>
    8000369e:	d9efd0ef          	jal	80000c3c <acquire>
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    800036a2:	449c                	lw	a5,8(s1)
    800036a4:	4705                	li	a4,1
    800036a6:	00e78f63          	beq	a5,a4,800036c4 <iput+0x3a>
  ip->ref--;
    800036aa:	37fd                	addiw	a5,a5,-1
    800036ac:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800036ae:	0001b517          	auipc	a0,0x1b
    800036b2:	86a50513          	addi	a0,a0,-1942 # 8001df18 <itable>
    800036b6:	e0afd0ef          	jal	80000cc0 <release>
}
    800036ba:	70a2                	ld	ra,40(sp)
    800036bc:	7402                	ld	s0,32(sp)
    800036be:	64e2                	ld	s1,24(sp)
    800036c0:	6145                	addi	sp,sp,48
    800036c2:	8082                	ret
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    800036c4:	40b8                	lw	a4,64(s1)
    800036c6:	d375                	beqz	a4,800036aa <iput+0x20>
    800036c8:	e84a                	sd	s2,16(sp)
    800036ca:	e052                	sd	s4,0(sp)
  uint dev = ip->dev, inum = ip->inum;
    800036cc:	0004aa03          	lw	s4,0(s1)
    800036d0:	0044a903          	lw	s2,4(s1)
  if (last) {
    800036d4:	04a49703          	lh	a4,74(s1)
    800036d8:	ef3d                	bnez	a4,80003756 <iput+0xcc>
    800036da:	e44e                	sd	s3,8(sp)
    acquiresleep(&ip->lock);
    800036dc:	01048793          	addi	a5,s1,16
    800036e0:	89be                	mv	s3,a5
    800036e2:	853e                	mv	a0,a5
    800036e4:	3af000ef          	jal	80004292 <acquiresleep>
    release(&itable.lock);
    800036e8:	0001b517          	auipc	a0,0x1b
    800036ec:	83050513          	addi	a0,a0,-2000 # 8001df18 <itable>
    800036f0:	dd0fd0ef          	jal	80000cc0 <release>
    itrunc(ip); // free the data blocks (type stays nonzero on disk)
    800036f4:	8526                	mv	a0,s1
    800036f6:	f01ff0ef          	jal	800035f6 <itrunc>
    ip->valid = 0;
    800036fa:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    800036fe:	854e                	mv	a0,s3
    80003700:	3e7000ef          	jal	800042e6 <releasesleep>
    acquire(&itable.lock);
    80003704:	0001b517          	auipc	a0,0x1b
    80003708:	81450513          	addi	a0,a0,-2028 # 8001df18 <itable>
    8000370c:	d30fd0ef          	jal	80000c3c <acquire>
  ip->ref--;
    80003710:	449c                	lw	a5,8(s1)
    80003712:	37fd                	addiw	a5,a5,-1
    80003714:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003716:	0001b517          	auipc	a0,0x1b
    8000371a:	80250513          	addi	a0,a0,-2046 # 8001df18 <itable>
    8000371e:	da2fd0ef          	jal	80000cc0 <release>
  struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003722:	0049579b          	srliw	a5,s2,0x4
    80003726:	0001a597          	auipc	a1,0x1a
    8000372a:	7ea5a583          	lw	a1,2026(a1) # 8001df10 <sb+0x18>
    8000372e:	9dbd                	addw	a1,a1,a5
    80003730:	8552                	mv	a0,s4
    80003732:	f36ff0ef          	jal	80002e68 <bread>
    80003736:	84aa                	mv	s1,a0
  struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    80003738:	00f97793          	andi	a5,s2,15
  dip->type = 0;
    8000373c:	079a                	slli	a5,a5,0x6
    8000373e:	97aa                	add	a5,a5,a0
    80003740:	04079c23          	sh	zero,88(a5)
  log_write(bp);
    80003744:	1e5000ef          	jal	80004128 <log_write>
  brelse(bp);
    80003748:	8526                	mv	a0,s1
    8000374a:	827ff0ef          	jal	80002f70 <brelse>
}
    8000374e:	6942                	ld	s2,16(sp)
    80003750:	69a2                	ld	s3,8(sp)
    80003752:	6a02                	ld	s4,0(sp)
    80003754:	b79d                	j	800036ba <iput+0x30>
    80003756:	6942                	ld	s2,16(sp)
    80003758:	6a02                	ld	s4,0(sp)
    8000375a:	bf81                	j	800036aa <iput+0x20>

000000008000375c <iunlockput>:
{
    8000375c:	1101                	addi	sp,sp,-32
    8000375e:	ec06                	sd	ra,24(sp)
    80003760:	e822                	sd	s0,16(sp)
    80003762:	e426                	sd	s1,8(sp)
    80003764:	1000                	addi	s0,sp,32
    80003766:	84aa                	mv	s1,a0
  iunlock(ip);
    80003768:	e4fff0ef          	jal	800035b6 <iunlock>
  iput(ip);
    8000376c:	8526                	mv	a0,s1
    8000376e:	f1dff0ef          	jal	8000368a <iput>
}
    80003772:	60e2                	ld	ra,24(sp)
    80003774:	6442                	ld	s0,16(sp)
    80003776:	64a2                	ld	s1,8(sp)
    80003778:	6105                	addi	sp,sp,32
    8000377a:	8082                	ret

000000008000377c <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    8000377c:	0001a717          	auipc	a4,0x1a
    80003780:	78872703          	lw	a4,1928(a4) # 8001df04 <sb+0xc>
    80003784:	4785                	li	a5,1
    80003786:	0ae7fe63          	bgeu	a5,a4,80003842 <ireclaim+0xc6>
{
    8000378a:	7139                	addi	sp,sp,-64
    8000378c:	fc06                	sd	ra,56(sp)
    8000378e:	f822                	sd	s0,48(sp)
    80003790:	f426                	sd	s1,40(sp)
    80003792:	f04a                	sd	s2,32(sp)
    80003794:	ec4e                	sd	s3,24(sp)
    80003796:	e852                	sd	s4,16(sp)
    80003798:	e456                	sd	s5,8(sp)
    8000379a:	e05a                	sd	s6,0(sp)
    8000379c:	0080                	addi	s0,sp,64
    8000379e:	8aaa                	mv	s5,a0
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800037a0:	84be                	mv	s1,a5
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    800037a2:	0001aa17          	auipc	s4,0x1a
    800037a6:	756a0a13          	addi	s4,s4,1878 # 8001def8 <sb>
      printk("ireclaim: orphaned inode %d\n", inum);
    800037aa:	00004b17          	auipc	s6,0x4
    800037ae:	d1eb0b13          	addi	s6,s6,-738 # 800074c8 <etext+0x4c8>
    800037b2:	a099                	j	800037f8 <ireclaim+0x7c>
    800037b4:	85ce                	mv	a1,s3
    800037b6:	855a                	mv	a0,s6
    800037b8:	d59fc0ef          	jal	80000510 <printk>
      ip = iget(dev, inum);
    800037bc:	85ce                	mv	a1,s3
    800037be:	8556                	mv	a0,s5
    800037c0:	acfff0ef          	jal	8000328e <iget>
    800037c4:	89aa                	mv	s3,a0
    brelse(bp);
    800037c6:	854a                	mv	a0,s2
    800037c8:	fa8ff0ef          	jal	80002f70 <brelse>
    if (ip) {
    800037cc:	00098f63          	beqz	s3,800037ea <ireclaim+0x6e>
      begin_op();
    800037d0:	7aa000ef          	jal	80003f7a <begin_op>
      ilock(ip);
    800037d4:	854e                	mv	a0,s3
    800037d6:	d33ff0ef          	jal	80003508 <ilock>
      iunlock(ip);
    800037da:	854e                	mv	a0,s3
    800037dc:	ddbff0ef          	jal	800035b6 <iunlock>
      iput(ip);
    800037e0:	854e                	mv	a0,s3
    800037e2:	ea9ff0ef          	jal	8000368a <iput>
      end_op();
    800037e6:	021000ef          	jal	80004006 <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800037ea:	0485                	addi	s1,s1,1
    800037ec:	00ca2703          	lw	a4,12(s4)
    800037f0:	0004879b          	sext.w	a5,s1
    800037f4:	02e7fd63          	bgeu	a5,a4,8000382e <ireclaim+0xb2>
    800037f8:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    800037fc:	0044d593          	srli	a1,s1,0x4
    80003800:	018a2783          	lw	a5,24(s4)
    80003804:	9dbd                	addw	a1,a1,a5
    80003806:	8556                	mv	a0,s5
    80003808:	e60ff0ef          	jal	80002e68 <bread>
    8000380c:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    8000380e:	05850793          	addi	a5,a0,88
    80003812:	00f9f713          	andi	a4,s3,15
    80003816:	071a                	slli	a4,a4,0x6
    80003818:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) { // is an orphaned inode
    8000381a:	00079703          	lh	a4,0(a5)
    8000381e:	c701                	beqz	a4,80003826 <ireclaim+0xaa>
    80003820:	00679783          	lh	a5,6(a5)
    80003824:	dbc1                	beqz	a5,800037b4 <ireclaim+0x38>
    brelse(bp);
    80003826:	854a                	mv	a0,s2
    80003828:	f48ff0ef          	jal	80002f70 <brelse>
    if (ip) {
    8000382c:	bf7d                	j	800037ea <ireclaim+0x6e>
}
    8000382e:	70e2                	ld	ra,56(sp)
    80003830:	7442                	ld	s0,48(sp)
    80003832:	74a2                	ld	s1,40(sp)
    80003834:	7902                	ld	s2,32(sp)
    80003836:	69e2                	ld	s3,24(sp)
    80003838:	6a42                	ld	s4,16(sp)
    8000383a:	6aa2                	ld	s5,8(sp)
    8000383c:	6b02                	ld	s6,0(sp)
    8000383e:	6121                	addi	sp,sp,64
    80003840:	8082                	ret
    80003842:	8082                	ret

0000000080003844 <fsinit>:
{
    80003844:	1101                	addi	sp,sp,-32
    80003846:	ec06                	sd	ra,24(sp)
    80003848:	e822                	sd	s0,16(sp)
    8000384a:	e426                	sd	s1,8(sp)
    8000384c:	e04a                	sd	s2,0(sp)
    8000384e:	1000                	addi	s0,sp,32
    80003850:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    80003852:	4585                	li	a1,1
    80003854:	e14ff0ef          	jal	80002e68 <bread>
    80003858:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    8000385a:	02000613          	li	a2,32
    8000385e:	05850593          	addi	a1,a0,88
    80003862:	0001a517          	auipc	a0,0x1a
    80003866:	69650513          	addi	a0,a0,1686 # 8001def8 <sb>
    8000386a:	ceafd0ef          	jal	80000d54 <memmove>
  brelse(bp);
    8000386e:	8526                	mv	a0,s1
    80003870:	f00ff0ef          	jal	80002f70 <brelse>
  if (sb.magic != FSMAGIC)
    80003874:	0001a717          	auipc	a4,0x1a
    80003878:	68472703          	lw	a4,1668(a4) # 8001def8 <sb>
    8000387c:	102037b7          	lui	a5,0x10203
    80003880:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80003884:	02f71263          	bne	a4,a5,800038a8 <fsinit+0x64>
  initlog(dev, &sb);
    80003888:	0001a597          	auipc	a1,0x1a
    8000388c:	67058593          	addi	a1,a1,1648 # 8001def8 <sb>
    80003890:	854a                	mv	a0,s2
    80003892:	666000ef          	jal	80003ef8 <initlog>
  ireclaim(dev);
    80003896:	854a                	mv	a0,s2
    80003898:	ee5ff0ef          	jal	8000377c <ireclaim>
}
    8000389c:	60e2                	ld	ra,24(sp)
    8000389e:	6442                	ld	s0,16(sp)
    800038a0:	64a2                	ld	s1,8(sp)
    800038a2:	6902                	ld	s2,0(sp)
    800038a4:	6105                	addi	sp,sp,32
    800038a6:	8082                	ret
    panic("invalid file system");
    800038a8:	00004517          	auipc	a0,0x4
    800038ac:	c4050513          	addi	a0,a0,-960 # 800074e8 <etext+0x4e8>
    800038b0:	f99fc0ef          	jal	80000848 <panic>

00000000800038b4 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    800038b4:	1141                	addi	sp,sp,-16
    800038b6:	e406                	sd	ra,8(sp)
    800038b8:	e022                	sd	s0,0(sp)
    800038ba:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    800038bc:	411c                	lw	a5,0(a0)
    800038be:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    800038c0:	415c                	lw	a5,4(a0)
    800038c2:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    800038c4:	04451783          	lh	a5,68(a0)
    800038c8:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    800038cc:	04a51783          	lh	a5,74(a0)
    800038d0:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    800038d4:	04c56783          	lwu	a5,76(a0)
    800038d8:	e99c                	sd	a5,16(a1)
}
    800038da:	60a2                	ld	ra,8(sp)
    800038dc:	6402                	ld	s0,0(sp)
    800038de:	0141                	addi	sp,sp,16
    800038e0:	8082                	ret

00000000800038e2 <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    800038e2:	457c                	lw	a5,76(a0)
    800038e4:	0ed7e663          	bltu	a5,a3,800039d0 <readi+0xee>
{
    800038e8:	7159                	addi	sp,sp,-112
    800038ea:	f486                	sd	ra,104(sp)
    800038ec:	f0a2                	sd	s0,96(sp)
    800038ee:	eca6                	sd	s1,88(sp)
    800038f0:	e0d2                	sd	s4,64(sp)
    800038f2:	fc56                	sd	s5,56(sp)
    800038f4:	f85a                	sd	s6,48(sp)
    800038f6:	f45e                	sd	s7,40(sp)
    800038f8:	1880                	addi	s0,sp,112
    800038fa:	8b2a                	mv	s6,a0
    800038fc:	8bae                	mv	s7,a1
    800038fe:	8a32                	mv	s4,a2
    80003900:	84b6                	mv	s1,a3
    80003902:	8aba                	mv	s5,a4
  if (off > ip->size || off + n < off)
    80003904:	9f35                	addw	a4,a4,a3
    return 0;
    80003906:	4501                	li	a0,0
  if (off > ip->size || off + n < off)
    80003908:	0ad76b63          	bltu	a4,a3,800039be <readi+0xdc>
    8000390c:	e4ce                	sd	s3,72(sp)
  if (off + n > ip->size)
    8000390e:	00e7f463          	bgeu	a5,a4,80003916 <readi+0x34>
    n = ip->size - off;
    80003912:	40d78abb          	subw	s5,a5,a3

  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003916:	080a8b63          	beqz	s5,800039ac <readi+0xca>
    8000391a:	e8ca                	sd	s2,80(sp)
    8000391c:	f062                	sd	s8,32(sp)
    8000391e:	ec66                	sd	s9,24(sp)
    80003920:	e86a                	sd	s10,16(sp)
    80003922:	e46e                	sd	s11,8(sp)
    80003924:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80003926:	40000c93          	li	s9,1024
    if (either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    8000392a:	5c7d                	li	s8,-1
    8000392c:	a80d                	j	8000395e <readi+0x7c>
    8000392e:	020d1d93          	slli	s11,s10,0x20
    80003932:	020ddd93          	srli	s11,s11,0x20
    80003936:	05890613          	addi	a2,s2,88
    8000393a:	86ee                	mv	a3,s11
    8000393c:	963e                	add	a2,a2,a5
    8000393e:	85d2                	mv	a1,s4
    80003940:	855e                	mv	a0,s7
    80003942:	af9fe0ef          	jal	8000243a <either_copyout>
    80003946:	05850363          	beq	a0,s8,8000398c <readi+0xaa>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    8000394a:	854a                	mv	a0,s2
    8000394c:	e24ff0ef          	jal	80002f70 <brelse>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003950:	013d09bb          	addw	s3,s10,s3
    80003954:	009d04bb          	addw	s1,s10,s1
    80003958:	9a6e                	add	s4,s4,s11
    8000395a:	0559f363          	bgeu	s3,s5,800039a0 <readi+0xbe>
    uint addr = bmap(ip, off / BSIZE);
    8000395e:	00a4d59b          	srliw	a1,s1,0xa
    80003962:	855a                	mv	a0,s6
    80003964:	86bff0ef          	jal	800031ce <bmap>
    80003968:	85aa                	mv	a1,a0
    if (addr == 0)
    8000396a:	c139                	beqz	a0,800039b0 <readi+0xce>
    bp = bread(ip->dev, addr);
    8000396c:	000b2503          	lw	a0,0(s6)
    80003970:	cf8ff0ef          	jal	80002e68 <bread>
    80003974:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80003976:	3ff4f793          	andi	a5,s1,1023
    8000397a:	40fc873b          	subw	a4,s9,a5
    8000397e:	413a86bb          	subw	a3,s5,s3
    80003982:	8d3a                	mv	s10,a4
    80003984:	fae6f5e3          	bgeu	a3,a4,8000392e <readi+0x4c>
    80003988:	8d36                	mv	s10,a3
    8000398a:	b755                	j	8000392e <readi+0x4c>
      brelse(bp);
    8000398c:	854a                	mv	a0,s2
    8000398e:	de2ff0ef          	jal	80002f70 <brelse>
      tot = -1;
    80003992:	59fd                	li	s3,-1
      break;
    80003994:	6946                	ld	s2,80(sp)
    80003996:	7c02                	ld	s8,32(sp)
    80003998:	6ce2                	ld	s9,24(sp)
    8000399a:	6d42                	ld	s10,16(sp)
    8000399c:	6da2                	ld	s11,8(sp)
    8000399e:	a831                	j	800039ba <readi+0xd8>
    800039a0:	6946                	ld	s2,80(sp)
    800039a2:	7c02                	ld	s8,32(sp)
    800039a4:	6ce2                	ld	s9,24(sp)
    800039a6:	6d42                	ld	s10,16(sp)
    800039a8:	6da2                	ld	s11,8(sp)
    800039aa:	a801                	j	800039ba <readi+0xd8>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    800039ac:	89d6                	mv	s3,s5
    800039ae:	a031                	j	800039ba <readi+0xd8>
    800039b0:	6946                	ld	s2,80(sp)
    800039b2:	7c02                	ld	s8,32(sp)
    800039b4:	6ce2                	ld	s9,24(sp)
    800039b6:	6d42                	ld	s10,16(sp)
    800039b8:	6da2                	ld	s11,8(sp)
  }
  return tot;
    800039ba:	854e                	mv	a0,s3
    800039bc:	69a6                	ld	s3,72(sp)
}
    800039be:	70a6                	ld	ra,104(sp)
    800039c0:	7406                	ld	s0,96(sp)
    800039c2:	64e6                	ld	s1,88(sp)
    800039c4:	6a06                	ld	s4,64(sp)
    800039c6:	7ae2                	ld	s5,56(sp)
    800039c8:	7b42                	ld	s6,48(sp)
    800039ca:	7ba2                	ld	s7,40(sp)
    800039cc:	6165                	addi	sp,sp,112
    800039ce:	8082                	ret
    return 0;
    800039d0:	4501                	li	a0,0
}
    800039d2:	8082                	ret

00000000800039d4 <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    800039d4:	457c                	lw	a5,76(a0)
    800039d6:	10d7e163          	bltu	a5,a3,80003ad8 <writei+0x104>
{
    800039da:	7159                	addi	sp,sp,-112
    800039dc:	f486                	sd	ra,104(sp)
    800039de:	f0a2                	sd	s0,96(sp)
    800039e0:	e8ca                	sd	s2,80(sp)
    800039e2:	e0d2                	sd	s4,64(sp)
    800039e4:	fc56                	sd	s5,56(sp)
    800039e6:	f85a                	sd	s6,48(sp)
    800039e8:	f45e                	sd	s7,40(sp)
    800039ea:	1880                	addi	s0,sp,112
    800039ec:	8aaa                	mv	s5,a0
    800039ee:	8bae                	mv	s7,a1
    800039f0:	8a32                	mv	s4,a2
    800039f2:	8936                	mv	s2,a3
    800039f4:	8b3a                	mv	s6,a4
  if (off > ip->size || off + n < off)
    800039f6:	9f35                	addw	a4,a4,a3
    return -1;
  if (off + n > MAXFILE * BSIZE)
    800039f8:	000437b7          	lui	a5,0x43
    800039fc:	00e7b7b3          	sltu	a5,a5,a4
  if (off > ip->size || off + n < off)
    80003a00:	00d73733          	sltu	a4,a4,a3
  if (off + n > MAXFILE * BSIZE)
    80003a04:	8fd9                	or	a5,a5,a4
    80003a06:	ef91                	bnez	a5,80003a22 <writei+0x4e>
    80003a08:	e4ce                	sd	s3,72(sp)
    return -1;

  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003a0a:	0a0b0f63          	beqz	s6,80003ac8 <writei+0xf4>
    80003a0e:	eca6                	sd	s1,88(sp)
    80003a10:	f062                	sd	s8,32(sp)
    80003a12:	ec66                	sd	s9,24(sp)
    80003a14:	e86a                	sd	s10,16(sp)
    80003a16:	e46e                	sd	s11,8(sp)
    80003a18:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80003a1a:	40000c93          	li	s9,1024
    if (either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80003a1e:	5c7d                	li	s8,-1
    80003a20:	a835                	j	80003a5c <writei+0x88>
    return -1;
    80003a22:	557d                	li	a0,-1
    80003a24:	a849                	j	80003ab6 <writei+0xe2>
    if (either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80003a26:	020d1d93          	slli	s11,s10,0x20
    80003a2a:	020ddd93          	srli	s11,s11,0x20
    80003a2e:	05848513          	addi	a0,s1,88
    80003a32:	86ee                	mv	a3,s11
    80003a34:	8652                	mv	a2,s4
    80003a36:	85de                	mv	a1,s7
    80003a38:	953e                	add	a0,a0,a5
    80003a3a:	a4dfe0ef          	jal	80002486 <either_copyin>
    80003a3e:	05850663          	beq	a0,s8,80003a8a <writei+0xb6>
      // Might have partially updated the block, so we need to log it.
      log_write(bp);
      brelse(bp);
      break;
    }
    log_write(bp);
    80003a42:	8526                	mv	a0,s1
    80003a44:	6e4000ef          	jal	80004128 <log_write>
    brelse(bp);
    80003a48:	8526                	mv	a0,s1
    80003a4a:	d26ff0ef          	jal	80002f70 <brelse>
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003a4e:	013d09bb          	addw	s3,s10,s3
    80003a52:	012d093b          	addw	s2,s10,s2
    80003a56:	9a6e                	add	s4,s4,s11
    80003a58:	0369ff63          	bgeu	s3,s6,80003a96 <writei+0xc2>
    uint addr = bmap(ip, off / BSIZE);
    80003a5c:	00a9559b          	srliw	a1,s2,0xa
    80003a60:	8556                	mv	a0,s5
    80003a62:	f6cff0ef          	jal	800031ce <bmap>
    80003a66:	85aa                	mv	a1,a0
    if (addr == 0)
    80003a68:	c51d                	beqz	a0,80003a96 <writei+0xc2>
    bp = bread(ip->dev, addr);
    80003a6a:	000aa503          	lw	a0,0(s5)
    80003a6e:	bfaff0ef          	jal	80002e68 <bread>
    80003a72:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80003a74:	3ff97793          	andi	a5,s2,1023
    80003a78:	40fc873b          	subw	a4,s9,a5
    80003a7c:	413b06bb          	subw	a3,s6,s3
    80003a80:	8d3a                	mv	s10,a4
    80003a82:	fae6f2e3          	bgeu	a3,a4,80003a26 <writei+0x52>
    80003a86:	8d36                	mv	s10,a3
    80003a88:	bf79                	j	80003a26 <writei+0x52>
      log_write(bp);
    80003a8a:	8526                	mv	a0,s1
    80003a8c:	69c000ef          	jal	80004128 <log_write>
      brelse(bp);
    80003a90:	8526                	mv	a0,s1
    80003a92:	cdeff0ef          	jal	80002f70 <brelse>
  }

  if (off > ip->size)
    80003a96:	04caa783          	lw	a5,76(s5)
    80003a9a:	0327f963          	bgeu	a5,s2,80003acc <writei+0xf8>
    ip->size = off;
    80003a9e:	052aa623          	sw	s2,76(s5)
    80003aa2:	64e6                	ld	s1,88(sp)
    80003aa4:	7c02                	ld	s8,32(sp)
    80003aa6:	6ce2                	ld	s9,24(sp)
    80003aa8:	6d42                	ld	s10,16(sp)
    80003aaa:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80003aac:	8556                	mv	a0,s5
    80003aae:	9a7ff0ef          	jal	80003454 <iupdate>

  return tot;
    80003ab2:	854e                	mv	a0,s3
    80003ab4:	69a6                	ld	s3,72(sp)
}
    80003ab6:	70a6                	ld	ra,104(sp)
    80003ab8:	7406                	ld	s0,96(sp)
    80003aba:	6946                	ld	s2,80(sp)
    80003abc:	6a06                	ld	s4,64(sp)
    80003abe:	7ae2                	ld	s5,56(sp)
    80003ac0:	7b42                	ld	s6,48(sp)
    80003ac2:	7ba2                	ld	s7,40(sp)
    80003ac4:	6165                	addi	sp,sp,112
    80003ac6:	8082                	ret
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003ac8:	89da                	mv	s3,s6
    80003aca:	b7cd                	j	80003aac <writei+0xd8>
    80003acc:	64e6                	ld	s1,88(sp)
    80003ace:	7c02                	ld	s8,32(sp)
    80003ad0:	6ce2                	ld	s9,24(sp)
    80003ad2:	6d42                	ld	s10,16(sp)
    80003ad4:	6da2                	ld	s11,8(sp)
    80003ad6:	bfd9                	j	80003aac <writei+0xd8>
    return -1;
    80003ad8:	557d                	li	a0,-1
}
    80003ada:	8082                	ret

0000000080003adc <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80003adc:	1141                	addi	sp,sp,-16
    80003ade:	e406                	sd	ra,8(sp)
    80003ae0:	e022                	sd	s0,0(sp)
    80003ae2:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80003ae4:	4639                	li	a2,14
    80003ae6:	ae2fd0ef          	jal	80000dc8 <strncmp>
}
    80003aea:	60a2                	ld	ra,8(sp)
    80003aec:	6402                	ld	s0,0(sp)
    80003aee:	0141                	addi	sp,sp,16
    80003af0:	8082                	ret

0000000080003af2 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode *
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003af2:	711d                	addi	sp,sp,-96
    80003af4:	ec86                	sd	ra,88(sp)
    80003af6:	e8a2                	sd	s0,80(sp)
    80003af8:	e4a6                	sd	s1,72(sp)
    80003afa:	e0ca                	sd	s2,64(sp)
    80003afc:	fc4e                	sd	s3,56(sp)
    80003afe:	f852                	sd	s4,48(sp)
    80003b00:	f456                	sd	s5,40(sp)
    80003b02:	f05a                	sd	s6,32(sp)
    80003b04:	ec5e                	sd	s7,24(sp)
    80003b06:	1080                	addi	s0,sp,96
  uint off, inum;
  struct dirent de;

  if (dp->type != T_DIR)
    80003b08:	04451703          	lh	a4,68(a0)
    80003b0c:	4785                	li	a5,1
    80003b0e:	02f71963          	bne	a4,a5,80003b40 <dirlookup+0x4e>
    80003b12:	892a                	mv	s2,a0
    80003b14:	8aae                	mv	s5,a1
    80003b16:	8bb2                	mv	s7,a2
    panic("dirlookup not DIR");

  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003b18:	457c                	lw	a5,76(a0)
    80003b1a:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003b1c:	fa040a13          	addi	s4,s0,-96
    80003b20:	49c1                	li	s3,16
      panic("dirlookup read");
    if (de.inum == 0)
      continue;
    if (namecmp(name, de.name) == 0) {
    80003b22:	fa240b13          	addi	s6,s0,-94
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003b26:	ef95                	bnez	a5,80003b62 <dirlookup+0x70>
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80003b28:	4501                	li	a0,0
}
    80003b2a:	60e6                	ld	ra,88(sp)
    80003b2c:	6446                	ld	s0,80(sp)
    80003b2e:	64a6                	ld	s1,72(sp)
    80003b30:	6906                	ld	s2,64(sp)
    80003b32:	79e2                	ld	s3,56(sp)
    80003b34:	7a42                	ld	s4,48(sp)
    80003b36:	7aa2                	ld	s5,40(sp)
    80003b38:	7b02                	ld	s6,32(sp)
    80003b3a:	6be2                	ld	s7,24(sp)
    80003b3c:	6125                	addi	sp,sp,96
    80003b3e:	8082                	ret
    panic("dirlookup not DIR");
    80003b40:	00004517          	auipc	a0,0x4
    80003b44:	9c050513          	addi	a0,a0,-1600 # 80007500 <etext+0x500>
    80003b48:	d01fc0ef          	jal	80000848 <panic>
      panic("dirlookup read");
    80003b4c:	00004517          	auipc	a0,0x4
    80003b50:	9cc50513          	addi	a0,a0,-1588 # 80007518 <etext+0x518>
    80003b54:	cf5fc0ef          	jal	80000848 <panic>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003b58:	24c1                	addiw	s1,s1,16
    80003b5a:	04c92783          	lw	a5,76(s2)
    80003b5e:	fcf4f5e3          	bgeu	s1,a5,80003b28 <dirlookup+0x36>
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003b62:	874e                	mv	a4,s3
    80003b64:	86a6                	mv	a3,s1
    80003b66:	8652                	mv	a2,s4
    80003b68:	4581                	li	a1,0
    80003b6a:	854a                	mv	a0,s2
    80003b6c:	d77ff0ef          	jal	800038e2 <readi>
    80003b70:	fd351ee3          	bne	a0,s3,80003b4c <dirlookup+0x5a>
    if (de.inum == 0)
    80003b74:	fa045783          	lhu	a5,-96(s0)
    80003b78:	d3e5                	beqz	a5,80003b58 <dirlookup+0x66>
    if (namecmp(name, de.name) == 0) {
    80003b7a:	85da                	mv	a1,s6
    80003b7c:	8556                	mv	a0,s5
    80003b7e:	f5fff0ef          	jal	80003adc <namecmp>
    80003b82:	f979                	bnez	a0,80003b58 <dirlookup+0x66>
      if (poff)
    80003b84:	000b8463          	beqz	s7,80003b8c <dirlookup+0x9a>
        *poff = off;
    80003b88:	009ba023          	sw	s1,0(s7)
      return iget(dp->dev, inum);
    80003b8c:	fa045583          	lhu	a1,-96(s0)
    80003b90:	00092503          	lw	a0,0(s2)
    80003b94:	efaff0ef          	jal	8000328e <iget>
    80003b98:	bf49                	j	80003b2a <dirlookup+0x38>

0000000080003b9a <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode *
namex(char *path, int nameiparent, char *name)
{
    80003b9a:	711d                	addi	sp,sp,-96
    80003b9c:	ec86                	sd	ra,88(sp)
    80003b9e:	e8a2                	sd	s0,80(sp)
    80003ba0:	e4a6                	sd	s1,72(sp)
    80003ba2:	e0ca                	sd	s2,64(sp)
    80003ba4:	fc4e                	sd	s3,56(sp)
    80003ba6:	f852                	sd	s4,48(sp)
    80003ba8:	f456                	sd	s5,40(sp)
    80003baa:	f05a                	sd	s6,32(sp)
    80003bac:	ec5e                	sd	s7,24(sp)
    80003bae:	e862                	sd	s8,16(sp)
    80003bb0:	e466                	sd	s9,8(sp)
    80003bb2:	e06a                	sd	s10,0(sp)
    80003bb4:	1080                	addi	s0,sp,96
    80003bb6:	84aa                	mv	s1,a0
    80003bb8:	8b2e                	mv	s6,a1
    80003bba:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if (*path == '/')
    80003bbc:	00054703          	lbu	a4,0(a0)
    80003bc0:	02f00793          	li	a5,47
    80003bc4:	00f70f63          	beq	a4,a5,80003be2 <namex+0x48>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80003bc8:	eeffd0ef          	jal	80001ab6 <myproc>
    80003bcc:	15053503          	ld	a0,336(a0)
    80003bd0:	903ff0ef          	jal	800034d2 <idup>
    80003bd4:	8a2a                	mv	s4,a0
  while (*path == '/')
    80003bd6:	02f00993          	li	s3,47
  if (len >= DIRSIZ)
    80003bda:	4c35                	li	s8,13
    memmove(name, s, DIRSIZ);
    80003bdc:	4cb9                	li	s9,14

  while ((path = skipelem(path, name)) != 0) {
    ilock(ip);
    if (ip->type != T_DIR) {
    80003bde:	4b85                	li	s7,1
    80003be0:	a075                	j	80003c8c <namex+0xf2>
    ip = iget(ROOTDEV, ROOTINO);
    80003be2:	4585                	li	a1,1
    80003be4:	852e                	mv	a0,a1
    80003be6:	ea8ff0ef          	jal	8000328e <iget>
    80003bea:	8a2a                	mv	s4,a0
    80003bec:	b7ed                	j	80003bd6 <namex+0x3c>
      iunlockput(ip);
    80003bee:	8552                	mv	a0,s4
    80003bf0:	b6dff0ef          	jal	8000375c <iunlockput>
      return 0;
    80003bf4:	4a01                	li	s4,0
  if (nameiparent) {
    iput(ip);
    return 0;
  }
  return ip;
}
    80003bf6:	8552                	mv	a0,s4
    80003bf8:	60e6                	ld	ra,88(sp)
    80003bfa:	6446                	ld	s0,80(sp)
    80003bfc:	64a6                	ld	s1,72(sp)
    80003bfe:	6906                	ld	s2,64(sp)
    80003c00:	79e2                	ld	s3,56(sp)
    80003c02:	7a42                	ld	s4,48(sp)
    80003c04:	7aa2                	ld	s5,40(sp)
    80003c06:	7b02                	ld	s6,32(sp)
    80003c08:	6be2                	ld	s7,24(sp)
    80003c0a:	6c42                	ld	s8,16(sp)
    80003c0c:	6ca2                	ld	s9,8(sp)
    80003c0e:	6d02                	ld	s10,0(sp)
    80003c10:	6125                	addi	sp,sp,96
    80003c12:	8082                	ret
      iunlockput(ip);
    80003c14:	8552                	mv	a0,s4
    80003c16:	b47ff0ef          	jal	8000375c <iunlockput>
      return 0;
    80003c1a:	bfe9                	j	80003bf4 <namex+0x5a>
      iunlock(ip);
    80003c1c:	8552                	mv	a0,s4
    80003c1e:	999ff0ef          	jal	800035b6 <iunlock>
      return ip;
    80003c22:	bfd1                	j	80003bf6 <namex+0x5c>
      iunlockput(ip);
    80003c24:	8552                	mv	a0,s4
    80003c26:	b37ff0ef          	jal	8000375c <iunlockput>
      return 0;
    80003c2a:	8a4a                	mv	s4,s2
    80003c2c:	b7e9                	j	80003bf6 <namex+0x5c>
  while (*path != '/' && *path != 0)
    80003c2e:	8926                	mv	s2,s1
  len = path - s;
    80003c30:	4d01                	li	s10,0
    80003c32:	4601                	li	a2,0
    memmove(name, s, len);
    80003c34:	2601                	sext.w	a2,a2
    80003c36:	85a6                	mv	a1,s1
    80003c38:	8556                	mv	a0,s5
    80003c3a:	91afd0ef          	jal	80000d54 <memmove>
    name[len] = 0;
    80003c3e:	9d56                	add	s10,s10,s5
    80003c40:	000d0023          	sb	zero,0(s10) # fffffffffffff000 <end+0xffffffff7ffde400>
    80003c44:	84ca                	mv	s1,s2
  while (*path == '/')
    80003c46:	0004c783          	lbu	a5,0(s1)
    80003c4a:	01379763          	bne	a5,s3,80003c58 <namex+0xbe>
    path++;
    80003c4e:	0485                	addi	s1,s1,1
  while (*path == '/')
    80003c50:	0004c783          	lbu	a5,0(s1)
    80003c54:	ff378de3          	beq	a5,s3,80003c4e <namex+0xb4>
    ilock(ip);
    80003c58:	8552                	mv	a0,s4
    80003c5a:	8afff0ef          	jal	80003508 <ilock>
    if (ip->type != T_DIR) {
    80003c5e:	044a1783          	lh	a5,68(s4)
    80003c62:	f97796e3          	bne	a5,s7,80003bee <namex+0x54>
    if (ip->nlink == 0) {
    80003c66:	04aa1783          	lh	a5,74(s4)
    80003c6a:	d7cd                	beqz	a5,80003c14 <namex+0x7a>
    if (nameiparent && *path == '\0') {
    80003c6c:	000b0563          	beqz	s6,80003c76 <namex+0xdc>
    80003c70:	0004c783          	lbu	a5,0(s1)
    80003c74:	d7c5                	beqz	a5,80003c1c <namex+0x82>
    if ((next = dirlookup(ip, name, 0)) == 0) {
    80003c76:	4601                	li	a2,0
    80003c78:	85d6                	mv	a1,s5
    80003c7a:	8552                	mv	a0,s4
    80003c7c:	e77ff0ef          	jal	80003af2 <dirlookup>
    80003c80:	892a                	mv	s2,a0
    80003c82:	d14d                	beqz	a0,80003c24 <namex+0x8a>
    iunlockput(ip);
    80003c84:	8552                	mv	a0,s4
    80003c86:	ad7ff0ef          	jal	8000375c <iunlockput>
    ip = next;
    80003c8a:	8a4a                	mv	s4,s2
  while (*path == '/')
    80003c8c:	0004c783          	lbu	a5,0(s1)
    80003c90:	01379763          	bne	a5,s3,80003c9e <namex+0x104>
    path++;
    80003c94:	0485                	addi	s1,s1,1
  while (*path == '/')
    80003c96:	0004c783          	lbu	a5,0(s1)
    80003c9a:	ff378de3          	beq	a5,s3,80003c94 <namex+0xfa>
  if (*path == 0)
    80003c9e:	c7a1                	beqz	a5,80003ce6 <namex+0x14c>
  while (*path != '/' && *path != 0)
    80003ca0:	0004c703          	lbu	a4,0(s1)
    80003ca4:	fd170793          	addi	a5,a4,-47
    80003ca8:	00f037b3          	snez	a5,a5
    80003cac:	00e03733          	snez	a4,a4
    80003cb0:	8ff9                	and	a5,a5,a4
    80003cb2:	dfb5                	beqz	a5,80003c2e <namex+0x94>
    80003cb4:	8926                	mv	s2,s1
    path++;
    80003cb6:	0905                	addi	s2,s2,1
  while (*path != '/' && *path != 0)
    80003cb8:	00094703          	lbu	a4,0(s2)
    80003cbc:	fd170793          	addi	a5,a4,-47
    80003cc0:	00f037b3          	snez	a5,a5
    80003cc4:	00e03733          	snez	a4,a4
    80003cc8:	8ff9                	and	a5,a5,a4
    80003cca:	f7f5                	bnez	a5,80003cb6 <namex+0x11c>
  len = path - s;
    80003ccc:	40990633          	sub	a2,s2,s1
    80003cd0:	00060d1b          	sext.w	s10,a2
  if (len >= DIRSIZ)
    80003cd4:	f7ac50e3          	bge	s8,s10,80003c34 <namex+0x9a>
    memmove(name, s, DIRSIZ);
    80003cd8:	8666                	mv	a2,s9
    80003cda:	85a6                	mv	a1,s1
    80003cdc:	8556                	mv	a0,s5
    80003cde:	876fd0ef          	jal	80000d54 <memmove>
    80003ce2:	84ca                	mv	s1,s2
    80003ce4:	b78d                	j	80003c46 <namex+0xac>
  if (nameiparent) {
    80003ce6:	f00b08e3          	beqz	s6,80003bf6 <namex+0x5c>
    iput(ip);
    80003cea:	8552                	mv	a0,s4
    80003cec:	99fff0ef          	jal	8000368a <iput>
    return 0;
    80003cf0:	b711                	j	80003bf4 <namex+0x5a>

0000000080003cf2 <dirlink>:
{
    80003cf2:	715d                	addi	sp,sp,-80
    80003cf4:	e486                	sd	ra,72(sp)
    80003cf6:	e0a2                	sd	s0,64(sp)
    80003cf8:	f84a                	sd	s2,48(sp)
    80003cfa:	ec56                	sd	s5,24(sp)
    80003cfc:	e85a                	sd	s6,16(sp)
    80003cfe:	0880                	addi	s0,sp,80
    80003d00:	892a                	mv	s2,a0
    80003d02:	8aae                	mv	s5,a1
    80003d04:	8b32                	mv	s6,a2
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80003d06:	4601                	li	a2,0
    80003d08:	debff0ef          	jal	80003af2 <dirlookup>
    80003d0c:	ed1d                	bnez	a0,80003d4a <dirlink+0x58>
    80003d0e:	fc26                	sd	s1,56(sp)
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003d10:	04c92483          	lw	s1,76(s2)
    80003d14:	c4b9                	beqz	s1,80003d62 <dirlink+0x70>
    80003d16:	f44e                	sd	s3,40(sp)
    80003d18:	f052                	sd	s4,32(sp)
    80003d1a:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003d1c:	fb040a13          	addi	s4,s0,-80
    80003d20:	49c1                	li	s3,16
    80003d22:	874e                	mv	a4,s3
    80003d24:	86a6                	mv	a3,s1
    80003d26:	8652                	mv	a2,s4
    80003d28:	4581                	li	a1,0
    80003d2a:	854a                	mv	a0,s2
    80003d2c:	bb7ff0ef          	jal	800038e2 <readi>
    80003d30:	03351163          	bne	a0,s3,80003d52 <dirlink+0x60>
    if (de.inum == 0)
    80003d34:	fb045783          	lhu	a5,-80(s0)
    80003d38:	c39d                	beqz	a5,80003d5e <dirlink+0x6c>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003d3a:	24c1                	addiw	s1,s1,16
    80003d3c:	04c92783          	lw	a5,76(s2)
    80003d40:	fef4e1e3          	bltu	s1,a5,80003d22 <dirlink+0x30>
    80003d44:	79a2                	ld	s3,40(sp)
    80003d46:	7a02                	ld	s4,32(sp)
    80003d48:	a829                	j	80003d62 <dirlink+0x70>
    iput(ip);
    80003d4a:	941ff0ef          	jal	8000368a <iput>
    return -1;
    80003d4e:	557d                	li	a0,-1
    80003d50:	a83d                	j	80003d8e <dirlink+0x9c>
      panic("dirlink read");
    80003d52:	00003517          	auipc	a0,0x3
    80003d56:	7d650513          	addi	a0,a0,2006 # 80007528 <etext+0x528>
    80003d5a:	aeffc0ef          	jal	80000848 <panic>
    80003d5e:	79a2                	ld	s3,40(sp)
    80003d60:	7a02                	ld	s4,32(sp)
  strncpy(de.name, name, DIRSIZ);
    80003d62:	4639                	li	a2,14
    80003d64:	85d6                	mv	a1,s5
    80003d66:	fb240513          	addi	a0,s0,-78
    80003d6a:	894fd0ef          	jal	80000dfe <strncpy>
  de.inum = inum;
    80003d6e:	fb641823          	sh	s6,-80(s0)
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003d72:	4741                	li	a4,16
    80003d74:	86a6                	mv	a3,s1
    80003d76:	fb040613          	addi	a2,s0,-80
    80003d7a:	4581                	li	a1,0
    80003d7c:	854a                	mv	a0,s2
    80003d7e:	c57ff0ef          	jal	800039d4 <writei>
    80003d82:	1541                	addi	a0,a0,-16
    80003d84:	00a03533          	snez	a0,a0
    80003d88:	40a0053b          	negw	a0,a0
    80003d8c:	74e2                	ld	s1,56(sp)
}
    80003d8e:	60a6                	ld	ra,72(sp)
    80003d90:	6406                	ld	s0,64(sp)
    80003d92:	7942                	ld	s2,48(sp)
    80003d94:	6ae2                	ld	s5,24(sp)
    80003d96:	6b42                	ld	s6,16(sp)
    80003d98:	6161                	addi	sp,sp,80
    80003d9a:	8082                	ret

0000000080003d9c <namei>:

struct inode *
namei(char *path)
{
    80003d9c:	1101                	addi	sp,sp,-32
    80003d9e:	ec06                	sd	ra,24(sp)
    80003da0:	e822                	sd	s0,16(sp)
    80003da2:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003da4:	fe040613          	addi	a2,s0,-32
    80003da8:	4581                	li	a1,0
    80003daa:	df1ff0ef          	jal	80003b9a <namex>
}
    80003dae:	60e2                	ld	ra,24(sp)
    80003db0:	6442                	ld	s0,16(sp)
    80003db2:	6105                	addi	sp,sp,32
    80003db4:	8082                	ret

0000000080003db6 <nameiparent>:

struct inode *
nameiparent(char *path, char *name)
{
    80003db6:	1141                	addi	sp,sp,-16
    80003db8:	e406                	sd	ra,8(sp)
    80003dba:	e022                	sd	s0,0(sp)
    80003dbc:	0800                	addi	s0,sp,16
    80003dbe:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80003dc0:	4585                	li	a1,1
    80003dc2:	dd9ff0ef          	jal	80003b9a <namex>
}
    80003dc6:	60a2                	ld	ra,8(sp)
    80003dc8:	6402                	ld	s0,0(sp)
    80003dca:	0141                	addi	sp,sp,16
    80003dcc:	8082                	ret

0000000080003dce <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80003dce:	1101                	addi	sp,sp,-32
    80003dd0:	ec06                	sd	ra,24(sp)
    80003dd2:	e822                	sd	s0,16(sp)
    80003dd4:	e426                	sd	s1,8(sp)
    80003dd6:	e04a                	sd	s2,0(sp)
    80003dd8:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80003dda:	0001c917          	auipc	s2,0x1c
    80003dde:	be690913          	addi	s2,s2,-1050 # 8001f9c0 <log>
    80003de2:	01892583          	lw	a1,24(s2)
    80003de6:	02492503          	lw	a0,36(s2)
    80003dea:	87eff0ef          	jal	80002e68 <bread>
    80003dee:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *)(buf->data);
  int i;
  hb->n = log.lh.n;
    80003df0:	02c92603          	lw	a2,44(s2)
    80003df4:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003df6:	00c05f63          	blez	a2,80003e14 <write_head+0x46>
    80003dfa:	0001c717          	auipc	a4,0x1c
    80003dfe:	bf670713          	addi	a4,a4,-1034 # 8001f9f0 <log+0x30>
    80003e02:	87aa                	mv	a5,a0
    80003e04:	060a                	slli	a2,a2,0x2
    80003e06:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80003e08:	4314                	lw	a3,0(a4)
    80003e0a:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80003e0c:	0711                	addi	a4,a4,4
    80003e0e:	0791                	addi	a5,a5,4 # 43004 <_entry-0x7ffbcffc>
    80003e10:	fec79ce3          	bne	a5,a2,80003e08 <write_head+0x3a>
  }
  bwrite(buf);
    80003e14:	8526                	mv	a0,s1
    80003e16:	928ff0ef          	jal	80002f3e <bwrite>
  brelse(buf);
    80003e1a:	8526                	mv	a0,s1
    80003e1c:	954ff0ef          	jal	80002f70 <brelse>
}
    80003e20:	60e2                	ld	ra,24(sp)
    80003e22:	6442                	ld	s0,16(sp)
    80003e24:	64a2                	ld	s1,8(sp)
    80003e26:	6902                	ld	s2,0(sp)
    80003e28:	6105                	addi	sp,sp,32
    80003e2a:	8082                	ret

0000000080003e2c <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80003e2c:	0001c797          	auipc	a5,0x1c
    80003e30:	bc07a783          	lw	a5,-1088(a5) # 8001f9ec <log+0x2c>
    80003e34:	0cf05163          	blez	a5,80003ef6 <install_trans+0xca>
{
    80003e38:	715d                	addi	sp,sp,-80
    80003e3a:	e486                	sd	ra,72(sp)
    80003e3c:	e0a2                	sd	s0,64(sp)
    80003e3e:	fc26                	sd	s1,56(sp)
    80003e40:	f84a                	sd	s2,48(sp)
    80003e42:	f44e                	sd	s3,40(sp)
    80003e44:	f052                	sd	s4,32(sp)
    80003e46:	ec56                	sd	s5,24(sp)
    80003e48:	e85a                	sd	s6,16(sp)
    80003e4a:	e45e                	sd	s7,8(sp)
    80003e4c:	e062                	sd	s8,0(sp)
    80003e4e:	0880                	addi	s0,sp,80
    80003e50:	8b2a                	mv	s6,a0
    80003e52:	0001ca97          	auipc	s5,0x1c
    80003e56:	b9ea8a93          	addi	s5,s5,-1122 # 8001f9f0 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003e5a:	4981                	li	s3,0
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003e5c:	00003c17          	auipc	s8,0x3
    80003e60:	6dcc0c13          	addi	s8,s8,1756 # 80007538 <etext+0x538>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    80003e64:	0001ca17          	auipc	s4,0x1c
    80003e68:	b5ca0a13          	addi	s4,s4,-1188 # 8001f9c0 <log>
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    80003e6c:	40000b93          	li	s7,1024
    80003e70:	a025                	j	80003e98 <install_trans+0x6c>
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003e72:	000aa603          	lw	a2,0(s5)
    80003e76:	85ce                	mv	a1,s3
    80003e78:	8562                	mv	a0,s8
    80003e7a:	e96fc0ef          	jal	80000510 <printk>
    80003e7e:	a839                	j	80003e9c <install_trans+0x70>
    brelse(lbuf);
    80003e80:	854a                	mv	a0,s2
    80003e82:	8eeff0ef          	jal	80002f70 <brelse>
    brelse(dbuf);
    80003e86:	8526                	mv	a0,s1
    80003e88:	8e8ff0ef          	jal	80002f70 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003e8c:	2985                	addiw	s3,s3,1
    80003e8e:	0a91                	addi	s5,s5,4
    80003e90:	02ca2783          	lw	a5,44(s4)
    80003e94:	04f9d563          	bge	s3,a5,80003ede <install_trans+0xb2>
    if (recovering) {
    80003e98:	fc0b1de3          	bnez	s6,80003e72 <install_trans+0x46>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    80003e9c:	018a2583          	lw	a1,24(s4)
    80003ea0:	013585bb          	addw	a1,a1,s3
    80003ea4:	2585                	addiw	a1,a1,1
    80003ea6:	024a2503          	lw	a0,36(s4)
    80003eaa:	fbffe0ef          	jal	80002e68 <bread>
    80003eae:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]);   // read dst
    80003eb0:	000aa583          	lw	a1,0(s5)
    80003eb4:	024a2503          	lw	a0,36(s4)
    80003eb8:	fb1fe0ef          	jal	80002e68 <bread>
    80003ebc:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    80003ebe:	865e                	mv	a2,s7
    80003ec0:	05890593          	addi	a1,s2,88
    80003ec4:	05850513          	addi	a0,a0,88
    80003ec8:	e8dfc0ef          	jal	80000d54 <memmove>
    bwrite(dbuf);                           // write dst to disk
    80003ecc:	8526                	mv	a0,s1
    80003ece:	870ff0ef          	jal	80002f3e <bwrite>
    if (recovering == 0)
    80003ed2:	fa0b17e3          	bnez	s6,80003e80 <install_trans+0x54>
      bunpin(dbuf);
    80003ed6:	8526                	mv	a0,s1
    80003ed8:	950ff0ef          	jal	80003028 <bunpin>
    80003edc:	b755                	j	80003e80 <install_trans+0x54>
}
    80003ede:	60a6                	ld	ra,72(sp)
    80003ee0:	6406                	ld	s0,64(sp)
    80003ee2:	74e2                	ld	s1,56(sp)
    80003ee4:	7942                	ld	s2,48(sp)
    80003ee6:	79a2                	ld	s3,40(sp)
    80003ee8:	7a02                	ld	s4,32(sp)
    80003eea:	6ae2                	ld	s5,24(sp)
    80003eec:	6b42                	ld	s6,16(sp)
    80003eee:	6ba2                	ld	s7,8(sp)
    80003ef0:	6c02                	ld	s8,0(sp)
    80003ef2:	6161                	addi	sp,sp,80
    80003ef4:	8082                	ret
    80003ef6:	8082                	ret

0000000080003ef8 <initlog>:
{
    80003ef8:	7179                	addi	sp,sp,-48
    80003efa:	f406                	sd	ra,40(sp)
    80003efc:	f022                	sd	s0,32(sp)
    80003efe:	ec26                	sd	s1,24(sp)
    80003f00:	e84a                	sd	s2,16(sp)
    80003f02:	e44e                	sd	s3,8(sp)
    80003f04:	1800                	addi	s0,sp,48
    80003f06:	84aa                	mv	s1,a0
    80003f08:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80003f0a:	0001c917          	auipc	s2,0x1c
    80003f0e:	ab690913          	addi	s2,s2,-1354 # 8001f9c0 <log>
    80003f12:	00003597          	auipc	a1,0x3
    80003f16:	64658593          	addi	a1,a1,1606 # 80007558 <etext+0x558>
    80003f1a:	854a                	mv	a0,s2
    80003f1c:	ca1fc0ef          	jal	80000bbc <initlock>
  log.start = sb->logstart;
    80003f20:	0149a583          	lw	a1,20(s3)
    80003f24:	00b92c23          	sw	a1,24(s2)
  log.dev = dev;
    80003f28:	02992223          	sw	s1,36(s2)
  struct buf *buf = bread(log.dev, log.start);
    80003f2c:	8526                	mv	a0,s1
    80003f2e:	f3bfe0ef          	jal	80002e68 <bread>
  log.lh.n = lh->n;
    80003f32:	4d30                	lw	a2,88(a0)
    80003f34:	02c92623          	sw	a2,44(s2)
  for (i = 0; i < log.lh.n; i++) {
    80003f38:	00c05f63          	blez	a2,80003f56 <initlog+0x5e>
    80003f3c:	87aa                	mv	a5,a0
    80003f3e:	0001c717          	auipc	a4,0x1c
    80003f42:	ab270713          	addi	a4,a4,-1358 # 8001f9f0 <log+0x30>
    80003f46:	060a                	slli	a2,a2,0x2
    80003f48:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80003f4a:	4ff4                	lw	a3,92(a5)
    80003f4c:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80003f4e:	0791                	addi	a5,a5,4
    80003f50:	0711                	addi	a4,a4,4
    80003f52:	fec79ce3          	bne	a5,a2,80003f4a <initlog+0x52>
  brelse(buf);
    80003f56:	81aff0ef          	jal	80002f70 <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80003f5a:	4505                	li	a0,1
    80003f5c:	ed1ff0ef          	jal	80003e2c <install_trans>
  log.lh.n = 0;
    80003f60:	0001c797          	auipc	a5,0x1c
    80003f64:	a807a623          	sw	zero,-1396(a5) # 8001f9ec <log+0x2c>
  write_head(); // clear the log
    80003f68:	e67ff0ef          	jal	80003dce <write_head>
}
    80003f6c:	70a2                	ld	ra,40(sp)
    80003f6e:	7402                	ld	s0,32(sp)
    80003f70:	64e2                	ld	s1,24(sp)
    80003f72:	6942                	ld	s2,16(sp)
    80003f74:	69a2                	ld	s3,8(sp)
    80003f76:	6145                	addi	sp,sp,48
    80003f78:	8082                	ret

0000000080003f7a <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80003f7a:	1101                	addi	sp,sp,-32
    80003f7c:	ec06                	sd	ra,24(sp)
    80003f7e:	e822                	sd	s0,16(sp)
    80003f80:	e426                	sd	s1,8(sp)
    80003f82:	e04a                	sd	s2,0(sp)
    80003f84:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80003f86:	0001c517          	auipc	a0,0x1c
    80003f8a:	a3a50513          	addi	a0,a0,-1478 # 8001f9c0 <log>
    80003f8e:	caffc0ef          	jal	80000c3c <acquire>
  while (1) {
    if (log.committing) {
    80003f92:	0001c497          	auipc	s1,0x1c
    80003f96:	a2e48493          	addi	s1,s1,-1490 # 8001f9c0 <log>
      sleep_prepare(&log);
      release(&log.lock);
      sleep();
      acquire(&log.lock);
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    80003f9a:	4979                	li	s2,30
    80003f9c:	a821                	j	80003fb4 <begin_op+0x3a>
      sleep_prepare(&log);
    80003f9e:	8526                	mv	a0,s1
    80003fa0:	90efe0ef          	jal	800020ae <sleep_prepare>
      release(&log.lock);
    80003fa4:	8526                	mv	a0,s1
    80003fa6:	d1bfc0ef          	jal	80000cc0 <release>
      sleep();
    80003faa:	940fe0ef          	jal	800020ea <sleep>
      acquire(&log.lock);
    80003fae:	8526                	mv	a0,s1
    80003fb0:	c8dfc0ef          	jal	80000c3c <acquire>
    if (log.committing) {
    80003fb4:	509c                	lw	a5,32(s1)
    80003fb6:	f7e5                	bnez	a5,80003f9e <begin_op+0x24>
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    80003fb8:	4cd8                	lw	a4,28(s1)
    80003fba:	2705                	addiw	a4,a4,1
    80003fbc:	0027179b          	slliw	a5,a4,0x2
    80003fc0:	9fb9                	addw	a5,a5,a4
    80003fc2:	0017979b          	slliw	a5,a5,0x1
    80003fc6:	54d4                	lw	a3,44(s1)
    80003fc8:	9fb5                	addw	a5,a5,a3
    80003fca:	00f95e63          	bge	s2,a5,80003fe6 <begin_op+0x6c>
      // this op might exhaust log space; wait for commit.
      sleep_prepare(&log);
    80003fce:	8526                	mv	a0,s1
    80003fd0:	8defe0ef          	jal	800020ae <sleep_prepare>
      release(&log.lock);
    80003fd4:	8526                	mv	a0,s1
    80003fd6:	cebfc0ef          	jal	80000cc0 <release>
      sleep();
    80003fda:	910fe0ef          	jal	800020ea <sleep>
      acquire(&log.lock);
    80003fde:	8526                	mv	a0,s1
    80003fe0:	c5dfc0ef          	jal	80000c3c <acquire>
    80003fe4:	bfc1                	j	80003fb4 <begin_op+0x3a>
    } else {
      log.outstanding += 1;
    80003fe6:	0001c797          	auipc	a5,0x1c
    80003fea:	9ee7ab23          	sw	a4,-1546(a5) # 8001f9dc <log+0x1c>
      release(&log.lock);
    80003fee:	0001c517          	auipc	a0,0x1c
    80003ff2:	9d250513          	addi	a0,a0,-1582 # 8001f9c0 <log>
    80003ff6:	ccbfc0ef          	jal	80000cc0 <release>
      break;
    }
  }
}
    80003ffa:	60e2                	ld	ra,24(sp)
    80003ffc:	6442                	ld	s0,16(sp)
    80003ffe:	64a2                	ld	s1,8(sp)
    80004000:	6902                	ld	s2,0(sp)
    80004002:	6105                	addi	sp,sp,32
    80004004:	8082                	ret

0000000080004006 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    80004006:	7139                	addi	sp,sp,-64
    80004008:	fc06                	sd	ra,56(sp)
    8000400a:	f822                	sd	s0,48(sp)
    8000400c:	f426                	sd	s1,40(sp)
    8000400e:	f04a                	sd	s2,32(sp)
    80004010:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80004012:	0001c497          	auipc	s1,0x1c
    80004016:	9ae48493          	addi	s1,s1,-1618 # 8001f9c0 <log>
    8000401a:	8526                	mv	a0,s1
    8000401c:	c21fc0ef          	jal	80000c3c <acquire>
  log.outstanding -= 1;
    80004020:	4cdc                	lw	a5,28(s1)
    80004022:	37fd                	addiw	a5,a5,-1
    80004024:	893e                	mv	s2,a5
    80004026:	ccdc                	sw	a5,28(s1)
  if (log.committing)
    80004028:	509c                	lw	a5,32(s1)
    8000402a:	e7b9                	bnez	a5,80004078 <end_op+0x72>
    panic("log.committing");
  if (log.outstanding == 0) {
    8000402c:	04091f63          	bnez	s2,8000408a <end_op+0x84>
    do_commit = 1;
    log.committing = 1;
    80004030:	0001c497          	auipc	s1,0x1c
    80004034:	99048493          	addi	s1,s1,-1648 # 8001f9c0 <log>
    80004038:	4785                	li	a5,1
    8000403a:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    8000403c:	8526                	mv	a0,s1
    8000403e:	c83fc0ef          	jal	80000cc0 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80004042:	54dc                	lw	a5,44(s1)
    80004044:	06f04063          	bgtz	a5,800040a4 <end_op+0x9e>
    acquire(&log.lock);
    80004048:	0001c497          	auipc	s1,0x1c
    8000404c:	97848493          	addi	s1,s1,-1672 # 8001f9c0 <log>
    80004050:	8526                	mv	a0,s1
    80004052:	bebfc0ef          	jal	80000c3c <acquire>
    log.committing = 0;
    80004056:	0204a023          	sw	zero,32(s1)
    log.ncommit += 1;
    8000405a:	549c                	lw	a5,40(s1)
    8000405c:	2785                	addiw	a5,a5,1
    8000405e:	d49c                	sw	a5,40(s1)
    wakeup(&log);
    80004060:	8526                	mv	a0,s1
    80004062:	8b8fe0ef          	jal	8000211a <wakeup>
    release(&log.lock);
    80004066:	8526                	mv	a0,s1
    80004068:	c59fc0ef          	jal	80000cc0 <release>
}
    8000406c:	70e2                	ld	ra,56(sp)
    8000406e:	7442                	ld	s0,48(sp)
    80004070:	74a2                	ld	s1,40(sp)
    80004072:	7902                	ld	s2,32(sp)
    80004074:	6121                	addi	sp,sp,64
    80004076:	8082                	ret
    80004078:	ec4e                	sd	s3,24(sp)
    8000407a:	e852                	sd	s4,16(sp)
    8000407c:	e456                	sd	s5,8(sp)
    panic("log.committing");
    8000407e:	00003517          	auipc	a0,0x3
    80004082:	4e250513          	addi	a0,a0,1250 # 80007560 <etext+0x560>
    80004086:	fc2fc0ef          	jal	80000848 <panic>
    wakeup(&log);
    8000408a:	0001c517          	auipc	a0,0x1c
    8000408e:	93650513          	addi	a0,a0,-1738 # 8001f9c0 <log>
    80004092:	888fe0ef          	jal	8000211a <wakeup>
  release(&log.lock);
    80004096:	0001c517          	auipc	a0,0x1c
    8000409a:	92a50513          	addi	a0,a0,-1750 # 8001f9c0 <log>
    8000409e:	c23fc0ef          	jal	80000cc0 <release>
  if (do_commit) {
    800040a2:	b7e9                	j	8000406c <end_op+0x66>
    800040a4:	ec4e                	sd	s3,24(sp)
    800040a6:	e852                	sd	s4,16(sp)
    800040a8:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    800040aa:	0001ca97          	auipc	s5,0x1c
    800040ae:	946a8a93          	addi	s5,s5,-1722 # 8001f9f0 <log+0x30>
    struct buf *to = bread(log.dev, log.start + tail + 1); // log block
    800040b2:	0001ca17          	auipc	s4,0x1c
    800040b6:	90ea0a13          	addi	s4,s4,-1778 # 8001f9c0 <log>
    800040ba:	018a2583          	lw	a1,24(s4)
    800040be:	012585bb          	addw	a1,a1,s2
    800040c2:	2585                	addiw	a1,a1,1
    800040c4:	024a2503          	lw	a0,36(s4)
    800040c8:	da1fe0ef          	jal	80002e68 <bread>
    800040cc:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    800040ce:	000aa583          	lw	a1,0(s5)
    800040d2:	024a2503          	lw	a0,36(s4)
    800040d6:	d93fe0ef          	jal	80002e68 <bread>
    800040da:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    800040dc:	40000613          	li	a2,1024
    800040e0:	05850593          	addi	a1,a0,88
    800040e4:	05848513          	addi	a0,s1,88
    800040e8:	c6dfc0ef          	jal	80000d54 <memmove>
    bwrite(to); // write the log
    800040ec:	8526                	mv	a0,s1
    800040ee:	e51fe0ef          	jal	80002f3e <bwrite>
    brelse(from);
    800040f2:	854e                	mv	a0,s3
    800040f4:	e7dfe0ef          	jal	80002f70 <brelse>
    brelse(to);
    800040f8:	8526                	mv	a0,s1
    800040fa:	e77fe0ef          	jal	80002f70 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    800040fe:	2905                	addiw	s2,s2,1
    80004100:	0a91                	addi	s5,s5,4
    80004102:	02ca2783          	lw	a5,44(s4)
    80004106:	faf94ae3          	blt	s2,a5,800040ba <end_op+0xb4>
    write_log();      // Write modified blocks from cache to log
    write_head();     // Write header to disk -- the real commit
    8000410a:	cc5ff0ef          	jal	80003dce <write_head>
    install_trans(0); // Now install writes to home locations
    8000410e:	4501                	li	a0,0
    80004110:	d1dff0ef          	jal	80003e2c <install_trans>
    log.lh.n = 0;
    80004114:	0001c797          	auipc	a5,0x1c
    80004118:	8c07ac23          	sw	zero,-1832(a5) # 8001f9ec <log+0x2c>
    write_head(); // Erase the transaction from the log
    8000411c:	cb3ff0ef          	jal	80003dce <write_head>
    80004120:	69e2                	ld	s3,24(sp)
    80004122:	6a42                	ld	s4,16(sp)
    80004124:	6aa2                	ld	s5,8(sp)
    80004126:	b70d                	j	80004048 <end_op+0x42>

0000000080004128 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80004128:	1101                	addi	sp,sp,-32
    8000412a:	ec06                	sd	ra,24(sp)
    8000412c:	e822                	sd	s0,16(sp)
    8000412e:	e426                	sd	s1,8(sp)
    80004130:	1000                	addi	s0,sp,32
    80004132:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    80004134:	0001c517          	auipc	a0,0x1c
    80004138:	88c50513          	addi	a0,a0,-1908 # 8001f9c0 <log>
    8000413c:	b01fc0ef          	jal	80000c3c <acquire>
  if (log.lh.n >= LOGBLOCKS)
    80004140:	0001c617          	auipc	a2,0x1c
    80004144:	8ac62603          	lw	a2,-1876(a2) # 8001f9ec <log+0x2c>
    80004148:	47f5                	li	a5,29
    8000414a:	04c7cc63          	blt	a5,a2,800041a2 <log_write+0x7a>
    panic("too big a transaction");
  if (log.outstanding < 1)
    8000414e:	0001c797          	auipc	a5,0x1c
    80004152:	88e7a783          	lw	a5,-1906(a5) # 8001f9dc <log+0x1c>
    80004156:	04f05c63          	blez	a5,800041ae <log_write+0x86>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    8000415a:	4781                	li	a5,0
    8000415c:	04c05f63          	blez	a2,800041ba <log_write+0x92>
    if (log.lh.block[i] == b->blockno) // log absorption
    80004160:	44cc                	lw	a1,12(s1)
    80004162:	0001c717          	auipc	a4,0x1c
    80004166:	88e70713          	addi	a4,a4,-1906 # 8001f9f0 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    8000416a:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno) // log absorption
    8000416c:	4314                	lw	a3,0(a4)
    8000416e:	04b68663          	beq	a3,a1,800041ba <log_write+0x92>
  for (i = 0; i < log.lh.n; i++) {
    80004172:	2785                	addiw	a5,a5,1
    80004174:	0711                	addi	a4,a4,4
    80004176:	fef61be3          	bne	a2,a5,8000416c <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    8000417a:	0621                	addi	a2,a2,8
    8000417c:	060a                	slli	a2,a2,0x2
    8000417e:	0001c797          	auipc	a5,0x1c
    80004182:	84278793          	addi	a5,a5,-1982 # 8001f9c0 <log>
    80004186:	97b2                	add	a5,a5,a2
    80004188:	44d8                	lw	a4,12(s1)
    8000418a:	cb98                	sw	a4,16(a5)
  if (i == log.lh.n) { // Add new block to log?
    bpin(b);
    8000418c:	8526                	mv	a0,s1
    8000418e:	e67fe0ef          	jal	80002ff4 <bpin>
    log.lh.n++;
    80004192:	0001c717          	auipc	a4,0x1c
    80004196:	82e70713          	addi	a4,a4,-2002 # 8001f9c0 <log>
    8000419a:	575c                	lw	a5,44(a4)
    8000419c:	2785                	addiw	a5,a5,1
    8000419e:	d75c                	sw	a5,44(a4)
    800041a0:	a80d                	j	800041d2 <log_write+0xaa>
    panic("too big a transaction");
    800041a2:	00003517          	auipc	a0,0x3
    800041a6:	3ce50513          	addi	a0,a0,974 # 80007570 <etext+0x570>
    800041aa:	e9efc0ef          	jal	80000848 <panic>
    panic("log_write outside of trans");
    800041ae:	00003517          	auipc	a0,0x3
    800041b2:	3da50513          	addi	a0,a0,986 # 80007588 <etext+0x588>
    800041b6:	e92fc0ef          	jal	80000848 <panic>
  log.lh.block[i] = b->blockno;
    800041ba:	00878693          	addi	a3,a5,8
    800041be:	068a                	slli	a3,a3,0x2
    800041c0:	0001c717          	auipc	a4,0x1c
    800041c4:	80070713          	addi	a4,a4,-2048 # 8001f9c0 <log>
    800041c8:	9736                	add	a4,a4,a3
    800041ca:	44d4                	lw	a3,12(s1)
    800041cc:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) { // Add new block to log?
    800041ce:	faf60fe3          	beq	a2,a5,8000418c <log_write+0x64>
  }
  release(&log.lock);
    800041d2:	0001b517          	auipc	a0,0x1b
    800041d6:	7ee50513          	addi	a0,a0,2030 # 8001f9c0 <log>
    800041da:	ae7fc0ef          	jal	80000cc0 <release>
}
    800041de:	60e2                	ld	ra,24(sp)
    800041e0:	6442                	ld	s0,16(sp)
    800041e2:	64a2                	ld	s1,8(sp)
    800041e4:	6105                	addi	sp,sp,32
    800041e6:	8082                	ret

00000000800041e8 <sys_sync>:

uint64
sys_sync(void)
{
    800041e8:	1101                	addi	sp,sp,-32
    800041ea:	ec06                	sd	ra,24(sp)
    800041ec:	e822                	sd	s0,16(sp)
    800041ee:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    800041f0:	0001b517          	auipc	a0,0x1b
    800041f4:	7d050513          	addi	a0,a0,2000 # 8001f9c0 <log>
    800041f8:	a45fc0ef          	jal	80000c3c <acquire>
  if (log.committing || log.outstanding > 0) {
    800041fc:	0001b797          	auipc	a5,0x1b
    80004200:	7e47a783          	lw	a5,2020(a5) # 8001f9e0 <log+0x20>
    80004204:	e799                	bnez	a5,80004212 <sys_sync+0x2a>
    80004206:	0001b797          	auipc	a5,0x1b
    8000420a:	7d67a783          	lw	a5,2006(a5) # 8001f9dc <log+0x1c>
    8000420e:	02f05c63          	blez	a5,80004246 <sys_sync+0x5e>
    80004212:	e426                	sd	s1,8(sp)
    80004214:	e04a                	sd	s2,0(sp)
    int n = log.ncommit + 1;
    80004216:	0001b917          	auipc	s2,0x1b
    8000421a:	7d292903          	lw	s2,2002(s2) # 8001f9e8 <log+0x28>
    while (log.ncommit < n) {
      sleep_prepare(&log);
    8000421e:	0001b497          	auipc	s1,0x1b
    80004222:	7a248493          	addi	s1,s1,1954 # 8001f9c0 <log>
    80004226:	8526                	mv	a0,s1
    80004228:	e87fd0ef          	jal	800020ae <sleep_prepare>
      release(&log.lock);
    8000422c:	8526                	mv	a0,s1
    8000422e:	a93fc0ef          	jal	80000cc0 <release>
      sleep();
    80004232:	eb9fd0ef          	jal	800020ea <sleep>
      acquire(&log.lock);
    80004236:	8526                	mv	a0,s1
    80004238:	a05fc0ef          	jal	80000c3c <acquire>
    while (log.ncommit < n) {
    8000423c:	549c                	lw	a5,40(s1)
    8000423e:	fef954e3          	bge	s2,a5,80004226 <sys_sync+0x3e>
    80004242:	64a2                	ld	s1,8(sp)
    80004244:	6902                	ld	s2,0(sp)
    }
  }
  release(&log.lock);
    80004246:	0001b517          	auipc	a0,0x1b
    8000424a:	77a50513          	addi	a0,a0,1914 # 8001f9c0 <log>
    8000424e:	a73fc0ef          	jal	80000cc0 <release>
  return 0;
}
    80004252:	4501                	li	a0,0
    80004254:	60e2                	ld	ra,24(sp)
    80004256:	6442                	ld	s0,16(sp)
    80004258:	6105                	addi	sp,sp,32
    8000425a:	8082                	ret

000000008000425c <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    8000425c:	1101                	addi	sp,sp,-32
    8000425e:	ec06                	sd	ra,24(sp)
    80004260:	e822                	sd	s0,16(sp)
    80004262:	e426                	sd	s1,8(sp)
    80004264:	e04a                	sd	s2,0(sp)
    80004266:	1000                	addi	s0,sp,32
    80004268:	84aa                	mv	s1,a0
    8000426a:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    8000426c:	00003597          	auipc	a1,0x3
    80004270:	33c58593          	addi	a1,a1,828 # 800075a8 <etext+0x5a8>
    80004274:	0521                	addi	a0,a0,8
    80004276:	947fc0ef          	jal	80000bbc <initlock>
  lk->name = name;
    8000427a:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    8000427e:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004282:	0204a423          	sw	zero,40(s1)
}
    80004286:	60e2                	ld	ra,24(sp)
    80004288:	6442                	ld	s0,16(sp)
    8000428a:	64a2                	ld	s1,8(sp)
    8000428c:	6902                	ld	s2,0(sp)
    8000428e:	6105                	addi	sp,sp,32
    80004290:	8082                	ret

0000000080004292 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    80004292:	1101                	addi	sp,sp,-32
    80004294:	ec06                	sd	ra,24(sp)
    80004296:	e822                	sd	s0,16(sp)
    80004298:	e426                	sd	s1,8(sp)
    8000429a:	e04a                	sd	s2,0(sp)
    8000429c:	1000                	addi	s0,sp,32
    8000429e:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    800042a0:	00850913          	addi	s2,a0,8
    800042a4:	854a                	mv	a0,s2
    800042a6:	997fc0ef          	jal	80000c3c <acquire>
  while (lk->locked) {
    800042aa:	409c                	lw	a5,0(s1)
    800042ac:	cf91                	beqz	a5,800042c8 <acquiresleep+0x36>
    sleep_prepare(lk);
    800042ae:	8526                	mv	a0,s1
    800042b0:	dfffd0ef          	jal	800020ae <sleep_prepare>
    release(&lk->lk);
    800042b4:	854a                	mv	a0,s2
    800042b6:	a0bfc0ef          	jal	80000cc0 <release>
    sleep();
    800042ba:	e31fd0ef          	jal	800020ea <sleep>
    acquire(&lk->lk);
    800042be:	854a                	mv	a0,s2
    800042c0:	97dfc0ef          	jal	80000c3c <acquire>
  while (lk->locked) {
    800042c4:	409c                	lw	a5,0(s1)
    800042c6:	f7e5                	bnez	a5,800042ae <acquiresleep+0x1c>
  }
  lk->locked = 1;
    800042c8:	4785                	li	a5,1
    800042ca:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    800042cc:	feafd0ef          	jal	80001ab6 <myproc>
    800042d0:	591c                	lw	a5,48(a0)
    800042d2:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    800042d4:	854a                	mv	a0,s2
    800042d6:	9ebfc0ef          	jal	80000cc0 <release>
}
    800042da:	60e2                	ld	ra,24(sp)
    800042dc:	6442                	ld	s0,16(sp)
    800042de:	64a2                	ld	s1,8(sp)
    800042e0:	6902                	ld	s2,0(sp)
    800042e2:	6105                	addi	sp,sp,32
    800042e4:	8082                	ret

00000000800042e6 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    800042e6:	1101                	addi	sp,sp,-32
    800042e8:	ec06                	sd	ra,24(sp)
    800042ea:	e822                	sd	s0,16(sp)
    800042ec:	e426                	sd	s1,8(sp)
    800042ee:	e04a                	sd	s2,0(sp)
    800042f0:	1000                	addi	s0,sp,32
    800042f2:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    800042f4:	00850913          	addi	s2,a0,8
    800042f8:	854a                	mv	a0,s2
    800042fa:	943fc0ef          	jal	80000c3c <acquire>
  lk->locked = 0;
    800042fe:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004302:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    80004306:	8526                	mv	a0,s1
    80004308:	e13fd0ef          	jal	8000211a <wakeup>
  release(&lk->lk);
    8000430c:	854a                	mv	a0,s2
    8000430e:	9b3fc0ef          	jal	80000cc0 <release>
}
    80004312:	60e2                	ld	ra,24(sp)
    80004314:	6442                	ld	s0,16(sp)
    80004316:	64a2                	ld	s1,8(sp)
    80004318:	6902                	ld	s2,0(sp)
    8000431a:	6105                	addi	sp,sp,32
    8000431c:	8082                	ret

000000008000431e <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    8000431e:	7179                	addi	sp,sp,-48
    80004320:	f406                	sd	ra,40(sp)
    80004322:	f022                	sd	s0,32(sp)
    80004324:	ec26                	sd	s1,24(sp)
    80004326:	e84a                	sd	s2,16(sp)
    80004328:	1800                	addi	s0,sp,48
    8000432a:	84aa                	mv	s1,a0
  int r;

  acquire(&lk->lk);
    8000432c:	00850913          	addi	s2,a0,8
    80004330:	854a                	mv	a0,s2
    80004332:	90bfc0ef          	jal	80000c3c <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    80004336:	409c                	lw	a5,0(s1)
    80004338:	ef81                	bnez	a5,80004350 <holdingsleep+0x32>
    8000433a:	4481                	li	s1,0
  release(&lk->lk);
    8000433c:	854a                	mv	a0,s2
    8000433e:	983fc0ef          	jal	80000cc0 <release>
  return r;
}
    80004342:	8526                	mv	a0,s1
    80004344:	70a2                	ld	ra,40(sp)
    80004346:	7402                	ld	s0,32(sp)
    80004348:	64e2                	ld	s1,24(sp)
    8000434a:	6942                	ld	s2,16(sp)
    8000434c:	6145                	addi	sp,sp,48
    8000434e:	8082                	ret
    80004350:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    80004352:	0284a983          	lw	s3,40(s1)
    80004356:	f60fd0ef          	jal	80001ab6 <myproc>
    8000435a:	5904                	lw	s1,48(a0)
    8000435c:	413484b3          	sub	s1,s1,s3
    80004360:	0014b493          	seqz	s1,s1
    80004364:	69a2                	ld	s3,8(sp)
    80004366:	bfd9                	j	8000433c <holdingsleep+0x1e>

0000000080004368 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    80004368:	1141                	addi	sp,sp,-16
    8000436a:	e406                	sd	ra,8(sp)
    8000436c:	e022                	sd	s0,0(sp)
    8000436e:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    80004370:	00003597          	auipc	a1,0x3
    80004374:	24858593          	addi	a1,a1,584 # 800075b8 <etext+0x5b8>
    80004378:	0001b517          	auipc	a0,0x1b
    8000437c:	79050513          	addi	a0,a0,1936 # 8001fb08 <ftable>
    80004380:	83dfc0ef          	jal	80000bbc <initlock>
}
    80004384:	60a2                	ld	ra,8(sp)
    80004386:	6402                	ld	s0,0(sp)
    80004388:	0141                	addi	sp,sp,16
    8000438a:	8082                	ret

000000008000438c <filealloc>:

// Allocate a file structure.
struct file *
filealloc(void)
{
    8000438c:	1101                	addi	sp,sp,-32
    8000438e:	ec06                	sd	ra,24(sp)
    80004390:	e822                	sd	s0,16(sp)
    80004392:	e426                	sd	s1,8(sp)
    80004394:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    80004396:	0001b517          	auipc	a0,0x1b
    8000439a:	77250513          	addi	a0,a0,1906 # 8001fb08 <ftable>
    8000439e:	89ffc0ef          	jal	80000c3c <acquire>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    800043a2:	0001b497          	auipc	s1,0x1b
    800043a6:	77e48493          	addi	s1,s1,1918 # 8001fb20 <ftable+0x18>
    800043aa:	0001c717          	auipc	a4,0x1c
    800043ae:	71670713          	addi	a4,a4,1814 # 80020ac0 <disk>
    if (f->ref == 0) {
    800043b2:	40dc                	lw	a5,4(s1)
    800043b4:	cf89                	beqz	a5,800043ce <filealloc+0x42>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    800043b6:	02848493          	addi	s1,s1,40
    800043ba:	fee49ce3          	bne	s1,a4,800043b2 <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    800043be:	0001b517          	auipc	a0,0x1b
    800043c2:	74a50513          	addi	a0,a0,1866 # 8001fb08 <ftable>
    800043c6:	8fbfc0ef          	jal	80000cc0 <release>
  return 0;
    800043ca:	4481                	li	s1,0
    800043cc:	a809                	j	800043de <filealloc+0x52>
      f->ref = 1;
    800043ce:	4785                	li	a5,1
    800043d0:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    800043d2:	0001b517          	auipc	a0,0x1b
    800043d6:	73650513          	addi	a0,a0,1846 # 8001fb08 <ftable>
    800043da:	8e7fc0ef          	jal	80000cc0 <release>
}
    800043de:	8526                	mv	a0,s1
    800043e0:	60e2                	ld	ra,24(sp)
    800043e2:	6442                	ld	s0,16(sp)
    800043e4:	64a2                	ld	s1,8(sp)
    800043e6:	6105                	addi	sp,sp,32
    800043e8:	8082                	ret

00000000800043ea <filedup>:

// Increment ref count for file f.
struct file *
filedup(struct file *f)
{
    800043ea:	1101                	addi	sp,sp,-32
    800043ec:	ec06                	sd	ra,24(sp)
    800043ee:	e822                	sd	s0,16(sp)
    800043f0:	e426                	sd	s1,8(sp)
    800043f2:	1000                	addi	s0,sp,32
    800043f4:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    800043f6:	0001b517          	auipc	a0,0x1b
    800043fa:	71250513          	addi	a0,a0,1810 # 8001fb08 <ftable>
    800043fe:	83ffc0ef          	jal	80000c3c <acquire>
  if (f->ref < 1)
    80004402:	40dc                	lw	a5,4(s1)
    80004404:	02f05063          	blez	a5,80004424 <filedup+0x3a>
    panic("filedup");
  f->ref++;
    80004408:	2785                	addiw	a5,a5,1
    8000440a:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    8000440c:	0001b517          	auipc	a0,0x1b
    80004410:	6fc50513          	addi	a0,a0,1788 # 8001fb08 <ftable>
    80004414:	8adfc0ef          	jal	80000cc0 <release>
  return f;
}
    80004418:	8526                	mv	a0,s1
    8000441a:	60e2                	ld	ra,24(sp)
    8000441c:	6442                	ld	s0,16(sp)
    8000441e:	64a2                	ld	s1,8(sp)
    80004420:	6105                	addi	sp,sp,32
    80004422:	8082                	ret
    panic("filedup");
    80004424:	00003517          	auipc	a0,0x3
    80004428:	19c50513          	addi	a0,a0,412 # 800075c0 <etext+0x5c0>
    8000442c:	c1cfc0ef          	jal	80000848 <panic>

0000000080004430 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    80004430:	7139                	addi	sp,sp,-64
    80004432:	fc06                	sd	ra,56(sp)
    80004434:	f822                	sd	s0,48(sp)
    80004436:	f426                	sd	s1,40(sp)
    80004438:	0080                	addi	s0,sp,64
    8000443a:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    8000443c:	0001b517          	auipc	a0,0x1b
    80004440:	6cc50513          	addi	a0,a0,1740 # 8001fb08 <ftable>
    80004444:	ff8fc0ef          	jal	80000c3c <acquire>
  if (f->ref < 1)
    80004448:	40dc                	lw	a5,4(s1)
    8000444a:	04f05a63          	blez	a5,8000449e <fileclose+0x6e>
    panic("fileclose");
  if (--f->ref > 0) {
    8000444e:	37fd                	addiw	a5,a5,-1
    80004450:	c0dc                	sw	a5,4(s1)
    80004452:	06f04063          	bgtz	a5,800044b2 <fileclose+0x82>
    80004456:	f04a                	sd	s2,32(sp)
    80004458:	ec4e                	sd	s3,24(sp)
    8000445a:	e852                	sd	s4,16(sp)
    8000445c:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    8000445e:	0004a903          	lw	s2,0(s1)
    80004462:	0094c783          	lbu	a5,9(s1)
    80004466:	89be                	mv	s3,a5
    80004468:	689c                	ld	a5,16(s1)
    8000446a:	8a3e                	mv	s4,a5
    8000446c:	6c9c                	ld	a5,24(s1)
    8000446e:	8abe                	mv	s5,a5
  f->ref = 0;
    80004470:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    80004474:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    80004478:	0001b517          	auipc	a0,0x1b
    8000447c:	69050513          	addi	a0,a0,1680 # 8001fb08 <ftable>
    80004480:	841fc0ef          	jal	80000cc0 <release>

  if (ff.type == FD_PIPE) {
    80004484:	4785                	li	a5,1
    80004486:	04f90163          	beq	s2,a5,800044c8 <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if (ff.type == FD_INODE || ff.type == FD_DEVICE) {
    8000448a:	ffe9079b          	addiw	a5,s2,-2
    8000448e:	4705                	li	a4,1
    80004490:	04f77563          	bgeu	a4,a5,800044da <fileclose+0xaa>
    80004494:	7902                	ld	s2,32(sp)
    80004496:	69e2                	ld	s3,24(sp)
    80004498:	6a42                	ld	s4,16(sp)
    8000449a:	6aa2                	ld	s5,8(sp)
    8000449c:	a00d                	j	800044be <fileclose+0x8e>
    8000449e:	f04a                	sd	s2,32(sp)
    800044a0:	ec4e                	sd	s3,24(sp)
    800044a2:	e852                	sd	s4,16(sp)
    800044a4:	e456                	sd	s5,8(sp)
    panic("fileclose");
    800044a6:	00003517          	auipc	a0,0x3
    800044aa:	12250513          	addi	a0,a0,290 # 800075c8 <etext+0x5c8>
    800044ae:	b9afc0ef          	jal	80000848 <panic>
    release(&ftable.lock);
    800044b2:	0001b517          	auipc	a0,0x1b
    800044b6:	65650513          	addi	a0,a0,1622 # 8001fb08 <ftable>
    800044ba:	807fc0ef          	jal	80000cc0 <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    800044be:	70e2                	ld	ra,56(sp)
    800044c0:	7442                	ld	s0,48(sp)
    800044c2:	74a2                	ld	s1,40(sp)
    800044c4:	6121                	addi	sp,sp,64
    800044c6:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    800044c8:	85ce                	mv	a1,s3
    800044ca:	8552                	mv	a0,s4
    800044cc:	348000ef          	jal	80004814 <pipeclose>
    800044d0:	7902                	ld	s2,32(sp)
    800044d2:	69e2                	ld	s3,24(sp)
    800044d4:	6a42                	ld	s4,16(sp)
    800044d6:	6aa2                	ld	s5,8(sp)
    800044d8:	b7dd                	j	800044be <fileclose+0x8e>
    begin_op();
    800044da:	aa1ff0ef          	jal	80003f7a <begin_op>
    iput(ff.ip);
    800044de:	8556                	mv	a0,s5
    800044e0:	9aaff0ef          	jal	8000368a <iput>
    end_op();
    800044e4:	b23ff0ef          	jal	80004006 <end_op>
    800044e8:	7902                	ld	s2,32(sp)
    800044ea:	69e2                	ld	s3,24(sp)
    800044ec:	6a42                	ld	s4,16(sp)
    800044ee:	6aa2                	ld	s5,8(sp)
    800044f0:	b7f9                	j	800044be <fileclose+0x8e>

00000000800044f2 <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    800044f2:	715d                	addi	sp,sp,-80
    800044f4:	e486                	sd	ra,72(sp)
    800044f6:	e0a2                	sd	s0,64(sp)
    800044f8:	fc26                	sd	s1,56(sp)
    800044fa:	f052                	sd	s4,32(sp)
    800044fc:	0880                	addi	s0,sp,80
    800044fe:	84aa                	mv	s1,a0
    80004500:	8a2e                	mv	s4,a1
  struct proc *p = myproc();
    80004502:	db4fd0ef          	jal	80001ab6 <myproc>
  struct stat st;

  if (f->type == FD_INODE || f->type == FD_DEVICE) {
    80004506:	409c                	lw	a5,0(s1)
    80004508:	37f9                	addiw	a5,a5,-2
    8000450a:	4705                	li	a4,1
    8000450c:	04f76463          	bltu	a4,a5,80004554 <filestat+0x62>
    80004510:	f84a                	sd	s2,48(sp)
    80004512:	f44e                	sd	s3,40(sp)
    80004514:	892a                	mv	s2,a0
    ilock(f->ip);
    80004516:	6c88                	ld	a0,24(s1)
    80004518:	ff1fe0ef          	jal	80003508 <ilock>
    stati(f->ip, &st);
    8000451c:	fb840993          	addi	s3,s0,-72
    80004520:	85ce                	mv	a1,s3
    80004522:	6c88                	ld	a0,24(s1)
    80004524:	b90ff0ef          	jal	800038b4 <stati>
    iunlock(f->ip);
    80004528:	6c88                	ld	a0,24(s1)
    8000452a:	88cff0ef          	jal	800035b6 <iunlock>
    if (copyout(p->pagetable, p->sz, addr, (char *)&st, sizeof(st)) < 0)
    8000452e:	4761                	li	a4,24
    80004530:	86ce                	mv	a3,s3
    80004532:	8652                	mv	a2,s4
    80004534:	04893583          	ld	a1,72(s2)
    80004538:	05093503          	ld	a0,80(s2)
    8000453c:	994fd0ef          	jal	800016d0 <copyout>
    80004540:	41f5551b          	sraiw	a0,a0,0x1f
    80004544:	7942                	ld	s2,48(sp)
    80004546:	79a2                	ld	s3,40(sp)
      return -1;
    return 0;
  }
  return -1;
}
    80004548:	60a6                	ld	ra,72(sp)
    8000454a:	6406                	ld	s0,64(sp)
    8000454c:	74e2                	ld	s1,56(sp)
    8000454e:	7a02                	ld	s4,32(sp)
    80004550:	6161                	addi	sp,sp,80
    80004552:	8082                	ret
  return -1;
    80004554:	557d                	li	a0,-1
    80004556:	bfcd                	j	80004548 <filestat+0x56>

0000000080004558 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    80004558:	7179                	addi	sp,sp,-48
    8000455a:	f406                	sd	ra,40(sp)
    8000455c:	f022                	sd	s0,32(sp)
    8000455e:	e84a                	sd	s2,16(sp)
    80004560:	1800                	addi	s0,sp,48
  int r = 0;

  if (f->readable == 0 || n < 0)
    80004562:	00854783          	lbu	a5,8(a0)
    80004566:	0017b793          	seqz	a5,a5
    8000456a:	01f6571b          	srliw	a4,a2,0x1f
    8000456e:	8fd9                	or	a5,a5,a4
    80004570:	e3c5                	bnez	a5,80004610 <fileread+0xb8>
    80004572:	ec26                	sd	s1,24(sp)
    80004574:	e44e                	sd	s3,8(sp)
    80004576:	84aa                	mv	s1,a0
    80004578:	892e                	mv	s2,a1
    8000457a:	89b2                	mv	s3,a2
    return -1;

  if (f->type == FD_PIPE) {
    8000457c:	411c                	lw	a5,0(a0)
    8000457e:	4705                	li	a4,1
    80004580:	04e78363          	beq	a5,a4,800045c6 <fileread+0x6e>
    r = piperead(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    80004584:	470d                	li	a4,3
    80004586:	04e78763          	beq	a5,a4,800045d4 <fileread+0x7c>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if (f->type == FD_INODE) {
    8000458a:	4709                	li	a4,2
    8000458c:	06e79a63          	bne	a5,a4,80004600 <fileread+0xa8>
    ilock(f->ip);
    80004590:	6d08                	ld	a0,24(a0)
    80004592:	f77fe0ef          	jal	80003508 <ilock>
    if ((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    80004596:	874e                	mv	a4,s3
    80004598:	5094                	lw	a3,32(s1)
    8000459a:	864a                	mv	a2,s2
    8000459c:	4585                	li	a1,1
    8000459e:	6c88                	ld	a0,24(s1)
    800045a0:	b42ff0ef          	jal	800038e2 <readi>
    800045a4:	892a                	mv	s2,a0
    800045a6:	00a05563          	blez	a0,800045b0 <fileread+0x58>
      f->off += r;
    800045aa:	509c                	lw	a5,32(s1)
    800045ac:	9fa9                	addw	a5,a5,a0
    800045ae:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    800045b0:	6c88                	ld	a0,24(s1)
    800045b2:	804ff0ef          	jal	800035b6 <iunlock>
    800045b6:	64e2                	ld	s1,24(sp)
    800045b8:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    800045ba:	854a                	mv	a0,s2
    800045bc:	70a2                	ld	ra,40(sp)
    800045be:	7402                	ld	s0,32(sp)
    800045c0:	6942                	ld	s2,16(sp)
    800045c2:	6145                	addi	sp,sp,48
    800045c4:	8082                	ret
    r = piperead(f->pipe, addr, n);
    800045c6:	6908                	ld	a0,16(a0)
    800045c8:	3c6000ef          	jal	8000498e <piperead>
    800045cc:	892a                	mv	s2,a0
    800045ce:	64e2                	ld	s1,24(sp)
    800045d0:	69a2                	ld	s3,8(sp)
    800045d2:	b7e5                	j	800045ba <fileread+0x62>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    800045d4:	02451783          	lh	a5,36(a0)
    800045d8:	03079693          	slli	a3,a5,0x30
    800045dc:	92c1                	srli	a3,a3,0x30
    800045de:	4725                	li	a4,9
    800045e0:	02d76663          	bltu	a4,a3,8000460c <fileread+0xb4>
    800045e4:	0792                	slli	a5,a5,0x4
    800045e6:	0001b717          	auipc	a4,0x1b
    800045ea:	48270713          	addi	a4,a4,1154 # 8001fa68 <devsw>
    800045ee:	97ba                	add	a5,a5,a4
    800045f0:	639c                	ld	a5,0(a5)
    800045f2:	c395                	beqz	a5,80004616 <fileread+0xbe>
    r = devsw[f->major].read(1, addr, n);
    800045f4:	4505                	li	a0,1
    800045f6:	9782                	jalr	a5
    800045f8:	892a                	mv	s2,a0
    800045fa:	64e2                	ld	s1,24(sp)
    800045fc:	69a2                	ld	s3,8(sp)
    800045fe:	bf75                	j	800045ba <fileread+0x62>
    panic("fileread");
    80004600:	00003517          	auipc	a0,0x3
    80004604:	fd850513          	addi	a0,a0,-40 # 800075d8 <etext+0x5d8>
    80004608:	a40fc0ef          	jal	80000848 <panic>
    8000460c:	64e2                	ld	s1,24(sp)
    8000460e:	69a2                	ld	s3,8(sp)
    return -1;
    80004610:	57fd                	li	a5,-1
    80004612:	893e                	mv	s2,a5
    80004614:	b75d                	j	800045ba <fileread+0x62>
    80004616:	64e2                	ld	s1,24(sp)
    80004618:	69a2                	ld	s3,8(sp)
    8000461a:	bfdd                	j	80004610 <fileread+0xb8>

000000008000461c <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if (f->writable == 0 || n < 0)
    8000461c:	00954783          	lbu	a5,9(a0)
    80004620:	0017b793          	seqz	a5,a5
    80004624:	01f6571b          	srliw	a4,a2,0x1f
    80004628:	8fd9                	or	a5,a5,a4
    8000462a:	12079363          	bnez	a5,80004750 <filewrite+0x134>
{
    8000462e:	711d                	addi	sp,sp,-96
    80004630:	ec86                	sd	ra,88(sp)
    80004632:	e8a2                	sd	s0,80(sp)
    80004634:	e0ca                	sd	s2,64(sp)
    80004636:	f456                	sd	s5,40(sp)
    80004638:	f05a                	sd	s6,32(sp)
    8000463a:	1080                	addi	s0,sp,96
    8000463c:	892a                	mv	s2,a0
    8000463e:	8b2e                	mv	s6,a1
    80004640:	8ab2                	mv	s5,a2
    return -1;

  if (f->type == FD_PIPE) {
    80004642:	411c                	lw	a5,0(a0)
    80004644:	4705                	li	a4,1
    80004646:	02e78a63          	beq	a5,a4,8000467a <filewrite+0x5e>
    ret = pipewrite(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    8000464a:	470d                	li	a4,3
    8000464c:	02e78b63          	beq	a5,a4,80004682 <filewrite+0x66>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if (f->type == FD_INODE) {
    80004650:	4709                	li	a4,2
    80004652:	0ce79763          	bne	a5,a4,80004720 <filewrite+0x104>
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS - 1 - 1 - 2) / 2) * BSIZE;
    int i = 0;
    while (i < n) {
    80004656:	0ec05363          	blez	a2,8000473c <filewrite+0x120>
    8000465a:	e4a6                	sd	s1,72(sp)
    8000465c:	fc4e                	sd	s3,56(sp)
    8000465e:	f852                	sd	s4,48(sp)
    80004660:	ec5e                	sd	s7,24(sp)
    80004662:	e862                	sd	s8,16(sp)
    80004664:	e466                	sd	s9,8(sp)
    int i = 0;
    80004666:	4a01                	li	s4,0
      int n1 = n - i;
      if (n1 > max)
    80004668:	6b85                	lui	s7,0x1
    8000466a:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    8000466e:	6785                	lui	a5,0x1
    80004670:	c007879b          	addiw	a5,a5,-1024 # c00 <_entry-0x7ffff400>
    80004674:	8cbe                	mv	s9,a5
        n1 = max;

      begin_op();
      ilock(f->ip);
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004676:	4c05                	li	s8,1
    80004678:	a8ad                	j	800046f2 <filewrite+0xd6>
    ret = pipewrite(f->pipe, addr, n);
    8000467a:	6908                	ld	a0,16(a0)
    8000467c:	1f6000ef          	jal	80004872 <pipewrite>
    80004680:	a849                	j	80004712 <filewrite+0xf6>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    80004682:	02451783          	lh	a5,36(a0)
    80004686:	03079693          	slli	a3,a5,0x30
    8000468a:	92c1                	srli	a3,a3,0x30
    8000468c:	4725                	li	a4,9
    8000468e:	0ad76563          	bltu	a4,a3,80004738 <filewrite+0x11c>
    80004692:	0792                	slli	a5,a5,0x4
    80004694:	0001b717          	auipc	a4,0x1b
    80004698:	3d470713          	addi	a4,a4,980 # 8001fa68 <devsw>
    8000469c:	97ba                	add	a5,a5,a4
    8000469e:	679c                	ld	a5,8(a5)
    800046a0:	cfc1                	beqz	a5,80004738 <filewrite+0x11c>
    ret = devsw[f->major].write(1, addr, n);
    800046a2:	4505                	li	a0,1
    800046a4:	9782                	jalr	a5
    800046a6:	a0b5                	j	80004712 <filewrite+0xf6>
      if (n1 > max)
    800046a8:	2981                	sext.w	s3,s3
      begin_op();
    800046aa:	8d1ff0ef          	jal	80003f7a <begin_op>
      ilock(f->ip);
    800046ae:	01893503          	ld	a0,24(s2)
    800046b2:	e57fe0ef          	jal	80003508 <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    800046b6:	874e                	mv	a4,s3
    800046b8:	02092683          	lw	a3,32(s2)
    800046bc:	016a0633          	add	a2,s4,s6
    800046c0:	85e2                	mv	a1,s8
    800046c2:	01893503          	ld	a0,24(s2)
    800046c6:	b0eff0ef          	jal	800039d4 <writei>
    800046ca:	84aa                	mv	s1,a0
    800046cc:	00a05763          	blez	a0,800046da <filewrite+0xbe>
        f->off += r;
    800046d0:	02092783          	lw	a5,32(s2)
    800046d4:	9fa9                	addw	a5,a5,a0
    800046d6:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    800046da:	01893503          	ld	a0,24(s2)
    800046de:	ed9fe0ef          	jal	800035b6 <iunlock>
      end_op();
    800046e2:	925ff0ef          	jal	80004006 <end_op>

      if (r != n1) {
    800046e6:	00999d63          	bne	s3,s1,80004700 <filewrite+0xe4>
        // error from writei
        break;
      }
      i += r;
    800046ea:	01448a3b          	addw	s4,s1,s4
    while (i < n) {
    800046ee:	015a5963          	bge	s4,s5,80004700 <filewrite+0xe4>
      int n1 = n - i;
    800046f2:	414a87bb          	subw	a5,s5,s4
    800046f6:	89be                	mv	s3,a5
      if (n1 > max)
    800046f8:	fafbd8e3          	bge	s7,a5,800046a8 <filewrite+0x8c>
    800046fc:	89e6                	mv	s3,s9
    800046fe:	b76d                	j	800046a8 <filewrite+0x8c>
    }
    ret = (i == n ? n : -1);
    80004700:	054a9063          	bne	s5,s4,80004740 <filewrite+0x124>
    80004704:	8556                	mv	a0,s5
    80004706:	64a6                	ld	s1,72(sp)
    80004708:	79e2                	ld	s3,56(sp)
    8000470a:	7a42                	ld	s4,48(sp)
    8000470c:	6be2                	ld	s7,24(sp)
    8000470e:	6c42                	ld	s8,16(sp)
    80004710:	6ca2                	ld	s9,8(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    80004712:	60e6                	ld	ra,88(sp)
    80004714:	6446                	ld	s0,80(sp)
    80004716:	6906                	ld	s2,64(sp)
    80004718:	7aa2                	ld	s5,40(sp)
    8000471a:	7b02                	ld	s6,32(sp)
    8000471c:	6125                	addi	sp,sp,96
    8000471e:	8082                	ret
    80004720:	e4a6                	sd	s1,72(sp)
    80004722:	fc4e                	sd	s3,56(sp)
    80004724:	f852                	sd	s4,48(sp)
    80004726:	ec5e                	sd	s7,24(sp)
    80004728:	e862                	sd	s8,16(sp)
    8000472a:	e466                	sd	s9,8(sp)
    panic("filewrite");
    8000472c:	00003517          	auipc	a0,0x3
    80004730:	ebc50513          	addi	a0,a0,-324 # 800075e8 <etext+0x5e8>
    80004734:	914fc0ef          	jal	80000848 <panic>
    return -1;
    80004738:	557d                	li	a0,-1
    8000473a:	bfe1                	j	80004712 <filewrite+0xf6>
    ret = (i == n ? n : -1);
    8000473c:	8532                	mv	a0,a2
    8000473e:	bfd1                	j	80004712 <filewrite+0xf6>
    80004740:	557d                	li	a0,-1
    80004742:	64a6                	ld	s1,72(sp)
    80004744:	79e2                	ld	s3,56(sp)
    80004746:	7a42                	ld	s4,48(sp)
    80004748:	6be2                	ld	s7,24(sp)
    8000474a:	6c42                	ld	s8,16(sp)
    8000474c:	6ca2                	ld	s9,8(sp)
    8000474e:	b7d1                	j	80004712 <filewrite+0xf6>
    return -1;
    80004750:	557d                	li	a0,-1
}
    80004752:	8082                	ret

0000000080004754 <pipealloc>:
  int writeopen; // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    80004754:	7179                	addi	sp,sp,-48
    80004756:	f406                	sd	ra,40(sp)
    80004758:	f022                	sd	s0,32(sp)
    8000475a:	ec26                	sd	s1,24(sp)
    8000475c:	e052                	sd	s4,0(sp)
    8000475e:	1800                	addi	s0,sp,48
    80004760:	84aa                	mv	s1,a0
    80004762:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    80004764:	0005b023          	sd	zero,0(a1)
    80004768:	00053023          	sd	zero,0(a0)
  if ((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    8000476c:	c21ff0ef          	jal	8000438c <filealloc>
    80004770:	e088                	sd	a0,0(s1)
    80004772:	c549                	beqz	a0,800047fc <pipealloc+0xa8>
    80004774:	c19ff0ef          	jal	8000438c <filealloc>
    80004778:	00aa3023          	sd	a0,0(s4)
    8000477c:	cd25                	beqz	a0,800047f4 <pipealloc+0xa0>
    8000477e:	e84a                	sd	s2,16(sp)
    goto bad;
  if ((pi = (struct pipe *)kalloc()) == 0)
    80004780:	b9efc0ef          	jal	80000b1e <kalloc>
    80004784:	892a                	mv	s2,a0
    80004786:	c12d                	beqz	a0,800047e8 <pipealloc+0x94>
    80004788:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    8000478a:	4985                	li	s3,1
    8000478c:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    80004790:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    80004794:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    80004798:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    8000479c:	00003597          	auipc	a1,0x3
    800047a0:	e5c58593          	addi	a1,a1,-420 # 800075f8 <etext+0x5f8>
    800047a4:	c18fc0ef          	jal	80000bbc <initlock>
  (*f0)->type = FD_PIPE;
    800047a8:	609c                	ld	a5,0(s1)
    800047aa:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    800047ae:	609c                	ld	a5,0(s1)
    800047b0:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    800047b4:	609c                	ld	a5,0(s1)
    800047b6:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    800047ba:	609c                	ld	a5,0(s1)
    800047bc:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    800047c0:	000a3783          	ld	a5,0(s4)
    800047c4:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    800047c8:	000a3783          	ld	a5,0(s4)
    800047cc:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    800047d0:	000a3783          	ld	a5,0(s4)
    800047d4:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    800047d8:	000a3783          	ld	a5,0(s4)
    800047dc:	0127b823          	sd	s2,16(a5)
  return 0;
    800047e0:	4501                	li	a0,0
    800047e2:	6942                	ld	s2,16(sp)
    800047e4:	69a2                	ld	s3,8(sp)
    800047e6:	a00d                	j	80004808 <pipealloc+0xb4>

bad:
  if (pi)
    kfree((char *)pi);
  if (*f0)
    800047e8:	6088                	ld	a0,0(s1)
    800047ea:	c119                	beqz	a0,800047f0 <pipealloc+0x9c>
    800047ec:	6942                	ld	s2,16(sp)
    800047ee:	a029                	j	800047f8 <pipealloc+0xa4>
    800047f0:	6942                	ld	s2,16(sp)
    800047f2:	a029                	j	800047fc <pipealloc+0xa8>
    800047f4:	6088                	ld	a0,0(s1)
    800047f6:	c901                	beqz	a0,80004806 <pipealloc+0xb2>
    fileclose(*f0);
    800047f8:	c39ff0ef          	jal	80004430 <fileclose>
  if (*f1)
    800047fc:	000a3503          	ld	a0,0(s4)
    80004800:	c119                	beqz	a0,80004806 <pipealloc+0xb2>
    fileclose(*f1);
    80004802:	c2fff0ef          	jal	80004430 <fileclose>
  return -1;
    80004806:	557d                	li	a0,-1
}
    80004808:	70a2                	ld	ra,40(sp)
    8000480a:	7402                	ld	s0,32(sp)
    8000480c:	64e2                	ld	s1,24(sp)
    8000480e:	6a02                	ld	s4,0(sp)
    80004810:	6145                	addi	sp,sp,48
    80004812:	8082                	ret

0000000080004814 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80004814:	1101                	addi	sp,sp,-32
    80004816:	ec06                	sd	ra,24(sp)
    80004818:	e822                	sd	s0,16(sp)
    8000481a:	e426                	sd	s1,8(sp)
    8000481c:	e04a                	sd	s2,0(sp)
    8000481e:	1000                	addi	s0,sp,32
    80004820:	84aa                	mv	s1,a0
    80004822:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80004824:	c18fc0ef          	jal	80000c3c <acquire>
  if (writable) {
    80004828:	02090763          	beqz	s2,80004856 <pipeclose+0x42>
    pi->writeopen = 0;
    8000482c:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    80004830:	21848513          	addi	a0,s1,536
    80004834:	8e7fd0ef          	jal	8000211a <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if (pi->readopen == 0 && pi->writeopen == 0) {
    80004838:	2204a783          	lw	a5,544(s1)
    8000483c:	e781                	bnez	a5,80004844 <pipeclose+0x30>
    8000483e:	2244a783          	lw	a5,548(s1)
    80004842:	c38d                	beqz	a5,80004864 <pipeclose+0x50>
    release(&pi->lock);
    kfree((char *)pi);
  } else
    release(&pi->lock);
    80004844:	8526                	mv	a0,s1
    80004846:	c7afc0ef          	jal	80000cc0 <release>
}
    8000484a:	60e2                	ld	ra,24(sp)
    8000484c:	6442                	ld	s0,16(sp)
    8000484e:	64a2                	ld	s1,8(sp)
    80004850:	6902                	ld	s2,0(sp)
    80004852:	6105                	addi	sp,sp,32
    80004854:	8082                	ret
    pi->readopen = 0;
    80004856:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    8000485a:	21c48513          	addi	a0,s1,540
    8000485e:	8bdfd0ef          	jal	8000211a <wakeup>
    80004862:	bfd9                	j	80004838 <pipeclose+0x24>
    release(&pi->lock);
    80004864:	8526                	mv	a0,s1
    80004866:	c5afc0ef          	jal	80000cc0 <release>
    kfree((char *)pi);
    8000486a:	8526                	mv	a0,s1
    8000486c:	9cafc0ef          	jal	80000a36 <kfree>
    80004870:	bfe9                	j	8000484a <pipeclose+0x36>

0000000080004872 <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80004872:	7159                	addi	sp,sp,-112
    80004874:	f486                	sd	ra,104(sp)
    80004876:	f0a2                	sd	s0,96(sp)
    80004878:	eca6                	sd	s1,88(sp)
    8000487a:	e8ca                	sd	s2,80(sp)
    8000487c:	e4ce                	sd	s3,72(sp)
    8000487e:	e0d2                	sd	s4,64(sp)
    80004880:	fc56                	sd	s5,56(sp)
    80004882:	1880                	addi	s0,sp,112
    80004884:	84aa                	mv	s1,a0
    80004886:	8aae                	mv	s5,a1
    80004888:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    8000488a:	a2cfd0ef          	jal	80001ab6 <myproc>
    8000488e:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80004890:	8526                	mv	a0,s1
    80004892:	baafc0ef          	jal	80000c3c <acquire>
  while (i < n) {
    80004896:	0f405a63          	blez	s4,8000498a <pipewrite+0x118>
    8000489a:	f85a                	sd	s6,48(sp)
    8000489c:	f45e                	sd	s7,40(sp)
    8000489e:	f062                	sd	s8,32(sp)
    800048a0:	ec66                	sd	s9,24(sp)
    800048a2:	e86a                	sd	s10,16(sp)
  int i = 0;
    800048a4:	4901                	li	s2,0
      release(&pi->lock);
      sleep();
      acquire(&pi->lock);
    } else {
      char ch;
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    800048a6:	f9f40c13          	addi	s8,s0,-97
    800048aa:	4b85                	li	s7,1
    800048ac:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    800048ae:	21848d13          	addi	s10,s1,536
      sleep_prepare(&pi->nwrite);
    800048b2:	21c48c93          	addi	s9,s1,540
    800048b6:	a0a1                	j	800048fe <pipewrite+0x8c>
      release(&pi->lock);
    800048b8:	8526                	mv	a0,s1
    800048ba:	c06fc0ef          	jal	80000cc0 <release>
      return -1;
    800048be:	597d                	li	s2,-1
    800048c0:	7b42                	ld	s6,48(sp)
    800048c2:	7ba2                	ld	s7,40(sp)
    800048c4:	7c02                	ld	s8,32(sp)
    800048c6:	6ce2                	ld	s9,24(sp)
    800048c8:	6d42                	ld	s10,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    800048ca:	854a                	mv	a0,s2
    800048cc:	70a6                	ld	ra,104(sp)
    800048ce:	7406                	ld	s0,96(sp)
    800048d0:	64e6                	ld	s1,88(sp)
    800048d2:	6946                	ld	s2,80(sp)
    800048d4:	69a6                	ld	s3,72(sp)
    800048d6:	6a06                	ld	s4,64(sp)
    800048d8:	7ae2                	ld	s5,56(sp)
    800048da:	6165                	addi	sp,sp,112
    800048dc:	8082                	ret
      wakeup(&pi->nread);
    800048de:	856a                	mv	a0,s10
    800048e0:	83bfd0ef          	jal	8000211a <wakeup>
      sleep_prepare(&pi->nwrite);
    800048e4:	8566                	mv	a0,s9
    800048e6:	fc8fd0ef          	jal	800020ae <sleep_prepare>
      release(&pi->lock);
    800048ea:	8526                	mv	a0,s1
    800048ec:	bd4fc0ef          	jal	80000cc0 <release>
      sleep();
    800048f0:	ffafd0ef          	jal	800020ea <sleep>
      acquire(&pi->lock);
    800048f4:	8526                	mv	a0,s1
    800048f6:	b46fc0ef          	jal	80000c3c <acquire>
  while (i < n) {
    800048fa:	07495b63          	bge	s2,s4,80004970 <pipewrite+0xfe>
    if (pi->readopen == 0 || killed(pr)) {
    800048fe:	2204a783          	lw	a5,544(s1)
    80004902:	dbdd                	beqz	a5,800048b8 <pipewrite+0x46>
    80004904:	854e                	mv	a0,s3
    80004906:	a03fd0ef          	jal	80002308 <killed>
    8000490a:	f55d                	bnez	a0,800048b8 <pipewrite+0x46>
    if (pi->nwrite == pi->nread + PIPESIZE) { //DOC: pipewrite-full
    8000490c:	2184a783          	lw	a5,536(s1)
    80004910:	21c4a703          	lw	a4,540(s1)
    80004914:	2007879b          	addiw	a5,a5,512
    80004918:	fcf703e3          	beq	a4,a5,800048de <pipewrite+0x6c>
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    8000491c:	875e                	mv	a4,s7
    8000491e:	015906b3          	add	a3,s2,s5
    80004922:	8662                	mv	a2,s8
    80004924:	0489b583          	ld	a1,72(s3)
    80004928:	0509b503          	ld	a0,80(s3)
    8000492c:	e65fc0ef          	jal	80001790 <copyin>
    80004930:	03650163          	beq	a0,s6,80004952 <pipewrite+0xe0>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80004934:	21c4a783          	lw	a5,540(s1)
    80004938:	0017871b          	addiw	a4,a5,1
    8000493c:	20e4ae23          	sw	a4,540(s1)
    80004940:	1ff7f793          	andi	a5,a5,511
    80004944:	97a6                	add	a5,a5,s1
    80004946:	f9f44703          	lbu	a4,-97(s0)
    8000494a:	00e78c23          	sb	a4,24(a5)
      i++;
    8000494e:	2905                	addiw	s2,s2,1
    80004950:	b76d                	j	800048fa <pipewrite+0x88>
        if (i == 0)
    80004952:	00090863          	beqz	s2,80004962 <pipewrite+0xf0>
    80004956:	7b42                	ld	s6,48(sp)
    80004958:	7ba2                	ld	s7,40(sp)
    8000495a:	7c02                	ld	s8,32(sp)
    8000495c:	6ce2                	ld	s9,24(sp)
    8000495e:	6d42                	ld	s10,16(sp)
    80004960:	a829                	j	8000497a <pipewrite+0x108>
          i = -1;
    80004962:	892a                	mv	s2,a0
        break;
    80004964:	7b42                	ld	s6,48(sp)
    80004966:	7ba2                	ld	s7,40(sp)
    80004968:	7c02                	ld	s8,32(sp)
    8000496a:	6ce2                	ld	s9,24(sp)
    8000496c:	6d42                	ld	s10,16(sp)
    8000496e:	a031                	j	8000497a <pipewrite+0x108>
    80004970:	7b42                	ld	s6,48(sp)
    80004972:	7ba2                	ld	s7,40(sp)
    80004974:	7c02                	ld	s8,32(sp)
    80004976:	6ce2                	ld	s9,24(sp)
    80004978:	6d42                	ld	s10,16(sp)
  wakeup(&pi->nread);
    8000497a:	21848513          	addi	a0,s1,536
    8000497e:	f9cfd0ef          	jal	8000211a <wakeup>
  release(&pi->lock);
    80004982:	8526                	mv	a0,s1
    80004984:	b3cfc0ef          	jal	80000cc0 <release>
  return i;
    80004988:	b789                	j	800048ca <pipewrite+0x58>
  int i = 0;
    8000498a:	4901                	li	s2,0
    8000498c:	b7fd                	j	8000497a <pipewrite+0x108>

000000008000498e <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    8000498e:	711d                	addi	sp,sp,-96
    80004990:	ec86                	sd	ra,88(sp)
    80004992:	e8a2                	sd	s0,80(sp)
    80004994:	e4a6                	sd	s1,72(sp)
    80004996:	e0ca                	sd	s2,64(sp)
    80004998:	fc4e                	sd	s3,56(sp)
    8000499a:	f852                	sd	s4,48(sp)
    8000499c:	f456                	sd	s5,40(sp)
    8000499e:	1080                	addi	s0,sp,96
    800049a0:	84aa                	mv	s1,a0
    800049a2:	89ae                	mv	s3,a1
    800049a4:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    800049a6:	910fd0ef          	jal	80001ab6 <myproc>
    800049aa:	892a                	mv	s2,a0
  char ch;

  acquire(&pi->lock);
    800049ac:	8526                	mv	a0,s1
    800049ae:	a8efc0ef          	jal	80000c3c <acquire>
  while (pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    800049b2:	2184a703          	lw	a4,536(s1)
    800049b6:	21c4a783          	lw	a5,540(s1)
    if (killed(pr)) {
      release(&pi->lock);
      return -1;
    }
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    800049ba:	21848a13          	addi	s4,s1,536
  while (pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    800049be:	02f71a63          	bne	a4,a5,800049f2 <piperead+0x64>
    800049c2:	2244a783          	lw	a5,548(s1)
    800049c6:	c795                	beqz	a5,800049f2 <piperead+0x64>
    if (killed(pr)) {
    800049c8:	854a                	mv	a0,s2
    800049ca:	93ffd0ef          	jal	80002308 <killed>
    800049ce:	e149                	bnez	a0,80004a50 <piperead+0xc2>
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    800049d0:	8552                	mv	a0,s4
    800049d2:	edcfd0ef          	jal	800020ae <sleep_prepare>
    release(&pi->lock);
    800049d6:	8526                	mv	a0,s1
    800049d8:	ae8fc0ef          	jal	80000cc0 <release>
    sleep();
    800049dc:	f0efd0ef          	jal	800020ea <sleep>
    acquire(&pi->lock);
    800049e0:	8526                	mv	a0,s1
    800049e2:	a5afc0ef          	jal	80000c3c <acquire>
  while (pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    800049e6:	2184a703          	lw	a4,536(s1)
    800049ea:	21c4a783          	lw	a5,540(s1)
    800049ee:	fcf70ae3          	beq	a4,a5,800049c2 <piperead+0x34>
  }
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    800049f2:	07505a63          	blez	s5,80004a66 <piperead+0xd8>
    800049f6:	f05a                	sd	s6,32(sp)
    800049f8:	ec5e                	sd	s7,24(sp)
    800049fa:	e862                	sd	s8,16(sp)
    800049fc:	4a01                	li	s4,0
    if (pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread % PIPESIZE];
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    800049fe:	faf40c13          	addi	s8,s0,-81
    80004a02:	4b85                	li	s7,1
    80004a04:	5b7d                	li	s6,-1
    if (pi->nread == pi->nwrite)
    80004a06:	2184a783          	lw	a5,536(s1)
    80004a0a:	21c4a703          	lw	a4,540(s1)
    80004a0e:	06f70363          	beq	a4,a5,80004a74 <piperead+0xe6>
    ch = pi->data[pi->nread % PIPESIZE];
    80004a12:	1ff7f793          	andi	a5,a5,511
    80004a16:	97a6                	add	a5,a5,s1
    80004a18:	0187c783          	lbu	a5,24(a5)
    80004a1c:	faf407a3          	sb	a5,-81(s0)
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    80004a20:	875e                	mv	a4,s7
    80004a22:	86e2                	mv	a3,s8
    80004a24:	864e                	mv	a2,s3
    80004a26:	04893583          	ld	a1,72(s2)
    80004a2a:	05093503          	ld	a0,80(s2)
    80004a2e:	ca3fc0ef          	jal	800016d0 <copyout>
    80004a32:	03650463          	beq	a0,s6,80004a5a <piperead+0xcc>
      if (i == 0)
        i = -1;
      break;
    }
    pi->nread++;
    80004a36:	2184a783          	lw	a5,536(s1)
    80004a3a:	2785                	addiw	a5,a5,1
    80004a3c:	20f4ac23          	sw	a5,536(s1)
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    80004a40:	2a05                	addiw	s4,s4,1
    80004a42:	0985                	addi	s3,s3,1
    80004a44:	fd4a91e3          	bne	s5,s4,80004a06 <piperead+0x78>
    80004a48:	7b02                	ld	s6,32(sp)
    80004a4a:	6be2                	ld	s7,24(sp)
    80004a4c:	6c42                	ld	s8,16(sp)
    80004a4e:	a035                	j	80004a7a <piperead+0xec>
      release(&pi->lock);
    80004a50:	8526                	mv	a0,s1
    80004a52:	a6efc0ef          	jal	80000cc0 <release>
      return -1;
    80004a56:	5a7d                	li	s4,-1
    80004a58:	a805                	j	80004a88 <piperead+0xfa>
      if (i == 0)
    80004a5a:	000a0863          	beqz	s4,80004a6a <piperead+0xdc>
    80004a5e:	7b02                	ld	s6,32(sp)
    80004a60:	6be2                	ld	s7,24(sp)
    80004a62:	6c42                	ld	s8,16(sp)
    80004a64:	a819                	j	80004a7a <piperead+0xec>
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    80004a66:	4a01                	li	s4,0
    80004a68:	a809                	j	80004a7a <piperead+0xec>
        i = -1;
    80004a6a:	8a2a                	mv	s4,a0
    80004a6c:	7b02                	ld	s6,32(sp)
    80004a6e:	6be2                	ld	s7,24(sp)
    80004a70:	6c42                	ld	s8,16(sp)
    80004a72:	a021                	j	80004a7a <piperead+0xec>
    80004a74:	7b02                	ld	s6,32(sp)
    80004a76:	6be2                	ld	s7,24(sp)
    80004a78:	6c42                	ld	s8,16(sp)
  }
  wakeup(&pi->nwrite); //DOC: piperead-wakeup
    80004a7a:	21c48513          	addi	a0,s1,540
    80004a7e:	e9cfd0ef          	jal	8000211a <wakeup>
  release(&pi->lock);
    80004a82:	8526                	mv	a0,s1
    80004a84:	a3cfc0ef          	jal	80000cc0 <release>
  return i;
}
    80004a88:	8552                	mv	a0,s4
    80004a8a:	60e6                	ld	ra,88(sp)
    80004a8c:	6446                	ld	s0,80(sp)
    80004a8e:	64a6                	ld	s1,72(sp)
    80004a90:	6906                	ld	s2,64(sp)
    80004a92:	79e2                	ld	s3,56(sp)
    80004a94:	7a42                	ld	s4,48(sp)
    80004a96:	7aa2                	ld	s5,40(sp)
    80004a98:	6125                	addi	sp,sp,96
    80004a9a:	8082                	ret

0000000080004a9c <flags2perm>:
static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int
flags2perm(int flags)
{
    80004a9c:	1141                	addi	sp,sp,-16
    80004a9e:	e406                	sd	ra,8(sp)
    80004aa0:	e022                	sd	s0,0(sp)
    80004aa2:	0800                	addi	s0,sp,16
    80004aa4:	87aa                	mv	a5,a0
  int perm = 0;
  if (flags & 0x1)
    80004aa6:	0035151b          	slliw	a0,a0,0x3
    80004aaa:	8921                	andi	a0,a0,8
    perm = PTE_X;
  if (flags & 0x2)
    80004aac:	8b89                	andi	a5,a5,2
    80004aae:	c399                	beqz	a5,80004ab4 <flags2perm+0x18>
    perm |= PTE_W;
    80004ab0:	00456513          	ori	a0,a0,4
  return perm;
}
    80004ab4:	60a2                	ld	ra,8(sp)
    80004ab6:	6402                	ld	s0,0(sp)
    80004ab8:	0141                	addi	sp,sp,16
    80004aba:	8082                	ret

0000000080004abc <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    80004abc:	df010113          	addi	sp,sp,-528
    80004ac0:	20113423          	sd	ra,520(sp)
    80004ac4:	20813023          	sd	s0,512(sp)
    80004ac8:	ffa6                	sd	s1,504(sp)
    80004aca:	fbca                	sd	s2,496(sp)
    80004acc:	0c00                	addi	s0,sp,528
    80004ace:	892a                	mv	s2,a0
    80004ad0:	e0a43023          	sd	a0,-512(s0)
    80004ad4:	deb43c23          	sd	a1,-520(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    80004ad8:	fdffc0ef          	jal	80001ab6 <myproc>
    80004adc:	84aa                	mv	s1,a0

  begin_op();
    80004ade:	c9cff0ef          	jal	80003f7a <begin_op>

  // Open the executable file.
  if ((ip = namei(path)) == 0) {
    80004ae2:	854a                	mv	a0,s2
    80004ae4:	ab8ff0ef          	jal	80003d9c <namei>
    80004ae8:	c931                	beqz	a0,80004b3c <kexec+0x80>
    80004aea:	f3d2                	sd	s4,480(sp)
    80004aec:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80004aee:	a1bfe0ef          	jal	80003508 <ilock>

  // Read the ELF header.
  if (readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80004af2:	04000713          	li	a4,64
    80004af6:	4681                	li	a3,0
    80004af8:	e5040613          	addi	a2,s0,-432
    80004afc:	4581                	li	a1,0
    80004afe:	8552                	mv	a0,s4
    80004b00:	de3fe0ef          	jal	800038e2 <readi>
    80004b04:	04000793          	li	a5,64
    80004b08:	00f51a63          	bne	a0,a5,80004b1c <kexec+0x60>
    goto bad;

  // Is this really an ELF file?
  if (elf.magic != ELF_MAGIC)
    80004b0c:	e5042703          	lw	a4,-432(s0)
    80004b10:	464c47b7          	lui	a5,0x464c4
    80004b14:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80004b18:	02f70563          	beq	a4,a5,80004b42 <kexec+0x86>

bad:
  if (pagetable)
    proc_freepagetable(pagetable, sz);
  if (ip) {
    iunlockput(ip);
    80004b1c:	8552                	mv	a0,s4
    80004b1e:	c3ffe0ef          	jal	8000375c <iunlockput>
    end_op();
    80004b22:	ce4ff0ef          	jal	80004006 <end_op>
    80004b26:	7a1e                	ld	s4,480(sp)
    return -1;
    80004b28:	557d                	li	a0,-1
  }
  return -1;
}
    80004b2a:	20813083          	ld	ra,520(sp)
    80004b2e:	20013403          	ld	s0,512(sp)
    80004b32:	74fe                	ld	s1,504(sp)
    80004b34:	795e                	ld	s2,496(sp)
    80004b36:	21010113          	addi	sp,sp,528
    80004b3a:	8082                	ret
    end_op();
    80004b3c:	ccaff0ef          	jal	80004006 <end_op>
    return -1;
    80004b40:	b7e5                	j	80004b28 <kexec+0x6c>
    80004b42:	ebda                	sd	s6,464(sp)
  if ((pagetable = proc_pagetable(p)) == 0)
    80004b44:	8526                	mv	a0,s1
    80004b46:	876fd0ef          	jal	80001bbc <proc_pagetable>
    80004b4a:	8b2a                	mv	s6,a0
    80004b4c:	26050263          	beqz	a0,80004db0 <kexec+0x2f4>
    80004b50:	f7ce                	sd	s3,488(sp)
    80004b52:	efd6                	sd	s5,472(sp)
    80004b54:	e7de                	sd	s7,456(sp)
    80004b56:	e3e2                	sd	s8,448(sp)
    80004b58:	ff66                	sd	s9,440(sp)
    80004b5a:	fb6a                	sd	s10,432(sp)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004b5c:	e8845783          	lhu	a5,-376(s0)
    80004b60:	12078763          	beqz	a5,80004c8e <kexec+0x1d2>
    80004b64:	f76e                	sd	s11,424(sp)
    80004b66:	e7042683          	lw	a3,-400(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004b6a:	4901                	li	s2,0
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004b6c:	4d01                	li	s10,0
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80004b6e:	03800d93          	li	s11,56

  for (i = 0; i < sz; i += PGSIZE) {
    pa = walkaddr(pagetable, va + i);
    if (pa == 0)
      panic("loadseg: address should exist");
    if (sz - i < PGSIZE)
    80004b72:	6c85                	lui	s9,0x1
    80004b74:	6a85                	lui	s5,0x1
    80004b76:	a085                	j	80004bd6 <kexec+0x11a>
      panic("loadseg: address should exist");
    80004b78:	00003517          	auipc	a0,0x3
    80004b7c:	a8850513          	addi	a0,a0,-1400 # 80007600 <etext+0x600>
    80004b80:	cc9fb0ef          	jal	80000848 <panic>
    if (sz - i < PGSIZE)
    80004b84:	2901                	sext.w	s2,s2
      n = sz - i;
    else
      n = PGSIZE;
    if (readi(ip, 0, (uint64)pa, offset + i, n) != n)
    80004b86:	874a                	mv	a4,s2
    80004b88:	009b86bb          	addw	a3,s7,s1
    80004b8c:	4581                	li	a1,0
    80004b8e:	8552                	mv	a0,s4
    80004b90:	d53fe0ef          	jal	800038e2 <readi>
    80004b94:	22a91263          	bne	s2,a0,80004db8 <kexec+0x2fc>
  for (i = 0; i < sz; i += PGSIZE) {
    80004b98:	009a84bb          	addw	s1,s5,s1
    80004b9c:	0334f263          	bgeu	s1,s3,80004bc0 <kexec+0x104>
    pa = walkaddr(pagetable, va + i);
    80004ba0:	02049593          	slli	a1,s1,0x20
    80004ba4:	9181                	srli	a1,a1,0x20
    80004ba6:	95e2                	add	a1,a1,s8
    80004ba8:	855a                	mv	a0,s6
    80004baa:	dd2fc0ef          	jal	8000117c <walkaddr>
    80004bae:	862a                	mv	a2,a0
    if (pa == 0)
    80004bb0:	d561                	beqz	a0,80004b78 <kexec+0xbc>
    if (sz - i < PGSIZE)
    80004bb2:	409987bb          	subw	a5,s3,s1
    80004bb6:	893e                	mv	s2,a5
    80004bb8:	fcfcf6e3          	bgeu	s9,a5,80004b84 <kexec+0xc8>
    80004bbc:	8956                	mv	s2,s5
    80004bbe:	b7d9                	j	80004b84 <kexec+0xc8>
    sz = sz1;
    80004bc0:	df043903          	ld	s2,-528(s0)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004bc4:	2d05                	addiw	s10,s10,1
    80004bc6:	e0843783          	ld	a5,-504(s0)
    80004bca:	0387869b          	addiw	a3,a5,56
    80004bce:	e8845783          	lhu	a5,-376(s0)
    80004bd2:	06fd5863          	bge	s10,a5,80004c42 <kexec+0x186>
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80004bd6:	e0d43423          	sd	a3,-504(s0)
    80004bda:	876e                	mv	a4,s11
    80004bdc:	e1840613          	addi	a2,s0,-488
    80004be0:	4581                	li	a1,0
    80004be2:	8552                	mv	a0,s4
    80004be4:	cfffe0ef          	jal	800038e2 <readi>
    80004be8:	1db51663          	bne	a0,s11,80004db4 <kexec+0x2f8>
    if (ph.type != ELF_PROG_LOAD)
    80004bec:	e1842783          	lw	a5,-488(s0)
    80004bf0:	4705                	li	a4,1
    80004bf2:	fce799e3          	bne	a5,a4,80004bc4 <kexec+0x108>
    if (ph.memsz < ph.filesz)
    80004bf6:	e4043483          	ld	s1,-448(s0)
    80004bfa:	e3843783          	ld	a5,-456(s0)
    80004bfe:	1af4eb63          	bltu	s1,a5,80004db4 <kexec+0x2f8>
    if (ph.vaddr + ph.memsz < ph.vaddr)
    80004c02:	e2843783          	ld	a5,-472(s0)
    80004c06:	94be                	add	s1,s1,a5
    80004c08:	1af4e663          	bltu	s1,a5,80004db4 <kexec+0x2f8>
    if (ph.vaddr % PGSIZE != 0)
    80004c0c:	17d2                	slli	a5,a5,0x34
    80004c0e:	1a079363          	bnez	a5,80004db4 <kexec+0x2f8>
    if ((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz,
    80004c12:	e1c42503          	lw	a0,-484(s0)
    80004c16:	e87ff0ef          	jal	80004a9c <flags2perm>
    80004c1a:	86aa                	mv	a3,a0
    80004c1c:	8626                	mv	a2,s1
    80004c1e:	85ca                	mv	a1,s2
    80004c20:	855a                	mv	a0,s6
    80004c22:	829fc0ef          	jal	8000144a <uvmalloc>
    80004c26:	dea43823          	sd	a0,-528(s0)
    80004c2a:	18050563          	beqz	a0,80004db4 <kexec+0x2f8>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004c2e:	e3842983          	lw	s3,-456(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    80004c32:	f80987e3          	beqz	s3,80004bc0 <kexec+0x104>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004c36:	e2843c03          	ld	s8,-472(s0)
    80004c3a:	e2042b83          	lw	s7,-480(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    80004c3e:	4481                	li	s1,0
    80004c40:	b785                	j	80004ba0 <kexec+0xe4>
    80004c42:	7dba                	ld	s11,424(sp)
  iunlockput(ip);
    80004c44:	8552                	mv	a0,s4
    80004c46:	b17fe0ef          	jal	8000375c <iunlockput>
  end_op();
    80004c4a:	bbcff0ef          	jal	80004006 <end_op>
  p = myproc();
    80004c4e:	e69fc0ef          	jal	80001ab6 <myproc>
    80004c52:	89aa                	mv	s3,a0
  uint64 oldsz = p->sz;
    80004c54:	04853a03          	ld	s4,72(a0)
  sz = PGROUNDUP(sz);
    80004c58:	6485                	lui	s1,0x1
    80004c5a:	14fd                	addi	s1,s1,-1 # fff <_entry-0x7ffff001>
    80004c5c:	94ca                	add	s1,s1,s2
    80004c5e:	77fd                	lui	a5,0xfffff
    80004c60:	8cfd                	and	s1,s1,a5
  if ((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK + 1) * PGSIZE, PTE_W)) ==
    80004c62:	4691                	li	a3,4
    80004c64:	6609                	lui	a2,0x2
    80004c66:	9626                	add	a2,a2,s1
    80004c68:	85a6                	mv	a1,s1
    80004c6a:	855a                	mv	a0,s6
    80004c6c:	fdefc0ef          	jal	8000144a <uvmalloc>
    80004c70:	8aaa                	mv	s5,a0
    80004c72:	e105                	bnez	a0,80004c92 <kexec+0x1d6>
    proc_freepagetable(pagetable, sz);
    80004c74:	85a6                	mv	a1,s1
    80004c76:	855a                	mv	a0,s6
    80004c78:	fc7fc0ef          	jal	80001c3e <proc_freepagetable>
  if (ip) {
    80004c7c:	79be                	ld	s3,488(sp)
    80004c7e:	7a1e                	ld	s4,480(sp)
    80004c80:	6afe                	ld	s5,472(sp)
    80004c82:	6b5e                	ld	s6,464(sp)
    80004c84:	6bbe                	ld	s7,456(sp)
    80004c86:	6c1e                	ld	s8,448(sp)
    80004c88:	7cfa                	ld	s9,440(sp)
    80004c8a:	7d5a                	ld	s10,432(sp)
    80004c8c:	bd71                	j	80004b28 <kexec+0x6c>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004c8e:	4901                	li	s2,0
    80004c90:	bf55                	j	80004c44 <kexec+0x188>
  uvmclear(pagetable, sz - (USERSTACK + 1) * PGSIZE);
    80004c92:	75f9                	lui	a1,0xffffe
    80004c94:	95aa                	add	a1,a1,a0
    80004c96:	855a                	mv	a0,s6
    80004c98:	97bfc0ef          	jal	80001612 <uvmclear>
  stackbase = sp - USERSTACK * PGSIZE;
    80004c9c:	7bfd                	lui	s7,0xfffff
    80004c9e:	9bd6                	add	s7,s7,s5
  for (argc = 0; argv[argc]; argc++) {
    80004ca0:	df843783          	ld	a5,-520(s0)
    80004ca4:	6388                	ld	a0,0(a5)
    80004ca6:	cd3d                	beqz	a0,80004d24 <kexec+0x268>
  sp = sz;
    80004ca8:	8c56                	mv	s8,s5
  for (argc = 0; argv[argc]; argc++) {
    80004caa:	4481                	li	s1,0
    ustack[argc] = sp;
    80004cac:	e9040913          	addi	s2,s0,-368
    sp -= strlen(argv[argc]) + 1;
    80004cb0:	9c8fc0ef          	jal	80000e78 <strlen>
    80004cb4:	0015079b          	addiw	a5,a0,1
    80004cb8:	40fc07b3          	sub	a5,s8,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80004cbc:	ff07fc13          	andi	s8,a5,-16
    if (sp < stackbase)
    80004cc0:	077c6063          	bltu	s8,s7,80004d20 <kexec+0x264>
    if (copyout(pagetable, sz, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80004cc4:	df843d03          	ld	s10,-520(s0)
    80004cc8:	000d3c83          	ld	s9,0(s10)
    80004ccc:	8566                	mv	a0,s9
    80004cce:	9aafc0ef          	jal	80000e78 <strlen>
    80004cd2:	0015071b          	addiw	a4,a0,1
    80004cd6:	86e6                	mv	a3,s9
    80004cd8:	8662                	mv	a2,s8
    80004cda:	85d6                	mv	a1,s5
    80004cdc:	855a                	mv	a0,s6
    80004cde:	9f3fc0ef          	jal	800016d0 <copyout>
    80004ce2:	02054f63          	bltz	a0,80004d20 <kexec+0x264>
    ustack[argc] = sp;
    80004ce6:	00349793          	slli	a5,s1,0x3
    80004cea:	97ca                	add	a5,a5,s2
    80004cec:	0187b023          	sd	s8,0(a5) # fffffffffffff000 <end+0xffffffff7ffde400>
  for (argc = 0; argv[argc]; argc++) {
    80004cf0:	0485                	addi	s1,s1,1
    80004cf2:	008d0793          	addi	a5,s10,8
    80004cf6:	def43c23          	sd	a5,-520(s0)
    80004cfa:	008d3503          	ld	a0,8(s10)
    80004cfe:	f94d                	bnez	a0,80004cb0 <kexec+0x1f4>
  ustack[argc] = 0;
    80004d00:	00349793          	slli	a5,s1,0x3
    80004d04:	f9040713          	addi	a4,s0,-112
    80004d08:	97ba                	add	a5,a5,a4
    80004d0a:	f007b023          	sd	zero,-256(a5)
  sp -= (argc + 1) * sizeof(uint64);
    80004d0e:	00148713          	addi	a4,s1,1
    80004d12:	070e                	slli	a4,a4,0x3
    80004d14:	40ec0933          	sub	s2,s8,a4
  sp -= sp % 16;
    80004d18:	ff097913          	andi	s2,s2,-16
  if (sp < stackbase)
    80004d1c:	01797763          	bgeu	s2,s7,80004d2a <kexec+0x26e>
  sz = sz1;
    80004d20:	84d6                	mv	s1,s5
    80004d22:	bf89                	j	80004c74 <kexec+0x1b8>
  sp = sz;
    80004d24:	8c56                	mv	s8,s5
  for (argc = 0; argv[argc]; argc++) {
    80004d26:	4481                	li	s1,0
    80004d28:	bfe1                	j	80004d00 <kexec+0x244>
  if (copyout(pagetable, sz, sp, (char *)ustack, (argc + 1) * sizeof(uint64)) <
    80004d2a:	e9040693          	addi	a3,s0,-368
    80004d2e:	864a                	mv	a2,s2
    80004d30:	85d6                	mv	a1,s5
    80004d32:	855a                	mv	a0,s6
    80004d34:	99dfc0ef          	jal	800016d0 <copyout>
    80004d38:	fe0544e3          	bltz	a0,80004d20 <kexec+0x264>
  p->trapframe->a1 = sp;
    80004d3c:	0589b783          	ld	a5,88(s3)
    80004d40:	0727bc23          	sd	s2,120(a5)
  for (last = s = path; *s; s++)
    80004d44:	e0043783          	ld	a5,-512(s0)
    80004d48:	0007c703          	lbu	a4,0(a5)
    80004d4c:	cf11                	beqz	a4,80004d68 <kexec+0x2ac>
    80004d4e:	0785                	addi	a5,a5,1
    if (*s == '/')
    80004d50:	02f00693          	li	a3,47
    80004d54:	a029                	j	80004d5e <kexec+0x2a2>
  for (last = s = path; *s; s++)
    80004d56:	0785                	addi	a5,a5,1
    80004d58:	fff7c703          	lbu	a4,-1(a5)
    80004d5c:	c711                	beqz	a4,80004d68 <kexec+0x2ac>
    if (*s == '/')
    80004d5e:	fed71ce3          	bne	a4,a3,80004d56 <kexec+0x29a>
      last = s + 1;
    80004d62:	e0f43023          	sd	a5,-512(s0)
    80004d66:	bfc5                	j	80004d56 <kexec+0x29a>
  safestrcpy(p->name, last, sizeof(p->name));
    80004d68:	4641                	li	a2,16
    80004d6a:	e0043583          	ld	a1,-512(s0)
    80004d6e:	15898513          	addi	a0,s3,344
    80004d72:	8d0fc0ef          	jal	80000e42 <safestrcpy>
  oldpagetable = p->pagetable;
    80004d76:	0509b503          	ld	a0,80(s3)
  p->pagetable = pagetable;
    80004d7a:	0569b823          	sd	s6,80(s3)
  p->sz = sz;
    80004d7e:	0559b423          	sd	s5,72(s3)
  p->trapframe->epc = elf.entry; // initial program counter = ulib.c:start()
    80004d82:	0589b783          	ld	a5,88(s3)
    80004d86:	e6843703          	ld	a4,-408(s0)
    80004d8a:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp;         // initial stack pointer
    80004d8c:	0589b783          	ld	a5,88(s3)
    80004d90:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80004d94:	85d2                	mv	a1,s4
    80004d96:	ea9fc0ef          	jal	80001c3e <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80004d9a:	0004851b          	sext.w	a0,s1
    80004d9e:	79be                	ld	s3,488(sp)
    80004da0:	7a1e                	ld	s4,480(sp)
    80004da2:	6afe                	ld	s5,472(sp)
    80004da4:	6b5e                	ld	s6,464(sp)
    80004da6:	6bbe                	ld	s7,456(sp)
    80004da8:	6c1e                	ld	s8,448(sp)
    80004daa:	7cfa                	ld	s9,440(sp)
    80004dac:	7d5a                	ld	s10,432(sp)
    80004dae:	bbb5                	j	80004b2a <kexec+0x6e>
    80004db0:	6b5e                	ld	s6,464(sp)
    80004db2:	b3ad                	j	80004b1c <kexec+0x60>
    return -1;
    80004db4:	df243823          	sd	s2,-528(s0)
    proc_freepagetable(pagetable, sz);
    80004db8:	df043583          	ld	a1,-528(s0)
    80004dbc:	855a                	mv	a0,s6
    80004dbe:	e81fc0ef          	jal	80001c3e <proc_freepagetable>
  if (ip) {
    80004dc2:	79be                	ld	s3,488(sp)
    80004dc4:	6afe                	ld	s5,472(sp)
    80004dc6:	6b5e                	ld	s6,464(sp)
    80004dc8:	6bbe                	ld	s7,456(sp)
    80004dca:	6c1e                	ld	s8,448(sp)
    80004dcc:	7cfa                	ld	s9,440(sp)
    80004dce:	7d5a                	ld	s10,432(sp)
    80004dd0:	7dba                	ld	s11,424(sp)
    80004dd2:	b3a9                	j	80004b1c <kexec+0x60>

0000000080004dd4 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80004dd4:	7179                	addi	sp,sp,-48
    80004dd6:	f406                	sd	ra,40(sp)
    80004dd8:	f022                	sd	s0,32(sp)
    80004dda:	ec26                	sd	s1,24(sp)
    80004ddc:	e84a                	sd	s2,16(sp)
    80004dde:	1800                	addi	s0,sp,48
    80004de0:	892e                	mv	s2,a1
    80004de2:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    80004de4:	fdc40593          	addi	a1,s0,-36
    80004de8:	beffd0ef          	jal	800029d6 <argint>
  if (fd < 0 || fd >= NOFILE || (f = myproc()->ofile[fd]) == 0)
    80004dec:	fdc42703          	lw	a4,-36(s0)
    80004df0:	47bd                	li	a5,15
    80004df2:	02e7e963          	bltu	a5,a4,80004e24 <argfd+0x50>
    80004df6:	cc1fc0ef          	jal	80001ab6 <myproc>
    80004dfa:	fdc42703          	lw	a4,-36(s0)
    80004dfe:	01a70793          	addi	a5,a4,26
    80004e02:	078e                	slli	a5,a5,0x3
    80004e04:	953e                	add	a0,a0,a5
    80004e06:	611c                	ld	a5,0(a0)
    80004e08:	cf91                	beqz	a5,80004e24 <argfd+0x50>
    return -1;
  if (pfd)
    80004e0a:	00090463          	beqz	s2,80004e12 <argfd+0x3e>
    *pfd = fd;
    80004e0e:	00e92023          	sw	a4,0(s2)
  if (pf)
    80004e12:	c091                	beqz	s1,80004e16 <argfd+0x42>
    *pf = f;
    80004e14:	e09c                	sd	a5,0(s1)
  return 0;
    80004e16:	4501                	li	a0,0
}
    80004e18:	70a2                	ld	ra,40(sp)
    80004e1a:	7402                	ld	s0,32(sp)
    80004e1c:	64e2                	ld	s1,24(sp)
    80004e1e:	6942                	ld	s2,16(sp)
    80004e20:	6145                	addi	sp,sp,48
    80004e22:	8082                	ret
    return -1;
    80004e24:	557d                	li	a0,-1
    80004e26:	bfcd                	j	80004e18 <argfd+0x44>

0000000080004e28 <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    80004e28:	1101                	addi	sp,sp,-32
    80004e2a:	ec06                	sd	ra,24(sp)
    80004e2c:	e822                	sd	s0,16(sp)
    80004e2e:	e426                	sd	s1,8(sp)
    80004e30:	1000                	addi	s0,sp,32
    80004e32:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    80004e34:	c83fc0ef          	jal	80001ab6 <myproc>
    80004e38:	862a                	mv	a2,a0

  for (fd = 0; fd < NOFILE; fd++) {
    80004e3a:	0d050793          	addi	a5,a0,208
    80004e3e:	4501                	li	a0,0
    80004e40:	46c1                	li	a3,16
    if (p->ofile[fd] == 0) {
    80004e42:	6398                	ld	a4,0(a5)
    80004e44:	cb19                	beqz	a4,80004e5a <fdalloc+0x32>
  for (fd = 0; fd < NOFILE; fd++) {
    80004e46:	2505                	addiw	a0,a0,1
    80004e48:	07a1                	addi	a5,a5,8
    80004e4a:	fed51ce3          	bne	a0,a3,80004e42 <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80004e4e:	557d                	li	a0,-1
}
    80004e50:	60e2                	ld	ra,24(sp)
    80004e52:	6442                	ld	s0,16(sp)
    80004e54:	64a2                	ld	s1,8(sp)
    80004e56:	6105                	addi	sp,sp,32
    80004e58:	8082                	ret
      p->ofile[fd] = f;
    80004e5a:	01a50793          	addi	a5,a0,26
    80004e5e:	078e                	slli	a5,a5,0x3
    80004e60:	963e                	add	a2,a2,a5
    80004e62:	e204                	sd	s1,0(a2)
      return fd;
    80004e64:	b7f5                	j	80004e50 <fdalloc+0x28>

0000000080004e66 <create>:
  return -1;
}

static struct inode *
create(char *path, short type, short major, short minor)
{
    80004e66:	715d                	addi	sp,sp,-80
    80004e68:	e486                	sd	ra,72(sp)
    80004e6a:	e0a2                	sd	s0,64(sp)
    80004e6c:	fc26                	sd	s1,56(sp)
    80004e6e:	f84a                	sd	s2,48(sp)
    80004e70:	f44e                	sd	s3,40(sp)
    80004e72:	ec56                	sd	s5,24(sp)
    80004e74:	e85a                	sd	s6,16(sp)
    80004e76:	0880                	addi	s0,sp,80
    80004e78:	89ae                	mv	s3,a1
    80004e7a:	8ab2                	mv	s5,a2
    80004e7c:	8b36                	mv	s6,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if ((dp = nameiparent(path, name)) == 0)
    80004e7e:	fb040593          	addi	a1,s0,-80
    80004e82:	f35fe0ef          	jal	80003db6 <nameiparent>
    80004e86:	84aa                	mv	s1,a0
    return 0;
    80004e88:	892a                	mv	s2,a0
  if ((dp = nameiparent(path, name)) == 0)
    80004e8a:	cd31                	beqz	a0,80004ee6 <create+0x80>

  ilock(dp);
    80004e8c:	e7cfe0ef          	jal	80003508 <ilock>

  if (dp->nlink == 0) {
    80004e90:	04a49783          	lh	a5,74(s1)
    80004e94:	c3bd                	beqz	a5,80004efa <create+0x94>
    iunlockput(dp);
    return 0;
  }

  // a new directory's ".." would push dp->nlink past its maximum
  if (type == T_DIR && dp->nlink >= NLINK_MAX) {
    80004e96:	7761                	lui	a4,0xffff8
    80004e98:	0705                	addi	a4,a4,1 # ffffffffffff8001 <end+0xffffffff7ffd7401>
    80004e9a:	97ba                	add	a5,a5,a4
    80004e9c:	0017b793          	seqz	a5,a5
    80004ea0:	fff98713          	addi	a4,s3,-1
    80004ea4:	00173713          	seqz	a4,a4
    80004ea8:	8ff9                	and	a5,a5,a4
    80004eaa:	efa1                	bnez	a5,80004f02 <create+0x9c>
    iunlockput(dp);
    return 0;
  }

  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80004eac:	4601                	li	a2,0
    80004eae:	fb040593          	addi	a1,s0,-80
    80004eb2:	8526                	mv	a0,s1
    80004eb4:	c3ffe0ef          	jal	80003af2 <dirlookup>
    80004eb8:	892a                	mv	s2,a0
    80004eba:	c921                	beqz	a0,80004f0a <create+0xa4>
    iunlockput(dp);
    80004ebc:	8526                	mv	a0,s1
    80004ebe:	89ffe0ef          	jal	8000375c <iunlockput>
    ilock(ip);
    80004ec2:	854a                	mv	a0,s2
    80004ec4:	e44fe0ef          	jal	80003508 <ilock>
    if (type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    80004ec8:	4789                	li	a5,2
    80004eca:	00f99a63          	bne	s3,a5,80004ede <create+0x78>
    80004ece:	04495783          	lhu	a5,68(s2)
    80004ed2:	37f9                	addiw	a5,a5,-2
    80004ed4:	17c2                	slli	a5,a5,0x30
    80004ed6:	93c1                	srli	a5,a5,0x30
    80004ed8:	4705                	li	a4,1
    80004eda:	00f77663          	bgeu	a4,a5,80004ee6 <create+0x80>
      return ip;
    iunlockput(ip);
    80004ede:	854a                	mv	a0,s2
    80004ee0:	87dfe0ef          	jal	8000375c <iunlockput>
    return 0;
    80004ee4:	4901                	li	s2,0
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    80004ee6:	854a                	mv	a0,s2
    80004ee8:	60a6                	ld	ra,72(sp)
    80004eea:	6406                	ld	s0,64(sp)
    80004eec:	74e2                	ld	s1,56(sp)
    80004eee:	7942                	ld	s2,48(sp)
    80004ef0:	79a2                	ld	s3,40(sp)
    80004ef2:	6ae2                	ld	s5,24(sp)
    80004ef4:	6b42                	ld	s6,16(sp)
    80004ef6:	6161                	addi	sp,sp,80
    80004ef8:	8082                	ret
    iunlockput(dp);
    80004efa:	8526                	mv	a0,s1
    80004efc:	861fe0ef          	jal	8000375c <iunlockput>
    return 0;
    80004f00:	b7d5                	j	80004ee4 <create+0x7e>
    iunlockput(dp);
    80004f02:	8526                	mv	a0,s1
    80004f04:	859fe0ef          	jal	8000375c <iunlockput>
    return 0;
    80004f08:	bff1                	j	80004ee4 <create+0x7e>
    80004f0a:	f052                	sd	s4,32(sp)
  if ((ip = ialloc(dp->dev, type)) == 0) {
    80004f0c:	85ce                	mv	a1,s3
    80004f0e:	4088                	lw	a0,0(s1)
    80004f10:	c88fe0ef          	jal	80003398 <ialloc>
    80004f14:	8a2a                	mv	s4,a0
    80004f16:	cd1d                	beqz	a0,80004f54 <create+0xee>
  ilock(ip);
    80004f18:	df0fe0ef          	jal	80003508 <ilock>
  ip->major = major;
    80004f1c:	055a1323          	sh	s5,70(s4)
  ip->minor = minor;
    80004f20:	056a1423          	sh	s6,72(s4)
  ip->nlink = 1;
    80004f24:	4705                	li	a4,1
    80004f26:	04ea1523          	sh	a4,74(s4)
  iupdate(ip);
    80004f2a:	8552                	mv	a0,s4
    80004f2c:	d28fe0ef          	jal	80003454 <iupdate>
  if (type == T_DIR) { // Create . and .. entries.
    80004f30:	4785                	li	a5,1
    80004f32:	02f98563          	beq	s3,a5,80004f5c <create+0xf6>
  if (dirlink(dp, name, ip->inum) < 0)
    80004f36:	004a2603          	lw	a2,4(s4)
    80004f3a:	fb040593          	addi	a1,s0,-80
    80004f3e:	8526                	mv	a0,s1
    80004f40:	db3fe0ef          	jal	80003cf2 <dirlink>
    80004f44:	06054363          	bltz	a0,80004faa <create+0x144>
  iunlockput(dp);
    80004f48:	8526                	mv	a0,s1
    80004f4a:	813fe0ef          	jal	8000375c <iunlockput>
    return 0;
    80004f4e:	8952                	mv	s2,s4
    80004f50:	7a02                	ld	s4,32(sp)
    80004f52:	bf51                	j	80004ee6 <create+0x80>
    iunlockput(dp);
    80004f54:	8526                	mv	a0,s1
    80004f56:	807fe0ef          	jal	8000375c <iunlockput>
    return 0;
    80004f5a:	bfd5                	j	80004f4e <create+0xe8>
    if (dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80004f5c:	004a2603          	lw	a2,4(s4)
    80004f60:	00002597          	auipc	a1,0x2
    80004f64:	6c058593          	addi	a1,a1,1728 # 80007620 <etext+0x620>
    80004f68:	8552                	mv	a0,s4
    80004f6a:	d89fe0ef          	jal	80003cf2 <dirlink>
    80004f6e:	02054e63          	bltz	a0,80004faa <create+0x144>
    80004f72:	40d0                	lw	a2,4(s1)
    80004f74:	00002597          	auipc	a1,0x2
    80004f78:	6b458593          	addi	a1,a1,1716 # 80007628 <etext+0x628>
    80004f7c:	8552                	mv	a0,s4
    80004f7e:	d75fe0ef          	jal	80003cf2 <dirlink>
    80004f82:	02054463          	bltz	a0,80004faa <create+0x144>
  if (dirlink(dp, name, ip->inum) < 0)
    80004f86:	004a2603          	lw	a2,4(s4)
    80004f8a:	fb040593          	addi	a1,s0,-80
    80004f8e:	8526                	mv	a0,s1
    80004f90:	d63fe0ef          	jal	80003cf2 <dirlink>
    80004f94:	00054b63          	bltz	a0,80004faa <create+0x144>
    dp->nlink++; // for ".."
    80004f98:	04a4d783          	lhu	a5,74(s1)
    80004f9c:	2785                	addiw	a5,a5,1
    80004f9e:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80004fa2:	8526                	mv	a0,s1
    80004fa4:	cb0fe0ef          	jal	80003454 <iupdate>
    80004fa8:	b745                	j	80004f48 <create+0xe2>
  ip->nlink = 0;
    80004faa:	040a1523          	sh	zero,74(s4)
  iupdate(ip);
    80004fae:	8552                	mv	a0,s4
    80004fb0:	ca4fe0ef          	jal	80003454 <iupdate>
  iunlockput(ip);
    80004fb4:	8552                	mv	a0,s4
    80004fb6:	fa6fe0ef          	jal	8000375c <iunlockput>
  iunlockput(dp);
    80004fba:	8526                	mv	a0,s1
    80004fbc:	fa0fe0ef          	jal	8000375c <iunlockput>
  return 0;
    80004fc0:	7a02                	ld	s4,32(sp)
    80004fc2:	b715                	j	80004ee6 <create+0x80>

0000000080004fc4 <sys_dup>:
{
    80004fc4:	7179                	addi	sp,sp,-48
    80004fc6:	f406                	sd	ra,40(sp)
    80004fc8:	f022                	sd	s0,32(sp)
    80004fca:	1800                	addi	s0,sp,48
  if (argfd(0, 0, &f) < 0)
    80004fcc:	fd840613          	addi	a2,s0,-40
    80004fd0:	4581                	li	a1,0
    80004fd2:	4501                	li	a0,0
    80004fd4:	e01ff0ef          	jal	80004dd4 <argfd>
    80004fd8:	02054863          	bltz	a0,80005008 <sys_dup+0x44>
    80004fdc:	ec26                	sd	s1,24(sp)
    80004fde:	e84a                	sd	s2,16(sp)
  if ((fd = fdalloc(f)) < 0)
    80004fe0:	fd843483          	ld	s1,-40(s0)
    80004fe4:	8526                	mv	a0,s1
    80004fe6:	e43ff0ef          	jal	80004e28 <fdalloc>
    80004fea:	892a                	mv	s2,a0
    80004fec:	00054c63          	bltz	a0,80005004 <sys_dup+0x40>
  filedup(f);
    80004ff0:	8526                	mv	a0,s1
    80004ff2:	bf8ff0ef          	jal	800043ea <filedup>
  return fd;
    80004ff6:	854a                	mv	a0,s2
    80004ff8:	64e2                	ld	s1,24(sp)
    80004ffa:	6942                	ld	s2,16(sp)
}
    80004ffc:	70a2                	ld	ra,40(sp)
    80004ffe:	7402                	ld	s0,32(sp)
    80005000:	6145                	addi	sp,sp,48
    80005002:	8082                	ret
    80005004:	64e2                	ld	s1,24(sp)
    80005006:	6942                	ld	s2,16(sp)
    return -1;
    80005008:	557d                	li	a0,-1
    8000500a:	bfcd                	j	80004ffc <sys_dup+0x38>

000000008000500c <sys_read>:
{
    8000500c:	7179                	addi	sp,sp,-48
    8000500e:	f406                	sd	ra,40(sp)
    80005010:	f022                	sd	s0,32(sp)
    80005012:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80005014:	fd840593          	addi	a1,s0,-40
    80005018:	4505                	li	a0,1
    8000501a:	9d9fd0ef          	jal	800029f2 <argaddr>
  argint(2, &n);
    8000501e:	fe440593          	addi	a1,s0,-28
    80005022:	4509                	li	a0,2
    80005024:	9b3fd0ef          	jal	800029d6 <argint>
  if (argfd(0, 0, &f) < 0)
    80005028:	fe840613          	addi	a2,s0,-24
    8000502c:	4581                	li	a1,0
    8000502e:	4501                	li	a0,0
    80005030:	da5ff0ef          	jal	80004dd4 <argfd>
    80005034:	87aa                	mv	a5,a0
    return -1;
    80005036:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80005038:	0007ca63          	bltz	a5,8000504c <sys_read+0x40>
  return fileread(f, p, n);
    8000503c:	fe442603          	lw	a2,-28(s0)
    80005040:	fd843583          	ld	a1,-40(s0)
    80005044:	fe843503          	ld	a0,-24(s0)
    80005048:	d10ff0ef          	jal	80004558 <fileread>
}
    8000504c:	70a2                	ld	ra,40(sp)
    8000504e:	7402                	ld	s0,32(sp)
    80005050:	6145                	addi	sp,sp,48
    80005052:	8082                	ret

0000000080005054 <sys_write>:
{
    80005054:	7179                	addi	sp,sp,-48
    80005056:	f406                	sd	ra,40(sp)
    80005058:	f022                	sd	s0,32(sp)
    8000505a:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    8000505c:	fd840593          	addi	a1,s0,-40
    80005060:	4505                	li	a0,1
    80005062:	991fd0ef          	jal	800029f2 <argaddr>
  argint(2, &n);
    80005066:	fe440593          	addi	a1,s0,-28
    8000506a:	4509                	li	a0,2
    8000506c:	96bfd0ef          	jal	800029d6 <argint>
  if (argfd(0, 0, &f) < 0)
    80005070:	fe840613          	addi	a2,s0,-24
    80005074:	4581                	li	a1,0
    80005076:	4501                	li	a0,0
    80005078:	d5dff0ef          	jal	80004dd4 <argfd>
    8000507c:	87aa                	mv	a5,a0
    return -1;
    8000507e:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80005080:	0007ca63          	bltz	a5,80005094 <sys_write+0x40>
  return filewrite(f, p, n);
    80005084:	fe442603          	lw	a2,-28(s0)
    80005088:	fd843583          	ld	a1,-40(s0)
    8000508c:	fe843503          	ld	a0,-24(s0)
    80005090:	d8cff0ef          	jal	8000461c <filewrite>
}
    80005094:	70a2                	ld	ra,40(sp)
    80005096:	7402                	ld	s0,32(sp)
    80005098:	6145                	addi	sp,sp,48
    8000509a:	8082                	ret

000000008000509c <sys_close>:
{
    8000509c:	1101                	addi	sp,sp,-32
    8000509e:	ec06                	sd	ra,24(sp)
    800050a0:	e822                	sd	s0,16(sp)
    800050a2:	1000                	addi	s0,sp,32
  if (argfd(0, &fd, &f) < 0)
    800050a4:	fe040613          	addi	a2,s0,-32
    800050a8:	fec40593          	addi	a1,s0,-20
    800050ac:	4501                	li	a0,0
    800050ae:	d27ff0ef          	jal	80004dd4 <argfd>
    return -1;
    800050b2:	57fd                	li	a5,-1
  if (argfd(0, &fd, &f) < 0)
    800050b4:	02054063          	bltz	a0,800050d4 <sys_close+0x38>
  myproc()->ofile[fd] = 0;
    800050b8:	9fffc0ef          	jal	80001ab6 <myproc>
    800050bc:	fec42783          	lw	a5,-20(s0)
    800050c0:	07e9                	addi	a5,a5,26
    800050c2:	078e                	slli	a5,a5,0x3
    800050c4:	953e                	add	a0,a0,a5
    800050c6:	00053023          	sd	zero,0(a0)
  fileclose(f);
    800050ca:	fe043503          	ld	a0,-32(s0)
    800050ce:	b62ff0ef          	jal	80004430 <fileclose>
  return 0;
    800050d2:	4781                	li	a5,0
}
    800050d4:	853e                	mv	a0,a5
    800050d6:	60e2                	ld	ra,24(sp)
    800050d8:	6442                	ld	s0,16(sp)
    800050da:	6105                	addi	sp,sp,32
    800050dc:	8082                	ret

00000000800050de <sys_fstat>:
{
    800050de:	1101                	addi	sp,sp,-32
    800050e0:	ec06                	sd	ra,24(sp)
    800050e2:	e822                	sd	s0,16(sp)
    800050e4:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    800050e6:	fe040593          	addi	a1,s0,-32
    800050ea:	4505                	li	a0,1
    800050ec:	907fd0ef          	jal	800029f2 <argaddr>
  if (argfd(0, 0, &f) < 0)
    800050f0:	fe840613          	addi	a2,s0,-24
    800050f4:	4581                	li	a1,0
    800050f6:	4501                	li	a0,0
    800050f8:	cddff0ef          	jal	80004dd4 <argfd>
    800050fc:	87aa                	mv	a5,a0
    return -1;
    800050fe:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80005100:	0007c863          	bltz	a5,80005110 <sys_fstat+0x32>
  return filestat(f, st);
    80005104:	fe043583          	ld	a1,-32(s0)
    80005108:	fe843503          	ld	a0,-24(s0)
    8000510c:	be6ff0ef          	jal	800044f2 <filestat>
}
    80005110:	60e2                	ld	ra,24(sp)
    80005112:	6442                	ld	s0,16(sp)
    80005114:	6105                	addi	sp,sp,32
    80005116:	8082                	ret

0000000080005118 <sys_link>:
{
    80005118:	7169                	addi	sp,sp,-304
    8000511a:	f606                	sd	ra,296(sp)
    8000511c:	f222                	sd	s0,288(sp)
    8000511e:	1a00                	addi	s0,sp,304
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005120:	08000613          	li	a2,128
    80005124:	ed040593          	addi	a1,s0,-304
    80005128:	4501                	li	a0,0
    8000512a:	8e5fd0ef          	jal	80002a0e <argstr>
    8000512e:	0e054c63          	bltz	a0,80005226 <sys_link+0x10e>
    80005132:	08000613          	li	a2,128
    80005136:	f5040593          	addi	a1,s0,-176
    8000513a:	4505                	li	a0,1
    8000513c:	8d3fd0ef          	jal	80002a0e <argstr>
    80005140:	0e054363          	bltz	a0,80005226 <sys_link+0x10e>
    80005144:	ee26                	sd	s1,280(sp)
  begin_op();
    80005146:	e35fe0ef          	jal	80003f7a <begin_op>
  if ((ip = namei(old)) == 0) {
    8000514a:	ed040513          	addi	a0,s0,-304
    8000514e:	c4ffe0ef          	jal	80003d9c <namei>
    80005152:	84aa                	mv	s1,a0
    80005154:	cd35                	beqz	a0,800051d0 <sys_link+0xb8>
  ilock(ip);
    80005156:	bb2fe0ef          	jal	80003508 <ilock>
  if (ip->type == T_DIR) {
    8000515a:	04449703          	lh	a4,68(s1)
    8000515e:	4785                	li	a5,1
    80005160:	06f70c63          	beq	a4,a5,800051d8 <sys_link+0xc0>
  if (ip->nlink >= NLINK_MAX) {
    80005164:	04a49783          	lh	a5,74(s1)
    80005168:	6721                	lui	a4,0x8
    8000516a:	177d                	addi	a4,a4,-1 # 7fff <_entry-0x7fff8001>
    8000516c:	06e78d63          	beq	a5,a4,800051e6 <sys_link+0xce>
    80005170:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    80005172:	2785                	addiw	a5,a5,1
    80005174:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80005178:	8526                	mv	a0,s1
    8000517a:	adafe0ef          	jal	80003454 <iupdate>
  iunlock(ip);
    8000517e:	8526                	mv	a0,s1
    80005180:	c36fe0ef          	jal	800035b6 <iunlock>
  if ((dp = nameiparent(new, name)) == 0)
    80005184:	fd040593          	addi	a1,s0,-48
    80005188:	f5040513          	addi	a0,s0,-176
    8000518c:	c2bfe0ef          	jal	80003db6 <nameiparent>
    80005190:	892a                	mv	s2,a0
    80005192:	c925                	beqz	a0,80005202 <sys_link+0xea>
  ilock(dp);
    80005194:	b74fe0ef          	jal	80003508 <ilock>
  if (dp->nlink == 0) {
    80005198:	04a91783          	lh	a5,74(s2)
    8000519c:	cfa1                	beqz	a5,800051f4 <sys_link+0xdc>
  if (dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0) {
    8000519e:	854a                	mv	a0,s2
    800051a0:	00092703          	lw	a4,0(s2)
    800051a4:	409c                	lw	a5,0(s1)
    800051a6:	04f71b63          	bne	a4,a5,800051fc <sys_link+0xe4>
    800051aa:	40d0                	lw	a2,4(s1)
    800051ac:	fd040593          	addi	a1,s0,-48
    800051b0:	b43fe0ef          	jal	80003cf2 <dirlink>
    800051b4:	04054463          	bltz	a0,800051fc <sys_link+0xe4>
  iunlockput(dp);
    800051b8:	854a                	mv	a0,s2
    800051ba:	da2fe0ef          	jal	8000375c <iunlockput>
  iput(ip);
    800051be:	8526                	mv	a0,s1
    800051c0:	ccafe0ef          	jal	8000368a <iput>
  end_op();
    800051c4:	e43fe0ef          	jal	80004006 <end_op>
  return 0;
    800051c8:	4501                	li	a0,0
    800051ca:	64f2                	ld	s1,280(sp)
    800051cc:	6952                	ld	s2,272(sp)
    800051ce:	a8a9                	j	80005228 <sys_link+0x110>
    end_op();
    800051d0:	e37fe0ef          	jal	80004006 <end_op>
    return -1;
    800051d4:	64f2                	ld	s1,280(sp)
    800051d6:	a881                	j	80005226 <sys_link+0x10e>
    iunlockput(ip);
    800051d8:	8526                	mv	a0,s1
    800051da:	d82fe0ef          	jal	8000375c <iunlockput>
    end_op();
    800051de:	e29fe0ef          	jal	80004006 <end_op>
    return -1;
    800051e2:	64f2                	ld	s1,280(sp)
    800051e4:	a089                	j	80005226 <sys_link+0x10e>
    iunlockput(ip);
    800051e6:	8526                	mv	a0,s1
    800051e8:	d74fe0ef          	jal	8000375c <iunlockput>
    end_op();
    800051ec:	e1bfe0ef          	jal	80004006 <end_op>
    return -1;
    800051f0:	64f2                	ld	s1,280(sp)
    800051f2:	a815                	j	80005226 <sys_link+0x10e>
    iunlockput(dp);
    800051f4:	854a                	mv	a0,s2
    800051f6:	d66fe0ef          	jal	8000375c <iunlockput>
    goto bad;
    800051fa:	a021                	j	80005202 <sys_link+0xea>
    iunlockput(dp);
    800051fc:	854a                	mv	a0,s2
    800051fe:	d5efe0ef          	jal	8000375c <iunlockput>
  ilock(ip);
    80005202:	8526                	mv	a0,s1
    80005204:	b04fe0ef          	jal	80003508 <ilock>
  ip->nlink--;
    80005208:	04a4d783          	lhu	a5,74(s1)
    8000520c:	37fd                	addiw	a5,a5,-1
    8000520e:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80005212:	8526                	mv	a0,s1
    80005214:	a40fe0ef          	jal	80003454 <iupdate>
  iunlockput(ip);
    80005218:	8526                	mv	a0,s1
    8000521a:	d42fe0ef          	jal	8000375c <iunlockput>
  end_op();
    8000521e:	de9fe0ef          	jal	80004006 <end_op>
  return -1;
    80005222:	64f2                	ld	s1,280(sp)
    80005224:	6952                	ld	s2,272(sp)
    return -1;
    80005226:	557d                	li	a0,-1
}
    80005228:	70b2                	ld	ra,296(sp)
    8000522a:	7412                	ld	s0,288(sp)
    8000522c:	6155                	addi	sp,sp,304
    8000522e:	8082                	ret

0000000080005230 <sys_unlink>:
{
    80005230:	7151                	addi	sp,sp,-240
    80005232:	f586                	sd	ra,232(sp)
    80005234:	f1a2                	sd	s0,224(sp)
    80005236:	1980                	addi	s0,sp,240
  if (argstr(0, path, MAXPATH) < 0)
    80005238:	08000613          	li	a2,128
    8000523c:	f3040593          	addi	a1,s0,-208
    80005240:	4501                	li	a0,0
    80005242:	fccfd0ef          	jal	80002a0e <argstr>
    80005246:	14054763          	bltz	a0,80005394 <sys_unlink+0x164>
    8000524a:	eda6                	sd	s1,216(sp)
  begin_op();
    8000524c:	d2ffe0ef          	jal	80003f7a <begin_op>
  if ((dp = nameiparent(path, name)) == 0) {
    80005250:	fb040593          	addi	a1,s0,-80
    80005254:	f3040513          	addi	a0,s0,-208
    80005258:	b5ffe0ef          	jal	80003db6 <nameiparent>
    8000525c:	84aa                	mv	s1,a0
    8000525e:	c955                	beqz	a0,80005312 <sys_unlink+0xe2>
  ilock(dp);
    80005260:	aa8fe0ef          	jal	80003508 <ilock>
  if (namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    80005264:	00002597          	auipc	a1,0x2
    80005268:	3bc58593          	addi	a1,a1,956 # 80007620 <etext+0x620>
    8000526c:	fb040513          	addi	a0,s0,-80
    80005270:	86dfe0ef          	jal	80003adc <namecmp>
    80005274:	10050a63          	beqz	a0,80005388 <sys_unlink+0x158>
    80005278:	00002597          	auipc	a1,0x2
    8000527c:	3b058593          	addi	a1,a1,944 # 80007628 <etext+0x628>
    80005280:	fb040513          	addi	a0,s0,-80
    80005284:	859fe0ef          	jal	80003adc <namecmp>
    80005288:	10050063          	beqz	a0,80005388 <sys_unlink+0x158>
    8000528c:	e9ca                	sd	s2,208(sp)
  if ((ip = dirlookup(dp, name, &off)) == 0)
    8000528e:	f2c40613          	addi	a2,s0,-212
    80005292:	fb040593          	addi	a1,s0,-80
    80005296:	8526                	mv	a0,s1
    80005298:	85bfe0ef          	jal	80003af2 <dirlookup>
    8000529c:	892a                	mv	s2,a0
    8000529e:	0e050463          	beqz	a0,80005386 <sys_unlink+0x156>
    800052a2:	e5ce                	sd	s3,200(sp)
  ilock(ip);
    800052a4:	a64fe0ef          	jal	80003508 <ilock>
  if (ip->nlink < 1)
    800052a8:	04a91783          	lh	a5,74(s2)
    800052ac:	06f05763          	blez	a5,8000531a <sys_unlink+0xea>
  if (ip->type == T_DIR && !isdirempty(ip)) {
    800052b0:	04491703          	lh	a4,68(s2)
    800052b4:	4785                	li	a5,1
    800052b6:	06f70863          	beq	a4,a5,80005326 <sys_unlink+0xf6>
  memset(&de, 0, sizeof(de));
    800052ba:	fc040993          	addi	s3,s0,-64
    800052be:	4641                	li	a2,16
    800052c0:	4581                	li	a1,0
    800052c2:	854e                	mv	a0,s3
    800052c4:	a35fb0ef          	jal	80000cf8 <memset>
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800052c8:	4741                	li	a4,16
    800052ca:	f2c42683          	lw	a3,-212(s0)
    800052ce:	864e                	mv	a2,s3
    800052d0:	4581                	li	a1,0
    800052d2:	8526                	mv	a0,s1
    800052d4:	f00fe0ef          	jal	800039d4 <writei>
    800052d8:	47c1                	li	a5,16
    800052da:	08f51763          	bne	a0,a5,80005368 <sys_unlink+0x138>
  if (ip->type == T_DIR) {
    800052de:	04491703          	lh	a4,68(s2)
    800052e2:	4785                	li	a5,1
    800052e4:	08f70863          	beq	a4,a5,80005374 <sys_unlink+0x144>
  iunlockput(dp);
    800052e8:	8526                	mv	a0,s1
    800052ea:	c72fe0ef          	jal	8000375c <iunlockput>
  ip->nlink--;
    800052ee:	04a95783          	lhu	a5,74(s2)
    800052f2:	37fd                	addiw	a5,a5,-1
    800052f4:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    800052f8:	854a                	mv	a0,s2
    800052fa:	95afe0ef          	jal	80003454 <iupdate>
  iunlockput(ip);
    800052fe:	854a                	mv	a0,s2
    80005300:	c5cfe0ef          	jal	8000375c <iunlockput>
  end_op();
    80005304:	d03fe0ef          	jal	80004006 <end_op>
  return 0;
    80005308:	4501                	li	a0,0
    8000530a:	64ee                	ld	s1,216(sp)
    8000530c:	694e                	ld	s2,208(sp)
    8000530e:	69ae                	ld	s3,200(sp)
    80005310:	a059                	j	80005396 <sys_unlink+0x166>
    end_op();
    80005312:	cf5fe0ef          	jal	80004006 <end_op>
    return -1;
    80005316:	64ee                	ld	s1,216(sp)
    80005318:	a8b5                	j	80005394 <sys_unlink+0x164>
    panic("unlink: nlink < 1");
    8000531a:	00002517          	auipc	a0,0x2
    8000531e:	31650513          	addi	a0,a0,790 # 80007630 <etext+0x630>
    80005322:	d26fb0ef          	jal	80000848 <panic>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    80005326:	04c92703          	lw	a4,76(s2)
    8000532a:	02000793          	li	a5,32
    8000532e:	f8e7f6e3          	bgeu	a5,a4,800052ba <sys_unlink+0x8a>
    80005332:	89be                	mv	s3,a5
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005334:	4741                	li	a4,16
    80005336:	86ce                	mv	a3,s3
    80005338:	f1840613          	addi	a2,s0,-232
    8000533c:	4581                	li	a1,0
    8000533e:	854a                	mv	a0,s2
    80005340:	da2fe0ef          	jal	800038e2 <readi>
    80005344:	47c1                	li	a5,16
    80005346:	00f51b63          	bne	a0,a5,8000535c <sys_unlink+0x12c>
    if (de.inum != 0)
    8000534a:	f1845783          	lhu	a5,-232(s0)
    8000534e:	eba1                	bnez	a5,8000539e <sys_unlink+0x16e>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    80005350:	29c1                	addiw	s3,s3,16
    80005352:	04c92783          	lw	a5,76(s2)
    80005356:	fcf9efe3          	bltu	s3,a5,80005334 <sys_unlink+0x104>
    8000535a:	b785                	j	800052ba <sys_unlink+0x8a>
      panic("isdirempty: readi");
    8000535c:	00002517          	auipc	a0,0x2
    80005360:	2ec50513          	addi	a0,a0,748 # 80007648 <etext+0x648>
    80005364:	ce4fb0ef          	jal	80000848 <panic>
    panic("unlink: writei");
    80005368:	00002517          	auipc	a0,0x2
    8000536c:	2f850513          	addi	a0,a0,760 # 80007660 <etext+0x660>
    80005370:	cd8fb0ef          	jal	80000848 <panic>
    dp->nlink--;
    80005374:	04a4d783          	lhu	a5,74(s1)
    80005378:	37fd                	addiw	a5,a5,-1
    8000537a:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    8000537e:	8526                	mv	a0,s1
    80005380:	8d4fe0ef          	jal	80003454 <iupdate>
    80005384:	b795                	j	800052e8 <sys_unlink+0xb8>
    80005386:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    80005388:	8526                	mv	a0,s1
    8000538a:	bd2fe0ef          	jal	8000375c <iunlockput>
  end_op();
    8000538e:	c79fe0ef          	jal	80004006 <end_op>
  return -1;
    80005392:	64ee                	ld	s1,216(sp)
    return -1;
    80005394:	557d                	li	a0,-1
}
    80005396:	70ae                	ld	ra,232(sp)
    80005398:	740e                	ld	s0,224(sp)
    8000539a:	616d                	addi	sp,sp,240
    8000539c:	8082                	ret
    iunlockput(ip);
    8000539e:	854a                	mv	a0,s2
    800053a0:	bbcfe0ef          	jal	8000375c <iunlockput>
    goto bad;
    800053a4:	694e                	ld	s2,208(sp)
    800053a6:	69ae                	ld	s3,200(sp)
    800053a8:	b7c5                	j	80005388 <sys_unlink+0x158>

00000000800053aa <sys_open>:

uint64
sys_open(void)
{
    800053aa:	7131                	addi	sp,sp,-192
    800053ac:	fd06                	sd	ra,184(sp)
    800053ae:	f922                	sd	s0,176(sp)
    800053b0:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    800053b2:	f4c40593          	addi	a1,s0,-180
    800053b6:	4505                	li	a0,1
    800053b8:	e1efd0ef          	jal	800029d6 <argint>
  if ((n = argstr(0, path, MAXPATH)) < 0)
    800053bc:	08000613          	li	a2,128
    800053c0:	f5040593          	addi	a1,s0,-176
    800053c4:	4501                	li	a0,0
    800053c6:	e48fd0ef          	jal	80002a0e <argstr>
    800053ca:	10054563          	bltz	a0,800054d4 <sys_open+0x12a>
    800053ce:	f526                	sd	s1,168(sp)
    return -1;

  begin_op();
    800053d0:	babfe0ef          	jal	80003f7a <begin_op>

  if (omode & O_CREATE) {
    800053d4:	f4c42783          	lw	a5,-180(s0)
    800053d8:	2007f793          	andi	a5,a5,512
    800053dc:	cfd9                	beqz	a5,8000547a <sys_open+0xd0>
    ip = create(path, T_FILE, 0, 0);
    800053de:	4681                	li	a3,0
    800053e0:	4601                	li	a2,0
    800053e2:	4589                	li	a1,2
    800053e4:	f5040513          	addi	a0,s0,-176
    800053e8:	a7fff0ef          	jal	80004e66 <create>
    800053ec:	84aa                	mv	s1,a0
    if (ip == 0) {
    800053ee:	c151                	beqz	a0,80005472 <sys_open+0xc8>
      end_op();
      return -1;
    }
  }

  if (ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)) {
    800053f0:	04449703          	lh	a4,68(s1)
    800053f4:	478d                	li	a5,3
    800053f6:	00f71763          	bne	a4,a5,80005404 <sys_open+0x5a>
    800053fa:	0464d703          	lhu	a4,70(s1)
    800053fe:	47a5                	li	a5,9
    80005400:	0ae7e863          	bltu	a5,a4,800054b0 <sys_open+0x106>
    80005404:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if ((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0) {
    80005406:	f87fe0ef          	jal	8000438c <filealloc>
    8000540a:	892a                	mv	s2,a0
    8000540c:	cd4d                	beqz	a0,800054c6 <sys_open+0x11c>
    8000540e:	ed4e                	sd	s3,152(sp)
    80005410:	a19ff0ef          	jal	80004e28 <fdalloc>
    80005414:	89aa                	mv	s3,a0
    80005416:	0a054463          	bltz	a0,800054be <sys_open+0x114>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if (ip->type == T_DEVICE) {
    8000541a:	04449703          	lh	a4,68(s1)
    8000541e:	478d                	li	a5,3
    80005420:	0af70f63          	beq	a4,a5,800054de <sys_open+0x134>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    80005424:	4789                	li	a5,2
    80005426:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    8000542a:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    8000542e:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    80005432:	f4c42783          	lw	a5,-180(s0)
    80005436:	0017f713          	andi	a4,a5,1
    8000543a:	00174713          	xori	a4,a4,1
    8000543e:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    80005442:	0037f713          	andi	a4,a5,3
    80005446:	00e03733          	snez	a4,a4
    8000544a:	00e904a3          	sb	a4,9(s2)

  if ((omode & O_TRUNC) && ip->type == T_FILE) {
    8000544e:	4007f793          	andi	a5,a5,1024
    80005452:	c791                	beqz	a5,8000545e <sys_open+0xb4>
    80005454:	04449703          	lh	a4,68(s1)
    80005458:	4789                	li	a5,2
    8000545a:	08f70963          	beq	a4,a5,800054ec <sys_open+0x142>
    itrunc(ip);
  }

  iunlock(ip);
    8000545e:	8526                	mv	a0,s1
    80005460:	956fe0ef          	jal	800035b6 <iunlock>
  end_op();
    80005464:	ba3fe0ef          	jal	80004006 <end_op>

  return fd;
    80005468:	854e                	mv	a0,s3
    8000546a:	74aa                	ld	s1,168(sp)
    8000546c:	790a                	ld	s2,160(sp)
    8000546e:	69ea                	ld	s3,152(sp)
    80005470:	a09d                	j	800054d6 <sys_open+0x12c>
      end_op();
    80005472:	b95fe0ef          	jal	80004006 <end_op>
      return -1;
    80005476:	74aa                	ld	s1,168(sp)
    80005478:	a8b1                	j	800054d4 <sys_open+0x12a>
    if ((ip = namei(path)) == 0) {
    8000547a:	f5040513          	addi	a0,s0,-176
    8000547e:	91ffe0ef          	jal	80003d9c <namei>
    80005482:	84aa                	mv	s1,a0
    80005484:	c115                	beqz	a0,800054a8 <sys_open+0xfe>
    ilock(ip);
    80005486:	882fe0ef          	jal	80003508 <ilock>
    if (ip->type == T_DIR && omode != O_RDONLY) {
    8000548a:	04449703          	lh	a4,68(s1)
    8000548e:	4785                	li	a5,1
    80005490:	f6f710e3          	bne	a4,a5,800053f0 <sys_open+0x46>
    80005494:	f4c42783          	lw	a5,-180(s0)
    80005498:	d7b5                	beqz	a5,80005404 <sys_open+0x5a>
      iunlockput(ip);
    8000549a:	8526                	mv	a0,s1
    8000549c:	ac0fe0ef          	jal	8000375c <iunlockput>
      end_op();
    800054a0:	b67fe0ef          	jal	80004006 <end_op>
      return -1;
    800054a4:	74aa                	ld	s1,168(sp)
    800054a6:	a03d                	j	800054d4 <sys_open+0x12a>
      end_op();
    800054a8:	b5ffe0ef          	jal	80004006 <end_op>
      return -1;
    800054ac:	74aa                	ld	s1,168(sp)
    800054ae:	a01d                	j	800054d4 <sys_open+0x12a>
    iunlockput(ip);
    800054b0:	8526                	mv	a0,s1
    800054b2:	aaafe0ef          	jal	8000375c <iunlockput>
    end_op();
    800054b6:	b51fe0ef          	jal	80004006 <end_op>
    return -1;
    800054ba:	74aa                	ld	s1,168(sp)
    800054bc:	a821                	j	800054d4 <sys_open+0x12a>
      fileclose(f);
    800054be:	854a                	mv	a0,s2
    800054c0:	f71fe0ef          	jal	80004430 <fileclose>
    800054c4:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    800054c6:	8526                	mv	a0,s1
    800054c8:	a94fe0ef          	jal	8000375c <iunlockput>
    end_op();
    800054cc:	b3bfe0ef          	jal	80004006 <end_op>
    return -1;
    800054d0:	74aa                	ld	s1,168(sp)
    800054d2:	790a                	ld	s2,160(sp)
    return -1;
    800054d4:	557d                	li	a0,-1
}
    800054d6:	70ea                	ld	ra,184(sp)
    800054d8:	744a                	ld	s0,176(sp)
    800054da:	6129                	addi	sp,sp,192
    800054dc:	8082                	ret
    f->type = FD_DEVICE;
    800054de:	00e92023          	sw	a4,0(s2)
    f->major = ip->major;
    800054e2:	04649783          	lh	a5,70(s1)
    800054e6:	02f91223          	sh	a5,36(s2)
    800054ea:	b791                	j	8000542e <sys_open+0x84>
    itrunc(ip);
    800054ec:	8526                	mv	a0,s1
    800054ee:	908fe0ef          	jal	800035f6 <itrunc>
    800054f2:	b7b5                	j	8000545e <sys_open+0xb4>

00000000800054f4 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    800054f4:	7175                	addi	sp,sp,-144
    800054f6:	e506                	sd	ra,136(sp)
    800054f8:	e122                	sd	s0,128(sp)
    800054fa:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    800054fc:	a7ffe0ef          	jal	80003f7a <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0) {
    80005500:	08000613          	li	a2,128
    80005504:	f7040593          	addi	a1,s0,-144
    80005508:	4501                	li	a0,0
    8000550a:	d04fd0ef          	jal	80002a0e <argstr>
    8000550e:	02054363          	bltz	a0,80005534 <sys_mkdir+0x40>
    80005512:	4681                	li	a3,0
    80005514:	4601                	li	a2,0
    80005516:	4585                	li	a1,1
    80005518:	f7040513          	addi	a0,s0,-144
    8000551c:	94bff0ef          	jal	80004e66 <create>
    80005520:	c911                	beqz	a0,80005534 <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005522:	a3afe0ef          	jal	8000375c <iunlockput>
  end_op();
    80005526:	ae1fe0ef          	jal	80004006 <end_op>
  return 0;
    8000552a:	4501                	li	a0,0
}
    8000552c:	60aa                	ld	ra,136(sp)
    8000552e:	640a                	ld	s0,128(sp)
    80005530:	6149                	addi	sp,sp,144
    80005532:	8082                	ret
    end_op();
    80005534:	ad3fe0ef          	jal	80004006 <end_op>
    return -1;
    80005538:	557d                	li	a0,-1
    8000553a:	bfcd                	j	8000552c <sys_mkdir+0x38>

000000008000553c <sys_mknod>:

uint64
sys_mknod(void)
{
    8000553c:	7135                	addi	sp,sp,-160
    8000553e:	ed06                	sd	ra,152(sp)
    80005540:	e922                	sd	s0,144(sp)
    80005542:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80005544:	a37fe0ef          	jal	80003f7a <begin_op>
  argint(1, &major);
    80005548:	f6c40593          	addi	a1,s0,-148
    8000554c:	4505                	li	a0,1
    8000554e:	c88fd0ef          	jal	800029d6 <argint>
  argint(2, &minor);
    80005552:	f6840593          	addi	a1,s0,-152
    80005556:	4509                	li	a0,2
    80005558:	c7efd0ef          	jal	800029d6 <argint>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    8000555c:	08000613          	li	a2,128
    80005560:	f7040593          	addi	a1,s0,-144
    80005564:	4501                	li	a0,0
    80005566:	ca8fd0ef          	jal	80002a0e <argstr>
    8000556a:	02054563          	bltz	a0,80005594 <sys_mknod+0x58>
      (ip = create(path, T_DEVICE, major, minor)) == 0) {
    8000556e:	f6841683          	lh	a3,-152(s0)
    80005572:	f6c41603          	lh	a2,-148(s0)
    80005576:	458d                	li	a1,3
    80005578:	f7040513          	addi	a0,s0,-144
    8000557c:	8ebff0ef          	jal	80004e66 <create>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    80005580:	c911                	beqz	a0,80005594 <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005582:	9dafe0ef          	jal	8000375c <iunlockput>
  end_op();
    80005586:	a81fe0ef          	jal	80004006 <end_op>
  return 0;
    8000558a:	4501                	li	a0,0
}
    8000558c:	60ea                	ld	ra,152(sp)
    8000558e:	644a                	ld	s0,144(sp)
    80005590:	610d                	addi	sp,sp,160
    80005592:	8082                	ret
    end_op();
    80005594:	a73fe0ef          	jal	80004006 <end_op>
    return -1;
    80005598:	557d                	li	a0,-1
    8000559a:	bfcd                	j	8000558c <sys_mknod+0x50>

000000008000559c <sys_chdir>:

uint64
sys_chdir(void)
{
    8000559c:	7135                	addi	sp,sp,-160
    8000559e:	ed06                	sd	ra,152(sp)
    800055a0:	e922                	sd	s0,144(sp)
    800055a2:	e14a                	sd	s2,128(sp)
    800055a4:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    800055a6:	d10fc0ef          	jal	80001ab6 <myproc>
    800055aa:	892a                	mv	s2,a0

  begin_op();
    800055ac:	9cffe0ef          	jal	80003f7a <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0) {
    800055b0:	08000613          	li	a2,128
    800055b4:	f6040593          	addi	a1,s0,-160
    800055b8:	4501                	li	a0,0
    800055ba:	c54fd0ef          	jal	80002a0e <argstr>
    800055be:	02054f63          	bltz	a0,800055fc <sys_chdir+0x60>
    800055c2:	e526                	sd	s1,136(sp)
    800055c4:	f6040513          	addi	a0,s0,-160
    800055c8:	fd4fe0ef          	jal	80003d9c <namei>
    800055cc:	84aa                	mv	s1,a0
    800055ce:	c515                	beqz	a0,800055fa <sys_chdir+0x5e>
    end_op();
    return -1;
  }
  ilock(ip);
    800055d0:	f39fd0ef          	jal	80003508 <ilock>
  if (ip->type != T_DIR) {
    800055d4:	04449703          	lh	a4,68(s1)
    800055d8:	4785                	li	a5,1
    800055da:	02f71963          	bne	a4,a5,8000560c <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    800055de:	8526                	mv	a0,s1
    800055e0:	fd7fd0ef          	jal	800035b6 <iunlock>
  iput(p->cwd);
    800055e4:	15093503          	ld	a0,336(s2)
    800055e8:	8a2fe0ef          	jal	8000368a <iput>
  end_op();
    800055ec:	a1bfe0ef          	jal	80004006 <end_op>
  p->cwd = ip;
    800055f0:	14993823          	sd	s1,336(s2)
  return 0;
    800055f4:	4501                	li	a0,0
    800055f6:	64aa                	ld	s1,136(sp)
    800055f8:	a029                	j	80005602 <sys_chdir+0x66>
    800055fa:	64aa                	ld	s1,136(sp)
    end_op();
    800055fc:	a0bfe0ef          	jal	80004006 <end_op>
    return -1;
    80005600:	557d                	li	a0,-1
}
    80005602:	60ea                	ld	ra,152(sp)
    80005604:	644a                	ld	s0,144(sp)
    80005606:	690a                	ld	s2,128(sp)
    80005608:	610d                	addi	sp,sp,160
    8000560a:	8082                	ret
    iunlockput(ip);
    8000560c:	8526                	mv	a0,s1
    8000560e:	94efe0ef          	jal	8000375c <iunlockput>
    end_op();
    80005612:	9f5fe0ef          	jal	80004006 <end_op>
    return -1;
    80005616:	64aa                	ld	s1,136(sp)
    80005618:	b7e5                	j	80005600 <sys_chdir+0x64>

000000008000561a <sys_exec>:

uint64
sys_exec(void)
{
    8000561a:	7105                	addi	sp,sp,-480
    8000561c:	ef86                	sd	ra,472(sp)
    8000561e:	eba2                	sd	s0,464(sp)
    80005620:	1380                	addi	s0,sp,480
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    80005622:	e2840593          	addi	a1,s0,-472
    80005626:	4505                	li	a0,1
    80005628:	bcafd0ef          	jal	800029f2 <argaddr>
  if (argstr(0, path, MAXPATH) < 0) {
    8000562c:	08000613          	li	a2,128
    80005630:	f3040593          	addi	a1,s0,-208
    80005634:	4501                	li	a0,0
    80005636:	bd8fd0ef          	jal	80002a0e <argstr>
    8000563a:	0c054e63          	bltz	a0,80005716 <sys_exec+0xfc>
    8000563e:	e7a6                	sd	s1,456(sp)
    80005640:	e3ca                	sd	s2,448(sp)
    80005642:	ff4e                	sd	s3,440(sp)
    80005644:	fb52                	sd	s4,432(sp)
    80005646:	f756                	sd	s5,424(sp)
    80005648:	f35a                	sd	s6,416(sp)
    8000564a:	ef5e                	sd	s7,408(sp)
    return -1;
  }
  memset(argv, 0, sizeof(argv));
    8000564c:	e3040a13          	addi	s4,s0,-464
    80005650:	10000613          	li	a2,256
    80005654:	4581                	li	a1,0
    80005656:	8552                	mv	a0,s4
    80005658:	ea0fb0ef          	jal	80000cf8 <memset>
  for (i = 0;; i++) {
    if (i >= NELEM(argv)) {
    8000565c:	84d2                	mv	s1,s4
  memset(argv, 0, sizeof(argv));
    8000565e:	89d2                	mv	s3,s4
    80005660:	4901                	li	s2,0
      goto bad;
    }
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    80005662:	e2040a93          	addi	s5,s0,-480
      break;
    }
    argv[i] = kalloc();
    if (argv[i] == 0)
      goto bad;
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005666:	6b05                	lui	s6,0x1
    if (i >= NELEM(argv)) {
    80005668:	02000b93          	li	s7,32
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    8000566c:	00391513          	slli	a0,s2,0x3
    80005670:	85d6                	mv	a1,s5
    80005672:	e2843783          	ld	a5,-472(s0)
    80005676:	953e                	add	a0,a0,a5
    80005678:	ad6fd0ef          	jal	8000294e <fetchaddr>
    8000567c:	02054663          	bltz	a0,800056a8 <sys_exec+0x8e>
    if (uarg == 0) {
    80005680:	e2043783          	ld	a5,-480(s0)
    80005684:	c3b9                	beqz	a5,800056ca <sys_exec+0xb0>
    argv[i] = kalloc();
    80005686:	c98fb0ef          	jal	80000b1e <kalloc>
    8000568a:	85aa                	mv	a1,a0
    8000568c:	00a9b023          	sd	a0,0(s3)
    if (argv[i] == 0)
    80005690:	cd01                	beqz	a0,800056a8 <sys_exec+0x8e>
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005692:	865a                	mv	a2,s6
    80005694:	e2043503          	ld	a0,-480(s0)
    80005698:	afcfd0ef          	jal	80002994 <fetchstr>
    8000569c:	00054663          	bltz	a0,800056a8 <sys_exec+0x8e>
    if (i >= NELEM(argv)) {
    800056a0:	0905                	addi	s2,s2,1
    800056a2:	09a1                	addi	s3,s3,8
    800056a4:	fd7914e3          	bne	s2,s7,8000566c <sys_exec+0x52>
    kfree(argv[i]);

  return ret;

bad:
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800056a8:	100a0a13          	addi	s4,s4,256
    800056ac:	6088                	ld	a0,0(s1)
    800056ae:	cd29                	beqz	a0,80005708 <sys_exec+0xee>
    kfree(argv[i]);
    800056b0:	b86fb0ef          	jal	80000a36 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800056b4:	04a1                	addi	s1,s1,8
    800056b6:	ff449be3          	bne	s1,s4,800056ac <sys_exec+0x92>
    800056ba:	64be                	ld	s1,456(sp)
    800056bc:	691e                	ld	s2,448(sp)
    800056be:	79fa                	ld	s3,440(sp)
    800056c0:	7a5a                	ld	s4,432(sp)
    800056c2:	7aba                	ld	s5,424(sp)
    800056c4:	7b1a                	ld	s6,416(sp)
    800056c6:	6bfa                	ld	s7,408(sp)
    800056c8:	a0b9                	j	80005716 <sys_exec+0xfc>
      argv[i] = 0;
    800056ca:	0009079b          	sext.w	a5,s2
    800056ce:	e3040593          	addi	a1,s0,-464
    800056d2:	078e                	slli	a5,a5,0x3
    800056d4:	97ae                	add	a5,a5,a1
    800056d6:	0007b023          	sd	zero,0(a5)
  int ret = kexec(path, argv);
    800056da:	f3040513          	addi	a0,s0,-208
    800056de:	bdeff0ef          	jal	80004abc <kexec>
    800056e2:	892a                	mv	s2,a0
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800056e4:	100a0a13          	addi	s4,s4,256
    800056e8:	6088                	ld	a0,0(s1)
    800056ea:	c511                	beqz	a0,800056f6 <sys_exec+0xdc>
    kfree(argv[i]);
    800056ec:	b4afb0ef          	jal	80000a36 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800056f0:	04a1                	addi	s1,s1,8
    800056f2:	ff449be3          	bne	s1,s4,800056e8 <sys_exec+0xce>
  return ret;
    800056f6:	854a                	mv	a0,s2
    800056f8:	64be                	ld	s1,456(sp)
    800056fa:	691e                	ld	s2,448(sp)
    800056fc:	79fa                	ld	s3,440(sp)
    800056fe:	7a5a                	ld	s4,432(sp)
    80005700:	7aba                	ld	s5,424(sp)
    80005702:	7b1a                	ld	s6,416(sp)
    80005704:	6bfa                	ld	s7,408(sp)
    80005706:	a809                	j	80005718 <sys_exec+0xfe>
    80005708:	64be                	ld	s1,456(sp)
    8000570a:	691e                	ld	s2,448(sp)
    8000570c:	79fa                	ld	s3,440(sp)
    8000570e:	7a5a                	ld	s4,432(sp)
    80005710:	7aba                	ld	s5,424(sp)
    80005712:	7b1a                	ld	s6,416(sp)
    80005714:	6bfa                	ld	s7,408(sp)
    return -1;
    80005716:	557d                	li	a0,-1
  return -1;
}
    80005718:	60fe                	ld	ra,472(sp)
    8000571a:	645e                	ld	s0,464(sp)
    8000571c:	613d                	addi	sp,sp,480
    8000571e:	8082                	ret

0000000080005720 <sys_pipe>:

uint64
sys_pipe(void)
{
    80005720:	7139                	addi	sp,sp,-64
    80005722:	fc06                	sd	ra,56(sp)
    80005724:	f822                	sd	s0,48(sp)
    80005726:	f426                	sd	s1,40(sp)
    80005728:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    8000572a:	b8cfc0ef          	jal	80001ab6 <myproc>
    8000572e:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    80005730:	fd840593          	addi	a1,s0,-40
    80005734:	4501                	li	a0,0
    80005736:	abcfd0ef          	jal	800029f2 <argaddr>
  if (pipealloc(&rf, &wf) < 0)
    8000573a:	fc840593          	addi	a1,s0,-56
    8000573e:	fd040513          	addi	a0,s0,-48
    80005742:	812ff0ef          	jal	80004754 <pipealloc>
    80005746:	0a054663          	bltz	a0,800057f2 <sys_pipe+0xd2>
    return -1;
  fd0 = -1;
    8000574a:	57fd                	li	a5,-1
    8000574c:	fcf42223          	sw	a5,-60(s0)
  if ((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0) {
    80005750:	fd043503          	ld	a0,-48(s0)
    80005754:	ed4ff0ef          	jal	80004e28 <fdalloc>
    80005758:	fca42223          	sw	a0,-60(s0)
    8000575c:	08054363          	bltz	a0,800057e2 <sys_pipe+0xc2>
    80005760:	fc843503          	ld	a0,-56(s0)
    80005764:	ec4ff0ef          	jal	80004e28 <fdalloc>
    80005768:	fca42023          	sw	a0,-64(s0)
    8000576c:	06054263          	bltz	a0,800057d0 <sys_pipe+0xb0>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    80005770:	4711                	li	a4,4
    80005772:	fc440693          	addi	a3,s0,-60
    80005776:	fd843603          	ld	a2,-40(s0)
    8000577a:	64ac                	ld	a1,72(s1)
    8000577c:	68a8                	ld	a0,80(s1)
    8000577e:	f53fb0ef          	jal	800016d0 <copyout>
    80005782:	02054063          	bltz	a0,800057a2 <sys_pipe+0x82>
      copyout(p->pagetable, p->sz, fdarray + sizeof(fd0), (char *)&fd1,
    80005786:	4711                	li	a4,4
    80005788:	fc040693          	addi	a3,s0,-64
    8000578c:	fd843603          	ld	a2,-40(s0)
    80005790:	963a                	add	a2,a2,a4
    80005792:	64ac                	ld	a1,72(s1)
    80005794:	68a8                	ld	a0,80(s1)
    80005796:	f3bfb0ef          	jal	800016d0 <copyout>
    8000579a:	87aa                	mv	a5,a0
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    8000579c:	4501                	li	a0,0
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    8000579e:	0407db63          	bgez	a5,800057f4 <sys_pipe+0xd4>
    p->ofile[fd0] = 0;
    800057a2:	fc442783          	lw	a5,-60(s0)
    800057a6:	07e9                	addi	a5,a5,26
    800057a8:	078e                	slli	a5,a5,0x3
    800057aa:	97a6                	add	a5,a5,s1
    800057ac:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    800057b0:	fc042783          	lw	a5,-64(s0)
    800057b4:	07e9                	addi	a5,a5,26
    800057b6:	078e                	slli	a5,a5,0x3
    800057b8:	94be                	add	s1,s1,a5
    800057ba:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    800057be:	fd043503          	ld	a0,-48(s0)
    800057c2:	c6ffe0ef          	jal	80004430 <fileclose>
    fileclose(wf);
    800057c6:	fc843503          	ld	a0,-56(s0)
    800057ca:	c67fe0ef          	jal	80004430 <fileclose>
    return -1;
    800057ce:	a015                	j	800057f2 <sys_pipe+0xd2>
    if (fd0 >= 0)
    800057d0:	fc442783          	lw	a5,-60(s0)
    800057d4:	0007c763          	bltz	a5,800057e2 <sys_pipe+0xc2>
      p->ofile[fd0] = 0;
    800057d8:	07e9                	addi	a5,a5,26
    800057da:	078e                	slli	a5,a5,0x3
    800057dc:	97a6                	add	a5,a5,s1
    800057de:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    800057e2:	fd043503          	ld	a0,-48(s0)
    800057e6:	c4bfe0ef          	jal	80004430 <fileclose>
    fileclose(wf);
    800057ea:	fc843503          	ld	a0,-56(s0)
    800057ee:	c43fe0ef          	jal	80004430 <fileclose>
    return -1;
    800057f2:	557d                	li	a0,-1
}
    800057f4:	70e2                	ld	ra,56(sp)
    800057f6:	7442                	ld	s0,48(sp)
    800057f8:	74a2                	ld	s1,40(sp)
    800057fa:	6121                	addi	sp,sp,64
    800057fc:	8082                	ret
	...

0000000080005800 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80005800:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80005802:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80005804:	e80e                	sd	gp,16(sp)
        # sd tp, 24(sp)
        sd t0, 32(sp)
    80005806:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    80005808:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    8000580a:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    8000580c:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    8000580e:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80005810:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80005812:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80005814:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80005816:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    80005818:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    8000581a:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    8000581c:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    8000581e:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    80005820:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    80005822:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    80005824:	838fd0ef          	jal	8000285c <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    80005828:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    8000582a:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    8000582c:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    8000582e:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    80005830:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    80005832:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    80005834:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    80005836:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    80005838:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    8000583a:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    8000583c:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    8000583e:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    80005840:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    80005842:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    80005844:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    80005846:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    80005848:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    8000584a:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    8000584c:	10200073          	sret
    80005850:	0001                	nop
    80005852:	00000013          	nop
    80005856:	00000013          	nop
    8000585a:	00000013          	nop

000000008000585e <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    8000585e:	1141                	addi	sp,sp,-16
    80005860:	e406                	sd	ra,8(sp)
    80005862:	e022                	sd	s0,0(sp)
    80005864:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32 *)(PLIC + UART0_IRQ * 4) = 1;
    80005866:	0c000737          	lui	a4,0xc000
    8000586a:	4785                	li	a5,1
    8000586c:	d71c                	sw	a5,40(a4)
  *(uint32 *)(PLIC + VIRTIO0_IRQ * 4) = 1;
    8000586e:	c35c                	sw	a5,4(a4)
}
    80005870:	60a2                	ld	ra,8(sp)
    80005872:	6402                	ld	s0,0(sp)
    80005874:	0141                	addi	sp,sp,16
    80005876:	8082                	ret

0000000080005878 <plicinithart>:

void
plicinithart(void)
{
    80005878:	1141                	addi	sp,sp,-16
    8000587a:	e406                	sd	ra,8(sp)
    8000587c:	e022                	sd	s0,0(sp)
    8000587e:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005880:	a02fc0ef          	jal	80001a82 <cpuid>

  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(uint32 *)PLIC_SENABLE(hart) = (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    80005884:	0085171b          	slliw	a4,a0,0x8
    80005888:	0c0027b7          	lui	a5,0xc002
    8000588c:	97ba                	add	a5,a5,a4
    8000588e:	40200713          	li	a4,1026
    80005892:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32 *)PLIC_SPRIORITY(hart) = 0;
    80005896:	00d5151b          	slliw	a0,a0,0xd
    8000589a:	0c2017b7          	lui	a5,0xc201
    8000589e:	97aa                	add	a5,a5,a0
    800058a0:	0007a023          	sw	zero,0(a5) # c201000 <_entry-0x73dff000>
}
    800058a4:	60a2                	ld	ra,8(sp)
    800058a6:	6402                	ld	s0,0(sp)
    800058a8:	0141                	addi	sp,sp,16
    800058aa:	8082                	ret

00000000800058ac <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    800058ac:	1141                	addi	sp,sp,-16
    800058ae:	e406                	sd	ra,8(sp)
    800058b0:	e022                	sd	s0,0(sp)
    800058b2:	0800                	addi	s0,sp,16
  int hart = cpuid();
    800058b4:	9cefc0ef          	jal	80001a82 <cpuid>
  int irq = *(uint32 *)PLIC_SCLAIM(hart);
    800058b8:	00d5151b          	slliw	a0,a0,0xd
    800058bc:	0c2017b7          	lui	a5,0xc201
    800058c0:	97aa                	add	a5,a5,a0
  return irq;
}
    800058c2:	43c8                	lw	a0,4(a5)
    800058c4:	60a2                	ld	ra,8(sp)
    800058c6:	6402                	ld	s0,0(sp)
    800058c8:	0141                	addi	sp,sp,16
    800058ca:	8082                	ret

00000000800058cc <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    800058cc:	1101                	addi	sp,sp,-32
    800058ce:	ec06                	sd	ra,24(sp)
    800058d0:	e822                	sd	s0,16(sp)
    800058d2:	e426                	sd	s1,8(sp)
    800058d4:	1000                	addi	s0,sp,32
    800058d6:	84aa                	mv	s1,a0
  int hart = cpuid();
    800058d8:	9aafc0ef          	jal	80001a82 <cpuid>
  *(uint32 *)PLIC_SCLAIM(hart) = irq;
    800058dc:	00d5179b          	slliw	a5,a0,0xd
    800058e0:	0c201737          	lui	a4,0xc201
    800058e4:	97ba                	add	a5,a5,a4
    800058e6:	c3c4                	sw	s1,4(a5)
}
    800058e8:	60e2                	ld	ra,24(sp)
    800058ea:	6442                	ld	s0,16(sp)
    800058ec:	64a2                	ld	s1,8(sp)
    800058ee:	6105                	addi	sp,sp,32
    800058f0:	8082                	ret

00000000800058f2 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    800058f2:	1141                	addi	sp,sp,-16
    800058f4:	e406                	sd	ra,8(sp)
    800058f6:	e022                	sd	s0,0(sp)
    800058f8:	0800                	addi	s0,sp,16
  if (i >= NUM)
    800058fa:	479d                	li	a5,7
    800058fc:	04a7ca63          	blt	a5,a0,80005950 <free_desc+0x5e>
    panic("free_desc 1");
  if (disk.free[i])
    80005900:	0001b797          	auipc	a5,0x1b
    80005904:	1c078793          	addi	a5,a5,448 # 80020ac0 <disk>
    80005908:	97aa                	add	a5,a5,a0
    8000590a:	0187c783          	lbu	a5,24(a5)
    8000590e:	e7b9                	bnez	a5,8000595c <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80005910:	00451693          	slli	a3,a0,0x4
    80005914:	0001b797          	auipc	a5,0x1b
    80005918:	1ac78793          	addi	a5,a5,428 # 80020ac0 <disk>
    8000591c:	6398                	ld	a4,0(a5)
    8000591e:	9736                	add	a4,a4,a3
    80005920:	00073023          	sd	zero,0(a4) # c201000 <_entry-0x73dff000>
  disk.desc[i].len = 0;
    80005924:	6398                	ld	a4,0(a5)
    80005926:	9736                	add	a4,a4,a3
    80005928:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    8000592c:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80005930:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    80005934:	97aa                	add	a5,a5,a0
    80005936:	4705                	li	a4,1
    80005938:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    8000593c:	0001b517          	auipc	a0,0x1b
    80005940:	19c50513          	addi	a0,a0,412 # 80020ad8 <disk+0x18>
    80005944:	fd6fc0ef          	jal	8000211a <wakeup>
}
    80005948:	60a2                	ld	ra,8(sp)
    8000594a:	6402                	ld	s0,0(sp)
    8000594c:	0141                	addi	sp,sp,16
    8000594e:	8082                	ret
    panic("free_desc 1");
    80005950:	00002517          	auipc	a0,0x2
    80005954:	d2050513          	addi	a0,a0,-736 # 80007670 <etext+0x670>
    80005958:	ef1fa0ef          	jal	80000848 <panic>
    panic("free_desc 2");
    8000595c:	00002517          	auipc	a0,0x2
    80005960:	d2450513          	addi	a0,a0,-732 # 80007680 <etext+0x680>
    80005964:	ee5fa0ef          	jal	80000848 <panic>

0000000080005968 <virtio_disk_init>:
{
    80005968:	1101                	addi	sp,sp,-32
    8000596a:	ec06                	sd	ra,24(sp)
    8000596c:	e822                	sd	s0,16(sp)
    8000596e:	e426                	sd	s1,8(sp)
    80005970:	e04a                	sd	s2,0(sp)
    80005972:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    80005974:	00002597          	auipc	a1,0x2
    80005978:	d1c58593          	addi	a1,a1,-740 # 80007690 <etext+0x690>
    8000597c:	0001b517          	auipc	a0,0x1b
    80005980:	26c50513          	addi	a0,a0,620 # 80020be8 <disk+0x128>
    80005984:	a38fb0ef          	jal	80000bbc <initlock>
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005988:	100017b7          	lui	a5,0x10001
    8000598c:	4398                	lw	a4,0(a5)
    8000598e:	747277b7          	lui	a5,0x74727
    80005992:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80005996:	14f71263          	bne	a4,a5,80005ada <virtio_disk_init+0x172>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    8000599a:	100017b7          	lui	a5,0x10001
    8000599e:	43d8                	lw	a4,4(a5)
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    800059a0:	4789                	li	a5,2
    800059a2:	12f71c63          	bne	a4,a5,80005ada <virtio_disk_init+0x172>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    800059a6:	100017b7          	lui	a5,0x10001
    800059aa:	4798                	lw	a4,8(a5)
    800059ac:	4789                	li	a5,2
    800059ae:	12f71663          	bne	a4,a5,80005ada <virtio_disk_init+0x172>
      *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551) {
    800059b2:	100017b7          	lui	a5,0x10001
    800059b6:	47d8                	lw	a4,12(a5)
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    800059b8:	554d47b7          	lui	a5,0x554d4
    800059bc:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    800059c0:	10f71d63          	bne	a4,a5,80005ada <virtio_disk_init+0x172>
  *R(VIRTIO_MMIO_STATUS) = status;
    800059c4:	100017b7          	lui	a5,0x10001
    800059c8:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    800059cc:	4705                	li	a4,1
    800059ce:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    800059d0:	470d                	li	a4,3
    800059d2:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    800059d4:	10001737          	lui	a4,0x10001
    800059d8:	4b18                	lw	a4,16(a4)
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    800059da:	c7ffe6b7          	lui	a3,0xc7ffe
    800059de:	55f68693          	addi	a3,a3,1375 # ffffffffc7ffe55f <end+0xffffffff47fdd95f>
    800059e2:	8f75                	and	a4,a4,a3
    800059e4:	100016b7          	lui	a3,0x10001
    800059e8:	d298                	sw	a4,32(a3)
  *R(VIRTIO_MMIO_STATUS) = status;
    800059ea:	472d                	li	a4,11
    800059ec:	dbb8                	sw	a4,112(a5)
  status = *R(VIRTIO_MMIO_STATUS);
    800059ee:	0707a903          	lw	s2,112(a5)
  if (!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    800059f2:	00897793          	andi	a5,s2,8
    800059f6:	0e078863          	beqz	a5,80005ae6 <virtio_disk_init+0x17e>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    800059fa:	100017b7          	lui	a5,0x10001
    800059fe:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if (*R(VIRTIO_MMIO_QUEUE_READY))
    80005a02:	43fc                	lw	a5,68(a5)
    80005a04:	0e079763          	bnez	a5,80005af2 <virtio_disk_init+0x18a>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80005a08:	100017b7          	lui	a5,0x10001
    80005a0c:	5bdc                	lw	a5,52(a5)
  if (max == 0)
    80005a0e:	0e078863          	beqz	a5,80005afe <virtio_disk_init+0x196>
  if (max < NUM)
    80005a12:	471d                	li	a4,7
    80005a14:	0ef77b63          	bgeu	a4,a5,80005b0a <virtio_disk_init+0x1a2>
  disk.desc = kalloc();
    80005a18:	906fb0ef          	jal	80000b1e <kalloc>
    80005a1c:	0001b497          	auipc	s1,0x1b
    80005a20:	0a448493          	addi	s1,s1,164 # 80020ac0 <disk>
    80005a24:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    80005a26:	8f8fb0ef          	jal	80000b1e <kalloc>
    80005a2a:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    80005a2c:	8f2fb0ef          	jal	80000b1e <kalloc>
    80005a30:	87aa                	mv	a5,a0
    80005a32:	e888                	sd	a0,16(s1)
  if (!disk.desc || !disk.avail || !disk.used)
    80005a34:	6088                	ld	a0,0(s1)
    80005a36:	0e050063          	beqz	a0,80005b16 <virtio_disk_init+0x1ae>
    80005a3a:	0001b717          	auipc	a4,0x1b
    80005a3e:	08e73703          	ld	a4,142(a4) # 80020ac8 <disk+0x8>
    80005a42:	00173713          	seqz	a4,a4
    80005a46:	0017b793          	seqz	a5,a5
    80005a4a:	8fd9                	or	a5,a5,a4
    80005a4c:	e7e9                	bnez	a5,80005b16 <virtio_disk_init+0x1ae>
  memset(disk.desc, 0, PGSIZE);
    80005a4e:	6605                	lui	a2,0x1
    80005a50:	4581                	li	a1,0
    80005a52:	aa6fb0ef          	jal	80000cf8 <memset>
  memset(disk.avail, 0, PGSIZE);
    80005a56:	0001b497          	auipc	s1,0x1b
    80005a5a:	06a48493          	addi	s1,s1,106 # 80020ac0 <disk>
    80005a5e:	6605                	lui	a2,0x1
    80005a60:	4581                	li	a1,0
    80005a62:	6488                	ld	a0,8(s1)
    80005a64:	a94fb0ef          	jal	80000cf8 <memset>
  memset(disk.used, 0, PGSIZE);
    80005a68:	6605                	lui	a2,0x1
    80005a6a:	4581                	li	a1,0
    80005a6c:	6888                	ld	a0,16(s1)
    80005a6e:	a8afb0ef          	jal	80000cf8 <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    80005a72:	100017b7          	lui	a5,0x10001
    80005a76:	4721                	li	a4,8
    80005a78:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    80005a7a:	4098                	lw	a4,0(s1)
    80005a7c:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    80005a80:	40d8                	lw	a4,4(s1)
    80005a82:	08e7a223          	sw	a4,132(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    80005a86:	649c                	ld	a5,8(s1)
    80005a88:	10001737          	lui	a4,0x10001
    80005a8c:	08f72823          	sw	a5,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    80005a90:	9781                	srai	a5,a5,0x20
    80005a92:	08f72a23          	sw	a5,148(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80005a96:	689c                	ld	a5,16(s1)
    80005a98:	0af72023          	sw	a5,160(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    80005a9c:	9781                	srai	a5,a5,0x20
    80005a9e:	0af72223          	sw	a5,164(a4)
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80005aa2:	4785                	li	a5,1
    80005aa4:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    80005aa6:	00f48c23          	sb	a5,24(s1)
    80005aaa:	00f48ca3          	sb	a5,25(s1)
    80005aae:	00f48d23          	sb	a5,26(s1)
    80005ab2:	00f48da3          	sb	a5,27(s1)
    80005ab6:	00f48e23          	sb	a5,28(s1)
    80005aba:	00f48ea3          	sb	a5,29(s1)
    80005abe:	00f48f23          	sb	a5,30(s1)
    80005ac2:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    80005ac6:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    80005aca:	07272823          	sw	s2,112(a4)
}
    80005ace:	60e2                	ld	ra,24(sp)
    80005ad0:	6442                	ld	s0,16(sp)
    80005ad2:	64a2                	ld	s1,8(sp)
    80005ad4:	6902                	ld	s2,0(sp)
    80005ad6:	6105                	addi	sp,sp,32
    80005ad8:	8082                	ret
    panic("could not find virtio disk");
    80005ada:	00002517          	auipc	a0,0x2
    80005ade:	bc650513          	addi	a0,a0,-1082 # 800076a0 <etext+0x6a0>
    80005ae2:	d67fa0ef          	jal	80000848 <panic>
    panic("virtio disk FEATURES_OK unset");
    80005ae6:	00002517          	auipc	a0,0x2
    80005aea:	bda50513          	addi	a0,a0,-1062 # 800076c0 <etext+0x6c0>
    80005aee:	d5bfa0ef          	jal	80000848 <panic>
    panic("virtio disk should not be ready");
    80005af2:	00002517          	auipc	a0,0x2
    80005af6:	bee50513          	addi	a0,a0,-1042 # 800076e0 <etext+0x6e0>
    80005afa:	d4ffa0ef          	jal	80000848 <panic>
    panic("virtio disk has no queue 0");
    80005afe:	00002517          	auipc	a0,0x2
    80005b02:	c0250513          	addi	a0,a0,-1022 # 80007700 <etext+0x700>
    80005b06:	d43fa0ef          	jal	80000848 <panic>
    panic("virtio disk max queue too short");
    80005b0a:	00002517          	auipc	a0,0x2
    80005b0e:	c1650513          	addi	a0,a0,-1002 # 80007720 <etext+0x720>
    80005b12:	d37fa0ef          	jal	80000848 <panic>
    panic("virtio disk kalloc");
    80005b16:	00002517          	auipc	a0,0x2
    80005b1a:	c2a50513          	addi	a0,a0,-982 # 80007740 <etext+0x740>
    80005b1e:	d2bfa0ef          	jal	80000848 <panic>

0000000080005b22 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80005b22:	711d                	addi	sp,sp,-96
    80005b24:	ec86                	sd	ra,88(sp)
    80005b26:	e8a2                	sd	s0,80(sp)
    80005b28:	e4a6                	sd	s1,72(sp)
    80005b2a:	e0ca                	sd	s2,64(sp)
    80005b2c:	fc4e                	sd	s3,56(sp)
    80005b2e:	f852                	sd	s4,48(sp)
    80005b30:	f456                	sd	s5,40(sp)
    80005b32:	f05a                	sd	s6,32(sp)
    80005b34:	ec5e                	sd	s7,24(sp)
    80005b36:	e862                	sd	s8,16(sp)
    80005b38:	1080                	addi	s0,sp,96
    80005b3a:	89aa                	mv	s3,a0
    80005b3c:	8b2e                	mv	s6,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    80005b3e:	00c52b83          	lw	s7,12(a0)
    80005b42:	001b9b9b          	slliw	s7,s7,0x1
    80005b46:	1b82                	slli	s7,s7,0x20
    80005b48:	020bdb93          	srli	s7,s7,0x20

  acquire(&disk.vdisk_lock);
    80005b4c:	0001b517          	auipc	a0,0x1b
    80005b50:	09c50513          	addi	a0,a0,156 # 80020be8 <disk+0x128>
    80005b54:	8e8fb0ef          	jal	80000c3c <acquire>
  for (int i = 0; i < NUM; i++) {
    80005b58:	44a1                	li	s1,8
      disk.free[i] = 0;
    80005b5a:	0001ba97          	auipc	s5,0x1b
    80005b5e:	f66a8a93          	addi	s5,s5,-154 # 80020ac0 <disk>
  for (int i = 0; i < 3; i++) {
    80005b62:	4a0d                	li	s4,3
    idx[i] = alloc_desc();
    80005b64:	5c7d                	li	s8,-1
    80005b66:	a8a5                	j	80005bde <virtio_disk_rw+0xbc>
      disk.free[i] = 0;
    80005b68:	00fa8733          	add	a4,s5,a5
    80005b6c:	00070c23          	sb	zero,24(a4)
    idx[i] = alloc_desc();
    80005b70:	c19c                	sw	a5,0(a1)
    if (idx[i] < 0) {
    80005b72:	0207c563          	bltz	a5,80005b9c <virtio_disk_rw+0x7a>
  for (int i = 0; i < 3; i++) {
    80005b76:	2905                	addiw	s2,s2,1
    80005b78:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    80005b7a:	07490663          	beq	s2,s4,80005be6 <virtio_disk_rw+0xc4>
    idx[i] = alloc_desc();
    80005b7e:	85b2                	mv	a1,a2
  for (int i = 0; i < NUM; i++) {
    80005b80:	0001b717          	auipc	a4,0x1b
    80005b84:	f4070713          	addi	a4,a4,-192 # 80020ac0 <disk>
    80005b88:	4781                	li	a5,0
    if (disk.free[i]) {
    80005b8a:	01874683          	lbu	a3,24(a4)
    80005b8e:	fee9                	bnez	a3,80005b68 <virtio_disk_rw+0x46>
  for (int i = 0; i < NUM; i++) {
    80005b90:	2785                	addiw	a5,a5,1
    80005b92:	0705                	addi	a4,a4,1
    80005b94:	fe979be3          	bne	a5,s1,80005b8a <virtio_disk_rw+0x68>
    idx[i] = alloc_desc();
    80005b98:	0185a023          	sw	s8,0(a1)
      for (int j = 0; j < i; j++)
    80005b9c:	01205d63          	blez	s2,80005bb6 <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80005ba0:	fa042503          	lw	a0,-96(s0)
    80005ba4:	d4fff0ef          	jal	800058f2 <free_desc>
      for (int j = 0; j < i; j++)
    80005ba8:	4785                	li	a5,1
    80005baa:	0127d663          	bge	a5,s2,80005bb6 <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80005bae:	fa442503          	lw	a0,-92(s0)
    80005bb2:	d41ff0ef          	jal	800058f2 <free_desc>
  int idx[3];
  while (1) {
    if (alloc3_desc(idx) == 0) {
      break;
    }
    sleep_prepare(&disk.free[0]);
    80005bb6:	0001b517          	auipc	a0,0x1b
    80005bba:	f2250513          	addi	a0,a0,-222 # 80020ad8 <disk+0x18>
    80005bbe:	cf0fc0ef          	jal	800020ae <sleep_prepare>
    release(&disk.vdisk_lock);
    80005bc2:	0001b517          	auipc	a0,0x1b
    80005bc6:	02650513          	addi	a0,a0,38 # 80020be8 <disk+0x128>
    80005bca:	8f6fb0ef          	jal	80000cc0 <release>
    sleep();
    80005bce:	d1cfc0ef          	jal	800020ea <sleep>
    acquire(&disk.vdisk_lock);
    80005bd2:	0001b517          	auipc	a0,0x1b
    80005bd6:	01650513          	addi	a0,a0,22 # 80020be8 <disk+0x128>
    80005bda:	862fb0ef          	jal	80000c3c <acquire>
  for (int i = 0; i < 3; i++) {
    80005bde:	fa040613          	addi	a2,s0,-96
    80005be2:	4901                	li	s2,0
    80005be4:	bf69                	j	80005b7e <virtio_disk_rw+0x5c>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005be6:	fa042503          	lw	a0,-96(s0)
    80005bea:	00451693          	slli	a3,a0,0x4

  if (write)
    80005bee:	0001b797          	auipc	a5,0x1b
    80005bf2:	ed278793          	addi	a5,a5,-302 # 80020ac0 <disk>
    80005bf6:	00451713          	slli	a4,a0,0x4
    80005bfa:	0a070713          	addi	a4,a4,160
    80005bfe:	973e                	add	a4,a4,a5
    80005c00:	01603633          	snez	a2,s6
    80005c04:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    80005c06:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    80005c0a:	01773823          	sd	s7,16(a4)

  disk.desc[idx[0]].addr = (uint64)buf0;
    80005c0e:	6398                	ld	a4,0(a5)
    80005c10:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005c12:	0a868613          	addi	a2,a3,168 # 100010a8 <_entry-0x6fffef58>
    80005c16:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64)buf0;
    80005c18:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    80005c1a:	6390                	ld	a2,0(a5)
    80005c1c:	00d605b3          	add	a1,a2,a3
    80005c20:	4741                	li	a4,16
    80005c22:	c598                	sw	a4,8(a1)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    80005c24:	4805                	li	a6,1
    80005c26:	01059623          	sh	a6,12(a1)
  disk.desc[idx[0]].next = idx[1];
    80005c2a:	fa442703          	lw	a4,-92(s0)
    80005c2e:	00e59723          	sh	a4,14(a1)

  disk.desc[idx[1]].addr = (uint64)b->data;
    80005c32:	0712                	slli	a4,a4,0x4
    80005c34:	963a                	add	a2,a2,a4
    80005c36:	05898593          	addi	a1,s3,88
    80005c3a:	e20c                	sd	a1,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    80005c3c:	0007b883          	ld	a7,0(a5)
    80005c40:	9746                	add	a4,a4,a7
    80005c42:	40000613          	li	a2,1024
    80005c46:	c710                	sw	a2,8(a4)
  if (write)
    80005c48:	001b3613          	seqz	a2,s6
    80005c4c:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    80005c50:	01066633          	or	a2,a2,a6
    80005c54:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    80005c58:	fa842583          	lw	a1,-88(s0)
    80005c5c:	00b71723          	sh	a1,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    80005c60:	00250613          	addi	a2,a0,2
    80005c64:	0612                	slli	a2,a2,0x4
    80005c66:	963e                	add	a2,a2,a5
    80005c68:	577d                	li	a4,-1
    80005c6a:	00e60823          	sb	a4,16(a2)
  disk.desc[idx[2]].addr = (uint64)&disk.info[idx[0]].status;
    80005c6e:	0592                	slli	a1,a1,0x4
    80005c70:	98ae                	add	a7,a7,a1
    80005c72:	03068713          	addi	a4,a3,48
    80005c76:	973e                	add	a4,a4,a5
    80005c78:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80005c7c:	6398                	ld	a4,0(a5)
    80005c7e:	972e                	add	a4,a4,a1
    80005c80:	01072423          	sw	a6,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80005c84:	4689                	li	a3,2
    80005c86:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    80005c8a:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    80005c8e:	0109a223          	sw	a6,4(s3)
  disk.info[idx[0]].b = b;
    80005c92:	01363423          	sd	s3,8(a2)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80005c96:	6794                	ld	a3,8(a5)
    80005c98:	0026d703          	lhu	a4,2(a3)
    80005c9c:	8b1d                	andi	a4,a4,7
    80005c9e:	0706                	slli	a4,a4,0x1
    80005ca0:	96ba                	add	a3,a3,a4
    80005ca2:	00a69223          	sh	a0,4(a3)

// fence for memory-mapped IO
static inline void
io_fence()
{
  asm volatile("fence iorw, iorw" ::: "memory");
    80005ca6:	0ff0000f          	fence

  io_fence();

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    80005caa:	6798                	ld	a4,8(a5)
    80005cac:	00275783          	lhu	a5,2(a4)
    80005cb0:	2785                	addiw	a5,a5,1
    80005cb2:	00f71123          	sh	a5,2(a4)
    80005cb6:	0ff0000f          	fence

  io_fence();

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    80005cba:	100017b7          	lui	a5,0x10001
    80005cbe:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while (b->disk == 1) {
    80005cc2:	0049a783          	lw	a5,4(s3)
    80005cc6:	03079663          	bne	a5,a6,80005cf2 <virtio_disk_rw+0x1d0>
    sleep_prepare(b);
    release(&disk.vdisk_lock);
    80005cca:	0001b497          	auipc	s1,0x1b
    80005cce:	f1e48493          	addi	s1,s1,-226 # 80020be8 <disk+0x128>
  while (b->disk == 1) {
    80005cd2:	893e                	mv	s2,a5
    sleep_prepare(b);
    80005cd4:	854e                	mv	a0,s3
    80005cd6:	bd8fc0ef          	jal	800020ae <sleep_prepare>
    release(&disk.vdisk_lock);
    80005cda:	8526                	mv	a0,s1
    80005cdc:	fe5fa0ef          	jal	80000cc0 <release>
    sleep();
    80005ce0:	c0afc0ef          	jal	800020ea <sleep>
    acquire(&disk.vdisk_lock);
    80005ce4:	8526                	mv	a0,s1
    80005ce6:	f57fa0ef          	jal	80000c3c <acquire>
  while (b->disk == 1) {
    80005cea:	0049a783          	lw	a5,4(s3)
    80005cee:	ff2783e3          	beq	a5,s2,80005cd4 <virtio_disk_rw+0x1b2>
  }

  disk.info[idx[0]].b = 0;
    80005cf2:	fa042903          	lw	s2,-96(s0)
    80005cf6:	00290713          	addi	a4,s2,2
    80005cfa:	0712                	slli	a4,a4,0x4
    80005cfc:	0001b797          	auipc	a5,0x1b
    80005d00:	dc478793          	addi	a5,a5,-572 # 80020ac0 <disk>
    80005d04:	97ba                	add	a5,a5,a4
    80005d06:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80005d0a:	0001b997          	auipc	s3,0x1b
    80005d0e:	db698993          	addi	s3,s3,-586 # 80020ac0 <disk>
    80005d12:	00491713          	slli	a4,s2,0x4
    80005d16:	0009b783          	ld	a5,0(s3)
    80005d1a:	97ba                	add	a5,a5,a4
    80005d1c:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80005d20:	854a                	mv	a0,s2
    80005d22:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    80005d26:	bcdff0ef          	jal	800058f2 <free_desc>
    if (flag & VRING_DESC_F_NEXT)
    80005d2a:	8885                	andi	s1,s1,1
    80005d2c:	f0fd                	bnez	s1,80005d12 <virtio_disk_rw+0x1f0>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80005d2e:	0001b517          	auipc	a0,0x1b
    80005d32:	eba50513          	addi	a0,a0,-326 # 80020be8 <disk+0x128>
    80005d36:	f8bfa0ef          	jal	80000cc0 <release>
}
    80005d3a:	60e6                	ld	ra,88(sp)
    80005d3c:	6446                	ld	s0,80(sp)
    80005d3e:	64a6                	ld	s1,72(sp)
    80005d40:	6906                	ld	s2,64(sp)
    80005d42:	79e2                	ld	s3,56(sp)
    80005d44:	7a42                	ld	s4,48(sp)
    80005d46:	7aa2                	ld	s5,40(sp)
    80005d48:	7b02                	ld	s6,32(sp)
    80005d4a:	6be2                	ld	s7,24(sp)
    80005d4c:	6c42                	ld	s8,16(sp)
    80005d4e:	6125                	addi	sp,sp,96
    80005d50:	8082                	ret

0000000080005d52 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80005d52:	1101                	addi	sp,sp,-32
    80005d54:	ec06                	sd	ra,24(sp)
    80005d56:	e822                	sd	s0,16(sp)
    80005d58:	e426                	sd	s1,8(sp)
    80005d5a:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80005d5c:	0001b497          	auipc	s1,0x1b
    80005d60:	d6448493          	addi	s1,s1,-668 # 80020ac0 <disk>
    80005d64:	0001b517          	auipc	a0,0x1b
    80005d68:	e8450513          	addi	a0,a0,-380 # 80020be8 <disk+0x128>
    80005d6c:	ed1fa0ef          	jal	80000c3c <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80005d70:	100017b7          	lui	a5,0x10001
    80005d74:	53bc                	lw	a5,96(a5)
    80005d76:	8b8d                	andi	a5,a5,3
    80005d78:	10001737          	lui	a4,0x10001
    80005d7c:	d37c                	sw	a5,100(a4)
    80005d7e:	0ff0000f          	fence
  io_fence();

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while (disk.used_idx != disk.used->idx) {
    80005d82:	689c                	ld	a5,16(s1)
    80005d84:	0204d703          	lhu	a4,32(s1)
    80005d88:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    80005d8c:	04f70663          	beq	a4,a5,80005dd8 <virtio_disk_intr+0x86>
    80005d90:	0ff0000f          	fence
    io_fence();
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80005d94:	6898                	ld	a4,16(s1)
    80005d96:	0204d783          	lhu	a5,32(s1)
    80005d9a:	8b9d                	andi	a5,a5,7
    80005d9c:	078e                	slli	a5,a5,0x3
    80005d9e:	97ba                	add	a5,a5,a4
    80005da0:	43dc                	lw	a5,4(a5)

    if (disk.info[id].status != 0)
    80005da2:	00278713          	addi	a4,a5,2
    80005da6:	0712                	slli	a4,a4,0x4
    80005da8:	9726                	add	a4,a4,s1
    80005daa:	01074703          	lbu	a4,16(a4) # 10001010 <_entry-0x6fffeff0>
    80005dae:	e321                	bnez	a4,80005dee <virtio_disk_intr+0x9c>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    80005db0:	0789                	addi	a5,a5,2
    80005db2:	0792                	slli	a5,a5,0x4
    80005db4:	97a6                	add	a5,a5,s1
    80005db6:	6788                	ld	a0,8(a5)
    b->disk = 0; // disk is done with buf
    80005db8:	00052223          	sw	zero,4(a0)
    wakeup(b);
    80005dbc:	b5efc0ef          	jal	8000211a <wakeup>

    disk.used_idx += 1;
    80005dc0:	0204d783          	lhu	a5,32(s1)
    80005dc4:	2785                	addiw	a5,a5,1
    80005dc6:	17c2                	slli	a5,a5,0x30
    80005dc8:	93c1                	srli	a5,a5,0x30
    80005dca:	02f49023          	sh	a5,32(s1)
  while (disk.used_idx != disk.used->idx) {
    80005dce:	6898                	ld	a4,16(s1)
    80005dd0:	00275703          	lhu	a4,2(a4)
    80005dd4:	faf71ee3          	bne	a4,a5,80005d90 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    80005dd8:	0001b517          	auipc	a0,0x1b
    80005ddc:	e1050513          	addi	a0,a0,-496 # 80020be8 <disk+0x128>
    80005de0:	ee1fa0ef          	jal	80000cc0 <release>
}
    80005de4:	60e2                	ld	ra,24(sp)
    80005de6:	6442                	ld	s0,16(sp)
    80005de8:	64a2                	ld	s1,8(sp)
    80005dea:	6105                	addi	sp,sp,32
    80005dec:	8082                	ret
      panic("virtio_disk_intr status");
    80005dee:	00002517          	auipc	a0,0x2
    80005df2:	96a50513          	addi	a0,a0,-1686 # 80007758 <etext+0x758>
    80005df6:	a53fa0ef          	jal	80000848 <panic>
	...

0000000080006000 <_trampoline>:
    80006000:	14051073          	csrw	sscratch,a0
    80006004:	02000537          	lui	a0,0x2000
    80006008:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    8000600a:	0536                	slli	a0,a0,0xd
    8000600c:	02153423          	sd	ra,40(a0)
    80006010:	02253823          	sd	sp,48(a0)
    80006014:	02353c23          	sd	gp,56(a0)
    80006018:	04453023          	sd	tp,64(a0)
    8000601c:	04553423          	sd	t0,72(a0)
    80006020:	04653823          	sd	t1,80(a0)
    80006024:	04753c23          	sd	t2,88(a0)
    80006028:	f120                	sd	s0,96(a0)
    8000602a:	f524                	sd	s1,104(a0)
    8000602c:	fd2c                	sd	a1,120(a0)
    8000602e:	e150                	sd	a2,128(a0)
    80006030:	e554                	sd	a3,136(a0)
    80006032:	e958                	sd	a4,144(a0)
    80006034:	ed5c                	sd	a5,152(a0)
    80006036:	0b053023          	sd	a6,160(a0)
    8000603a:	0b153423          	sd	a7,168(a0)
    8000603e:	0b253823          	sd	s2,176(a0)
    80006042:	0b353c23          	sd	s3,184(a0)
    80006046:	0d453023          	sd	s4,192(a0)
    8000604a:	0d553423          	sd	s5,200(a0)
    8000604e:	0d653823          	sd	s6,208(a0)
    80006052:	0d753c23          	sd	s7,216(a0)
    80006056:	0f853023          	sd	s8,224(a0)
    8000605a:	0f953423          	sd	s9,232(a0)
    8000605e:	0fa53823          	sd	s10,240(a0)
    80006062:	0fb53c23          	sd	s11,248(a0)
    80006066:	11c53023          	sd	t3,256(a0)
    8000606a:	11d53423          	sd	t4,264(a0)
    8000606e:	11e53823          	sd	t5,272(a0)
    80006072:	11f53c23          	sd	t6,280(a0)
    80006076:	140022f3          	csrr	t0,sscratch
    8000607a:	06553823          	sd	t0,112(a0)
    8000607e:	00853103          	ld	sp,8(a0)
    80006082:	02053203          	ld	tp,32(a0)
    80006086:	01053283          	ld	t0,16(a0)
    8000608a:	00053303          	ld	t1,0(a0)
    8000608e:	12000073          	sfence.vma
    80006092:	18031073          	csrw	satp,t1
    80006096:	12000073          	sfence.vma
    8000609a:	9282                	jalr	t0

000000008000609c <userret>:
    8000609c:	0000100f          	fence.i
    800060a0:	12000073          	sfence.vma
    800060a4:	18051073          	csrw	satp,a0
    800060a8:	12000073          	sfence.vma
    800060ac:	02000537          	lui	a0,0x2000
    800060b0:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    800060b2:	0536                	slli	a0,a0,0xd
    800060b4:	02853083          	ld	ra,40(a0)
    800060b8:	03053103          	ld	sp,48(a0)
    800060bc:	03853183          	ld	gp,56(a0)
    800060c0:	04053203          	ld	tp,64(a0)
    800060c4:	04853283          	ld	t0,72(a0)
    800060c8:	05053303          	ld	t1,80(a0)
    800060cc:	05853383          	ld	t2,88(a0)
    800060d0:	7120                	ld	s0,96(a0)
    800060d2:	7524                	ld	s1,104(a0)
    800060d4:	7d2c                	ld	a1,120(a0)
    800060d6:	6150                	ld	a2,128(a0)
    800060d8:	6554                	ld	a3,136(a0)
    800060da:	6958                	ld	a4,144(a0)
    800060dc:	6d5c                	ld	a5,152(a0)
    800060de:	0a053803          	ld	a6,160(a0)
    800060e2:	0a853883          	ld	a7,168(a0)
    800060e6:	0b053903          	ld	s2,176(a0)
    800060ea:	0b853983          	ld	s3,184(a0)
    800060ee:	0c053a03          	ld	s4,192(a0)
    800060f2:	0c853a83          	ld	s5,200(a0)
    800060f6:	0d053b03          	ld	s6,208(a0)
    800060fa:	0d853b83          	ld	s7,216(a0)
    800060fe:	0e053c03          	ld	s8,224(a0)
    80006102:	0e853c83          	ld	s9,232(a0)
    80006106:	0f053d03          	ld	s10,240(a0)
    8000610a:	0f853d83          	ld	s11,248(a0)
    8000610e:	10053e03          	ld	t3,256(a0)
    80006112:	10853e83          	ld	t4,264(a0)
    80006116:	11053f03          	ld	t5,272(a0)
    8000611a:	11853f83          	ld	t6,280(a0)
    8000611e:	7928                	ld	a0,112(a0)
    80006120:	10200073          	sret
	...
