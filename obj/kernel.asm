
bin/kernel:     file format elf64-littleriscv


Disassembly of section .text:

ffffffffc0200000 <kern_entry>:
    .globl kern_entry
kern_entry:
    # a0: hartid
    # a1: dtb physical address
    # save hartid and dtb address
    la t0, boot_hartid
ffffffffc0200000:	00009297          	auipc	t0,0x9
ffffffffc0200004:	00028293          	mv	t0,t0
    sd a0, 0(t0)
ffffffffc0200008:	00a2b023          	sd	a0,0(t0) # ffffffffc0209000 <boot_hartid>
    la t0, boot_dtb
ffffffffc020000c:	00009297          	auipc	t0,0x9
ffffffffc0200010:	ffc28293          	addi	t0,t0,-4 # ffffffffc0209008 <boot_dtb>
    sd a1, 0(t0)
ffffffffc0200014:	00b2b023          	sd	a1,0(t0)
    
    # t0 := 三级页表的虚拟地址
    lui     t0, %hi(boot_page_table_sv39)
ffffffffc0200018:	c02082b7          	lui	t0,0xc0208
    # t1 := 0xffffffff40000000 即虚实映射偏移量
    li      t1, 0xffffffffc0000000 - 0x80000000
ffffffffc020001c:	ffd0031b          	addiw	t1,zero,-3
ffffffffc0200020:	037a                	slli	t1,t1,0x1e
    # t0 减去虚实映射偏移量 0xffffffff40000000，变为三级页表的物理地址
    sub     t0, t0, t1
ffffffffc0200022:	406282b3          	sub	t0,t0,t1
    # t0 >>= 12，变为三级页表的物理页号
    srli    t0, t0, 12
ffffffffc0200026:	00c2d293          	srli	t0,t0,0xc

    # t1 := 8 << 60，设置 satp 的 MODE 字段为 Sv39
    li      t1, 8 << 60
ffffffffc020002a:	fff0031b          	addiw	t1,zero,-1
ffffffffc020002e:	137e                	slli	t1,t1,0x3f
    # 将刚才计算出的预设三级页表物理页号附加到 satp 中
    or      t0, t0, t1
ffffffffc0200030:	0062e2b3          	or	t0,t0,t1
    # 将算出的 t0(即新的MODE|页表基址物理页号) 覆盖到 satp 中
    csrw    satp, t0
ffffffffc0200034:	18029073          	csrw	satp,t0
    # 使用 sfence.vma 指令刷新 TLB
    sfence.vma
ffffffffc0200038:	12000073          	sfence.vma
    # 从此，我们给内核搭建出了一个完美的虚拟内存空间！
    #nop # 可能映射的位置有些bug。。插入一个nop
    
    # 我们在虚拟内存空间中：随意将 sp 设置为虚拟地址！
    lui sp, %hi(bootstacktop)
ffffffffc020003c:	c0208137          	lui	sp,0xc0208

    # 我们在虚拟内存空间中：随意跳转到虚拟地址！
    # 跳转到 kern_init
    lui t0, %hi(kern_init)
ffffffffc0200040:	c02002b7          	lui	t0,0xc0200
    addi t0, t0, %lo(kern_init)
ffffffffc0200044:	04a28293          	addi	t0,t0,74 # ffffffffc020004a <kern_init>
    jr t0
ffffffffc0200048:	8282                	jr	t0

ffffffffc020004a <kern_init>:
void grade_backtrace(void);

int kern_init(void)
{
    extern char edata[], end[];
    memset(edata, 0, end - edata);
ffffffffc020004a:	00009517          	auipc	a0,0x9
ffffffffc020004e:	fe650513          	addi	a0,a0,-26 # ffffffffc0209030 <buf>
ffffffffc0200052:	0000d617          	auipc	a2,0xd
ffffffffc0200056:	49a60613          	addi	a2,a2,1178 # ffffffffc020d4ec <end>
{
ffffffffc020005a:	1141                	addi	sp,sp,-16
    memset(edata, 0, end - edata);
ffffffffc020005c:	8e09                	sub	a2,a2,a0
ffffffffc020005e:	4581                	li	a1,0
{
ffffffffc0200060:	e406                	sd	ra,8(sp)
    memset(edata, 0, end - edata);
ffffffffc0200062:	5c9030ef          	jal	ra,ffffffffc0203e2a <memset>
    dtb_init();
ffffffffc0200066:	514000ef          	jal	ra,ffffffffc020057a <dtb_init>
    cons_init(); // init the console
ffffffffc020006a:	49e000ef          	jal	ra,ffffffffc0200508 <cons_init>

    const char *message = "(THU.CST) os is loading ...";
    cprintf("%s\n\n", message);
ffffffffc020006e:	00004597          	auipc	a1,0x4
ffffffffc0200072:	e0a58593          	addi	a1,a1,-502 # ffffffffc0203e78 <etext>
ffffffffc0200076:	00004517          	auipc	a0,0x4
ffffffffc020007a:	e2250513          	addi	a0,a0,-478 # ffffffffc0203e98 <etext+0x20>
ffffffffc020007e:	116000ef          	jal	ra,ffffffffc0200194 <cprintf>

    print_kerninfo();
ffffffffc0200082:	15a000ef          	jal	ra,ffffffffc02001dc <print_kerninfo>

    // grade_backtrace();

    pmm_init(); // init physical memory management
ffffffffc0200086:	08c020ef          	jal	ra,ffffffffc0202112 <pmm_init>

    pic_init(); // init interrupt controller
ffffffffc020008a:	0ad000ef          	jal	ra,ffffffffc0200936 <pic_init>
    idt_init(); // init interrupt descriptor table
ffffffffc020008e:	0ab000ef          	jal	ra,ffffffffc0200938 <idt_init>

    vmm_init();  // init virtual memory management
ffffffffc0200092:	5f5020ef          	jal	ra,ffffffffc0202e86 <vmm_init>
    proc_init(); // init process table
ffffffffc0200096:	574030ef          	jal	ra,ffffffffc020360a <proc_init>

    clock_init();  // init clock interrupt
ffffffffc020009a:	41c000ef          	jal	ra,ffffffffc02004b6 <clock_init>
    intr_enable(); // enable irq interrupt
ffffffffc020009e:	08d000ef          	jal	ra,ffffffffc020092a <intr_enable>

    cpu_idle(); // run idle process
ffffffffc02000a2:	796030ef          	jal	ra,ffffffffc0203838 <cpu_idle>

ffffffffc02000a6 <readline>:
 * The readline() function returns the text of the line read. If some errors
 * are happened, NULL is returned. The return value is a global variable,
 * thus it should be copied before it is used.
 * */
char *
readline(const char *prompt) {
ffffffffc02000a6:	715d                	addi	sp,sp,-80
ffffffffc02000a8:	e486                	sd	ra,72(sp)
ffffffffc02000aa:	e0a6                	sd	s1,64(sp)
ffffffffc02000ac:	fc4a                	sd	s2,56(sp)
ffffffffc02000ae:	f84e                	sd	s3,48(sp)
ffffffffc02000b0:	f452                	sd	s4,40(sp)
ffffffffc02000b2:	f056                	sd	s5,32(sp)
ffffffffc02000b4:	ec5a                	sd	s6,24(sp)
ffffffffc02000b6:	e85e                	sd	s7,16(sp)
    if (prompt != NULL) {
ffffffffc02000b8:	c901                	beqz	a0,ffffffffc02000c8 <readline+0x22>
ffffffffc02000ba:	85aa                	mv	a1,a0
        cprintf("%s", prompt);
ffffffffc02000bc:	00004517          	auipc	a0,0x4
ffffffffc02000c0:	de450513          	addi	a0,a0,-540 # ffffffffc0203ea0 <etext+0x28>
ffffffffc02000c4:	0d0000ef          	jal	ra,ffffffffc0200194 <cprintf>
readline(const char *prompt) {
ffffffffc02000c8:	4481                	li	s1,0
    while (1) {
        c = getchar();
        if (c < 0) {
            return NULL;
        }
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc02000ca:	497d                	li	s2,31
            cputchar(c);
            buf[i ++] = c;
        }
        else if (c == '\b' && i > 0) {
ffffffffc02000cc:	49a1                	li	s3,8
            cputchar(c);
            i --;
        }
        else if (c == '\n' || c == '\r') {
ffffffffc02000ce:	4aa9                	li	s5,10
ffffffffc02000d0:	4b35                	li	s6,13
            buf[i ++] = c;
ffffffffc02000d2:	00009b97          	auipc	s7,0x9
ffffffffc02000d6:	f5eb8b93          	addi	s7,s7,-162 # ffffffffc0209030 <buf>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc02000da:	3fe00a13          	li	s4,1022
        c = getchar();
ffffffffc02000de:	0ee000ef          	jal	ra,ffffffffc02001cc <getchar>
        if (c < 0) {
ffffffffc02000e2:	00054a63          	bltz	a0,ffffffffc02000f6 <readline+0x50>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc02000e6:	00a95a63          	bge	s2,a0,ffffffffc02000fa <readline+0x54>
ffffffffc02000ea:	029a5263          	bge	s4,s1,ffffffffc020010e <readline+0x68>
        c = getchar();
ffffffffc02000ee:	0de000ef          	jal	ra,ffffffffc02001cc <getchar>
        if (c < 0) {
ffffffffc02000f2:	fe055ae3          	bgez	a0,ffffffffc02000e6 <readline+0x40>
            return NULL;
ffffffffc02000f6:	4501                	li	a0,0
ffffffffc02000f8:	a091                	j	ffffffffc020013c <readline+0x96>
        else if (c == '\b' && i > 0) {
ffffffffc02000fa:	03351463          	bne	a0,s3,ffffffffc0200122 <readline+0x7c>
ffffffffc02000fe:	e8a9                	bnez	s1,ffffffffc0200150 <readline+0xaa>
        c = getchar();
ffffffffc0200100:	0cc000ef          	jal	ra,ffffffffc02001cc <getchar>
        if (c < 0) {
ffffffffc0200104:	fe0549e3          	bltz	a0,ffffffffc02000f6 <readline+0x50>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc0200108:	fea959e3          	bge	s2,a0,ffffffffc02000fa <readline+0x54>
ffffffffc020010c:	4481                	li	s1,0
            cputchar(c);
ffffffffc020010e:	e42a                	sd	a0,8(sp)
ffffffffc0200110:	0ba000ef          	jal	ra,ffffffffc02001ca <cputchar>
            buf[i ++] = c;
ffffffffc0200114:	6522                	ld	a0,8(sp)
ffffffffc0200116:	009b87b3          	add	a5,s7,s1
ffffffffc020011a:	2485                	addiw	s1,s1,1
ffffffffc020011c:	00a78023          	sb	a0,0(a5)
ffffffffc0200120:	bf7d                	j	ffffffffc02000de <readline+0x38>
        else if (c == '\n' || c == '\r') {
ffffffffc0200122:	01550463          	beq	a0,s5,ffffffffc020012a <readline+0x84>
ffffffffc0200126:	fb651ce3          	bne	a0,s6,ffffffffc02000de <readline+0x38>
            cputchar(c);
ffffffffc020012a:	0a0000ef          	jal	ra,ffffffffc02001ca <cputchar>
            buf[i] = '\0';
ffffffffc020012e:	00009517          	auipc	a0,0x9
ffffffffc0200132:	f0250513          	addi	a0,a0,-254 # ffffffffc0209030 <buf>
ffffffffc0200136:	94aa                	add	s1,s1,a0
ffffffffc0200138:	00048023          	sb	zero,0(s1)
            return buf;
        }
    }
}
ffffffffc020013c:	60a6                	ld	ra,72(sp)
ffffffffc020013e:	6486                	ld	s1,64(sp)
ffffffffc0200140:	7962                	ld	s2,56(sp)
ffffffffc0200142:	79c2                	ld	s3,48(sp)
ffffffffc0200144:	7a22                	ld	s4,40(sp)
ffffffffc0200146:	7a82                	ld	s5,32(sp)
ffffffffc0200148:	6b62                	ld	s6,24(sp)
ffffffffc020014a:	6bc2                	ld	s7,16(sp)
ffffffffc020014c:	6161                	addi	sp,sp,80
ffffffffc020014e:	8082                	ret
            cputchar(c);
ffffffffc0200150:	4521                	li	a0,8
ffffffffc0200152:	078000ef          	jal	ra,ffffffffc02001ca <cputchar>
            i --;
ffffffffc0200156:	34fd                	addiw	s1,s1,-1
ffffffffc0200158:	b759                	j	ffffffffc02000de <readline+0x38>

ffffffffc020015a <cputch>:
 * cputch - writes a single character @c to stdout, and it will
 * increace the value of counter pointed by @cnt.
 * */
static void
cputch(int c, int *cnt)
{
ffffffffc020015a:	1141                	addi	sp,sp,-16
ffffffffc020015c:	e022                	sd	s0,0(sp)
ffffffffc020015e:	e406                	sd	ra,8(sp)
ffffffffc0200160:	842e                	mv	s0,a1
    cons_putc(c);
ffffffffc0200162:	3a8000ef          	jal	ra,ffffffffc020050a <cons_putc>
    (*cnt)++;
ffffffffc0200166:	401c                	lw	a5,0(s0)
}
ffffffffc0200168:	60a2                	ld	ra,8(sp)
    (*cnt)++;
ffffffffc020016a:	2785                	addiw	a5,a5,1
ffffffffc020016c:	c01c                	sw	a5,0(s0)
}
ffffffffc020016e:	6402                	ld	s0,0(sp)
ffffffffc0200170:	0141                	addi	sp,sp,16
ffffffffc0200172:	8082                	ret

ffffffffc0200174 <vcprintf>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want cprintf() instead.
 * */
int vcprintf(const char *fmt, va_list ap)
{
ffffffffc0200174:	1101                	addi	sp,sp,-32
ffffffffc0200176:	862a                	mv	a2,a0
ffffffffc0200178:	86ae                	mv	a3,a1
    int cnt = 0;
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc020017a:	00000517          	auipc	a0,0x0
ffffffffc020017e:	fe050513          	addi	a0,a0,-32 # ffffffffc020015a <cputch>
ffffffffc0200182:	006c                	addi	a1,sp,12
{
ffffffffc0200184:	ec06                	sd	ra,24(sp)
    int cnt = 0;
ffffffffc0200186:	c602                	sw	zero,12(sp)
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc0200188:	07f030ef          	jal	ra,ffffffffc0203a06 <vprintfmt>
    return cnt;
}
ffffffffc020018c:	60e2                	ld	ra,24(sp)
ffffffffc020018e:	4532                	lw	a0,12(sp)
ffffffffc0200190:	6105                	addi	sp,sp,32
ffffffffc0200192:	8082                	ret

ffffffffc0200194 <cprintf>:
 *
 * The return value is the number of characters which would be
 * written to stdout.
 * */
int cprintf(const char *fmt, ...)
{
ffffffffc0200194:	711d                	addi	sp,sp,-96
    va_list ap;
    int cnt;
    va_start(ap, fmt);
ffffffffc0200196:	02810313          	addi	t1,sp,40 # ffffffffc0208028 <boot_page_table_sv39+0x28>
{
ffffffffc020019a:	8e2a                	mv	t3,a0
ffffffffc020019c:	f42e                	sd	a1,40(sp)
ffffffffc020019e:	f832                	sd	a2,48(sp)
ffffffffc02001a0:	fc36                	sd	a3,56(sp)
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc02001a2:	00000517          	auipc	a0,0x0
ffffffffc02001a6:	fb850513          	addi	a0,a0,-72 # ffffffffc020015a <cputch>
ffffffffc02001aa:	004c                	addi	a1,sp,4
ffffffffc02001ac:	869a                	mv	a3,t1
ffffffffc02001ae:	8672                	mv	a2,t3
{
ffffffffc02001b0:	ec06                	sd	ra,24(sp)
ffffffffc02001b2:	e0ba                	sd	a4,64(sp)
ffffffffc02001b4:	e4be                	sd	a5,72(sp)
ffffffffc02001b6:	e8c2                	sd	a6,80(sp)
ffffffffc02001b8:	ecc6                	sd	a7,88(sp)
    va_start(ap, fmt);
ffffffffc02001ba:	e41a                	sd	t1,8(sp)
    int cnt = 0;
ffffffffc02001bc:	c202                	sw	zero,4(sp)
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc02001be:	049030ef          	jal	ra,ffffffffc0203a06 <vprintfmt>
    cnt = vcprintf(fmt, ap);
    va_end(ap);
    return cnt;
}
ffffffffc02001c2:	60e2                	ld	ra,24(sp)
ffffffffc02001c4:	4512                	lw	a0,4(sp)
ffffffffc02001c6:	6125                	addi	sp,sp,96
ffffffffc02001c8:	8082                	ret

ffffffffc02001ca <cputchar>:

/* cputchar - writes a single character to stdout */
void cputchar(int c)
{
    cons_putc(c);
ffffffffc02001ca:	a681                	j	ffffffffc020050a <cons_putc>

ffffffffc02001cc <getchar>:
}

/* getchar - reads a single non-zero character from stdin */
int getchar(void)
{
ffffffffc02001cc:	1141                	addi	sp,sp,-16
ffffffffc02001ce:	e406                	sd	ra,8(sp)
    int c;
    while ((c = cons_getc()) == 0)
ffffffffc02001d0:	36e000ef          	jal	ra,ffffffffc020053e <cons_getc>
ffffffffc02001d4:	dd75                	beqz	a0,ffffffffc02001d0 <getchar+0x4>
        /* do nothing */;
    return c;
}
ffffffffc02001d6:	60a2                	ld	ra,8(sp)
ffffffffc02001d8:	0141                	addi	sp,sp,16
ffffffffc02001da:	8082                	ret

ffffffffc02001dc <print_kerninfo>:
 * print_kerninfo - print the information about kernel, including the location
 * of kernel entry, the start addresses of data and text segements, the start
 * address of free memory and how many memory that kernel has used.
 * */
void print_kerninfo(void)
{
ffffffffc02001dc:	1141                	addi	sp,sp,-16
    extern char etext[], edata[], end[], kern_init[];
    cprintf("Special kernel symbols:\n");
ffffffffc02001de:	00004517          	auipc	a0,0x4
ffffffffc02001e2:	cca50513          	addi	a0,a0,-822 # ffffffffc0203ea8 <etext+0x30>
{
ffffffffc02001e6:	e406                	sd	ra,8(sp)
    cprintf("Special kernel symbols:\n");
ffffffffc02001e8:	fadff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  entry  0x%08x (virtual)\n", kern_init);
ffffffffc02001ec:	00000597          	auipc	a1,0x0
ffffffffc02001f0:	e5e58593          	addi	a1,a1,-418 # ffffffffc020004a <kern_init>
ffffffffc02001f4:	00004517          	auipc	a0,0x4
ffffffffc02001f8:	cd450513          	addi	a0,a0,-812 # ffffffffc0203ec8 <etext+0x50>
ffffffffc02001fc:	f99ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  etext  0x%08x (virtual)\n", etext);
ffffffffc0200200:	00004597          	auipc	a1,0x4
ffffffffc0200204:	c7858593          	addi	a1,a1,-904 # ffffffffc0203e78 <etext>
ffffffffc0200208:	00004517          	auipc	a0,0x4
ffffffffc020020c:	ce050513          	addi	a0,a0,-800 # ffffffffc0203ee8 <etext+0x70>
ffffffffc0200210:	f85ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  edata  0x%08x (virtual)\n", edata);
ffffffffc0200214:	00009597          	auipc	a1,0x9
ffffffffc0200218:	e1c58593          	addi	a1,a1,-484 # ffffffffc0209030 <buf>
ffffffffc020021c:	00004517          	auipc	a0,0x4
ffffffffc0200220:	cec50513          	addi	a0,a0,-788 # ffffffffc0203f08 <etext+0x90>
ffffffffc0200224:	f71ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  end    0x%08x (virtual)\n", end);
ffffffffc0200228:	0000d597          	auipc	a1,0xd
ffffffffc020022c:	2c458593          	addi	a1,a1,708 # ffffffffc020d4ec <end>
ffffffffc0200230:	00004517          	auipc	a0,0x4
ffffffffc0200234:	cf850513          	addi	a0,a0,-776 # ffffffffc0203f28 <etext+0xb0>
ffffffffc0200238:	f5dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("Kernel executable memory footprint: %dKB\n",
            (end - kern_init + 1023) / 1024);
ffffffffc020023c:	0000d597          	auipc	a1,0xd
ffffffffc0200240:	6af58593          	addi	a1,a1,1711 # ffffffffc020d8eb <end+0x3ff>
ffffffffc0200244:	00000797          	auipc	a5,0x0
ffffffffc0200248:	e0678793          	addi	a5,a5,-506 # ffffffffc020004a <kern_init>
ffffffffc020024c:	40f587b3          	sub	a5,a1,a5
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc0200250:	43f7d593          	srai	a1,a5,0x3f
}
ffffffffc0200254:	60a2                	ld	ra,8(sp)
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc0200256:	3ff5f593          	andi	a1,a1,1023
ffffffffc020025a:	95be                	add	a1,a1,a5
ffffffffc020025c:	85a9                	srai	a1,a1,0xa
ffffffffc020025e:	00004517          	auipc	a0,0x4
ffffffffc0200262:	cea50513          	addi	a0,a0,-790 # ffffffffc0203f48 <etext+0xd0>
}
ffffffffc0200266:	0141                	addi	sp,sp,16
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc0200268:	b735                	j	ffffffffc0200194 <cprintf>

ffffffffc020026a <print_stackframe>:
 * jumping
 * to the kernel entry, the value of ebp has been set to zero, that's the
 * boundary.
 * */
void print_stackframe(void)
{
ffffffffc020026a:	1141                	addi	sp,sp,-16
    panic("Not Implemented!");
ffffffffc020026c:	00004617          	auipc	a2,0x4
ffffffffc0200270:	d0c60613          	addi	a2,a2,-756 # ffffffffc0203f78 <etext+0x100>
ffffffffc0200274:	04900593          	li	a1,73
ffffffffc0200278:	00004517          	auipc	a0,0x4
ffffffffc020027c:	d1850513          	addi	a0,a0,-744 # ffffffffc0203f90 <etext+0x118>
{
ffffffffc0200280:	e406                	sd	ra,8(sp)
    panic("Not Implemented!");
ffffffffc0200282:	1d8000ef          	jal	ra,ffffffffc020045a <__panic>

ffffffffc0200286 <mon_help>:
    }
}

/* mon_help - print the information about mon_* functions */
int
mon_help(int argc, char **argv, struct trapframe *tf) {
ffffffffc0200286:	1141                	addi	sp,sp,-16
    int i;
    for (i = 0; i < NCOMMANDS; i ++) {
        cprintf("%s - %s\n", commands[i].name, commands[i].desc);
ffffffffc0200288:	00004617          	auipc	a2,0x4
ffffffffc020028c:	d2060613          	addi	a2,a2,-736 # ffffffffc0203fa8 <etext+0x130>
ffffffffc0200290:	00004597          	auipc	a1,0x4
ffffffffc0200294:	d3858593          	addi	a1,a1,-712 # ffffffffc0203fc8 <etext+0x150>
ffffffffc0200298:	00004517          	auipc	a0,0x4
ffffffffc020029c:	d3850513          	addi	a0,a0,-712 # ffffffffc0203fd0 <etext+0x158>
mon_help(int argc, char **argv, struct trapframe *tf) {
ffffffffc02002a0:	e406                	sd	ra,8(sp)
        cprintf("%s - %s\n", commands[i].name, commands[i].desc);
ffffffffc02002a2:	ef3ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc02002a6:	00004617          	auipc	a2,0x4
ffffffffc02002aa:	d3a60613          	addi	a2,a2,-710 # ffffffffc0203fe0 <etext+0x168>
ffffffffc02002ae:	00004597          	auipc	a1,0x4
ffffffffc02002b2:	d5a58593          	addi	a1,a1,-678 # ffffffffc0204008 <etext+0x190>
ffffffffc02002b6:	00004517          	auipc	a0,0x4
ffffffffc02002ba:	d1a50513          	addi	a0,a0,-742 # ffffffffc0203fd0 <etext+0x158>
ffffffffc02002be:	ed7ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc02002c2:	00004617          	auipc	a2,0x4
ffffffffc02002c6:	d5660613          	addi	a2,a2,-682 # ffffffffc0204018 <etext+0x1a0>
ffffffffc02002ca:	00004597          	auipc	a1,0x4
ffffffffc02002ce:	d6e58593          	addi	a1,a1,-658 # ffffffffc0204038 <etext+0x1c0>
ffffffffc02002d2:	00004517          	auipc	a0,0x4
ffffffffc02002d6:	cfe50513          	addi	a0,a0,-770 # ffffffffc0203fd0 <etext+0x158>
ffffffffc02002da:	ebbff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    }
    return 0;
}
ffffffffc02002de:	60a2                	ld	ra,8(sp)
ffffffffc02002e0:	4501                	li	a0,0
ffffffffc02002e2:	0141                	addi	sp,sp,16
ffffffffc02002e4:	8082                	ret

ffffffffc02002e6 <mon_kerninfo>:
/* *
 * mon_kerninfo - call print_kerninfo in kern/debug/kdebug.c to
 * print the memory occupancy in kernel.
 * */
int
mon_kerninfo(int argc, char **argv, struct trapframe *tf) {
ffffffffc02002e6:	1141                	addi	sp,sp,-16
ffffffffc02002e8:	e406                	sd	ra,8(sp)
    print_kerninfo();
ffffffffc02002ea:	ef3ff0ef          	jal	ra,ffffffffc02001dc <print_kerninfo>
    return 0;
}
ffffffffc02002ee:	60a2                	ld	ra,8(sp)
ffffffffc02002f0:	4501                	li	a0,0
ffffffffc02002f2:	0141                	addi	sp,sp,16
ffffffffc02002f4:	8082                	ret

ffffffffc02002f6 <mon_backtrace>:
/* *
 * mon_backtrace - call print_stackframe in kern/debug/kdebug.c to
 * print a backtrace of the stack.
 * */
int
mon_backtrace(int argc, char **argv, struct trapframe *tf) {
ffffffffc02002f6:	1141                	addi	sp,sp,-16
ffffffffc02002f8:	e406                	sd	ra,8(sp)
    print_stackframe();
ffffffffc02002fa:	f71ff0ef          	jal	ra,ffffffffc020026a <print_stackframe>
    return 0;
}
ffffffffc02002fe:	60a2                	ld	ra,8(sp)
ffffffffc0200300:	4501                	li	a0,0
ffffffffc0200302:	0141                	addi	sp,sp,16
ffffffffc0200304:	8082                	ret

ffffffffc0200306 <kmonitor>:
kmonitor(struct trapframe *tf) {
ffffffffc0200306:	7115                	addi	sp,sp,-224
ffffffffc0200308:	ed5e                	sd	s7,152(sp)
ffffffffc020030a:	8baa                	mv	s7,a0
    cprintf("Welcome to the kernel debug monitor!!\n");
ffffffffc020030c:	00004517          	auipc	a0,0x4
ffffffffc0200310:	d3c50513          	addi	a0,a0,-708 # ffffffffc0204048 <etext+0x1d0>
kmonitor(struct trapframe *tf) {
ffffffffc0200314:	ed86                	sd	ra,216(sp)
ffffffffc0200316:	e9a2                	sd	s0,208(sp)
ffffffffc0200318:	e5a6                	sd	s1,200(sp)
ffffffffc020031a:	e1ca                	sd	s2,192(sp)
ffffffffc020031c:	fd4e                	sd	s3,184(sp)
ffffffffc020031e:	f952                	sd	s4,176(sp)
ffffffffc0200320:	f556                	sd	s5,168(sp)
ffffffffc0200322:	f15a                	sd	s6,160(sp)
ffffffffc0200324:	e962                	sd	s8,144(sp)
ffffffffc0200326:	e566                	sd	s9,136(sp)
ffffffffc0200328:	e16a                	sd	s10,128(sp)
    cprintf("Welcome to the kernel debug monitor!!\n");
ffffffffc020032a:	e6bff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("Type 'help' for a list of commands.\n");
ffffffffc020032e:	00004517          	auipc	a0,0x4
ffffffffc0200332:	d4250513          	addi	a0,a0,-702 # ffffffffc0204070 <etext+0x1f8>
ffffffffc0200336:	e5fff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    if (tf != NULL) {
ffffffffc020033a:	000b8563          	beqz	s7,ffffffffc0200344 <kmonitor+0x3e>
        print_trapframe(tf);
ffffffffc020033e:	855e                	mv	a0,s7
ffffffffc0200340:	7d8000ef          	jal	ra,ffffffffc0200b18 <print_trapframe>
#endif
}

static inline void sbi_shutdown(void)
{
	SBI_CALL_0(SBI_SHUTDOWN);
ffffffffc0200344:	4501                	li	a0,0
ffffffffc0200346:	4581                	li	a1,0
ffffffffc0200348:	4601                	li	a2,0
ffffffffc020034a:	48a1                	li	a7,8
ffffffffc020034c:	00000073          	ecall
ffffffffc0200350:	00004c17          	auipc	s8,0x4
ffffffffc0200354:	d90c0c13          	addi	s8,s8,-624 # ffffffffc02040e0 <commands>
        if ((buf = readline("K> ")) != NULL) {
ffffffffc0200358:	00004917          	auipc	s2,0x4
ffffffffc020035c:	d4090913          	addi	s2,s2,-704 # ffffffffc0204098 <etext+0x220>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL) {
ffffffffc0200360:	00004497          	auipc	s1,0x4
ffffffffc0200364:	d4048493          	addi	s1,s1,-704 # ffffffffc02040a0 <etext+0x228>
        if (argc == MAXARGS - 1) {
ffffffffc0200368:	49bd                	li	s3,15
            cprintf("Too many arguments (max %d).\n", MAXARGS);
ffffffffc020036a:	00004b17          	auipc	s6,0x4
ffffffffc020036e:	d3eb0b13          	addi	s6,s6,-706 # ffffffffc02040a8 <etext+0x230>
        argv[argc ++] = buf;
ffffffffc0200372:	00004a17          	auipc	s4,0x4
ffffffffc0200376:	c56a0a13          	addi	s4,s4,-938 # ffffffffc0203fc8 <etext+0x150>
    for (i = 0; i < NCOMMANDS; i ++) {
ffffffffc020037a:	4a8d                	li	s5,3
        if ((buf = readline("K> ")) != NULL) {
ffffffffc020037c:	854a                	mv	a0,s2
ffffffffc020037e:	d29ff0ef          	jal	ra,ffffffffc02000a6 <readline>
ffffffffc0200382:	842a                	mv	s0,a0
ffffffffc0200384:	dd65                	beqz	a0,ffffffffc020037c <kmonitor+0x76>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL) {
ffffffffc0200386:	00054583          	lbu	a1,0(a0)
    int argc = 0;
ffffffffc020038a:	4c81                	li	s9,0
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL) {
ffffffffc020038c:	e1bd                	bnez	a1,ffffffffc02003f2 <kmonitor+0xec>
    if (argc == 0) {
ffffffffc020038e:	fe0c87e3          	beqz	s9,ffffffffc020037c <kmonitor+0x76>
        if (strcmp(commands[i].name, argv[0]) == 0) {
ffffffffc0200392:	6582                	ld	a1,0(sp)
ffffffffc0200394:	00004d17          	auipc	s10,0x4
ffffffffc0200398:	d4cd0d13          	addi	s10,s10,-692 # ffffffffc02040e0 <commands>
        argv[argc ++] = buf;
ffffffffc020039c:	8552                	mv	a0,s4
    for (i = 0; i < NCOMMANDS; i ++) {
ffffffffc020039e:	4401                	li	s0,0
ffffffffc02003a0:	0d61                	addi	s10,s10,24
        if (strcmp(commands[i].name, argv[0]) == 0) {
ffffffffc02003a2:	22f030ef          	jal	ra,ffffffffc0203dd0 <strcmp>
ffffffffc02003a6:	c919                	beqz	a0,ffffffffc02003bc <kmonitor+0xb6>
    for (i = 0; i < NCOMMANDS; i ++) {
ffffffffc02003a8:	2405                	addiw	s0,s0,1
ffffffffc02003aa:	0b540063          	beq	s0,s5,ffffffffc020044a <kmonitor+0x144>
        if (strcmp(commands[i].name, argv[0]) == 0) {
ffffffffc02003ae:	000d3503          	ld	a0,0(s10)
ffffffffc02003b2:	6582                	ld	a1,0(sp)
    for (i = 0; i < NCOMMANDS; i ++) {
ffffffffc02003b4:	0d61                	addi	s10,s10,24
        if (strcmp(commands[i].name, argv[0]) == 0) {
ffffffffc02003b6:	21b030ef          	jal	ra,ffffffffc0203dd0 <strcmp>
ffffffffc02003ba:	f57d                	bnez	a0,ffffffffc02003a8 <kmonitor+0xa2>
            return commands[i].func(argc - 1, argv + 1, tf);
ffffffffc02003bc:	00141793          	slli	a5,s0,0x1
ffffffffc02003c0:	97a2                	add	a5,a5,s0
ffffffffc02003c2:	078e                	slli	a5,a5,0x3
ffffffffc02003c4:	97e2                	add	a5,a5,s8
ffffffffc02003c6:	6b9c                	ld	a5,16(a5)
ffffffffc02003c8:	865e                	mv	a2,s7
ffffffffc02003ca:	002c                	addi	a1,sp,8
ffffffffc02003cc:	fffc851b          	addiw	a0,s9,-1
ffffffffc02003d0:	9782                	jalr	a5
            if (runcmd(buf, tf) < 0) {
ffffffffc02003d2:	fa0555e3          	bgez	a0,ffffffffc020037c <kmonitor+0x76>
}
ffffffffc02003d6:	60ee                	ld	ra,216(sp)
ffffffffc02003d8:	644e                	ld	s0,208(sp)
ffffffffc02003da:	64ae                	ld	s1,200(sp)
ffffffffc02003dc:	690e                	ld	s2,192(sp)
ffffffffc02003de:	79ea                	ld	s3,184(sp)
ffffffffc02003e0:	7a4a                	ld	s4,176(sp)
ffffffffc02003e2:	7aaa                	ld	s5,168(sp)
ffffffffc02003e4:	7b0a                	ld	s6,160(sp)
ffffffffc02003e6:	6bea                	ld	s7,152(sp)
ffffffffc02003e8:	6c4a                	ld	s8,144(sp)
ffffffffc02003ea:	6caa                	ld	s9,136(sp)
ffffffffc02003ec:	6d0a                	ld	s10,128(sp)
ffffffffc02003ee:	612d                	addi	sp,sp,224
ffffffffc02003f0:	8082                	ret
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL) {
ffffffffc02003f2:	8526                	mv	a0,s1
ffffffffc02003f4:	221030ef          	jal	ra,ffffffffc0203e14 <strchr>
ffffffffc02003f8:	c901                	beqz	a0,ffffffffc0200408 <kmonitor+0x102>
ffffffffc02003fa:	00144583          	lbu	a1,1(s0)
            *buf ++ = '\0';
ffffffffc02003fe:	00040023          	sb	zero,0(s0)
ffffffffc0200402:	0405                	addi	s0,s0,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL) {
ffffffffc0200404:	d5c9                	beqz	a1,ffffffffc020038e <kmonitor+0x88>
ffffffffc0200406:	b7f5                	j	ffffffffc02003f2 <kmonitor+0xec>
        if (*buf == '\0') {
ffffffffc0200408:	00044783          	lbu	a5,0(s0)
ffffffffc020040c:	d3c9                	beqz	a5,ffffffffc020038e <kmonitor+0x88>
        if (argc == MAXARGS - 1) {
ffffffffc020040e:	033c8963          	beq	s9,s3,ffffffffc0200440 <kmonitor+0x13a>
        argv[argc ++] = buf;
ffffffffc0200412:	003c9793          	slli	a5,s9,0x3
ffffffffc0200416:	0118                	addi	a4,sp,128
ffffffffc0200418:	97ba                	add	a5,a5,a4
ffffffffc020041a:	f887b023          	sd	s0,-128(a5)
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL) {
ffffffffc020041e:	00044583          	lbu	a1,0(s0)
        argv[argc ++] = buf;
ffffffffc0200422:	2c85                	addiw	s9,s9,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL) {
ffffffffc0200424:	e591                	bnez	a1,ffffffffc0200430 <kmonitor+0x12a>
ffffffffc0200426:	b7b5                	j	ffffffffc0200392 <kmonitor+0x8c>
ffffffffc0200428:	00144583          	lbu	a1,1(s0)
            buf ++;
ffffffffc020042c:	0405                	addi	s0,s0,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL) {
ffffffffc020042e:	d1a5                	beqz	a1,ffffffffc020038e <kmonitor+0x88>
ffffffffc0200430:	8526                	mv	a0,s1
ffffffffc0200432:	1e3030ef          	jal	ra,ffffffffc0203e14 <strchr>
ffffffffc0200436:	d96d                	beqz	a0,ffffffffc0200428 <kmonitor+0x122>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL) {
ffffffffc0200438:	00044583          	lbu	a1,0(s0)
ffffffffc020043c:	d9a9                	beqz	a1,ffffffffc020038e <kmonitor+0x88>
ffffffffc020043e:	bf55                	j	ffffffffc02003f2 <kmonitor+0xec>
            cprintf("Too many arguments (max %d).\n", MAXARGS);
ffffffffc0200440:	45c1                	li	a1,16
ffffffffc0200442:	855a                	mv	a0,s6
ffffffffc0200444:	d51ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc0200448:	b7e9                	j	ffffffffc0200412 <kmonitor+0x10c>
    cprintf("Unknown command '%s'\n", argv[0]);
ffffffffc020044a:	6582                	ld	a1,0(sp)
ffffffffc020044c:	00004517          	auipc	a0,0x4
ffffffffc0200450:	c7c50513          	addi	a0,a0,-900 # ffffffffc02040c8 <etext+0x250>
ffffffffc0200454:	d41ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    return 0;
ffffffffc0200458:	b715                	j	ffffffffc020037c <kmonitor+0x76>

ffffffffc020045a <__panic>:
 * __panic - __panic is called on unresolvable fatal errors. it prints
 * "panic: 'message'", and then enters the kernel monitor.
 * */
void
__panic(const char *file, int line, const char *fmt, ...) {
    if (is_panic) {
ffffffffc020045a:	0000d317          	auipc	t1,0xd
ffffffffc020045e:	00e30313          	addi	t1,t1,14 # ffffffffc020d468 <is_panic>
ffffffffc0200462:	00032e03          	lw	t3,0(t1)
__panic(const char *file, int line, const char *fmt, ...) {
ffffffffc0200466:	715d                	addi	sp,sp,-80
ffffffffc0200468:	ec06                	sd	ra,24(sp)
ffffffffc020046a:	e822                	sd	s0,16(sp)
ffffffffc020046c:	f436                	sd	a3,40(sp)
ffffffffc020046e:	f83a                	sd	a4,48(sp)
ffffffffc0200470:	fc3e                	sd	a5,56(sp)
ffffffffc0200472:	e0c2                	sd	a6,64(sp)
ffffffffc0200474:	e4c6                	sd	a7,72(sp)
    if (is_panic) {
ffffffffc0200476:	020e1a63          	bnez	t3,ffffffffc02004aa <__panic+0x50>
        goto panic_dead;
    }
    is_panic = 1;
ffffffffc020047a:	4785                	li	a5,1
ffffffffc020047c:	00f32023          	sw	a5,0(t1)

    // print the 'message'
    va_list ap;
    va_start(ap, fmt);
ffffffffc0200480:	8432                	mv	s0,a2
ffffffffc0200482:	103c                	addi	a5,sp,40
    cprintf("kernel panic at %s:%d:\n    ", file, line);
ffffffffc0200484:	862e                	mv	a2,a1
ffffffffc0200486:	85aa                	mv	a1,a0
ffffffffc0200488:	00004517          	auipc	a0,0x4
ffffffffc020048c:	ca050513          	addi	a0,a0,-864 # ffffffffc0204128 <commands+0x48>
    va_start(ap, fmt);
ffffffffc0200490:	e43e                	sd	a5,8(sp)
    cprintf("kernel panic at %s:%d:\n    ", file, line);
ffffffffc0200492:	d03ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    vcprintf(fmt, ap);
ffffffffc0200496:	65a2                	ld	a1,8(sp)
ffffffffc0200498:	8522                	mv	a0,s0
ffffffffc020049a:	cdbff0ef          	jal	ra,ffffffffc0200174 <vcprintf>
    cprintf("\n");
ffffffffc020049e:	00005517          	auipc	a0,0x5
ffffffffc02004a2:	c3a50513          	addi	a0,a0,-966 # ffffffffc02050d8 <default_pmm_manager+0x530>
ffffffffc02004a6:	cefff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    va_end(ap);

panic_dead:
    intr_disable();
ffffffffc02004aa:	486000ef          	jal	ra,ffffffffc0200930 <intr_disable>
    while (1) {
        kmonitor(NULL);
ffffffffc02004ae:	4501                	li	a0,0
ffffffffc02004b0:	e57ff0ef          	jal	ra,ffffffffc0200306 <kmonitor>
    while (1) {
ffffffffc02004b4:	bfed                	j	ffffffffc02004ae <__panic+0x54>

ffffffffc02004b6 <clock_init>:
 * and then enable IRQ_TIMER.
 * */
void clock_init(void) {
    // divided by 500 when using Spike(2MHz)
    // divided by 100 when using QEMU(10MHz)
    timebase = 1e7 / 100;
ffffffffc02004b6:	67e1                	lui	a5,0x18
ffffffffc02004b8:	6a078793          	addi	a5,a5,1696 # 186a0 <kern_entry-0xffffffffc01e7960>
ffffffffc02004bc:	0000d717          	auipc	a4,0xd
ffffffffc02004c0:	faf73e23          	sd	a5,-68(a4) # ffffffffc020d478 <timebase>
    __asm__ __volatile__("rdtime %0" : "=r"(n));
ffffffffc02004c4:	c0102573          	rdtime	a0
	SBI_CALL_1(SBI_SET_TIMER, stime_value);
ffffffffc02004c8:	4581                	li	a1,0
    ticks = 0;

    cprintf("++ setup timer interrupts\n");
}

void clock_set_next_event(void) { sbi_set_timer(get_cycles() + timebase); }
ffffffffc02004ca:	953e                	add	a0,a0,a5
ffffffffc02004cc:	4601                	li	a2,0
ffffffffc02004ce:	4881                	li	a7,0
ffffffffc02004d0:	00000073          	ecall
    set_csr(sie, MIP_STIP);
ffffffffc02004d4:	02000793          	li	a5,32
ffffffffc02004d8:	1047a7f3          	csrrs	a5,sie,a5
    cprintf("++ setup timer interrupts\n");
ffffffffc02004dc:	00004517          	auipc	a0,0x4
ffffffffc02004e0:	c6c50513          	addi	a0,a0,-916 # ffffffffc0204148 <commands+0x68>
    ticks = 0;
ffffffffc02004e4:	0000d797          	auipc	a5,0xd
ffffffffc02004e8:	f807b623          	sd	zero,-116(a5) # ffffffffc020d470 <ticks>
    cprintf("++ setup timer interrupts\n");
ffffffffc02004ec:	b165                	j	ffffffffc0200194 <cprintf>

ffffffffc02004ee <clock_set_next_event>:
    __asm__ __volatile__("rdtime %0" : "=r"(n));
ffffffffc02004ee:	c0102573          	rdtime	a0
void clock_set_next_event(void) { sbi_set_timer(get_cycles() + timebase); }
ffffffffc02004f2:	0000d797          	auipc	a5,0xd
ffffffffc02004f6:	f867b783          	ld	a5,-122(a5) # ffffffffc020d478 <timebase>
ffffffffc02004fa:	953e                	add	a0,a0,a5
ffffffffc02004fc:	4581                	li	a1,0
ffffffffc02004fe:	4601                	li	a2,0
ffffffffc0200500:	4881                	li	a7,0
ffffffffc0200502:	00000073          	ecall
ffffffffc0200506:	8082                	ret

ffffffffc0200508 <cons_init>:

/* serial_intr - try to feed input characters from serial port */
void serial_intr(void) {}

/* cons_init - initializes the console devices */
void cons_init(void) {}
ffffffffc0200508:	8082                	ret

ffffffffc020050a <cons_putc>:
#include <defs.h>
#include <intr.h>
#include <riscv.h>

static inline bool __intr_save(void) {
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc020050a:	100027f3          	csrr	a5,sstatus
ffffffffc020050e:	8b89                	andi	a5,a5,2
	SBI_CALL_1(SBI_CONSOLE_PUTCHAR, ch);
ffffffffc0200510:	0ff57513          	zext.b	a0,a0
ffffffffc0200514:	e799                	bnez	a5,ffffffffc0200522 <cons_putc+0x18>
ffffffffc0200516:	4581                	li	a1,0
ffffffffc0200518:	4601                	li	a2,0
ffffffffc020051a:	4885                	li	a7,1
ffffffffc020051c:	00000073          	ecall
    }
    return 0;
}

static inline void __intr_restore(bool flag) {
    if (flag) {
ffffffffc0200520:	8082                	ret

/* cons_putc - print a single character @c to console devices */
void cons_putc(int c) {
ffffffffc0200522:	1101                	addi	sp,sp,-32
ffffffffc0200524:	ec06                	sd	ra,24(sp)
ffffffffc0200526:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0200528:	408000ef          	jal	ra,ffffffffc0200930 <intr_disable>
ffffffffc020052c:	6522                	ld	a0,8(sp)
ffffffffc020052e:	4581                	li	a1,0
ffffffffc0200530:	4601                	li	a2,0
ffffffffc0200532:	4885                	li	a7,1
ffffffffc0200534:	00000073          	ecall
    local_intr_save(intr_flag);
    {
        sbi_console_putchar((unsigned char)c);
    }
    local_intr_restore(intr_flag);
}
ffffffffc0200538:	60e2                	ld	ra,24(sp)
ffffffffc020053a:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc020053c:	a6fd                	j	ffffffffc020092a <intr_enable>

ffffffffc020053e <cons_getc>:
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc020053e:	100027f3          	csrr	a5,sstatus
ffffffffc0200542:	8b89                	andi	a5,a5,2
ffffffffc0200544:	eb89                	bnez	a5,ffffffffc0200556 <cons_getc+0x18>
	return SBI_CALL_0(SBI_CONSOLE_GETCHAR);
ffffffffc0200546:	4501                	li	a0,0
ffffffffc0200548:	4581                	li	a1,0
ffffffffc020054a:	4601                	li	a2,0
ffffffffc020054c:	4889                	li	a7,2
ffffffffc020054e:	00000073          	ecall
ffffffffc0200552:	2501                	sext.w	a0,a0
    {
        c = sbi_console_getchar();
    }
    local_intr_restore(intr_flag);
    return c;
}
ffffffffc0200554:	8082                	ret
int cons_getc(void) {
ffffffffc0200556:	1101                	addi	sp,sp,-32
ffffffffc0200558:	ec06                	sd	ra,24(sp)
        intr_disable();
ffffffffc020055a:	3d6000ef          	jal	ra,ffffffffc0200930 <intr_disable>
ffffffffc020055e:	4501                	li	a0,0
ffffffffc0200560:	4581                	li	a1,0
ffffffffc0200562:	4601                	li	a2,0
ffffffffc0200564:	4889                	li	a7,2
ffffffffc0200566:	00000073          	ecall
ffffffffc020056a:	2501                	sext.w	a0,a0
ffffffffc020056c:	e42a                	sd	a0,8(sp)
        intr_enable();
ffffffffc020056e:	3bc000ef          	jal	ra,ffffffffc020092a <intr_enable>
}
ffffffffc0200572:	60e2                	ld	ra,24(sp)
ffffffffc0200574:	6522                	ld	a0,8(sp)
ffffffffc0200576:	6105                	addi	sp,sp,32
ffffffffc0200578:	8082                	ret

ffffffffc020057a <dtb_init>:

// 保存解析出的系统物理内存信息
static uint64_t memory_base = 0;
static uint64_t memory_size = 0;

void dtb_init(void) {
ffffffffc020057a:	7119                	addi	sp,sp,-128
    cprintf("DTB Init\n");
ffffffffc020057c:	00004517          	auipc	a0,0x4
ffffffffc0200580:	bec50513          	addi	a0,a0,-1044 # ffffffffc0204168 <commands+0x88>
void dtb_init(void) {
ffffffffc0200584:	fc86                	sd	ra,120(sp)
ffffffffc0200586:	f8a2                	sd	s0,112(sp)
ffffffffc0200588:	e8d2                	sd	s4,80(sp)
ffffffffc020058a:	f4a6                	sd	s1,104(sp)
ffffffffc020058c:	f0ca                	sd	s2,96(sp)
ffffffffc020058e:	ecce                	sd	s3,88(sp)
ffffffffc0200590:	e4d6                	sd	s5,72(sp)
ffffffffc0200592:	e0da                	sd	s6,64(sp)
ffffffffc0200594:	fc5e                	sd	s7,56(sp)
ffffffffc0200596:	f862                	sd	s8,48(sp)
ffffffffc0200598:	f466                	sd	s9,40(sp)
ffffffffc020059a:	f06a                	sd	s10,32(sp)
ffffffffc020059c:	ec6e                	sd	s11,24(sp)
    cprintf("DTB Init\n");
ffffffffc020059e:	bf7ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("HartID: %ld\n", boot_hartid);
ffffffffc02005a2:	00009597          	auipc	a1,0x9
ffffffffc02005a6:	a5e5b583          	ld	a1,-1442(a1) # ffffffffc0209000 <boot_hartid>
ffffffffc02005aa:	00004517          	auipc	a0,0x4
ffffffffc02005ae:	bce50513          	addi	a0,a0,-1074 # ffffffffc0204178 <commands+0x98>
ffffffffc02005b2:	be3ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("DTB Address: 0x%lx\n", boot_dtb);
ffffffffc02005b6:	00009417          	auipc	s0,0x9
ffffffffc02005ba:	a5240413          	addi	s0,s0,-1454 # ffffffffc0209008 <boot_dtb>
ffffffffc02005be:	600c                	ld	a1,0(s0)
ffffffffc02005c0:	00004517          	auipc	a0,0x4
ffffffffc02005c4:	bc850513          	addi	a0,a0,-1080 # ffffffffc0204188 <commands+0xa8>
ffffffffc02005c8:	bcdff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    
    if (boot_dtb == 0) {
ffffffffc02005cc:	00043a03          	ld	s4,0(s0)
        cprintf("Error: DTB address is null\n");
ffffffffc02005d0:	00004517          	auipc	a0,0x4
ffffffffc02005d4:	bd050513          	addi	a0,a0,-1072 # ffffffffc02041a0 <commands+0xc0>
    if (boot_dtb == 0) {
ffffffffc02005d8:	120a0463          	beqz	s4,ffffffffc0200700 <dtb_init+0x186>
        return;
    }
    
    // 转换为虚拟地址
    uintptr_t dtb_vaddr = boot_dtb + PHYSICAL_MEMORY_OFFSET;
ffffffffc02005dc:	57f5                	li	a5,-3
ffffffffc02005de:	07fa                	slli	a5,a5,0x1e
ffffffffc02005e0:	00fa0733          	add	a4,s4,a5
    const struct fdt_header *header = (const struct fdt_header *)dtb_vaddr;
    
    // 验证DTB
    uint32_t magic = fdt32_to_cpu(header->magic);
ffffffffc02005e4:	431c                	lw	a5,0(a4)
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02005e6:	00ff0637          	lui	a2,0xff0
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02005ea:	6b41                	lui	s6,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02005ec:	0087d59b          	srliw	a1,a5,0x8
ffffffffc02005f0:	0187969b          	slliw	a3,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02005f4:	0187d51b          	srliw	a0,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02005f8:	0105959b          	slliw	a1,a1,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02005fc:	0107d79b          	srliw	a5,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200600:	8df1                	and	a1,a1,a2
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200602:	8ec9                	or	a3,a3,a0
ffffffffc0200604:	0087979b          	slliw	a5,a5,0x8
ffffffffc0200608:	1b7d                	addi	s6,s6,-1
ffffffffc020060a:	0167f7b3          	and	a5,a5,s6
ffffffffc020060e:	8dd5                	or	a1,a1,a3
ffffffffc0200610:	8ddd                	or	a1,a1,a5
    if (magic != 0xd00dfeed) {
ffffffffc0200612:	d00e07b7          	lui	a5,0xd00e0
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200616:	2581                	sext.w	a1,a1
    if (magic != 0xd00dfeed) {
ffffffffc0200618:	eed78793          	addi	a5,a5,-275 # ffffffffd00dfeed <end+0xfed2a01>
ffffffffc020061c:	10f59163          	bne	a1,a5,ffffffffc020071e <dtb_init+0x1a4>
        return;
    }
    
    // 提取内存信息
    uint64_t mem_base, mem_size;
    if (extract_memory_info(dtb_vaddr, header, &mem_base, &mem_size) == 0) {
ffffffffc0200620:	471c                	lw	a5,8(a4)
ffffffffc0200622:	4754                	lw	a3,12(a4)
    int in_memory_node = 0;
ffffffffc0200624:	4c81                	li	s9,0
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200626:	0087d59b          	srliw	a1,a5,0x8
ffffffffc020062a:	0086d51b          	srliw	a0,a3,0x8
ffffffffc020062e:	0186941b          	slliw	s0,a3,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200632:	0186d89b          	srliw	a7,a3,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200636:	01879a1b          	slliw	s4,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020063a:	0187d81b          	srliw	a6,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020063e:	0105151b          	slliw	a0,a0,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200642:	0106d69b          	srliw	a3,a3,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200646:	0105959b          	slliw	a1,a1,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020064a:	0107d79b          	srliw	a5,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020064e:	8d71                	and	a0,a0,a2
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200650:	01146433          	or	s0,s0,a7
ffffffffc0200654:	0086969b          	slliw	a3,a3,0x8
ffffffffc0200658:	010a6a33          	or	s4,s4,a6
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020065c:	8e6d                	and	a2,a2,a1
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020065e:	0087979b          	slliw	a5,a5,0x8
ffffffffc0200662:	8c49                	or	s0,s0,a0
ffffffffc0200664:	0166f6b3          	and	a3,a3,s6
ffffffffc0200668:	00ca6a33          	or	s4,s4,a2
ffffffffc020066c:	0167f7b3          	and	a5,a5,s6
ffffffffc0200670:	8c55                	or	s0,s0,a3
ffffffffc0200672:	00fa6a33          	or	s4,s4,a5
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc0200676:	1402                	slli	s0,s0,0x20
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc0200678:	1a02                	slli	s4,s4,0x20
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc020067a:	9001                	srli	s0,s0,0x20
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc020067c:	020a5a13          	srli	s4,s4,0x20
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc0200680:	943a                	add	s0,s0,a4
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc0200682:	9a3a                	add	s4,s4,a4
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200684:	00ff0c37          	lui	s8,0xff0
        switch (token) {
ffffffffc0200688:	4b8d                	li	s7,3
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc020068a:	00004917          	auipc	s2,0x4
ffffffffc020068e:	b6690913          	addi	s2,s2,-1178 # ffffffffc02041f0 <commands+0x110>
ffffffffc0200692:	49bd                	li	s3,15
        switch (token) {
ffffffffc0200694:	4d91                	li	s11,4
ffffffffc0200696:	4d05                	li	s10,1
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc0200698:	00004497          	auipc	s1,0x4
ffffffffc020069c:	b5048493          	addi	s1,s1,-1200 # ffffffffc02041e8 <commands+0x108>
        uint32_t token = fdt32_to_cpu(*struct_ptr++);
ffffffffc02006a0:	000a2703          	lw	a4,0(s4)
ffffffffc02006a4:	004a0a93          	addi	s5,s4,4
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006a8:	0087569b          	srliw	a3,a4,0x8
ffffffffc02006ac:	0187179b          	slliw	a5,a4,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006b0:	0187561b          	srliw	a2,a4,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006b4:	0106969b          	slliw	a3,a3,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006b8:	0107571b          	srliw	a4,a4,0x10
ffffffffc02006bc:	8fd1                	or	a5,a5,a2
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006be:	0186f6b3          	and	a3,a3,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006c2:	0087171b          	slliw	a4,a4,0x8
ffffffffc02006c6:	8fd5                	or	a5,a5,a3
ffffffffc02006c8:	00eb7733          	and	a4,s6,a4
ffffffffc02006cc:	8fd9                	or	a5,a5,a4
ffffffffc02006ce:	2781                	sext.w	a5,a5
        switch (token) {
ffffffffc02006d0:	09778c63          	beq	a5,s7,ffffffffc0200768 <dtb_init+0x1ee>
ffffffffc02006d4:	00fbea63          	bltu	s7,a5,ffffffffc02006e8 <dtb_init+0x16e>
ffffffffc02006d8:	07a78663          	beq	a5,s10,ffffffffc0200744 <dtb_init+0x1ca>
ffffffffc02006dc:	4709                	li	a4,2
ffffffffc02006de:	00e79763          	bne	a5,a4,ffffffffc02006ec <dtb_init+0x172>
ffffffffc02006e2:	4c81                	li	s9,0
ffffffffc02006e4:	8a56                	mv	s4,s5
ffffffffc02006e6:	bf6d                	j	ffffffffc02006a0 <dtb_init+0x126>
ffffffffc02006e8:	ffb78ee3          	beq	a5,s11,ffffffffc02006e4 <dtb_init+0x16a>
        cprintf("  End:  0x%016lx\n", mem_base + mem_size - 1);
        // 保存到全局变量，供 PMM 查询
        memory_base = mem_base;
        memory_size = mem_size;
    } else {
        cprintf("Warning: Could not extract memory info from DTB\n");
ffffffffc02006ec:	00004517          	auipc	a0,0x4
ffffffffc02006f0:	b7c50513          	addi	a0,a0,-1156 # ffffffffc0204268 <commands+0x188>
ffffffffc02006f4:	aa1ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    }
    cprintf("DTB init completed\n");
ffffffffc02006f8:	00004517          	auipc	a0,0x4
ffffffffc02006fc:	ba850513          	addi	a0,a0,-1112 # ffffffffc02042a0 <commands+0x1c0>
}
ffffffffc0200700:	7446                	ld	s0,112(sp)
ffffffffc0200702:	70e6                	ld	ra,120(sp)
ffffffffc0200704:	74a6                	ld	s1,104(sp)
ffffffffc0200706:	7906                	ld	s2,96(sp)
ffffffffc0200708:	69e6                	ld	s3,88(sp)
ffffffffc020070a:	6a46                	ld	s4,80(sp)
ffffffffc020070c:	6aa6                	ld	s5,72(sp)
ffffffffc020070e:	6b06                	ld	s6,64(sp)
ffffffffc0200710:	7be2                	ld	s7,56(sp)
ffffffffc0200712:	7c42                	ld	s8,48(sp)
ffffffffc0200714:	7ca2                	ld	s9,40(sp)
ffffffffc0200716:	7d02                	ld	s10,32(sp)
ffffffffc0200718:	6de2                	ld	s11,24(sp)
ffffffffc020071a:	6109                	addi	sp,sp,128
    cprintf("DTB init completed\n");
ffffffffc020071c:	bca5                	j	ffffffffc0200194 <cprintf>
}
ffffffffc020071e:	7446                	ld	s0,112(sp)
ffffffffc0200720:	70e6                	ld	ra,120(sp)
ffffffffc0200722:	74a6                	ld	s1,104(sp)
ffffffffc0200724:	7906                	ld	s2,96(sp)
ffffffffc0200726:	69e6                	ld	s3,88(sp)
ffffffffc0200728:	6a46                	ld	s4,80(sp)
ffffffffc020072a:	6aa6                	ld	s5,72(sp)
ffffffffc020072c:	6b06                	ld	s6,64(sp)
ffffffffc020072e:	7be2                	ld	s7,56(sp)
ffffffffc0200730:	7c42                	ld	s8,48(sp)
ffffffffc0200732:	7ca2                	ld	s9,40(sp)
ffffffffc0200734:	7d02                	ld	s10,32(sp)
ffffffffc0200736:	6de2                	ld	s11,24(sp)
        cprintf("Error: Invalid DTB magic number: 0x%x\n", magic);
ffffffffc0200738:	00004517          	auipc	a0,0x4
ffffffffc020073c:	a8850513          	addi	a0,a0,-1400 # ffffffffc02041c0 <commands+0xe0>
}
ffffffffc0200740:	6109                	addi	sp,sp,128
        cprintf("Error: Invalid DTB magic number: 0x%x\n", magic);
ffffffffc0200742:	bc89                	j	ffffffffc0200194 <cprintf>
                int name_len = strlen(name);
ffffffffc0200744:	8556                	mv	a0,s5
ffffffffc0200746:	642030ef          	jal	ra,ffffffffc0203d88 <strlen>
ffffffffc020074a:	8a2a                	mv	s4,a0
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc020074c:	4619                	li	a2,6
ffffffffc020074e:	85a6                	mv	a1,s1
ffffffffc0200750:	8556                	mv	a0,s5
                int name_len = strlen(name);
ffffffffc0200752:	2a01                	sext.w	s4,s4
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc0200754:	69a030ef          	jal	ra,ffffffffc0203dee <strncmp>
ffffffffc0200758:	e111                	bnez	a0,ffffffffc020075c <dtb_init+0x1e2>
                    in_memory_node = 1;
ffffffffc020075a:	4c85                	li	s9,1
                struct_ptr = (const uint32_t *)(((uintptr_t)struct_ptr + name_len + 4) & ~3);
ffffffffc020075c:	0a91                	addi	s5,s5,4
ffffffffc020075e:	9ad2                	add	s5,s5,s4
ffffffffc0200760:	ffcafa93          	andi	s5,s5,-4
        switch (token) {
ffffffffc0200764:	8a56                	mv	s4,s5
ffffffffc0200766:	bf2d                	j	ffffffffc02006a0 <dtb_init+0x126>
                uint32_t prop_len = fdt32_to_cpu(*struct_ptr++);
ffffffffc0200768:	004a2783          	lw	a5,4(s4)
                uint32_t prop_nameoff = fdt32_to_cpu(*struct_ptr++);
ffffffffc020076c:	00ca0693          	addi	a3,s4,12
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200770:	0087d71b          	srliw	a4,a5,0x8
ffffffffc0200774:	01879a9b          	slliw	s5,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200778:	0187d61b          	srliw	a2,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020077c:	0107171b          	slliw	a4,a4,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200780:	0107d79b          	srliw	a5,a5,0x10
ffffffffc0200784:	00caeab3          	or	s5,s5,a2
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200788:	01877733          	and	a4,a4,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020078c:	0087979b          	slliw	a5,a5,0x8
ffffffffc0200790:	00eaeab3          	or	s5,s5,a4
ffffffffc0200794:	00fb77b3          	and	a5,s6,a5
ffffffffc0200798:	00faeab3          	or	s5,s5,a5
ffffffffc020079c:	2a81                	sext.w	s5,s5
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc020079e:	000c9c63          	bnez	s9,ffffffffc02007b6 <dtb_init+0x23c>
                struct_ptr = (const uint32_t *)(((uintptr_t)struct_ptr + prop_len + 3) & ~3);
ffffffffc02007a2:	1a82                	slli	s5,s5,0x20
ffffffffc02007a4:	00368793          	addi	a5,a3,3
ffffffffc02007a8:	020ada93          	srli	s5,s5,0x20
ffffffffc02007ac:	9abe                	add	s5,s5,a5
ffffffffc02007ae:	ffcafa93          	andi	s5,s5,-4
        switch (token) {
ffffffffc02007b2:	8a56                	mv	s4,s5
ffffffffc02007b4:	b5f5                	j	ffffffffc02006a0 <dtb_init+0x126>
                uint32_t prop_nameoff = fdt32_to_cpu(*struct_ptr++);
ffffffffc02007b6:	008a2783          	lw	a5,8(s4)
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc02007ba:	85ca                	mv	a1,s2
ffffffffc02007bc:	e436                	sd	a3,8(sp)
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007be:	0087d51b          	srliw	a0,a5,0x8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007c2:	0187d61b          	srliw	a2,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007c6:	0187971b          	slliw	a4,a5,0x18
ffffffffc02007ca:	0105151b          	slliw	a0,a0,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007ce:	0107d79b          	srliw	a5,a5,0x10
ffffffffc02007d2:	8f51                	or	a4,a4,a2
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007d4:	01857533          	and	a0,a0,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007d8:	0087979b          	slliw	a5,a5,0x8
ffffffffc02007dc:	8d59                	or	a0,a0,a4
ffffffffc02007de:	00fb77b3          	and	a5,s6,a5
ffffffffc02007e2:	8d5d                	or	a0,a0,a5
                const char *prop_name = strings_base + prop_nameoff;
ffffffffc02007e4:	1502                	slli	a0,a0,0x20
ffffffffc02007e6:	9101                	srli	a0,a0,0x20
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc02007e8:	9522                	add	a0,a0,s0
ffffffffc02007ea:	5e6030ef          	jal	ra,ffffffffc0203dd0 <strcmp>
ffffffffc02007ee:	66a2                	ld	a3,8(sp)
ffffffffc02007f0:	f94d                	bnez	a0,ffffffffc02007a2 <dtb_init+0x228>
ffffffffc02007f2:	fb59f8e3          	bgeu	s3,s5,ffffffffc02007a2 <dtb_init+0x228>
                    *mem_base = fdt64_to_cpu(reg_data[0]);
ffffffffc02007f6:	00ca3783          	ld	a5,12(s4)
                    *mem_size = fdt64_to_cpu(reg_data[1]);
ffffffffc02007fa:	014a3703          	ld	a4,20(s4)
        cprintf("Physical Memory from DTB:\n");
ffffffffc02007fe:	00004517          	auipc	a0,0x4
ffffffffc0200802:	9fa50513          	addi	a0,a0,-1542 # ffffffffc02041f8 <commands+0x118>
           fdt32_to_cpu(x >> 32);
ffffffffc0200806:	4207d613          	srai	a2,a5,0x20
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020080a:	0087d31b          	srliw	t1,a5,0x8
           fdt32_to_cpu(x >> 32);
ffffffffc020080e:	42075593          	srai	a1,a4,0x20
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200812:	0187de1b          	srliw	t3,a5,0x18
ffffffffc0200816:	0186581b          	srliw	a6,a2,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020081a:	0187941b          	slliw	s0,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020081e:	0107d89b          	srliw	a7,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200822:	0187d693          	srli	a3,a5,0x18
ffffffffc0200826:	01861f1b          	slliw	t5,a2,0x18
ffffffffc020082a:	0087579b          	srliw	a5,a4,0x8
ffffffffc020082e:	0103131b          	slliw	t1,t1,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200832:	0106561b          	srliw	a2,a2,0x10
ffffffffc0200836:	010f6f33          	or	t5,t5,a6
ffffffffc020083a:	0187529b          	srliw	t0,a4,0x18
ffffffffc020083e:	0185df9b          	srliw	t6,a1,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200842:	01837333          	and	t1,t1,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200846:	01c46433          	or	s0,s0,t3
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020084a:	0186f6b3          	and	a3,a3,s8
ffffffffc020084e:	01859e1b          	slliw	t3,a1,0x18
ffffffffc0200852:	01871e9b          	slliw	t4,a4,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200856:	0107581b          	srliw	a6,a4,0x10
ffffffffc020085a:	0086161b          	slliw	a2,a2,0x8
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020085e:	8361                	srli	a4,a4,0x18
ffffffffc0200860:	0107979b          	slliw	a5,a5,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200864:	0105d59b          	srliw	a1,a1,0x10
ffffffffc0200868:	01e6e6b3          	or	a3,a3,t5
ffffffffc020086c:	00cb7633          	and	a2,s6,a2
ffffffffc0200870:	0088181b          	slliw	a6,a6,0x8
ffffffffc0200874:	0085959b          	slliw	a1,a1,0x8
ffffffffc0200878:	00646433          	or	s0,s0,t1
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020087c:	0187f7b3          	and	a5,a5,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200880:	01fe6333          	or	t1,t3,t6
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200884:	01877c33          	and	s8,a4,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200888:	0088989b          	slliw	a7,a7,0x8
ffffffffc020088c:	011b78b3          	and	a7,s6,a7
ffffffffc0200890:	005eeeb3          	or	t4,t4,t0
ffffffffc0200894:	00c6e733          	or	a4,a3,a2
ffffffffc0200898:	006c6c33          	or	s8,s8,t1
ffffffffc020089c:	010b76b3          	and	a3,s6,a6
ffffffffc02008a0:	00bb7b33          	and	s6,s6,a1
ffffffffc02008a4:	01d7e7b3          	or	a5,a5,t4
ffffffffc02008a8:	016c6b33          	or	s6,s8,s6
ffffffffc02008ac:	01146433          	or	s0,s0,a7
ffffffffc02008b0:	8fd5                	or	a5,a5,a3
           fdt32_to_cpu(x >> 32);
ffffffffc02008b2:	1702                	slli	a4,a4,0x20
ffffffffc02008b4:	1b02                	slli	s6,s6,0x20
    return ((uint64_t)fdt32_to_cpu(x & 0xffffffff) << 32) | 
ffffffffc02008b6:	1782                	slli	a5,a5,0x20
           fdt32_to_cpu(x >> 32);
ffffffffc02008b8:	9301                	srli	a4,a4,0x20
    return ((uint64_t)fdt32_to_cpu(x & 0xffffffff) << 32) | 
ffffffffc02008ba:	1402                	slli	s0,s0,0x20
           fdt32_to_cpu(x >> 32);
ffffffffc02008bc:	020b5b13          	srli	s6,s6,0x20
    return ((uint64_t)fdt32_to_cpu(x & 0xffffffff) << 32) | 
ffffffffc02008c0:	0167eb33          	or	s6,a5,s6
ffffffffc02008c4:	8c59                	or	s0,s0,a4
        cprintf("Physical Memory from DTB:\n");
ffffffffc02008c6:	8cfff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        cprintf("  Base: 0x%016lx\n", mem_base);
ffffffffc02008ca:	85a2                	mv	a1,s0
ffffffffc02008cc:	00004517          	auipc	a0,0x4
ffffffffc02008d0:	94c50513          	addi	a0,a0,-1716 # ffffffffc0204218 <commands+0x138>
ffffffffc02008d4:	8c1ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        cprintf("  Size: 0x%016lx (%ld MB)\n", mem_size, mem_size / (1024 * 1024));
ffffffffc02008d8:	014b5613          	srli	a2,s6,0x14
ffffffffc02008dc:	85da                	mv	a1,s6
ffffffffc02008de:	00004517          	auipc	a0,0x4
ffffffffc02008e2:	95250513          	addi	a0,a0,-1710 # ffffffffc0204230 <commands+0x150>
ffffffffc02008e6:	8afff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        cprintf("  End:  0x%016lx\n", mem_base + mem_size - 1);
ffffffffc02008ea:	008b05b3          	add	a1,s6,s0
ffffffffc02008ee:	15fd                	addi	a1,a1,-1
ffffffffc02008f0:	00004517          	auipc	a0,0x4
ffffffffc02008f4:	96050513          	addi	a0,a0,-1696 # ffffffffc0204250 <commands+0x170>
ffffffffc02008f8:	89dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("DTB init completed\n");
ffffffffc02008fc:	00004517          	auipc	a0,0x4
ffffffffc0200900:	9a450513          	addi	a0,a0,-1628 # ffffffffc02042a0 <commands+0x1c0>
        memory_base = mem_base;
ffffffffc0200904:	0000d797          	auipc	a5,0xd
ffffffffc0200908:	b687be23          	sd	s0,-1156(a5) # ffffffffc020d480 <memory_base>
        memory_size = mem_size;
ffffffffc020090c:	0000d797          	auipc	a5,0xd
ffffffffc0200910:	b767be23          	sd	s6,-1156(a5) # ffffffffc020d488 <memory_size>
    cprintf("DTB init completed\n");
ffffffffc0200914:	b3f5                	j	ffffffffc0200700 <dtb_init+0x186>

ffffffffc0200916 <get_memory_base>:

uint64_t get_memory_base(void) {
    return memory_base;
}
ffffffffc0200916:	0000d517          	auipc	a0,0xd
ffffffffc020091a:	b6a53503          	ld	a0,-1174(a0) # ffffffffc020d480 <memory_base>
ffffffffc020091e:	8082                	ret

ffffffffc0200920 <get_memory_size>:

uint64_t get_memory_size(void) {
    return memory_size;
ffffffffc0200920:	0000d517          	auipc	a0,0xd
ffffffffc0200924:	b6853503          	ld	a0,-1176(a0) # ffffffffc020d488 <memory_size>
ffffffffc0200928:	8082                	ret

ffffffffc020092a <intr_enable>:
#include <intr.h>
#include <riscv.h>

/* intr_enable - enable irq interrupt */
void intr_enable(void) { set_csr(sstatus, SSTATUS_SIE); }
ffffffffc020092a:	100167f3          	csrrsi	a5,sstatus,2
ffffffffc020092e:	8082                	ret

ffffffffc0200930 <intr_disable>:

/* intr_disable - disable irq interrupt */
void intr_disable(void) { clear_csr(sstatus, SSTATUS_SIE); }
ffffffffc0200930:	100177f3          	csrrci	a5,sstatus,2
ffffffffc0200934:	8082                	ret

ffffffffc0200936 <pic_init>:
#include <picirq.h>

void pic_enable(unsigned int irq) {}

/* pic_init - initialize the 8259A interrupt controllers */
void pic_init(void) {}
ffffffffc0200936:	8082                	ret

ffffffffc0200938 <idt_init>:
     */

    extern void __alltraps(void);
    /* Set sup0 scratch register to 0, indicating to exception vector
       that we are presently executing in the kernel */
    write_csr(sscratch, 0);
ffffffffc0200938:	14005073          	csrwi	sscratch,0
    /* Set the exception vector address */
    write_csr(stvec, &__alltraps);
ffffffffc020093c:	00000797          	auipc	a5,0x0
ffffffffc0200940:	39c78793          	addi	a5,a5,924 # ffffffffc0200cd8 <__alltraps>
ffffffffc0200944:	10579073          	csrw	stvec,a5
}
ffffffffc0200948:	8082                	ret

ffffffffc020094a <print_regs>:
    cprintf("  badvaddr 0x%08x\n", tf->badvaddr);
    cprintf("  cause    0x%08x\n", tf->cause);
}

void print_regs(struct pushregs *gpr) {
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc020094a:	610c                	ld	a1,0(a0)
void print_regs(struct pushregs *gpr) {
ffffffffc020094c:	1141                	addi	sp,sp,-16
ffffffffc020094e:	e022                	sd	s0,0(sp)
ffffffffc0200950:	842a                	mv	s0,a0
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc0200952:	00004517          	auipc	a0,0x4
ffffffffc0200956:	96650513          	addi	a0,a0,-1690 # ffffffffc02042b8 <commands+0x1d8>
void print_regs(struct pushregs *gpr) {
ffffffffc020095a:	e406                	sd	ra,8(sp)
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc020095c:	839ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  ra       0x%08x\n", gpr->ra);
ffffffffc0200960:	640c                	ld	a1,8(s0)
ffffffffc0200962:	00004517          	auipc	a0,0x4
ffffffffc0200966:	96e50513          	addi	a0,a0,-1682 # ffffffffc02042d0 <commands+0x1f0>
ffffffffc020096a:	82bff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  sp       0x%08x\n", gpr->sp);
ffffffffc020096e:	680c                	ld	a1,16(s0)
ffffffffc0200970:	00004517          	auipc	a0,0x4
ffffffffc0200974:	97850513          	addi	a0,a0,-1672 # ffffffffc02042e8 <commands+0x208>
ffffffffc0200978:	81dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  gp       0x%08x\n", gpr->gp);
ffffffffc020097c:	6c0c                	ld	a1,24(s0)
ffffffffc020097e:	00004517          	auipc	a0,0x4
ffffffffc0200982:	98250513          	addi	a0,a0,-1662 # ffffffffc0204300 <commands+0x220>
ffffffffc0200986:	80fff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  tp       0x%08x\n", gpr->tp);
ffffffffc020098a:	700c                	ld	a1,32(s0)
ffffffffc020098c:	00004517          	auipc	a0,0x4
ffffffffc0200990:	98c50513          	addi	a0,a0,-1652 # ffffffffc0204318 <commands+0x238>
ffffffffc0200994:	801ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t0       0x%08x\n", gpr->t0);
ffffffffc0200998:	740c                	ld	a1,40(s0)
ffffffffc020099a:	00004517          	auipc	a0,0x4
ffffffffc020099e:	99650513          	addi	a0,a0,-1642 # ffffffffc0204330 <commands+0x250>
ffffffffc02009a2:	ff2ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t1       0x%08x\n", gpr->t1);
ffffffffc02009a6:	780c                	ld	a1,48(s0)
ffffffffc02009a8:	00004517          	auipc	a0,0x4
ffffffffc02009ac:	9a050513          	addi	a0,a0,-1632 # ffffffffc0204348 <commands+0x268>
ffffffffc02009b0:	fe4ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t2       0x%08x\n", gpr->t2);
ffffffffc02009b4:	7c0c                	ld	a1,56(s0)
ffffffffc02009b6:	00004517          	auipc	a0,0x4
ffffffffc02009ba:	9aa50513          	addi	a0,a0,-1622 # ffffffffc0204360 <commands+0x280>
ffffffffc02009be:	fd6ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s0       0x%08x\n", gpr->s0);
ffffffffc02009c2:	602c                	ld	a1,64(s0)
ffffffffc02009c4:	00004517          	auipc	a0,0x4
ffffffffc02009c8:	9b450513          	addi	a0,a0,-1612 # ffffffffc0204378 <commands+0x298>
ffffffffc02009cc:	fc8ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s1       0x%08x\n", gpr->s1);
ffffffffc02009d0:	642c                	ld	a1,72(s0)
ffffffffc02009d2:	00004517          	auipc	a0,0x4
ffffffffc02009d6:	9be50513          	addi	a0,a0,-1602 # ffffffffc0204390 <commands+0x2b0>
ffffffffc02009da:	fbaff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a0       0x%08x\n", gpr->a0);
ffffffffc02009de:	682c                	ld	a1,80(s0)
ffffffffc02009e0:	00004517          	auipc	a0,0x4
ffffffffc02009e4:	9c850513          	addi	a0,a0,-1592 # ffffffffc02043a8 <commands+0x2c8>
ffffffffc02009e8:	facff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a1       0x%08x\n", gpr->a1);
ffffffffc02009ec:	6c2c                	ld	a1,88(s0)
ffffffffc02009ee:	00004517          	auipc	a0,0x4
ffffffffc02009f2:	9d250513          	addi	a0,a0,-1582 # ffffffffc02043c0 <commands+0x2e0>
ffffffffc02009f6:	f9eff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a2       0x%08x\n", gpr->a2);
ffffffffc02009fa:	702c                	ld	a1,96(s0)
ffffffffc02009fc:	00004517          	auipc	a0,0x4
ffffffffc0200a00:	9dc50513          	addi	a0,a0,-1572 # ffffffffc02043d8 <commands+0x2f8>
ffffffffc0200a04:	f90ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a3       0x%08x\n", gpr->a3);
ffffffffc0200a08:	742c                	ld	a1,104(s0)
ffffffffc0200a0a:	00004517          	auipc	a0,0x4
ffffffffc0200a0e:	9e650513          	addi	a0,a0,-1562 # ffffffffc02043f0 <commands+0x310>
ffffffffc0200a12:	f82ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a4       0x%08x\n", gpr->a4);
ffffffffc0200a16:	782c                	ld	a1,112(s0)
ffffffffc0200a18:	00004517          	auipc	a0,0x4
ffffffffc0200a1c:	9f050513          	addi	a0,a0,-1552 # ffffffffc0204408 <commands+0x328>
ffffffffc0200a20:	f74ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a5       0x%08x\n", gpr->a5);
ffffffffc0200a24:	7c2c                	ld	a1,120(s0)
ffffffffc0200a26:	00004517          	auipc	a0,0x4
ffffffffc0200a2a:	9fa50513          	addi	a0,a0,-1542 # ffffffffc0204420 <commands+0x340>
ffffffffc0200a2e:	f66ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a6       0x%08x\n", gpr->a6);
ffffffffc0200a32:	604c                	ld	a1,128(s0)
ffffffffc0200a34:	00004517          	auipc	a0,0x4
ffffffffc0200a38:	a0450513          	addi	a0,a0,-1532 # ffffffffc0204438 <commands+0x358>
ffffffffc0200a3c:	f58ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a7       0x%08x\n", gpr->a7);
ffffffffc0200a40:	644c                	ld	a1,136(s0)
ffffffffc0200a42:	00004517          	auipc	a0,0x4
ffffffffc0200a46:	a0e50513          	addi	a0,a0,-1522 # ffffffffc0204450 <commands+0x370>
ffffffffc0200a4a:	f4aff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s2       0x%08x\n", gpr->s2);
ffffffffc0200a4e:	684c                	ld	a1,144(s0)
ffffffffc0200a50:	00004517          	auipc	a0,0x4
ffffffffc0200a54:	a1850513          	addi	a0,a0,-1512 # ffffffffc0204468 <commands+0x388>
ffffffffc0200a58:	f3cff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s3       0x%08x\n", gpr->s3);
ffffffffc0200a5c:	6c4c                	ld	a1,152(s0)
ffffffffc0200a5e:	00004517          	auipc	a0,0x4
ffffffffc0200a62:	a2250513          	addi	a0,a0,-1502 # ffffffffc0204480 <commands+0x3a0>
ffffffffc0200a66:	f2eff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s4       0x%08x\n", gpr->s4);
ffffffffc0200a6a:	704c                	ld	a1,160(s0)
ffffffffc0200a6c:	00004517          	auipc	a0,0x4
ffffffffc0200a70:	a2c50513          	addi	a0,a0,-1492 # ffffffffc0204498 <commands+0x3b8>
ffffffffc0200a74:	f20ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s5       0x%08x\n", gpr->s5);
ffffffffc0200a78:	744c                	ld	a1,168(s0)
ffffffffc0200a7a:	00004517          	auipc	a0,0x4
ffffffffc0200a7e:	a3650513          	addi	a0,a0,-1482 # ffffffffc02044b0 <commands+0x3d0>
ffffffffc0200a82:	f12ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s6       0x%08x\n", gpr->s6);
ffffffffc0200a86:	784c                	ld	a1,176(s0)
ffffffffc0200a88:	00004517          	auipc	a0,0x4
ffffffffc0200a8c:	a4050513          	addi	a0,a0,-1472 # ffffffffc02044c8 <commands+0x3e8>
ffffffffc0200a90:	f04ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s7       0x%08x\n", gpr->s7);
ffffffffc0200a94:	7c4c                	ld	a1,184(s0)
ffffffffc0200a96:	00004517          	auipc	a0,0x4
ffffffffc0200a9a:	a4a50513          	addi	a0,a0,-1462 # ffffffffc02044e0 <commands+0x400>
ffffffffc0200a9e:	ef6ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s8       0x%08x\n", gpr->s8);
ffffffffc0200aa2:	606c                	ld	a1,192(s0)
ffffffffc0200aa4:	00004517          	auipc	a0,0x4
ffffffffc0200aa8:	a5450513          	addi	a0,a0,-1452 # ffffffffc02044f8 <commands+0x418>
ffffffffc0200aac:	ee8ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s9       0x%08x\n", gpr->s9);
ffffffffc0200ab0:	646c                	ld	a1,200(s0)
ffffffffc0200ab2:	00004517          	auipc	a0,0x4
ffffffffc0200ab6:	a5e50513          	addi	a0,a0,-1442 # ffffffffc0204510 <commands+0x430>
ffffffffc0200aba:	edaff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s10      0x%08x\n", gpr->s10);
ffffffffc0200abe:	686c                	ld	a1,208(s0)
ffffffffc0200ac0:	00004517          	auipc	a0,0x4
ffffffffc0200ac4:	a6850513          	addi	a0,a0,-1432 # ffffffffc0204528 <commands+0x448>
ffffffffc0200ac8:	eccff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s11      0x%08x\n", gpr->s11);
ffffffffc0200acc:	6c6c                	ld	a1,216(s0)
ffffffffc0200ace:	00004517          	auipc	a0,0x4
ffffffffc0200ad2:	a7250513          	addi	a0,a0,-1422 # ffffffffc0204540 <commands+0x460>
ffffffffc0200ad6:	ebeff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t3       0x%08x\n", gpr->t3);
ffffffffc0200ada:	706c                	ld	a1,224(s0)
ffffffffc0200adc:	00004517          	auipc	a0,0x4
ffffffffc0200ae0:	a7c50513          	addi	a0,a0,-1412 # ffffffffc0204558 <commands+0x478>
ffffffffc0200ae4:	eb0ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t4       0x%08x\n", gpr->t4);
ffffffffc0200ae8:	746c                	ld	a1,232(s0)
ffffffffc0200aea:	00004517          	auipc	a0,0x4
ffffffffc0200aee:	a8650513          	addi	a0,a0,-1402 # ffffffffc0204570 <commands+0x490>
ffffffffc0200af2:	ea2ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t5       0x%08x\n", gpr->t5);
ffffffffc0200af6:	786c                	ld	a1,240(s0)
ffffffffc0200af8:	00004517          	auipc	a0,0x4
ffffffffc0200afc:	a9050513          	addi	a0,a0,-1392 # ffffffffc0204588 <commands+0x4a8>
ffffffffc0200b00:	e94ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b04:	7c6c                	ld	a1,248(s0)
}
ffffffffc0200b06:	6402                	ld	s0,0(sp)
ffffffffc0200b08:	60a2                	ld	ra,8(sp)
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b0a:	00004517          	auipc	a0,0x4
ffffffffc0200b0e:	a9650513          	addi	a0,a0,-1386 # ffffffffc02045a0 <commands+0x4c0>
}
ffffffffc0200b12:	0141                	addi	sp,sp,16
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b14:	e80ff06f          	j	ffffffffc0200194 <cprintf>

ffffffffc0200b18 <print_trapframe>:
void print_trapframe(struct trapframe *tf) {
ffffffffc0200b18:	1141                	addi	sp,sp,-16
ffffffffc0200b1a:	e022                	sd	s0,0(sp)
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b1c:	85aa                	mv	a1,a0
void print_trapframe(struct trapframe *tf) {
ffffffffc0200b1e:	842a                	mv	s0,a0
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b20:	00004517          	auipc	a0,0x4
ffffffffc0200b24:	a9850513          	addi	a0,a0,-1384 # ffffffffc02045b8 <commands+0x4d8>
void print_trapframe(struct trapframe *tf) {
ffffffffc0200b28:	e406                	sd	ra,8(sp)
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b2a:	e6aff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    print_regs(&tf->gpr);
ffffffffc0200b2e:	8522                	mv	a0,s0
ffffffffc0200b30:	e1bff0ef          	jal	ra,ffffffffc020094a <print_regs>
    cprintf("  status   0x%08x\n", tf->status);
ffffffffc0200b34:	10043583          	ld	a1,256(s0)
ffffffffc0200b38:	00004517          	auipc	a0,0x4
ffffffffc0200b3c:	a9850513          	addi	a0,a0,-1384 # ffffffffc02045d0 <commands+0x4f0>
ffffffffc0200b40:	e54ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  epc      0x%08x\n", tf->epc);
ffffffffc0200b44:	10843583          	ld	a1,264(s0)
ffffffffc0200b48:	00004517          	auipc	a0,0x4
ffffffffc0200b4c:	aa050513          	addi	a0,a0,-1376 # ffffffffc02045e8 <commands+0x508>
ffffffffc0200b50:	e44ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  badvaddr 0x%08x\n", tf->badvaddr);
ffffffffc0200b54:	11043583          	ld	a1,272(s0)
ffffffffc0200b58:	00004517          	auipc	a0,0x4
ffffffffc0200b5c:	aa850513          	addi	a0,a0,-1368 # ffffffffc0204600 <commands+0x520>
ffffffffc0200b60:	e34ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200b64:	11843583          	ld	a1,280(s0)
}
ffffffffc0200b68:	6402                	ld	s0,0(sp)
ffffffffc0200b6a:	60a2                	ld	ra,8(sp)
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200b6c:	00004517          	auipc	a0,0x4
ffffffffc0200b70:	aac50513          	addi	a0,a0,-1364 # ffffffffc0204618 <commands+0x538>
}
ffffffffc0200b74:	0141                	addi	sp,sp,16
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200b76:	e1eff06f          	j	ffffffffc0200194 <cprintf>

ffffffffc0200b7a <interrupt_handler>:

void interrupt_handler(struct trapframe *tf) {
    intptr_t cause = (tf->cause << 1) >> 1;
ffffffffc0200b7a:	11853783          	ld	a5,280(a0)
ffffffffc0200b7e:	472d                	li	a4,11
ffffffffc0200b80:	0786                	slli	a5,a5,0x1
ffffffffc0200b82:	8385                	srli	a5,a5,0x1
ffffffffc0200b84:	08f76363          	bltu	a4,a5,ffffffffc0200c0a <interrupt_handler+0x90>
ffffffffc0200b88:	00004717          	auipc	a4,0x4
ffffffffc0200b8c:	b7070713          	addi	a4,a4,-1168 # ffffffffc02046f8 <commands+0x618>
ffffffffc0200b90:	078a                	slli	a5,a5,0x2
ffffffffc0200b92:	97ba                	add	a5,a5,a4
ffffffffc0200b94:	439c                	lw	a5,0(a5)
ffffffffc0200b96:	97ba                	add	a5,a5,a4
ffffffffc0200b98:	8782                	jr	a5
            break;
        case IRQ_H_SOFT:
            cprintf("Hypervisor software interrupt\n");
            break;
        case IRQ_M_SOFT:
            cprintf("Machine software interrupt\n");
ffffffffc0200b9a:	00004517          	auipc	a0,0x4
ffffffffc0200b9e:	af650513          	addi	a0,a0,-1290 # ffffffffc0204690 <commands+0x5b0>
ffffffffc0200ba2:	df2ff06f          	j	ffffffffc0200194 <cprintf>
            cprintf("Hypervisor software interrupt\n");
ffffffffc0200ba6:	00004517          	auipc	a0,0x4
ffffffffc0200baa:	aca50513          	addi	a0,a0,-1334 # ffffffffc0204670 <commands+0x590>
ffffffffc0200bae:	de6ff06f          	j	ffffffffc0200194 <cprintf>
            cprintf("User software interrupt\n");
ffffffffc0200bb2:	00004517          	auipc	a0,0x4
ffffffffc0200bb6:	a7e50513          	addi	a0,a0,-1410 # ffffffffc0204630 <commands+0x550>
ffffffffc0200bba:	ddaff06f          	j	ffffffffc0200194 <cprintf>
            break;
        case IRQ_U_TIMER:
            cprintf("User Timer interrupt\n");
ffffffffc0200bbe:	00004517          	auipc	a0,0x4
ffffffffc0200bc2:	af250513          	addi	a0,a0,-1294 # ffffffffc02046b0 <commands+0x5d0>
ffffffffc0200bc6:	dceff06f          	j	ffffffffc0200194 <cprintf>
void interrupt_handler(struct trapframe *tf) {
ffffffffc0200bca:	1141                	addi	sp,sp,-16
ffffffffc0200bcc:	e406                	sd	ra,8(sp)
             *(2)计数器（ticks）加一
             *(3)当计数器加到100的时候，我们会输出一个`100ticks`表示我们触发了100次时钟中断，同时打印次数（num）加一
            * (4)判断打印次数，当打印次数为10时，调用<sbi.h>中的关机函数关机
            */
           // (1) 设置下次时钟中断
           clock_set_next_event();
ffffffffc0200bce:	921ff0ef          	jal	ra,ffffffffc02004ee <clock_set_next_event>
    
           // (2) 计数器加一
           ticks++;
ffffffffc0200bd2:	0000d797          	auipc	a5,0xd
ffffffffc0200bd6:	89e78793          	addi	a5,a5,-1890 # ffffffffc020d470 <ticks>
ffffffffc0200bda:	6398                	ld	a4,0(a5)
ffffffffc0200bdc:	0705                	addi	a4,a4,1
ffffffffc0200bde:	e398                	sd	a4,0(a5)
    
          // (3) 每100次中断输出一次
          if (ticks % TICK_NUM == 0) {
ffffffffc0200be0:	639c                	ld	a5,0(a5)
ffffffffc0200be2:	06400713          	li	a4,100
ffffffffc0200be6:	02e7f7b3          	remu	a5,a5,a4
ffffffffc0200bea:	c38d                	beqz	a5,ffffffffc0200c0c <interrupt_handler+0x92>
            break;
        default:
            print_trapframe(tf);
            break;
    }
}
ffffffffc0200bec:	60a2                	ld	ra,8(sp)
ffffffffc0200bee:	0141                	addi	sp,sp,16
ffffffffc0200bf0:	8082                	ret
            cprintf("Supervisor external interrupt\n");
ffffffffc0200bf2:	00004517          	auipc	a0,0x4
ffffffffc0200bf6:	ae650513          	addi	a0,a0,-1306 # ffffffffc02046d8 <commands+0x5f8>
ffffffffc0200bfa:	d9aff06f          	j	ffffffffc0200194 <cprintf>
            cprintf("Supervisor software interrupt\n");
ffffffffc0200bfe:	00004517          	auipc	a0,0x4
ffffffffc0200c02:	a5250513          	addi	a0,a0,-1454 # ffffffffc0204650 <commands+0x570>
ffffffffc0200c06:	d8eff06f          	j	ffffffffc0200194 <cprintf>
            print_trapframe(tf);
ffffffffc0200c0a:	b739                	j	ffffffffc0200b18 <print_trapframe>
    cprintf("%d ticks\n", TICK_NUM);
ffffffffc0200c0c:	06400593          	li	a1,100
ffffffffc0200c10:	00004517          	auipc	a0,0x4
ffffffffc0200c14:	ab850513          	addi	a0,a0,-1352 # ffffffffc02046c8 <commands+0x5e8>
ffffffffc0200c18:	d7cff0ef          	jal	ra,ffffffffc0200194 <cprintf>
          num++;
ffffffffc0200c1c:	0000d717          	auipc	a4,0xd
ffffffffc0200c20:	87470713          	addi	a4,a4,-1932 # ffffffffc020d490 <num>
ffffffffc0200c24:	431c                	lw	a5,0(a4)
          if (num == 10) {
ffffffffc0200c26:	46a9                	li	a3,10
          num++;
ffffffffc0200c28:	0017861b          	addiw	a2,a5,1
ffffffffc0200c2c:	c310                	sw	a2,0(a4)
          if (num == 10) {
ffffffffc0200c2e:	fad61fe3          	bne	a2,a3,ffffffffc0200bec <interrupt_handler+0x72>
	SBI_CALL_0(SBI_SHUTDOWN);
ffffffffc0200c32:	4501                	li	a0,0
ffffffffc0200c34:	4581                	li	a1,0
ffffffffc0200c36:	4601                	li	a2,0
ffffffffc0200c38:	48a1                	li	a7,8
ffffffffc0200c3a:	00000073          	ecall
}
ffffffffc0200c3e:	b77d                	j	ffffffffc0200bec <interrupt_handler+0x72>

ffffffffc0200c40 <exception_handler>:

void exception_handler(struct trapframe *tf) {
    switch (tf->cause) {
ffffffffc0200c40:	11853783          	ld	a5,280(a0)
void exception_handler(struct trapframe *tf) {
ffffffffc0200c44:	1141                	addi	sp,sp,-16
ffffffffc0200c46:	e022                	sd	s0,0(sp)
ffffffffc0200c48:	e406                	sd	ra,8(sp)
ffffffffc0200c4a:	472d                	li	a4,11
ffffffffc0200c4c:	842a                	mv	s0,a0
ffffffffc0200c4e:	04f76263          	bltu	a4,a5,ffffffffc0200c92 <exception_handler+0x52>
ffffffffc0200c52:	00004717          	auipc	a4,0x4
ffffffffc0200c56:	b6270713          	addi	a4,a4,-1182 # ffffffffc02047b4 <commands+0x6d4>
ffffffffc0200c5a:	078a                	slli	a5,a5,0x2
ffffffffc0200c5c:	97ba                	add	a5,a5,a4
ffffffffc0200c5e:	439c                	lw	a5,0(a5)
ffffffffc0200c60:	97ba                	add	a5,a5,a4
ffffffffc0200c62:	8782                	jr	a5
             /* LAB3 CHALLENGE3   2313265  */
            /*(1)输出指令异常类型（ Illegal instruction）
             *(2)输出异常指令地址
             *(3)更新 tf->epc寄存器
            */
           cprintf("Exception type: Illegal instruction\n");
ffffffffc0200c64:	00004517          	auipc	a0,0x4
ffffffffc0200c68:	ac450513          	addi	a0,a0,-1340 # ffffffffc0204728 <commands+0x648>
ffffffffc0200c6c:	d28ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
           cprintf("Illegal instruction caught at 0x%08x\n", tf->epc);
ffffffffc0200c70:	10843583          	ld	a1,264(s0)
ffffffffc0200c74:	00004517          	auipc	a0,0x4
ffffffffc0200c78:	adc50513          	addi	a0,a0,-1316 # ffffffffc0204750 <commands+0x670>
ffffffffc0200c7c:	d18ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
           tf->epc += 4;  // 跳过当前指令，继续执行下一条指令
ffffffffc0200c80:	10843783          	ld	a5,264(s0)
ffffffffc0200c84:	0791                	addi	a5,a5,4
ffffffffc0200c86:	10f43423          	sd	a5,264(s0)
            break;
        default:
            print_trapframe(tf);
            break;
    }
}
ffffffffc0200c8a:	60a2                	ld	ra,8(sp)
ffffffffc0200c8c:	6402                	ld	s0,0(sp)
ffffffffc0200c8e:	0141                	addi	sp,sp,16
ffffffffc0200c90:	8082                	ret
            print_trapframe(tf);
ffffffffc0200c92:	8522                	mv	a0,s0
}
ffffffffc0200c94:	6402                	ld	s0,0(sp)
ffffffffc0200c96:	60a2                	ld	ra,8(sp)
ffffffffc0200c98:	0141                	addi	sp,sp,16
            print_trapframe(tf);
ffffffffc0200c9a:	bdbd                	j	ffffffffc0200b18 <print_trapframe>
           cprintf("Exception type: breakpoint\n");
ffffffffc0200c9c:	00004517          	auipc	a0,0x4
ffffffffc0200ca0:	adc50513          	addi	a0,a0,-1316 # ffffffffc0204778 <commands+0x698>
ffffffffc0200ca4:	cf0ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
           cprintf("ebreak caught at 0x%08x\n", tf->epc);
ffffffffc0200ca8:	10843583          	ld	a1,264(s0)
ffffffffc0200cac:	00004517          	auipc	a0,0x4
ffffffffc0200cb0:	aec50513          	addi	a0,a0,-1300 # ffffffffc0204798 <commands+0x6b8>
ffffffffc0200cb4:	ce0ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
           tf->epc += 2;  // 跳过当前指令，继续执行下一条指令
ffffffffc0200cb8:	10843783          	ld	a5,264(s0)
}
ffffffffc0200cbc:	60a2                	ld	ra,8(sp)
           tf->epc += 2;  // 跳过当前指令，继续执行下一条指令
ffffffffc0200cbe:	0789                	addi	a5,a5,2
ffffffffc0200cc0:	10f43423          	sd	a5,264(s0)
}
ffffffffc0200cc4:	6402                	ld	s0,0(sp)
ffffffffc0200cc6:	0141                	addi	sp,sp,16
ffffffffc0200cc8:	8082                	ret

ffffffffc0200cca <trap>:

static inline void trap_dispatch(struct trapframe *tf) {
    if ((intptr_t)tf->cause < 0) {
ffffffffc0200cca:	11853783          	ld	a5,280(a0)
ffffffffc0200cce:	0007c363          	bltz	a5,ffffffffc0200cd4 <trap+0xa>
        // interrupts
        interrupt_handler(tf);
    } else {
        // exceptions
        exception_handler(tf);
ffffffffc0200cd2:	b7bd                	j	ffffffffc0200c40 <exception_handler>
        interrupt_handler(tf);
ffffffffc0200cd4:	b55d                	j	ffffffffc0200b7a <interrupt_handler>
	...

ffffffffc0200cd8 <__alltraps>:
    .endm

    .globl __alltraps
    .align(2)
__alltraps:
    SAVE_ALL
ffffffffc0200cd8:	14011073          	csrw	sscratch,sp
ffffffffc0200cdc:	712d                	addi	sp,sp,-288
ffffffffc0200cde:	e002                	sd	zero,0(sp)
ffffffffc0200ce0:	e406                	sd	ra,8(sp)
ffffffffc0200ce2:	ec0e                	sd	gp,24(sp)
ffffffffc0200ce4:	f012                	sd	tp,32(sp)
ffffffffc0200ce6:	f416                	sd	t0,40(sp)
ffffffffc0200ce8:	f81a                	sd	t1,48(sp)
ffffffffc0200cea:	fc1e                	sd	t2,56(sp)
ffffffffc0200cec:	e0a2                	sd	s0,64(sp)
ffffffffc0200cee:	e4a6                	sd	s1,72(sp)
ffffffffc0200cf0:	e8aa                	sd	a0,80(sp)
ffffffffc0200cf2:	ecae                	sd	a1,88(sp)
ffffffffc0200cf4:	f0b2                	sd	a2,96(sp)
ffffffffc0200cf6:	f4b6                	sd	a3,104(sp)
ffffffffc0200cf8:	f8ba                	sd	a4,112(sp)
ffffffffc0200cfa:	fcbe                	sd	a5,120(sp)
ffffffffc0200cfc:	e142                	sd	a6,128(sp)
ffffffffc0200cfe:	e546                	sd	a7,136(sp)
ffffffffc0200d00:	e94a                	sd	s2,144(sp)
ffffffffc0200d02:	ed4e                	sd	s3,152(sp)
ffffffffc0200d04:	f152                	sd	s4,160(sp)
ffffffffc0200d06:	f556                	sd	s5,168(sp)
ffffffffc0200d08:	f95a                	sd	s6,176(sp)
ffffffffc0200d0a:	fd5e                	sd	s7,184(sp)
ffffffffc0200d0c:	e1e2                	sd	s8,192(sp)
ffffffffc0200d0e:	e5e6                	sd	s9,200(sp)
ffffffffc0200d10:	e9ea                	sd	s10,208(sp)
ffffffffc0200d12:	edee                	sd	s11,216(sp)
ffffffffc0200d14:	f1f2                	sd	t3,224(sp)
ffffffffc0200d16:	f5f6                	sd	t4,232(sp)
ffffffffc0200d18:	f9fa                	sd	t5,240(sp)
ffffffffc0200d1a:	fdfe                	sd	t6,248(sp)
ffffffffc0200d1c:	14001473          	csrrw	s0,sscratch,zero
ffffffffc0200d20:	100024f3          	csrr	s1,sstatus
ffffffffc0200d24:	14102973          	csrr	s2,sepc
ffffffffc0200d28:	143029f3          	csrr	s3,stval
ffffffffc0200d2c:	14202a73          	csrr	s4,scause
ffffffffc0200d30:	e822                	sd	s0,16(sp)
ffffffffc0200d32:	e226                	sd	s1,256(sp)
ffffffffc0200d34:	e64a                	sd	s2,264(sp)
ffffffffc0200d36:	ea4e                	sd	s3,272(sp)
ffffffffc0200d38:	ee52                	sd	s4,280(sp)

    move  a0, sp
ffffffffc0200d3a:	850a                	mv	a0,sp
    jal trap
ffffffffc0200d3c:	f8fff0ef          	jal	ra,ffffffffc0200cca <trap>

ffffffffc0200d40 <__trapret>:
    # sp should be the same as before "jal trap"

    .globl __trapret
__trapret:
    RESTORE_ALL
ffffffffc0200d40:	6492                	ld	s1,256(sp)
ffffffffc0200d42:	6932                	ld	s2,264(sp)
ffffffffc0200d44:	10049073          	csrw	sstatus,s1
ffffffffc0200d48:	14191073          	csrw	sepc,s2
ffffffffc0200d4c:	60a2                	ld	ra,8(sp)
ffffffffc0200d4e:	61e2                	ld	gp,24(sp)
ffffffffc0200d50:	7202                	ld	tp,32(sp)
ffffffffc0200d52:	72a2                	ld	t0,40(sp)
ffffffffc0200d54:	7342                	ld	t1,48(sp)
ffffffffc0200d56:	73e2                	ld	t2,56(sp)
ffffffffc0200d58:	6406                	ld	s0,64(sp)
ffffffffc0200d5a:	64a6                	ld	s1,72(sp)
ffffffffc0200d5c:	6546                	ld	a0,80(sp)
ffffffffc0200d5e:	65e6                	ld	a1,88(sp)
ffffffffc0200d60:	7606                	ld	a2,96(sp)
ffffffffc0200d62:	76a6                	ld	a3,104(sp)
ffffffffc0200d64:	7746                	ld	a4,112(sp)
ffffffffc0200d66:	77e6                	ld	a5,120(sp)
ffffffffc0200d68:	680a                	ld	a6,128(sp)
ffffffffc0200d6a:	68aa                	ld	a7,136(sp)
ffffffffc0200d6c:	694a                	ld	s2,144(sp)
ffffffffc0200d6e:	69ea                	ld	s3,152(sp)
ffffffffc0200d70:	7a0a                	ld	s4,160(sp)
ffffffffc0200d72:	7aaa                	ld	s5,168(sp)
ffffffffc0200d74:	7b4a                	ld	s6,176(sp)
ffffffffc0200d76:	7bea                	ld	s7,184(sp)
ffffffffc0200d78:	6c0e                	ld	s8,192(sp)
ffffffffc0200d7a:	6cae                	ld	s9,200(sp)
ffffffffc0200d7c:	6d4e                	ld	s10,208(sp)
ffffffffc0200d7e:	6dee                	ld	s11,216(sp)
ffffffffc0200d80:	7e0e                	ld	t3,224(sp)
ffffffffc0200d82:	7eae                	ld	t4,232(sp)
ffffffffc0200d84:	7f4e                	ld	t5,240(sp)
ffffffffc0200d86:	7fee                	ld	t6,248(sp)
ffffffffc0200d88:	6142                	ld	sp,16(sp)
    # return from supervisor call
    sret
ffffffffc0200d8a:	10200073          	sret

ffffffffc0200d8e <forkrets>:
    .globl forkrets
    forkrets:
    # set stack to this new process's trapframe
    move sp, a0
ffffffffc0200d8e:	812a                	mv	sp,a0
ffffffffc0200d90:	bf45                	j	ffffffffc0200d40 <__trapret>

ffffffffc0200d92 <default_init>:
 * list_init - initialize a new entry
 * @elm:        new entry to be initialized
 * */
static inline void
list_init(list_entry_t *elm) {
    elm->prev = elm->next = elm;
ffffffffc0200d92:	00008797          	auipc	a5,0x8
ffffffffc0200d96:	69e78793          	addi	a5,a5,1694 # ffffffffc0209430 <free_area>
ffffffffc0200d9a:	e79c                	sd	a5,8(a5)
ffffffffc0200d9c:	e39c                	sd	a5,0(a5)
#define nr_free (free_area.nr_free)

static void
default_init(void) {
    list_init(&free_list);
    nr_free = 0;
ffffffffc0200d9e:	0007a823          	sw	zero,16(a5)
}
ffffffffc0200da2:	8082                	ret

ffffffffc0200da4 <default_nr_free_pages>:
}

static size_t
default_nr_free_pages(void) {
    return nr_free;
}
ffffffffc0200da4:	00008517          	auipc	a0,0x8
ffffffffc0200da8:	69c56503          	lwu	a0,1692(a0) # ffffffffc0209440 <free_area+0x10>
ffffffffc0200dac:	8082                	ret

ffffffffc0200dae <default_check>:
}

// LAB2: below code is used to check the first fit allocation algorithm 
// NOTICE: You SHOULD NOT CHANGE basic_check, default_check functions!
static void
default_check(void) {
ffffffffc0200dae:	715d                	addi	sp,sp,-80
ffffffffc0200db0:	e0a2                	sd	s0,64(sp)
 * list_next - get the next entry
 * @listelm:    the list head
 **/
static inline list_entry_t *
list_next(list_entry_t *listelm) {
    return listelm->next;
ffffffffc0200db2:	00008417          	auipc	s0,0x8
ffffffffc0200db6:	67e40413          	addi	s0,s0,1662 # ffffffffc0209430 <free_area>
ffffffffc0200dba:	641c                	ld	a5,8(s0)
ffffffffc0200dbc:	e486                	sd	ra,72(sp)
ffffffffc0200dbe:	fc26                	sd	s1,56(sp)
ffffffffc0200dc0:	f84a                	sd	s2,48(sp)
ffffffffc0200dc2:	f44e                	sd	s3,40(sp)
ffffffffc0200dc4:	f052                	sd	s4,32(sp)
ffffffffc0200dc6:	ec56                	sd	s5,24(sp)
ffffffffc0200dc8:	e85a                	sd	s6,16(sp)
ffffffffc0200dca:	e45e                	sd	s7,8(sp)
ffffffffc0200dcc:	e062                	sd	s8,0(sp)
    int count = 0, total = 0;
    list_entry_t *le = &free_list;
    while ((le = list_next(le)) != &free_list) {
ffffffffc0200dce:	2a878d63          	beq	a5,s0,ffffffffc0201088 <default_check+0x2da>
    int count = 0, total = 0;
ffffffffc0200dd2:	4481                	li	s1,0
ffffffffc0200dd4:	4901                	li	s2,0
 * test_bit - Determine whether a bit is set
 * @nr:     the bit to test
 * @addr:   the address to count from
 * */
static inline bool test_bit(int nr, volatile void *addr) {
    return (((*(volatile unsigned long *)addr) >> nr) & 1);
ffffffffc0200dd6:	ff07b703          	ld	a4,-16(a5)
        struct Page *p = le2page(le, page_link);
        assert(PageProperty(p));
ffffffffc0200dda:	8b09                	andi	a4,a4,2
ffffffffc0200ddc:	2a070a63          	beqz	a4,ffffffffc0201090 <default_check+0x2e2>
        count ++, total += p->property;
ffffffffc0200de0:	ff87a703          	lw	a4,-8(a5)
ffffffffc0200de4:	679c                	ld	a5,8(a5)
ffffffffc0200de6:	2905                	addiw	s2,s2,1
ffffffffc0200de8:	9cb9                	addw	s1,s1,a4
    while ((le = list_next(le)) != &free_list) {
ffffffffc0200dea:	fe8796e3          	bne	a5,s0,ffffffffc0200dd6 <default_check+0x28>
    }
    assert(total == nr_free_pages());
ffffffffc0200dee:	89a6                	mv	s3,s1
ffffffffc0200df0:	6db000ef          	jal	ra,ffffffffc0201cca <nr_free_pages>
ffffffffc0200df4:	6f351e63          	bne	a0,s3,ffffffffc02014f0 <default_check+0x742>
    assert((p0 = alloc_page()) != NULL);
ffffffffc0200df8:	4505                	li	a0,1
ffffffffc0200dfa:	653000ef          	jal	ra,ffffffffc0201c4c <alloc_pages>
ffffffffc0200dfe:	8aaa                	mv	s5,a0
ffffffffc0200e00:	42050863          	beqz	a0,ffffffffc0201230 <default_check+0x482>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0200e04:	4505                	li	a0,1
ffffffffc0200e06:	647000ef          	jal	ra,ffffffffc0201c4c <alloc_pages>
ffffffffc0200e0a:	89aa                	mv	s3,a0
ffffffffc0200e0c:	70050263          	beqz	a0,ffffffffc0201510 <default_check+0x762>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0200e10:	4505                	li	a0,1
ffffffffc0200e12:	63b000ef          	jal	ra,ffffffffc0201c4c <alloc_pages>
ffffffffc0200e16:	8a2a                	mv	s4,a0
ffffffffc0200e18:	48050c63          	beqz	a0,ffffffffc02012b0 <default_check+0x502>
    assert(p0 != p1 && p0 != p2 && p1 != p2);
ffffffffc0200e1c:	293a8a63          	beq	s5,s3,ffffffffc02010b0 <default_check+0x302>
ffffffffc0200e20:	28aa8863          	beq	s5,a0,ffffffffc02010b0 <default_check+0x302>
ffffffffc0200e24:	28a98663          	beq	s3,a0,ffffffffc02010b0 <default_check+0x302>
    assert(page_ref(p0) == 0 && page_ref(p1) == 0 && page_ref(p2) == 0);
ffffffffc0200e28:	000aa783          	lw	a5,0(s5)
ffffffffc0200e2c:	2a079263          	bnez	a5,ffffffffc02010d0 <default_check+0x322>
ffffffffc0200e30:	0009a783          	lw	a5,0(s3)
ffffffffc0200e34:	28079e63          	bnez	a5,ffffffffc02010d0 <default_check+0x322>
ffffffffc0200e38:	411c                	lw	a5,0(a0)
ffffffffc0200e3a:	28079b63          	bnez	a5,ffffffffc02010d0 <default_check+0x322>
extern uint_t va_pa_offset;

static inline ppn_t
page2ppn(struct Page *page)
{
    return page - pages + nbase;
ffffffffc0200e3e:	0000c797          	auipc	a5,0xc
ffffffffc0200e42:	67a7b783          	ld	a5,1658(a5) # ffffffffc020d4b8 <pages>
ffffffffc0200e46:	40fa8733          	sub	a4,s5,a5
ffffffffc0200e4a:	00005617          	auipc	a2,0x5
ffffffffc0200e4e:	a7663603          	ld	a2,-1418(a2) # ffffffffc02058c0 <nbase>
ffffffffc0200e52:	8719                	srai	a4,a4,0x6
ffffffffc0200e54:	9732                	add	a4,a4,a2
    assert(page2pa(p0) < npage * PGSIZE);
ffffffffc0200e56:	0000c697          	auipc	a3,0xc
ffffffffc0200e5a:	65a6b683          	ld	a3,1626(a3) # ffffffffc020d4b0 <npage>
ffffffffc0200e5e:	06b2                	slli	a3,a3,0xc
}

static inline uintptr_t
page2pa(struct Page *page)
{
    return page2ppn(page) << PGSHIFT;
ffffffffc0200e60:	0732                	slli	a4,a4,0xc
ffffffffc0200e62:	28d77763          	bgeu	a4,a3,ffffffffc02010f0 <default_check+0x342>
    return page - pages + nbase;
ffffffffc0200e66:	40f98733          	sub	a4,s3,a5
ffffffffc0200e6a:	8719                	srai	a4,a4,0x6
ffffffffc0200e6c:	9732                	add	a4,a4,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc0200e6e:	0732                	slli	a4,a4,0xc
    assert(page2pa(p1) < npage * PGSIZE);
ffffffffc0200e70:	4cd77063          	bgeu	a4,a3,ffffffffc0201330 <default_check+0x582>
    return page - pages + nbase;
ffffffffc0200e74:	40f507b3          	sub	a5,a0,a5
ffffffffc0200e78:	8799                	srai	a5,a5,0x6
ffffffffc0200e7a:	97b2                	add	a5,a5,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc0200e7c:	07b2                	slli	a5,a5,0xc
    assert(page2pa(p2) < npage * PGSIZE);
ffffffffc0200e7e:	30d7f963          	bgeu	a5,a3,ffffffffc0201190 <default_check+0x3e2>
    assert(alloc_page() == NULL);
ffffffffc0200e82:	4505                	li	a0,1
    list_entry_t free_list_store = free_list;
ffffffffc0200e84:	00043c03          	ld	s8,0(s0)
ffffffffc0200e88:	00843b83          	ld	s7,8(s0)
    unsigned int nr_free_store = nr_free;
ffffffffc0200e8c:	01042b03          	lw	s6,16(s0)
    elm->prev = elm->next = elm;
ffffffffc0200e90:	e400                	sd	s0,8(s0)
ffffffffc0200e92:	e000                	sd	s0,0(s0)
    nr_free = 0;
ffffffffc0200e94:	00008797          	auipc	a5,0x8
ffffffffc0200e98:	5a07a623          	sw	zero,1452(a5) # ffffffffc0209440 <free_area+0x10>
    assert(alloc_page() == NULL);
ffffffffc0200e9c:	5b1000ef          	jal	ra,ffffffffc0201c4c <alloc_pages>
ffffffffc0200ea0:	2c051863          	bnez	a0,ffffffffc0201170 <default_check+0x3c2>
    free_page(p0);
ffffffffc0200ea4:	4585                	li	a1,1
ffffffffc0200ea6:	8556                	mv	a0,s5
ffffffffc0200ea8:	5e3000ef          	jal	ra,ffffffffc0201c8a <free_pages>
    free_page(p1);
ffffffffc0200eac:	4585                	li	a1,1
ffffffffc0200eae:	854e                	mv	a0,s3
ffffffffc0200eb0:	5db000ef          	jal	ra,ffffffffc0201c8a <free_pages>
    free_page(p2);
ffffffffc0200eb4:	4585                	li	a1,1
ffffffffc0200eb6:	8552                	mv	a0,s4
ffffffffc0200eb8:	5d3000ef          	jal	ra,ffffffffc0201c8a <free_pages>
    assert(nr_free == 3);
ffffffffc0200ebc:	4818                	lw	a4,16(s0)
ffffffffc0200ebe:	478d                	li	a5,3
ffffffffc0200ec0:	28f71863          	bne	a4,a5,ffffffffc0201150 <default_check+0x3a2>
    assert((p0 = alloc_page()) != NULL);
ffffffffc0200ec4:	4505                	li	a0,1
ffffffffc0200ec6:	587000ef          	jal	ra,ffffffffc0201c4c <alloc_pages>
ffffffffc0200eca:	89aa                	mv	s3,a0
ffffffffc0200ecc:	26050263          	beqz	a0,ffffffffc0201130 <default_check+0x382>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0200ed0:	4505                	li	a0,1
ffffffffc0200ed2:	57b000ef          	jal	ra,ffffffffc0201c4c <alloc_pages>
ffffffffc0200ed6:	8aaa                	mv	s5,a0
ffffffffc0200ed8:	3a050c63          	beqz	a0,ffffffffc0201290 <default_check+0x4e2>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0200edc:	4505                	li	a0,1
ffffffffc0200ede:	56f000ef          	jal	ra,ffffffffc0201c4c <alloc_pages>
ffffffffc0200ee2:	8a2a                	mv	s4,a0
ffffffffc0200ee4:	38050663          	beqz	a0,ffffffffc0201270 <default_check+0x4c2>
    assert(alloc_page() == NULL);
ffffffffc0200ee8:	4505                	li	a0,1
ffffffffc0200eea:	563000ef          	jal	ra,ffffffffc0201c4c <alloc_pages>
ffffffffc0200eee:	36051163          	bnez	a0,ffffffffc0201250 <default_check+0x4a2>
    free_page(p0);
ffffffffc0200ef2:	4585                	li	a1,1
ffffffffc0200ef4:	854e                	mv	a0,s3
ffffffffc0200ef6:	595000ef          	jal	ra,ffffffffc0201c8a <free_pages>
    assert(!list_empty(&free_list));
ffffffffc0200efa:	641c                	ld	a5,8(s0)
ffffffffc0200efc:	20878a63          	beq	a5,s0,ffffffffc0201110 <default_check+0x362>
    assert((p = alloc_page()) == p0);
ffffffffc0200f00:	4505                	li	a0,1
ffffffffc0200f02:	54b000ef          	jal	ra,ffffffffc0201c4c <alloc_pages>
ffffffffc0200f06:	30a99563          	bne	s3,a0,ffffffffc0201210 <default_check+0x462>
    assert(alloc_page() == NULL);
ffffffffc0200f0a:	4505                	li	a0,1
ffffffffc0200f0c:	541000ef          	jal	ra,ffffffffc0201c4c <alloc_pages>
ffffffffc0200f10:	2e051063          	bnez	a0,ffffffffc02011f0 <default_check+0x442>
    assert(nr_free == 0);
ffffffffc0200f14:	481c                	lw	a5,16(s0)
ffffffffc0200f16:	2a079d63          	bnez	a5,ffffffffc02011d0 <default_check+0x422>
    free_page(p);
ffffffffc0200f1a:	854e                	mv	a0,s3
ffffffffc0200f1c:	4585                	li	a1,1
    free_list = free_list_store;
ffffffffc0200f1e:	01843023          	sd	s8,0(s0)
ffffffffc0200f22:	01743423          	sd	s7,8(s0)
    nr_free = nr_free_store;
ffffffffc0200f26:	01642823          	sw	s6,16(s0)
    free_page(p);
ffffffffc0200f2a:	561000ef          	jal	ra,ffffffffc0201c8a <free_pages>
    free_page(p1);
ffffffffc0200f2e:	4585                	li	a1,1
ffffffffc0200f30:	8556                	mv	a0,s5
ffffffffc0200f32:	559000ef          	jal	ra,ffffffffc0201c8a <free_pages>
    free_page(p2);
ffffffffc0200f36:	4585                	li	a1,1
ffffffffc0200f38:	8552                	mv	a0,s4
ffffffffc0200f3a:	551000ef          	jal	ra,ffffffffc0201c8a <free_pages>

    basic_check();

    struct Page *p0 = alloc_pages(5), *p1, *p2;
ffffffffc0200f3e:	4515                	li	a0,5
ffffffffc0200f40:	50d000ef          	jal	ra,ffffffffc0201c4c <alloc_pages>
ffffffffc0200f44:	89aa                	mv	s3,a0
    assert(p0 != NULL);
ffffffffc0200f46:	26050563          	beqz	a0,ffffffffc02011b0 <default_check+0x402>
ffffffffc0200f4a:	651c                	ld	a5,8(a0)
ffffffffc0200f4c:	8385                	srli	a5,a5,0x1
    assert(!PageProperty(p0));
ffffffffc0200f4e:	8b85                	andi	a5,a5,1
ffffffffc0200f50:	54079063          	bnez	a5,ffffffffc0201490 <default_check+0x6e2>

    list_entry_t free_list_store = free_list;
    list_init(&free_list);
    assert(list_empty(&free_list));
    assert(alloc_page() == NULL);
ffffffffc0200f54:	4505                	li	a0,1
    list_entry_t free_list_store = free_list;
ffffffffc0200f56:	00043b03          	ld	s6,0(s0)
ffffffffc0200f5a:	00843a83          	ld	s5,8(s0)
ffffffffc0200f5e:	e000                	sd	s0,0(s0)
ffffffffc0200f60:	e400                	sd	s0,8(s0)
    assert(alloc_page() == NULL);
ffffffffc0200f62:	4eb000ef          	jal	ra,ffffffffc0201c4c <alloc_pages>
ffffffffc0200f66:	50051563          	bnez	a0,ffffffffc0201470 <default_check+0x6c2>

    unsigned int nr_free_store = nr_free;
    nr_free = 0;

    free_pages(p0 + 2, 3);
ffffffffc0200f6a:	08098a13          	addi	s4,s3,128
ffffffffc0200f6e:	8552                	mv	a0,s4
ffffffffc0200f70:	458d                	li	a1,3
    unsigned int nr_free_store = nr_free;
ffffffffc0200f72:	01042b83          	lw	s7,16(s0)
    nr_free = 0;
ffffffffc0200f76:	00008797          	auipc	a5,0x8
ffffffffc0200f7a:	4c07a523          	sw	zero,1226(a5) # ffffffffc0209440 <free_area+0x10>
    free_pages(p0 + 2, 3);
ffffffffc0200f7e:	50d000ef          	jal	ra,ffffffffc0201c8a <free_pages>
    assert(alloc_pages(4) == NULL);
ffffffffc0200f82:	4511                	li	a0,4
ffffffffc0200f84:	4c9000ef          	jal	ra,ffffffffc0201c4c <alloc_pages>
ffffffffc0200f88:	4c051463          	bnez	a0,ffffffffc0201450 <default_check+0x6a2>
ffffffffc0200f8c:	0889b783          	ld	a5,136(s3)
ffffffffc0200f90:	8385                	srli	a5,a5,0x1
    assert(PageProperty(p0 + 2) && p0[2].property == 3);
ffffffffc0200f92:	8b85                	andi	a5,a5,1
ffffffffc0200f94:	48078e63          	beqz	a5,ffffffffc0201430 <default_check+0x682>
ffffffffc0200f98:	0909a703          	lw	a4,144(s3)
ffffffffc0200f9c:	478d                	li	a5,3
ffffffffc0200f9e:	48f71963          	bne	a4,a5,ffffffffc0201430 <default_check+0x682>
    assert((p1 = alloc_pages(3)) != NULL);
ffffffffc0200fa2:	450d                	li	a0,3
ffffffffc0200fa4:	4a9000ef          	jal	ra,ffffffffc0201c4c <alloc_pages>
ffffffffc0200fa8:	8c2a                	mv	s8,a0
ffffffffc0200faa:	46050363          	beqz	a0,ffffffffc0201410 <default_check+0x662>
    assert(alloc_page() == NULL);
ffffffffc0200fae:	4505                	li	a0,1
ffffffffc0200fb0:	49d000ef          	jal	ra,ffffffffc0201c4c <alloc_pages>
ffffffffc0200fb4:	42051e63          	bnez	a0,ffffffffc02013f0 <default_check+0x642>
    assert(p0 + 2 == p1);
ffffffffc0200fb8:	418a1c63          	bne	s4,s8,ffffffffc02013d0 <default_check+0x622>

    p2 = p0 + 1;
    free_page(p0);
ffffffffc0200fbc:	4585                	li	a1,1
ffffffffc0200fbe:	854e                	mv	a0,s3
ffffffffc0200fc0:	4cb000ef          	jal	ra,ffffffffc0201c8a <free_pages>
    free_pages(p1, 3);
ffffffffc0200fc4:	458d                	li	a1,3
ffffffffc0200fc6:	8552                	mv	a0,s4
ffffffffc0200fc8:	4c3000ef          	jal	ra,ffffffffc0201c8a <free_pages>
ffffffffc0200fcc:	0089b783          	ld	a5,8(s3)
    p2 = p0 + 1;
ffffffffc0200fd0:	04098c13          	addi	s8,s3,64
ffffffffc0200fd4:	8385                	srli	a5,a5,0x1
    assert(PageProperty(p0) && p0->property == 1);
ffffffffc0200fd6:	8b85                	andi	a5,a5,1
ffffffffc0200fd8:	3c078c63          	beqz	a5,ffffffffc02013b0 <default_check+0x602>
ffffffffc0200fdc:	0109a703          	lw	a4,16(s3)
ffffffffc0200fe0:	4785                	li	a5,1
ffffffffc0200fe2:	3cf71763          	bne	a4,a5,ffffffffc02013b0 <default_check+0x602>
ffffffffc0200fe6:	008a3783          	ld	a5,8(s4)
ffffffffc0200fea:	8385                	srli	a5,a5,0x1
    assert(PageProperty(p1) && p1->property == 3);
ffffffffc0200fec:	8b85                	andi	a5,a5,1
ffffffffc0200fee:	3a078163          	beqz	a5,ffffffffc0201390 <default_check+0x5e2>
ffffffffc0200ff2:	010a2703          	lw	a4,16(s4)
ffffffffc0200ff6:	478d                	li	a5,3
ffffffffc0200ff8:	38f71c63          	bne	a4,a5,ffffffffc0201390 <default_check+0x5e2>

    assert((p0 = alloc_page()) == p2 - 1);
ffffffffc0200ffc:	4505                	li	a0,1
ffffffffc0200ffe:	44f000ef          	jal	ra,ffffffffc0201c4c <alloc_pages>
ffffffffc0201002:	36a99763          	bne	s3,a0,ffffffffc0201370 <default_check+0x5c2>
    free_page(p0);
ffffffffc0201006:	4585                	li	a1,1
ffffffffc0201008:	483000ef          	jal	ra,ffffffffc0201c8a <free_pages>
    assert((p0 = alloc_pages(2)) == p2 + 1);
ffffffffc020100c:	4509                	li	a0,2
ffffffffc020100e:	43f000ef          	jal	ra,ffffffffc0201c4c <alloc_pages>
ffffffffc0201012:	32aa1f63          	bne	s4,a0,ffffffffc0201350 <default_check+0x5a2>

    free_pages(p0, 2);
ffffffffc0201016:	4589                	li	a1,2
ffffffffc0201018:	473000ef          	jal	ra,ffffffffc0201c8a <free_pages>
    free_page(p2);
ffffffffc020101c:	4585                	li	a1,1
ffffffffc020101e:	8562                	mv	a0,s8
ffffffffc0201020:	46b000ef          	jal	ra,ffffffffc0201c8a <free_pages>

    assert((p0 = alloc_pages(5)) != NULL);
ffffffffc0201024:	4515                	li	a0,5
ffffffffc0201026:	427000ef          	jal	ra,ffffffffc0201c4c <alloc_pages>
ffffffffc020102a:	89aa                	mv	s3,a0
ffffffffc020102c:	48050263          	beqz	a0,ffffffffc02014b0 <default_check+0x702>
    assert(alloc_page() == NULL);
ffffffffc0201030:	4505                	li	a0,1
ffffffffc0201032:	41b000ef          	jal	ra,ffffffffc0201c4c <alloc_pages>
ffffffffc0201036:	2c051d63          	bnez	a0,ffffffffc0201310 <default_check+0x562>

    assert(nr_free == 0);
ffffffffc020103a:	481c                	lw	a5,16(s0)
ffffffffc020103c:	2a079a63          	bnez	a5,ffffffffc02012f0 <default_check+0x542>
    nr_free = nr_free_store;

    free_list = free_list_store;
    free_pages(p0, 5);
ffffffffc0201040:	4595                	li	a1,5
ffffffffc0201042:	854e                	mv	a0,s3
    nr_free = nr_free_store;
ffffffffc0201044:	01742823          	sw	s7,16(s0)
    free_list = free_list_store;
ffffffffc0201048:	01643023          	sd	s6,0(s0)
ffffffffc020104c:	01543423          	sd	s5,8(s0)
    free_pages(p0, 5);
ffffffffc0201050:	43b000ef          	jal	ra,ffffffffc0201c8a <free_pages>
    return listelm->next;
ffffffffc0201054:	641c                	ld	a5,8(s0)

    le = &free_list;
    while ((le = list_next(le)) != &free_list) {
ffffffffc0201056:	00878963          	beq	a5,s0,ffffffffc0201068 <default_check+0x2ba>
        struct Page *p = le2page(le, page_link);
        count --, total -= p->property;
ffffffffc020105a:	ff87a703          	lw	a4,-8(a5)
ffffffffc020105e:	679c                	ld	a5,8(a5)
ffffffffc0201060:	397d                	addiw	s2,s2,-1
ffffffffc0201062:	9c99                	subw	s1,s1,a4
    while ((le = list_next(le)) != &free_list) {
ffffffffc0201064:	fe879be3          	bne	a5,s0,ffffffffc020105a <default_check+0x2ac>
    }
    assert(count == 0);
ffffffffc0201068:	26091463          	bnez	s2,ffffffffc02012d0 <default_check+0x522>
    assert(total == 0);
ffffffffc020106c:	46049263          	bnez	s1,ffffffffc02014d0 <default_check+0x722>
}
ffffffffc0201070:	60a6                	ld	ra,72(sp)
ffffffffc0201072:	6406                	ld	s0,64(sp)
ffffffffc0201074:	74e2                	ld	s1,56(sp)
ffffffffc0201076:	7942                	ld	s2,48(sp)
ffffffffc0201078:	79a2                	ld	s3,40(sp)
ffffffffc020107a:	7a02                	ld	s4,32(sp)
ffffffffc020107c:	6ae2                	ld	s5,24(sp)
ffffffffc020107e:	6b42                	ld	s6,16(sp)
ffffffffc0201080:	6ba2                	ld	s7,8(sp)
ffffffffc0201082:	6c02                	ld	s8,0(sp)
ffffffffc0201084:	6161                	addi	sp,sp,80
ffffffffc0201086:	8082                	ret
    while ((le = list_next(le)) != &free_list) {
ffffffffc0201088:	4981                	li	s3,0
    int count = 0, total = 0;
ffffffffc020108a:	4481                	li	s1,0
ffffffffc020108c:	4901                	li	s2,0
ffffffffc020108e:	b38d                	j	ffffffffc0200df0 <default_check+0x42>
        assert(PageProperty(p));
ffffffffc0201090:	00003697          	auipc	a3,0x3
ffffffffc0201094:	75868693          	addi	a3,a3,1880 # ffffffffc02047e8 <commands+0x708>
ffffffffc0201098:	00003617          	auipc	a2,0x3
ffffffffc020109c:	76060613          	addi	a2,a2,1888 # ffffffffc02047f8 <commands+0x718>
ffffffffc02010a0:	0f000593          	li	a1,240
ffffffffc02010a4:	00003517          	auipc	a0,0x3
ffffffffc02010a8:	76c50513          	addi	a0,a0,1900 # ffffffffc0204810 <commands+0x730>
ffffffffc02010ac:	baeff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(p0 != p1 && p0 != p2 && p1 != p2);
ffffffffc02010b0:	00003697          	auipc	a3,0x3
ffffffffc02010b4:	7f868693          	addi	a3,a3,2040 # ffffffffc02048a8 <commands+0x7c8>
ffffffffc02010b8:	00003617          	auipc	a2,0x3
ffffffffc02010bc:	74060613          	addi	a2,a2,1856 # ffffffffc02047f8 <commands+0x718>
ffffffffc02010c0:	0bd00593          	li	a1,189
ffffffffc02010c4:	00003517          	auipc	a0,0x3
ffffffffc02010c8:	74c50513          	addi	a0,a0,1868 # ffffffffc0204810 <commands+0x730>
ffffffffc02010cc:	b8eff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(page_ref(p0) == 0 && page_ref(p1) == 0 && page_ref(p2) == 0);
ffffffffc02010d0:	00004697          	auipc	a3,0x4
ffffffffc02010d4:	80068693          	addi	a3,a3,-2048 # ffffffffc02048d0 <commands+0x7f0>
ffffffffc02010d8:	00003617          	auipc	a2,0x3
ffffffffc02010dc:	72060613          	addi	a2,a2,1824 # ffffffffc02047f8 <commands+0x718>
ffffffffc02010e0:	0be00593          	li	a1,190
ffffffffc02010e4:	00003517          	auipc	a0,0x3
ffffffffc02010e8:	72c50513          	addi	a0,a0,1836 # ffffffffc0204810 <commands+0x730>
ffffffffc02010ec:	b6eff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(page2pa(p0) < npage * PGSIZE);
ffffffffc02010f0:	00004697          	auipc	a3,0x4
ffffffffc02010f4:	82068693          	addi	a3,a3,-2016 # ffffffffc0204910 <commands+0x830>
ffffffffc02010f8:	00003617          	auipc	a2,0x3
ffffffffc02010fc:	70060613          	addi	a2,a2,1792 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201100:	0c000593          	li	a1,192
ffffffffc0201104:	00003517          	auipc	a0,0x3
ffffffffc0201108:	70c50513          	addi	a0,a0,1804 # ffffffffc0204810 <commands+0x730>
ffffffffc020110c:	b4eff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(!list_empty(&free_list));
ffffffffc0201110:	00004697          	auipc	a3,0x4
ffffffffc0201114:	88868693          	addi	a3,a3,-1912 # ffffffffc0204998 <commands+0x8b8>
ffffffffc0201118:	00003617          	auipc	a2,0x3
ffffffffc020111c:	6e060613          	addi	a2,a2,1760 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201120:	0d900593          	li	a1,217
ffffffffc0201124:	00003517          	auipc	a0,0x3
ffffffffc0201128:	6ec50513          	addi	a0,a0,1772 # ffffffffc0204810 <commands+0x730>
ffffffffc020112c:	b2eff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert((p0 = alloc_page()) != NULL);
ffffffffc0201130:	00003697          	auipc	a3,0x3
ffffffffc0201134:	71868693          	addi	a3,a3,1816 # ffffffffc0204848 <commands+0x768>
ffffffffc0201138:	00003617          	auipc	a2,0x3
ffffffffc020113c:	6c060613          	addi	a2,a2,1728 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201140:	0d200593          	li	a1,210
ffffffffc0201144:	00003517          	auipc	a0,0x3
ffffffffc0201148:	6cc50513          	addi	a0,a0,1740 # ffffffffc0204810 <commands+0x730>
ffffffffc020114c:	b0eff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(nr_free == 3);
ffffffffc0201150:	00004697          	auipc	a3,0x4
ffffffffc0201154:	83868693          	addi	a3,a3,-1992 # ffffffffc0204988 <commands+0x8a8>
ffffffffc0201158:	00003617          	auipc	a2,0x3
ffffffffc020115c:	6a060613          	addi	a2,a2,1696 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201160:	0d000593          	li	a1,208
ffffffffc0201164:	00003517          	auipc	a0,0x3
ffffffffc0201168:	6ac50513          	addi	a0,a0,1708 # ffffffffc0204810 <commands+0x730>
ffffffffc020116c:	aeeff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201170:	00004697          	auipc	a3,0x4
ffffffffc0201174:	80068693          	addi	a3,a3,-2048 # ffffffffc0204970 <commands+0x890>
ffffffffc0201178:	00003617          	auipc	a2,0x3
ffffffffc020117c:	68060613          	addi	a2,a2,1664 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201180:	0cb00593          	li	a1,203
ffffffffc0201184:	00003517          	auipc	a0,0x3
ffffffffc0201188:	68c50513          	addi	a0,a0,1676 # ffffffffc0204810 <commands+0x730>
ffffffffc020118c:	aceff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(page2pa(p2) < npage * PGSIZE);
ffffffffc0201190:	00003697          	auipc	a3,0x3
ffffffffc0201194:	7c068693          	addi	a3,a3,1984 # ffffffffc0204950 <commands+0x870>
ffffffffc0201198:	00003617          	auipc	a2,0x3
ffffffffc020119c:	66060613          	addi	a2,a2,1632 # ffffffffc02047f8 <commands+0x718>
ffffffffc02011a0:	0c200593          	li	a1,194
ffffffffc02011a4:	00003517          	auipc	a0,0x3
ffffffffc02011a8:	66c50513          	addi	a0,a0,1644 # ffffffffc0204810 <commands+0x730>
ffffffffc02011ac:	aaeff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(p0 != NULL);
ffffffffc02011b0:	00004697          	auipc	a3,0x4
ffffffffc02011b4:	83068693          	addi	a3,a3,-2000 # ffffffffc02049e0 <commands+0x900>
ffffffffc02011b8:	00003617          	auipc	a2,0x3
ffffffffc02011bc:	64060613          	addi	a2,a2,1600 # ffffffffc02047f8 <commands+0x718>
ffffffffc02011c0:	0f800593          	li	a1,248
ffffffffc02011c4:	00003517          	auipc	a0,0x3
ffffffffc02011c8:	64c50513          	addi	a0,a0,1612 # ffffffffc0204810 <commands+0x730>
ffffffffc02011cc:	a8eff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(nr_free == 0);
ffffffffc02011d0:	00004697          	auipc	a3,0x4
ffffffffc02011d4:	80068693          	addi	a3,a3,-2048 # ffffffffc02049d0 <commands+0x8f0>
ffffffffc02011d8:	00003617          	auipc	a2,0x3
ffffffffc02011dc:	62060613          	addi	a2,a2,1568 # ffffffffc02047f8 <commands+0x718>
ffffffffc02011e0:	0df00593          	li	a1,223
ffffffffc02011e4:	00003517          	auipc	a0,0x3
ffffffffc02011e8:	62c50513          	addi	a0,a0,1580 # ffffffffc0204810 <commands+0x730>
ffffffffc02011ec:	a6eff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(alloc_page() == NULL);
ffffffffc02011f0:	00003697          	auipc	a3,0x3
ffffffffc02011f4:	78068693          	addi	a3,a3,1920 # ffffffffc0204970 <commands+0x890>
ffffffffc02011f8:	00003617          	auipc	a2,0x3
ffffffffc02011fc:	60060613          	addi	a2,a2,1536 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201200:	0dd00593          	li	a1,221
ffffffffc0201204:	00003517          	auipc	a0,0x3
ffffffffc0201208:	60c50513          	addi	a0,a0,1548 # ffffffffc0204810 <commands+0x730>
ffffffffc020120c:	a4eff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert((p = alloc_page()) == p0);
ffffffffc0201210:	00003697          	auipc	a3,0x3
ffffffffc0201214:	7a068693          	addi	a3,a3,1952 # ffffffffc02049b0 <commands+0x8d0>
ffffffffc0201218:	00003617          	auipc	a2,0x3
ffffffffc020121c:	5e060613          	addi	a2,a2,1504 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201220:	0dc00593          	li	a1,220
ffffffffc0201224:	00003517          	auipc	a0,0x3
ffffffffc0201228:	5ec50513          	addi	a0,a0,1516 # ffffffffc0204810 <commands+0x730>
ffffffffc020122c:	a2eff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert((p0 = alloc_page()) != NULL);
ffffffffc0201230:	00003697          	auipc	a3,0x3
ffffffffc0201234:	61868693          	addi	a3,a3,1560 # ffffffffc0204848 <commands+0x768>
ffffffffc0201238:	00003617          	auipc	a2,0x3
ffffffffc020123c:	5c060613          	addi	a2,a2,1472 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201240:	0b900593          	li	a1,185
ffffffffc0201244:	00003517          	auipc	a0,0x3
ffffffffc0201248:	5cc50513          	addi	a0,a0,1484 # ffffffffc0204810 <commands+0x730>
ffffffffc020124c:	a0eff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201250:	00003697          	auipc	a3,0x3
ffffffffc0201254:	72068693          	addi	a3,a3,1824 # ffffffffc0204970 <commands+0x890>
ffffffffc0201258:	00003617          	auipc	a2,0x3
ffffffffc020125c:	5a060613          	addi	a2,a2,1440 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201260:	0d600593          	li	a1,214
ffffffffc0201264:	00003517          	auipc	a0,0x3
ffffffffc0201268:	5ac50513          	addi	a0,a0,1452 # ffffffffc0204810 <commands+0x730>
ffffffffc020126c:	9eeff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0201270:	00003697          	auipc	a3,0x3
ffffffffc0201274:	61868693          	addi	a3,a3,1560 # ffffffffc0204888 <commands+0x7a8>
ffffffffc0201278:	00003617          	auipc	a2,0x3
ffffffffc020127c:	58060613          	addi	a2,a2,1408 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201280:	0d400593          	li	a1,212
ffffffffc0201284:	00003517          	auipc	a0,0x3
ffffffffc0201288:	58c50513          	addi	a0,a0,1420 # ffffffffc0204810 <commands+0x730>
ffffffffc020128c:	9ceff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0201290:	00003697          	auipc	a3,0x3
ffffffffc0201294:	5d868693          	addi	a3,a3,1496 # ffffffffc0204868 <commands+0x788>
ffffffffc0201298:	00003617          	auipc	a2,0x3
ffffffffc020129c:	56060613          	addi	a2,a2,1376 # ffffffffc02047f8 <commands+0x718>
ffffffffc02012a0:	0d300593          	li	a1,211
ffffffffc02012a4:	00003517          	auipc	a0,0x3
ffffffffc02012a8:	56c50513          	addi	a0,a0,1388 # ffffffffc0204810 <commands+0x730>
ffffffffc02012ac:	9aeff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert((p2 = alloc_page()) != NULL);
ffffffffc02012b0:	00003697          	auipc	a3,0x3
ffffffffc02012b4:	5d868693          	addi	a3,a3,1496 # ffffffffc0204888 <commands+0x7a8>
ffffffffc02012b8:	00003617          	auipc	a2,0x3
ffffffffc02012bc:	54060613          	addi	a2,a2,1344 # ffffffffc02047f8 <commands+0x718>
ffffffffc02012c0:	0bb00593          	li	a1,187
ffffffffc02012c4:	00003517          	auipc	a0,0x3
ffffffffc02012c8:	54c50513          	addi	a0,a0,1356 # ffffffffc0204810 <commands+0x730>
ffffffffc02012cc:	98eff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(count == 0);
ffffffffc02012d0:	00004697          	auipc	a3,0x4
ffffffffc02012d4:	86068693          	addi	a3,a3,-1952 # ffffffffc0204b30 <commands+0xa50>
ffffffffc02012d8:	00003617          	auipc	a2,0x3
ffffffffc02012dc:	52060613          	addi	a2,a2,1312 # ffffffffc02047f8 <commands+0x718>
ffffffffc02012e0:	12500593          	li	a1,293
ffffffffc02012e4:	00003517          	auipc	a0,0x3
ffffffffc02012e8:	52c50513          	addi	a0,a0,1324 # ffffffffc0204810 <commands+0x730>
ffffffffc02012ec:	96eff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(nr_free == 0);
ffffffffc02012f0:	00003697          	auipc	a3,0x3
ffffffffc02012f4:	6e068693          	addi	a3,a3,1760 # ffffffffc02049d0 <commands+0x8f0>
ffffffffc02012f8:	00003617          	auipc	a2,0x3
ffffffffc02012fc:	50060613          	addi	a2,a2,1280 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201300:	11a00593          	li	a1,282
ffffffffc0201304:	00003517          	auipc	a0,0x3
ffffffffc0201308:	50c50513          	addi	a0,a0,1292 # ffffffffc0204810 <commands+0x730>
ffffffffc020130c:	94eff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201310:	00003697          	auipc	a3,0x3
ffffffffc0201314:	66068693          	addi	a3,a3,1632 # ffffffffc0204970 <commands+0x890>
ffffffffc0201318:	00003617          	auipc	a2,0x3
ffffffffc020131c:	4e060613          	addi	a2,a2,1248 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201320:	11800593          	li	a1,280
ffffffffc0201324:	00003517          	auipc	a0,0x3
ffffffffc0201328:	4ec50513          	addi	a0,a0,1260 # ffffffffc0204810 <commands+0x730>
ffffffffc020132c:	92eff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(page2pa(p1) < npage * PGSIZE);
ffffffffc0201330:	00003697          	auipc	a3,0x3
ffffffffc0201334:	60068693          	addi	a3,a3,1536 # ffffffffc0204930 <commands+0x850>
ffffffffc0201338:	00003617          	auipc	a2,0x3
ffffffffc020133c:	4c060613          	addi	a2,a2,1216 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201340:	0c100593          	li	a1,193
ffffffffc0201344:	00003517          	auipc	a0,0x3
ffffffffc0201348:	4cc50513          	addi	a0,a0,1228 # ffffffffc0204810 <commands+0x730>
ffffffffc020134c:	90eff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert((p0 = alloc_pages(2)) == p2 + 1);
ffffffffc0201350:	00003697          	auipc	a3,0x3
ffffffffc0201354:	7a068693          	addi	a3,a3,1952 # ffffffffc0204af0 <commands+0xa10>
ffffffffc0201358:	00003617          	auipc	a2,0x3
ffffffffc020135c:	4a060613          	addi	a2,a2,1184 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201360:	11200593          	li	a1,274
ffffffffc0201364:	00003517          	auipc	a0,0x3
ffffffffc0201368:	4ac50513          	addi	a0,a0,1196 # ffffffffc0204810 <commands+0x730>
ffffffffc020136c:	8eeff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert((p0 = alloc_page()) == p2 - 1);
ffffffffc0201370:	00003697          	auipc	a3,0x3
ffffffffc0201374:	76068693          	addi	a3,a3,1888 # ffffffffc0204ad0 <commands+0x9f0>
ffffffffc0201378:	00003617          	auipc	a2,0x3
ffffffffc020137c:	48060613          	addi	a2,a2,1152 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201380:	11000593          	li	a1,272
ffffffffc0201384:	00003517          	auipc	a0,0x3
ffffffffc0201388:	48c50513          	addi	a0,a0,1164 # ffffffffc0204810 <commands+0x730>
ffffffffc020138c:	8ceff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(PageProperty(p1) && p1->property == 3);
ffffffffc0201390:	00003697          	auipc	a3,0x3
ffffffffc0201394:	71868693          	addi	a3,a3,1816 # ffffffffc0204aa8 <commands+0x9c8>
ffffffffc0201398:	00003617          	auipc	a2,0x3
ffffffffc020139c:	46060613          	addi	a2,a2,1120 # ffffffffc02047f8 <commands+0x718>
ffffffffc02013a0:	10e00593          	li	a1,270
ffffffffc02013a4:	00003517          	auipc	a0,0x3
ffffffffc02013a8:	46c50513          	addi	a0,a0,1132 # ffffffffc0204810 <commands+0x730>
ffffffffc02013ac:	8aeff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(PageProperty(p0) && p0->property == 1);
ffffffffc02013b0:	00003697          	auipc	a3,0x3
ffffffffc02013b4:	6d068693          	addi	a3,a3,1744 # ffffffffc0204a80 <commands+0x9a0>
ffffffffc02013b8:	00003617          	auipc	a2,0x3
ffffffffc02013bc:	44060613          	addi	a2,a2,1088 # ffffffffc02047f8 <commands+0x718>
ffffffffc02013c0:	10d00593          	li	a1,269
ffffffffc02013c4:	00003517          	auipc	a0,0x3
ffffffffc02013c8:	44c50513          	addi	a0,a0,1100 # ffffffffc0204810 <commands+0x730>
ffffffffc02013cc:	88eff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(p0 + 2 == p1);
ffffffffc02013d0:	00003697          	auipc	a3,0x3
ffffffffc02013d4:	6a068693          	addi	a3,a3,1696 # ffffffffc0204a70 <commands+0x990>
ffffffffc02013d8:	00003617          	auipc	a2,0x3
ffffffffc02013dc:	42060613          	addi	a2,a2,1056 # ffffffffc02047f8 <commands+0x718>
ffffffffc02013e0:	10800593          	li	a1,264
ffffffffc02013e4:	00003517          	auipc	a0,0x3
ffffffffc02013e8:	42c50513          	addi	a0,a0,1068 # ffffffffc0204810 <commands+0x730>
ffffffffc02013ec:	86eff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(alloc_page() == NULL);
ffffffffc02013f0:	00003697          	auipc	a3,0x3
ffffffffc02013f4:	58068693          	addi	a3,a3,1408 # ffffffffc0204970 <commands+0x890>
ffffffffc02013f8:	00003617          	auipc	a2,0x3
ffffffffc02013fc:	40060613          	addi	a2,a2,1024 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201400:	10700593          	li	a1,263
ffffffffc0201404:	00003517          	auipc	a0,0x3
ffffffffc0201408:	40c50513          	addi	a0,a0,1036 # ffffffffc0204810 <commands+0x730>
ffffffffc020140c:	84eff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert((p1 = alloc_pages(3)) != NULL);
ffffffffc0201410:	00003697          	auipc	a3,0x3
ffffffffc0201414:	64068693          	addi	a3,a3,1600 # ffffffffc0204a50 <commands+0x970>
ffffffffc0201418:	00003617          	auipc	a2,0x3
ffffffffc020141c:	3e060613          	addi	a2,a2,992 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201420:	10600593          	li	a1,262
ffffffffc0201424:	00003517          	auipc	a0,0x3
ffffffffc0201428:	3ec50513          	addi	a0,a0,1004 # ffffffffc0204810 <commands+0x730>
ffffffffc020142c:	82eff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(PageProperty(p0 + 2) && p0[2].property == 3);
ffffffffc0201430:	00003697          	auipc	a3,0x3
ffffffffc0201434:	5f068693          	addi	a3,a3,1520 # ffffffffc0204a20 <commands+0x940>
ffffffffc0201438:	00003617          	auipc	a2,0x3
ffffffffc020143c:	3c060613          	addi	a2,a2,960 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201440:	10500593          	li	a1,261
ffffffffc0201444:	00003517          	auipc	a0,0x3
ffffffffc0201448:	3cc50513          	addi	a0,a0,972 # ffffffffc0204810 <commands+0x730>
ffffffffc020144c:	80eff0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(alloc_pages(4) == NULL);
ffffffffc0201450:	00003697          	auipc	a3,0x3
ffffffffc0201454:	5b868693          	addi	a3,a3,1464 # ffffffffc0204a08 <commands+0x928>
ffffffffc0201458:	00003617          	auipc	a2,0x3
ffffffffc020145c:	3a060613          	addi	a2,a2,928 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201460:	10400593          	li	a1,260
ffffffffc0201464:	00003517          	auipc	a0,0x3
ffffffffc0201468:	3ac50513          	addi	a0,a0,940 # ffffffffc0204810 <commands+0x730>
ffffffffc020146c:	feffe0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201470:	00003697          	auipc	a3,0x3
ffffffffc0201474:	50068693          	addi	a3,a3,1280 # ffffffffc0204970 <commands+0x890>
ffffffffc0201478:	00003617          	auipc	a2,0x3
ffffffffc020147c:	38060613          	addi	a2,a2,896 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201480:	0fe00593          	li	a1,254
ffffffffc0201484:	00003517          	auipc	a0,0x3
ffffffffc0201488:	38c50513          	addi	a0,a0,908 # ffffffffc0204810 <commands+0x730>
ffffffffc020148c:	fcffe0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(!PageProperty(p0));
ffffffffc0201490:	00003697          	auipc	a3,0x3
ffffffffc0201494:	56068693          	addi	a3,a3,1376 # ffffffffc02049f0 <commands+0x910>
ffffffffc0201498:	00003617          	auipc	a2,0x3
ffffffffc020149c:	36060613          	addi	a2,a2,864 # ffffffffc02047f8 <commands+0x718>
ffffffffc02014a0:	0f900593          	li	a1,249
ffffffffc02014a4:	00003517          	auipc	a0,0x3
ffffffffc02014a8:	36c50513          	addi	a0,a0,876 # ffffffffc0204810 <commands+0x730>
ffffffffc02014ac:	faffe0ef          	jal	ra,ffffffffc020045a <__panic>
    assert((p0 = alloc_pages(5)) != NULL);
ffffffffc02014b0:	00003697          	auipc	a3,0x3
ffffffffc02014b4:	66068693          	addi	a3,a3,1632 # ffffffffc0204b10 <commands+0xa30>
ffffffffc02014b8:	00003617          	auipc	a2,0x3
ffffffffc02014bc:	34060613          	addi	a2,a2,832 # ffffffffc02047f8 <commands+0x718>
ffffffffc02014c0:	11700593          	li	a1,279
ffffffffc02014c4:	00003517          	auipc	a0,0x3
ffffffffc02014c8:	34c50513          	addi	a0,a0,844 # ffffffffc0204810 <commands+0x730>
ffffffffc02014cc:	f8ffe0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(total == 0);
ffffffffc02014d0:	00003697          	auipc	a3,0x3
ffffffffc02014d4:	67068693          	addi	a3,a3,1648 # ffffffffc0204b40 <commands+0xa60>
ffffffffc02014d8:	00003617          	auipc	a2,0x3
ffffffffc02014dc:	32060613          	addi	a2,a2,800 # ffffffffc02047f8 <commands+0x718>
ffffffffc02014e0:	12600593          	li	a1,294
ffffffffc02014e4:	00003517          	auipc	a0,0x3
ffffffffc02014e8:	32c50513          	addi	a0,a0,812 # ffffffffc0204810 <commands+0x730>
ffffffffc02014ec:	f6ffe0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(total == nr_free_pages());
ffffffffc02014f0:	00003697          	auipc	a3,0x3
ffffffffc02014f4:	33868693          	addi	a3,a3,824 # ffffffffc0204828 <commands+0x748>
ffffffffc02014f8:	00003617          	auipc	a2,0x3
ffffffffc02014fc:	30060613          	addi	a2,a2,768 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201500:	0f300593          	li	a1,243
ffffffffc0201504:	00003517          	auipc	a0,0x3
ffffffffc0201508:	30c50513          	addi	a0,a0,780 # ffffffffc0204810 <commands+0x730>
ffffffffc020150c:	f4ffe0ef          	jal	ra,ffffffffc020045a <__panic>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0201510:	00003697          	auipc	a3,0x3
ffffffffc0201514:	35868693          	addi	a3,a3,856 # ffffffffc0204868 <commands+0x788>
ffffffffc0201518:	00003617          	auipc	a2,0x3
ffffffffc020151c:	2e060613          	addi	a2,a2,736 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201520:	0ba00593          	li	a1,186
ffffffffc0201524:	00003517          	auipc	a0,0x3
ffffffffc0201528:	2ec50513          	addi	a0,a0,748 # ffffffffc0204810 <commands+0x730>
ffffffffc020152c:	f2ffe0ef          	jal	ra,ffffffffc020045a <__panic>

ffffffffc0201530 <default_free_pages>:
default_free_pages(struct Page *base, size_t n) {
ffffffffc0201530:	1141                	addi	sp,sp,-16
ffffffffc0201532:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc0201534:	14058463          	beqz	a1,ffffffffc020167c <default_free_pages+0x14c>
    for (; p != base + n; p ++) {
ffffffffc0201538:	00659693          	slli	a3,a1,0x6
ffffffffc020153c:	96aa                	add	a3,a3,a0
ffffffffc020153e:	87aa                	mv	a5,a0
ffffffffc0201540:	02d50263          	beq	a0,a3,ffffffffc0201564 <default_free_pages+0x34>
ffffffffc0201544:	6798                	ld	a4,8(a5)
        assert(!PageReserved(p) && !PageProperty(p));
ffffffffc0201546:	8b05                	andi	a4,a4,1
ffffffffc0201548:	10071a63          	bnez	a4,ffffffffc020165c <default_free_pages+0x12c>
ffffffffc020154c:	6798                	ld	a4,8(a5)
ffffffffc020154e:	8b09                	andi	a4,a4,2
ffffffffc0201550:	10071663          	bnez	a4,ffffffffc020165c <default_free_pages+0x12c>
        p->flags = 0;
ffffffffc0201554:	0007b423          	sd	zero,8(a5)
}

static inline void
set_page_ref(struct Page *page, int val)
{
    page->ref = val;
ffffffffc0201558:	0007a023          	sw	zero,0(a5)
    for (; p != base + n; p ++) {
ffffffffc020155c:	04078793          	addi	a5,a5,64
ffffffffc0201560:	fed792e3          	bne	a5,a3,ffffffffc0201544 <default_free_pages+0x14>
    base->property = n;
ffffffffc0201564:	2581                	sext.w	a1,a1
ffffffffc0201566:	c90c                	sw	a1,16(a0)
    SetPageProperty(base);
ffffffffc0201568:	00850893          	addi	a7,a0,8
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc020156c:	4789                	li	a5,2
ffffffffc020156e:	40f8b02f          	amoor.d	zero,a5,(a7)
    nr_free += n;
ffffffffc0201572:	00008697          	auipc	a3,0x8
ffffffffc0201576:	ebe68693          	addi	a3,a3,-322 # ffffffffc0209430 <free_area>
ffffffffc020157a:	4a98                	lw	a4,16(a3)
    return list->next == list;
ffffffffc020157c:	669c                	ld	a5,8(a3)
        list_add(&free_list, &(base->page_link));
ffffffffc020157e:	01850613          	addi	a2,a0,24
    nr_free += n;
ffffffffc0201582:	9db9                	addw	a1,a1,a4
ffffffffc0201584:	ca8c                	sw	a1,16(a3)
    if (list_empty(&free_list)) {
ffffffffc0201586:	0ad78463          	beq	a5,a3,ffffffffc020162e <default_free_pages+0xfe>
            struct Page* page = le2page(le, page_link);
ffffffffc020158a:	fe878713          	addi	a4,a5,-24
ffffffffc020158e:	0006b803          	ld	a6,0(a3)
    if (list_empty(&free_list)) {
ffffffffc0201592:	4581                	li	a1,0
            if (base < page) {
ffffffffc0201594:	00e56a63          	bltu	a0,a4,ffffffffc02015a8 <default_free_pages+0x78>
    return listelm->next;
ffffffffc0201598:	6798                	ld	a4,8(a5)
            } else if (list_next(le) == &free_list) {
ffffffffc020159a:	04d70c63          	beq	a4,a3,ffffffffc02015f2 <default_free_pages+0xc2>
    for (; p != base + n; p ++) {
ffffffffc020159e:	87ba                	mv	a5,a4
            struct Page* page = le2page(le, page_link);
ffffffffc02015a0:	fe878713          	addi	a4,a5,-24
            if (base < page) {
ffffffffc02015a4:	fee57ae3          	bgeu	a0,a4,ffffffffc0201598 <default_free_pages+0x68>
ffffffffc02015a8:	c199                	beqz	a1,ffffffffc02015ae <default_free_pages+0x7e>
ffffffffc02015aa:	0106b023          	sd	a6,0(a3)
    __list_add(elm, listelm->prev, listelm);
ffffffffc02015ae:	6398                	ld	a4,0(a5)
 * This is only for internal list manipulation where we know
 * the prev/next entries already!
 * */
static inline void
__list_add(list_entry_t *elm, list_entry_t *prev, list_entry_t *next) {
    prev->next = next->prev = elm;
ffffffffc02015b0:	e390                	sd	a2,0(a5)
ffffffffc02015b2:	e710                	sd	a2,8(a4)
    elm->next = next;
ffffffffc02015b4:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc02015b6:	ed18                	sd	a4,24(a0)
    if (le != &free_list) {
ffffffffc02015b8:	00d70d63          	beq	a4,a3,ffffffffc02015d2 <default_free_pages+0xa2>
        if (p + p->property == base) {
ffffffffc02015bc:	ff872583          	lw	a1,-8(a4)
        p = le2page(le, page_link);
ffffffffc02015c0:	fe870613          	addi	a2,a4,-24
        if (p + p->property == base) {
ffffffffc02015c4:	02059813          	slli	a6,a1,0x20
ffffffffc02015c8:	01a85793          	srli	a5,a6,0x1a
ffffffffc02015cc:	97b2                	add	a5,a5,a2
ffffffffc02015ce:	02f50c63          	beq	a0,a5,ffffffffc0201606 <default_free_pages+0xd6>
    return listelm->next;
ffffffffc02015d2:	711c                	ld	a5,32(a0)
    if (le != &free_list) {
ffffffffc02015d4:	00d78c63          	beq	a5,a3,ffffffffc02015ec <default_free_pages+0xbc>
        if (base + base->property == p) {
ffffffffc02015d8:	4910                	lw	a2,16(a0)
        p = le2page(le, page_link);
ffffffffc02015da:	fe878693          	addi	a3,a5,-24
        if (base + base->property == p) {
ffffffffc02015de:	02061593          	slli	a1,a2,0x20
ffffffffc02015e2:	01a5d713          	srli	a4,a1,0x1a
ffffffffc02015e6:	972a                	add	a4,a4,a0
ffffffffc02015e8:	04e68a63          	beq	a3,a4,ffffffffc020163c <default_free_pages+0x10c>
}
ffffffffc02015ec:	60a2                	ld	ra,8(sp)
ffffffffc02015ee:	0141                	addi	sp,sp,16
ffffffffc02015f0:	8082                	ret
    prev->next = next->prev = elm;
ffffffffc02015f2:	e790                	sd	a2,8(a5)
    elm->next = next;
ffffffffc02015f4:	f114                	sd	a3,32(a0)
    return listelm->next;
ffffffffc02015f6:	6798                	ld	a4,8(a5)
    elm->prev = prev;
ffffffffc02015f8:	ed1c                	sd	a5,24(a0)
        while ((le = list_next(le)) != &free_list) {
ffffffffc02015fa:	02d70763          	beq	a4,a3,ffffffffc0201628 <default_free_pages+0xf8>
    prev->next = next->prev = elm;
ffffffffc02015fe:	8832                	mv	a6,a2
ffffffffc0201600:	4585                	li	a1,1
    for (; p != base + n; p ++) {
ffffffffc0201602:	87ba                	mv	a5,a4
ffffffffc0201604:	bf71                	j	ffffffffc02015a0 <default_free_pages+0x70>
            p->property += base->property;
ffffffffc0201606:	491c                	lw	a5,16(a0)
ffffffffc0201608:	9dbd                	addw	a1,a1,a5
ffffffffc020160a:	feb72c23          	sw	a1,-8(a4)
    __op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc020160e:	57f5                	li	a5,-3
ffffffffc0201610:	60f8b02f          	amoand.d	zero,a5,(a7)
    __list_del(listelm->prev, listelm->next);
ffffffffc0201614:	01853803          	ld	a6,24(a0)
ffffffffc0201618:	710c                	ld	a1,32(a0)
            base = p;
ffffffffc020161a:	8532                	mv	a0,a2
 * This is only for internal list manipulation where we know
 * the prev/next entries already!
 * */
static inline void
__list_del(list_entry_t *prev, list_entry_t *next) {
    prev->next = next;
ffffffffc020161c:	00b83423          	sd	a1,8(a6)
    return listelm->next;
ffffffffc0201620:	671c                	ld	a5,8(a4)
    next->prev = prev;
ffffffffc0201622:	0105b023          	sd	a6,0(a1)
ffffffffc0201626:	b77d                	j	ffffffffc02015d4 <default_free_pages+0xa4>
ffffffffc0201628:	e290                	sd	a2,0(a3)
        while ((le = list_next(le)) != &free_list) {
ffffffffc020162a:	873e                	mv	a4,a5
ffffffffc020162c:	bf41                	j	ffffffffc02015bc <default_free_pages+0x8c>
}
ffffffffc020162e:	60a2                	ld	ra,8(sp)
    prev->next = next->prev = elm;
ffffffffc0201630:	e390                	sd	a2,0(a5)
ffffffffc0201632:	e790                	sd	a2,8(a5)
    elm->next = next;
ffffffffc0201634:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc0201636:	ed1c                	sd	a5,24(a0)
ffffffffc0201638:	0141                	addi	sp,sp,16
ffffffffc020163a:	8082                	ret
            base->property += p->property;
ffffffffc020163c:	ff87a703          	lw	a4,-8(a5)
ffffffffc0201640:	ff078693          	addi	a3,a5,-16
ffffffffc0201644:	9e39                	addw	a2,a2,a4
ffffffffc0201646:	c910                	sw	a2,16(a0)
ffffffffc0201648:	5775                	li	a4,-3
ffffffffc020164a:	60e6b02f          	amoand.d	zero,a4,(a3)
    __list_del(listelm->prev, listelm->next);
ffffffffc020164e:	6398                	ld	a4,0(a5)
ffffffffc0201650:	679c                	ld	a5,8(a5)
}
ffffffffc0201652:	60a2                	ld	ra,8(sp)
    prev->next = next;
ffffffffc0201654:	e71c                	sd	a5,8(a4)
    next->prev = prev;
ffffffffc0201656:	e398                	sd	a4,0(a5)
ffffffffc0201658:	0141                	addi	sp,sp,16
ffffffffc020165a:	8082                	ret
        assert(!PageReserved(p) && !PageProperty(p));
ffffffffc020165c:	00003697          	auipc	a3,0x3
ffffffffc0201660:	4fc68693          	addi	a3,a3,1276 # ffffffffc0204b58 <commands+0xa78>
ffffffffc0201664:	00003617          	auipc	a2,0x3
ffffffffc0201668:	19460613          	addi	a2,a2,404 # ffffffffc02047f8 <commands+0x718>
ffffffffc020166c:	08300593          	li	a1,131
ffffffffc0201670:	00003517          	auipc	a0,0x3
ffffffffc0201674:	1a050513          	addi	a0,a0,416 # ffffffffc0204810 <commands+0x730>
ffffffffc0201678:	de3fe0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(n > 0);
ffffffffc020167c:	00003697          	auipc	a3,0x3
ffffffffc0201680:	4d468693          	addi	a3,a3,1236 # ffffffffc0204b50 <commands+0xa70>
ffffffffc0201684:	00003617          	auipc	a2,0x3
ffffffffc0201688:	17460613          	addi	a2,a2,372 # ffffffffc02047f8 <commands+0x718>
ffffffffc020168c:	08000593          	li	a1,128
ffffffffc0201690:	00003517          	auipc	a0,0x3
ffffffffc0201694:	18050513          	addi	a0,a0,384 # ffffffffc0204810 <commands+0x730>
ffffffffc0201698:	dc3fe0ef          	jal	ra,ffffffffc020045a <__panic>

ffffffffc020169c <default_alloc_pages>:
    assert(n > 0);
ffffffffc020169c:	c941                	beqz	a0,ffffffffc020172c <default_alloc_pages+0x90>
    if (n > nr_free) {
ffffffffc020169e:	00008597          	auipc	a1,0x8
ffffffffc02016a2:	d9258593          	addi	a1,a1,-622 # ffffffffc0209430 <free_area>
ffffffffc02016a6:	0105a803          	lw	a6,16(a1)
ffffffffc02016aa:	872a                	mv	a4,a0
ffffffffc02016ac:	02081793          	slli	a5,a6,0x20
ffffffffc02016b0:	9381                	srli	a5,a5,0x20
ffffffffc02016b2:	00a7ee63          	bltu	a5,a0,ffffffffc02016ce <default_alloc_pages+0x32>
    list_entry_t *le = &free_list;
ffffffffc02016b6:	87ae                	mv	a5,a1
ffffffffc02016b8:	a801                	j	ffffffffc02016c8 <default_alloc_pages+0x2c>
        if (p->property >= n) {
ffffffffc02016ba:	ff87a683          	lw	a3,-8(a5)
ffffffffc02016be:	02069613          	slli	a2,a3,0x20
ffffffffc02016c2:	9201                	srli	a2,a2,0x20
ffffffffc02016c4:	00e67763          	bgeu	a2,a4,ffffffffc02016d2 <default_alloc_pages+0x36>
    return listelm->next;
ffffffffc02016c8:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != &free_list) {
ffffffffc02016ca:	feb798e3          	bne	a5,a1,ffffffffc02016ba <default_alloc_pages+0x1e>
        return NULL;
ffffffffc02016ce:	4501                	li	a0,0
}
ffffffffc02016d0:	8082                	ret
    return listelm->prev;
ffffffffc02016d2:	0007b883          	ld	a7,0(a5)
    __list_del(listelm->prev, listelm->next);
ffffffffc02016d6:	0087b303          	ld	t1,8(a5)
        struct Page *p = le2page(le, page_link);
ffffffffc02016da:	fe878513          	addi	a0,a5,-24
            p->property = page->property - n;
ffffffffc02016de:	00070e1b          	sext.w	t3,a4
    prev->next = next;
ffffffffc02016e2:	0068b423          	sd	t1,8(a7)
    next->prev = prev;
ffffffffc02016e6:	01133023          	sd	a7,0(t1)
        if (page->property > n) {
ffffffffc02016ea:	02c77863          	bgeu	a4,a2,ffffffffc020171a <default_alloc_pages+0x7e>
            struct Page *p = page + n;
ffffffffc02016ee:	071a                	slli	a4,a4,0x6
ffffffffc02016f0:	972a                	add	a4,a4,a0
            p->property = page->property - n;
ffffffffc02016f2:	41c686bb          	subw	a3,a3,t3
ffffffffc02016f6:	cb14                	sw	a3,16(a4)
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc02016f8:	00870613          	addi	a2,a4,8
ffffffffc02016fc:	4689                	li	a3,2
ffffffffc02016fe:	40d6302f          	amoor.d	zero,a3,(a2)
    __list_add(elm, listelm, listelm->next);
ffffffffc0201702:	0088b683          	ld	a3,8(a7)
            list_add(prev, &(p->page_link));
ffffffffc0201706:	01870613          	addi	a2,a4,24
        nr_free -= n;
ffffffffc020170a:	0105a803          	lw	a6,16(a1)
    prev->next = next->prev = elm;
ffffffffc020170e:	e290                	sd	a2,0(a3)
ffffffffc0201710:	00c8b423          	sd	a2,8(a7)
    elm->next = next;
ffffffffc0201714:	f314                	sd	a3,32(a4)
    elm->prev = prev;
ffffffffc0201716:	01173c23          	sd	a7,24(a4)
ffffffffc020171a:	41c8083b          	subw	a6,a6,t3
ffffffffc020171e:	0105a823          	sw	a6,16(a1)
    __op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc0201722:	5775                	li	a4,-3
ffffffffc0201724:	17c1                	addi	a5,a5,-16
ffffffffc0201726:	60e7b02f          	amoand.d	zero,a4,(a5)
}
ffffffffc020172a:	8082                	ret
default_alloc_pages(size_t n) {
ffffffffc020172c:	1141                	addi	sp,sp,-16
    assert(n > 0);
ffffffffc020172e:	00003697          	auipc	a3,0x3
ffffffffc0201732:	42268693          	addi	a3,a3,1058 # ffffffffc0204b50 <commands+0xa70>
ffffffffc0201736:	00003617          	auipc	a2,0x3
ffffffffc020173a:	0c260613          	addi	a2,a2,194 # ffffffffc02047f8 <commands+0x718>
ffffffffc020173e:	06200593          	li	a1,98
ffffffffc0201742:	00003517          	auipc	a0,0x3
ffffffffc0201746:	0ce50513          	addi	a0,a0,206 # ffffffffc0204810 <commands+0x730>
default_alloc_pages(size_t n) {
ffffffffc020174a:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc020174c:	d0ffe0ef          	jal	ra,ffffffffc020045a <__panic>

ffffffffc0201750 <default_init_memmap>:
default_init_memmap(struct Page *base, size_t n) {
ffffffffc0201750:	1141                	addi	sp,sp,-16
ffffffffc0201752:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc0201754:	c5f1                	beqz	a1,ffffffffc0201820 <default_init_memmap+0xd0>
    for (; p != base + n; p ++) {
ffffffffc0201756:	00659693          	slli	a3,a1,0x6
ffffffffc020175a:	96aa                	add	a3,a3,a0
ffffffffc020175c:	87aa                	mv	a5,a0
ffffffffc020175e:	00d50f63          	beq	a0,a3,ffffffffc020177c <default_init_memmap+0x2c>
    return (((*(volatile unsigned long *)addr) >> nr) & 1);
ffffffffc0201762:	6798                	ld	a4,8(a5)
        assert(PageReserved(p));
ffffffffc0201764:	8b05                	andi	a4,a4,1
ffffffffc0201766:	cf49                	beqz	a4,ffffffffc0201800 <default_init_memmap+0xb0>
        p->flags = p->property = 0;
ffffffffc0201768:	0007a823          	sw	zero,16(a5)
ffffffffc020176c:	0007b423          	sd	zero,8(a5)
ffffffffc0201770:	0007a023          	sw	zero,0(a5)
    for (; p != base + n; p ++) {
ffffffffc0201774:	04078793          	addi	a5,a5,64
ffffffffc0201778:	fed795e3          	bne	a5,a3,ffffffffc0201762 <default_init_memmap+0x12>
    base->property = n;
ffffffffc020177c:	2581                	sext.w	a1,a1
ffffffffc020177e:	c90c                	sw	a1,16(a0)
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc0201780:	4789                	li	a5,2
ffffffffc0201782:	00850713          	addi	a4,a0,8
ffffffffc0201786:	40f7302f          	amoor.d	zero,a5,(a4)
    nr_free += n;
ffffffffc020178a:	00008697          	auipc	a3,0x8
ffffffffc020178e:	ca668693          	addi	a3,a3,-858 # ffffffffc0209430 <free_area>
ffffffffc0201792:	4a98                	lw	a4,16(a3)
    return list->next == list;
ffffffffc0201794:	669c                	ld	a5,8(a3)
        list_add(&free_list, &(base->page_link));
ffffffffc0201796:	01850613          	addi	a2,a0,24
    nr_free += n;
ffffffffc020179a:	9db9                	addw	a1,a1,a4
ffffffffc020179c:	ca8c                	sw	a1,16(a3)
    if (list_empty(&free_list)) {
ffffffffc020179e:	04d78a63          	beq	a5,a3,ffffffffc02017f2 <default_init_memmap+0xa2>
            struct Page* page = le2page(le, page_link);
ffffffffc02017a2:	fe878713          	addi	a4,a5,-24
ffffffffc02017a6:	0006b803          	ld	a6,0(a3)
    if (list_empty(&free_list)) {
ffffffffc02017aa:	4581                	li	a1,0
            if (base < page) {
ffffffffc02017ac:	00e56a63          	bltu	a0,a4,ffffffffc02017c0 <default_init_memmap+0x70>
    return listelm->next;
ffffffffc02017b0:	6798                	ld	a4,8(a5)
            } else if (list_next(le) == &free_list) {
ffffffffc02017b2:	02d70263          	beq	a4,a3,ffffffffc02017d6 <default_init_memmap+0x86>
    for (; p != base + n; p ++) {
ffffffffc02017b6:	87ba                	mv	a5,a4
            struct Page* page = le2page(le, page_link);
ffffffffc02017b8:	fe878713          	addi	a4,a5,-24
            if (base < page) {
ffffffffc02017bc:	fee57ae3          	bgeu	a0,a4,ffffffffc02017b0 <default_init_memmap+0x60>
ffffffffc02017c0:	c199                	beqz	a1,ffffffffc02017c6 <default_init_memmap+0x76>
ffffffffc02017c2:	0106b023          	sd	a6,0(a3)
    __list_add(elm, listelm->prev, listelm);
ffffffffc02017c6:	6398                	ld	a4,0(a5)
}
ffffffffc02017c8:	60a2                	ld	ra,8(sp)
    prev->next = next->prev = elm;
ffffffffc02017ca:	e390                	sd	a2,0(a5)
ffffffffc02017cc:	e710                	sd	a2,8(a4)
    elm->next = next;
ffffffffc02017ce:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc02017d0:	ed18                	sd	a4,24(a0)
ffffffffc02017d2:	0141                	addi	sp,sp,16
ffffffffc02017d4:	8082                	ret
    prev->next = next->prev = elm;
ffffffffc02017d6:	e790                	sd	a2,8(a5)
    elm->next = next;
ffffffffc02017d8:	f114                	sd	a3,32(a0)
    return listelm->next;
ffffffffc02017da:	6798                	ld	a4,8(a5)
    elm->prev = prev;
ffffffffc02017dc:	ed1c                	sd	a5,24(a0)
        while ((le = list_next(le)) != &free_list) {
ffffffffc02017de:	00d70663          	beq	a4,a3,ffffffffc02017ea <default_init_memmap+0x9a>
    prev->next = next->prev = elm;
ffffffffc02017e2:	8832                	mv	a6,a2
ffffffffc02017e4:	4585                	li	a1,1
    for (; p != base + n; p ++) {
ffffffffc02017e6:	87ba                	mv	a5,a4
ffffffffc02017e8:	bfc1                	j	ffffffffc02017b8 <default_init_memmap+0x68>
}
ffffffffc02017ea:	60a2                	ld	ra,8(sp)
ffffffffc02017ec:	e290                	sd	a2,0(a3)
ffffffffc02017ee:	0141                	addi	sp,sp,16
ffffffffc02017f0:	8082                	ret
ffffffffc02017f2:	60a2                	ld	ra,8(sp)
ffffffffc02017f4:	e390                	sd	a2,0(a5)
ffffffffc02017f6:	e790                	sd	a2,8(a5)
    elm->next = next;
ffffffffc02017f8:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc02017fa:	ed1c                	sd	a5,24(a0)
ffffffffc02017fc:	0141                	addi	sp,sp,16
ffffffffc02017fe:	8082                	ret
        assert(PageReserved(p));
ffffffffc0201800:	00003697          	auipc	a3,0x3
ffffffffc0201804:	38068693          	addi	a3,a3,896 # ffffffffc0204b80 <commands+0xaa0>
ffffffffc0201808:	00003617          	auipc	a2,0x3
ffffffffc020180c:	ff060613          	addi	a2,a2,-16 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201810:	04900593          	li	a1,73
ffffffffc0201814:	00003517          	auipc	a0,0x3
ffffffffc0201818:	ffc50513          	addi	a0,a0,-4 # ffffffffc0204810 <commands+0x730>
ffffffffc020181c:	c3ffe0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(n > 0);
ffffffffc0201820:	00003697          	auipc	a3,0x3
ffffffffc0201824:	33068693          	addi	a3,a3,816 # ffffffffc0204b50 <commands+0xa70>
ffffffffc0201828:	00003617          	auipc	a2,0x3
ffffffffc020182c:	fd060613          	addi	a2,a2,-48 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201830:	04600593          	li	a1,70
ffffffffc0201834:	00003517          	auipc	a0,0x3
ffffffffc0201838:	fdc50513          	addi	a0,a0,-36 # ffffffffc0204810 <commands+0x730>
ffffffffc020183c:	c1ffe0ef          	jal	ra,ffffffffc020045a <__panic>

ffffffffc0201840 <slob_free>:
static void slob_free(void *block, int size)
{
	slob_t *cur, *b = (slob_t *)block;
	unsigned long flags;

	if (!block)
ffffffffc0201840:	c94d                	beqz	a0,ffffffffc02018f2 <slob_free+0xb2>
{
ffffffffc0201842:	1141                	addi	sp,sp,-16
ffffffffc0201844:	e022                	sd	s0,0(sp)
ffffffffc0201846:	e406                	sd	ra,8(sp)
ffffffffc0201848:	842a                	mv	s0,a0
		return;

	if (size)
ffffffffc020184a:	e9c1                	bnez	a1,ffffffffc02018da <slob_free+0x9a>
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc020184c:	100027f3          	csrr	a5,sstatus
ffffffffc0201850:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0201852:	4501                	li	a0,0
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc0201854:	ebd9                	bnez	a5,ffffffffc02018ea <slob_free+0xaa>
		b->units = SLOB_UNITS(size);

	/* Find reinsertion point */
	spin_lock_irqsave(&slob_lock, flags);
	for (cur = slobfree; !(b > cur && b < cur->next); cur = cur->next)
ffffffffc0201856:	00007617          	auipc	a2,0x7
ffffffffc020185a:	7ca60613          	addi	a2,a2,1994 # ffffffffc0209020 <slobfree>
ffffffffc020185e:	621c                	ld	a5,0(a2)
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc0201860:	873e                	mv	a4,a5
	for (cur = slobfree; !(b > cur && b < cur->next); cur = cur->next)
ffffffffc0201862:	679c                	ld	a5,8(a5)
ffffffffc0201864:	02877a63          	bgeu	a4,s0,ffffffffc0201898 <slob_free+0x58>
ffffffffc0201868:	00f46463          	bltu	s0,a5,ffffffffc0201870 <slob_free+0x30>
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc020186c:	fef76ae3          	bltu	a4,a5,ffffffffc0201860 <slob_free+0x20>
			break;

	if (b + b->units == cur->next)
ffffffffc0201870:	400c                	lw	a1,0(s0)
ffffffffc0201872:	00459693          	slli	a3,a1,0x4
ffffffffc0201876:	96a2                	add	a3,a3,s0
ffffffffc0201878:	02d78a63          	beq	a5,a3,ffffffffc02018ac <slob_free+0x6c>
		b->next = cur->next->next;
	}
	else
		b->next = cur->next;

	if (cur + cur->units == b)
ffffffffc020187c:	4314                	lw	a3,0(a4)
		b->next = cur->next;
ffffffffc020187e:	e41c                	sd	a5,8(s0)
	if (cur + cur->units == b)
ffffffffc0201880:	00469793          	slli	a5,a3,0x4
ffffffffc0201884:	97ba                	add	a5,a5,a4
ffffffffc0201886:	02f40e63          	beq	s0,a5,ffffffffc02018c2 <slob_free+0x82>
	{
		cur->units += b->units;
		cur->next = b->next;
	}
	else
		cur->next = b;
ffffffffc020188a:	e700                	sd	s0,8(a4)

	slobfree = cur;
ffffffffc020188c:	e218                	sd	a4,0(a2)
    if (flag) {
ffffffffc020188e:	e129                	bnez	a0,ffffffffc02018d0 <slob_free+0x90>

	spin_unlock_irqrestore(&slob_lock, flags);
}
ffffffffc0201890:	60a2                	ld	ra,8(sp)
ffffffffc0201892:	6402                	ld	s0,0(sp)
ffffffffc0201894:	0141                	addi	sp,sp,16
ffffffffc0201896:	8082                	ret
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc0201898:	fcf764e3          	bltu	a4,a5,ffffffffc0201860 <slob_free+0x20>
ffffffffc020189c:	fcf472e3          	bgeu	s0,a5,ffffffffc0201860 <slob_free+0x20>
	if (b + b->units == cur->next)
ffffffffc02018a0:	400c                	lw	a1,0(s0)
ffffffffc02018a2:	00459693          	slli	a3,a1,0x4
ffffffffc02018a6:	96a2                	add	a3,a3,s0
ffffffffc02018a8:	fcd79ae3          	bne	a5,a3,ffffffffc020187c <slob_free+0x3c>
		b->units += cur->next->units;
ffffffffc02018ac:	4394                	lw	a3,0(a5)
		b->next = cur->next->next;
ffffffffc02018ae:	679c                	ld	a5,8(a5)
		b->units += cur->next->units;
ffffffffc02018b0:	9db5                	addw	a1,a1,a3
ffffffffc02018b2:	c00c                	sw	a1,0(s0)
	if (cur + cur->units == b)
ffffffffc02018b4:	4314                	lw	a3,0(a4)
		b->next = cur->next->next;
ffffffffc02018b6:	e41c                	sd	a5,8(s0)
	if (cur + cur->units == b)
ffffffffc02018b8:	00469793          	slli	a5,a3,0x4
ffffffffc02018bc:	97ba                	add	a5,a5,a4
ffffffffc02018be:	fcf416e3          	bne	s0,a5,ffffffffc020188a <slob_free+0x4a>
		cur->units += b->units;
ffffffffc02018c2:	401c                	lw	a5,0(s0)
		cur->next = b->next;
ffffffffc02018c4:	640c                	ld	a1,8(s0)
	slobfree = cur;
ffffffffc02018c6:	e218                	sd	a4,0(a2)
		cur->units += b->units;
ffffffffc02018c8:	9ebd                	addw	a3,a3,a5
ffffffffc02018ca:	c314                	sw	a3,0(a4)
		cur->next = b->next;
ffffffffc02018cc:	e70c                	sd	a1,8(a4)
ffffffffc02018ce:	d169                	beqz	a0,ffffffffc0201890 <slob_free+0x50>
}
ffffffffc02018d0:	6402                	ld	s0,0(sp)
ffffffffc02018d2:	60a2                	ld	ra,8(sp)
ffffffffc02018d4:	0141                	addi	sp,sp,16
        intr_enable();
ffffffffc02018d6:	854ff06f          	j	ffffffffc020092a <intr_enable>
		b->units = SLOB_UNITS(size);
ffffffffc02018da:	25bd                	addiw	a1,a1,15
ffffffffc02018dc:	8191                	srli	a1,a1,0x4
ffffffffc02018de:	c10c                	sw	a1,0(a0)
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc02018e0:	100027f3          	csrr	a5,sstatus
ffffffffc02018e4:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc02018e6:	4501                	li	a0,0
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc02018e8:	d7bd                	beqz	a5,ffffffffc0201856 <slob_free+0x16>
        intr_disable();
ffffffffc02018ea:	846ff0ef          	jal	ra,ffffffffc0200930 <intr_disable>
        return 1;
ffffffffc02018ee:	4505                	li	a0,1
ffffffffc02018f0:	b79d                	j	ffffffffc0201856 <slob_free+0x16>
ffffffffc02018f2:	8082                	ret

ffffffffc02018f4 <__slob_get_free_pages.constprop.0>:
	struct Page *page = alloc_pages(1 << order);
ffffffffc02018f4:	4785                	li	a5,1
static void *__slob_get_free_pages(gfp_t gfp, int order)
ffffffffc02018f6:	1141                	addi	sp,sp,-16
	struct Page *page = alloc_pages(1 << order);
ffffffffc02018f8:	00a7953b          	sllw	a0,a5,a0
static void *__slob_get_free_pages(gfp_t gfp, int order)
ffffffffc02018fc:	e406                	sd	ra,8(sp)
	struct Page *page = alloc_pages(1 << order);
ffffffffc02018fe:	34e000ef          	jal	ra,ffffffffc0201c4c <alloc_pages>
	if (!page)
ffffffffc0201902:	c91d                	beqz	a0,ffffffffc0201938 <__slob_get_free_pages.constprop.0+0x44>
    return page - pages + nbase;
ffffffffc0201904:	0000c697          	auipc	a3,0xc
ffffffffc0201908:	bb46b683          	ld	a3,-1100(a3) # ffffffffc020d4b8 <pages>
ffffffffc020190c:	8d15                	sub	a0,a0,a3
ffffffffc020190e:	8519                	srai	a0,a0,0x6
ffffffffc0201910:	00004697          	auipc	a3,0x4
ffffffffc0201914:	fb06b683          	ld	a3,-80(a3) # ffffffffc02058c0 <nbase>
ffffffffc0201918:	9536                	add	a0,a0,a3
    return KADDR(page2pa(page));
ffffffffc020191a:	00c51793          	slli	a5,a0,0xc
ffffffffc020191e:	83b1                	srli	a5,a5,0xc
ffffffffc0201920:	0000c717          	auipc	a4,0xc
ffffffffc0201924:	b9073703          	ld	a4,-1136(a4) # ffffffffc020d4b0 <npage>
    return page2ppn(page) << PGSHIFT;
ffffffffc0201928:	0532                	slli	a0,a0,0xc
    return KADDR(page2pa(page));
ffffffffc020192a:	00e7fa63          	bgeu	a5,a4,ffffffffc020193e <__slob_get_free_pages.constprop.0+0x4a>
ffffffffc020192e:	0000c697          	auipc	a3,0xc
ffffffffc0201932:	b9a6b683          	ld	a3,-1126(a3) # ffffffffc020d4c8 <va_pa_offset>
ffffffffc0201936:	9536                	add	a0,a0,a3
}
ffffffffc0201938:	60a2                	ld	ra,8(sp)
ffffffffc020193a:	0141                	addi	sp,sp,16
ffffffffc020193c:	8082                	ret
ffffffffc020193e:	86aa                	mv	a3,a0
ffffffffc0201940:	00003617          	auipc	a2,0x3
ffffffffc0201944:	2a060613          	addi	a2,a2,672 # ffffffffc0204be0 <default_pmm_manager+0x38>
ffffffffc0201948:	07700593          	li	a1,119
ffffffffc020194c:	00003517          	auipc	a0,0x3
ffffffffc0201950:	2bc50513          	addi	a0,a0,700 # ffffffffc0204c08 <default_pmm_manager+0x60>
ffffffffc0201954:	b07fe0ef          	jal	ra,ffffffffc020045a <__panic>

ffffffffc0201958 <slob_alloc.constprop.0>:
static void *slob_alloc(size_t size, gfp_t gfp, int align)
ffffffffc0201958:	1101                	addi	sp,sp,-32
ffffffffc020195a:	ec06                	sd	ra,24(sp)
ffffffffc020195c:	e822                	sd	s0,16(sp)
ffffffffc020195e:	e426                	sd	s1,8(sp)
ffffffffc0201960:	e04a                	sd	s2,0(sp)
	assert((size + SLOB_UNIT) < PAGE_SIZE);
ffffffffc0201962:	01050713          	addi	a4,a0,16
ffffffffc0201966:	6785                	lui	a5,0x1
ffffffffc0201968:	0cf77363          	bgeu	a4,a5,ffffffffc0201a2e <slob_alloc.constprop.0+0xd6>
	int delta = 0, units = SLOB_UNITS(size);
ffffffffc020196c:	00f50493          	addi	s1,a0,15
ffffffffc0201970:	8091                	srli	s1,s1,0x4
ffffffffc0201972:	2481                	sext.w	s1,s1
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc0201974:	10002673          	csrr	a2,sstatus
ffffffffc0201978:	8a09                	andi	a2,a2,2
ffffffffc020197a:	e25d                	bnez	a2,ffffffffc0201a20 <slob_alloc.constprop.0+0xc8>
	prev = slobfree;
ffffffffc020197c:	00007917          	auipc	s2,0x7
ffffffffc0201980:	6a490913          	addi	s2,s2,1700 # ffffffffc0209020 <slobfree>
ffffffffc0201984:	00093683          	ld	a3,0(s2)
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201988:	669c                	ld	a5,8(a3)
		if (cur->units >= units + delta)
ffffffffc020198a:	4398                	lw	a4,0(a5)
ffffffffc020198c:	08975e63          	bge	a4,s1,ffffffffc0201a28 <slob_alloc.constprop.0+0xd0>
		if (cur == slobfree)
ffffffffc0201990:	00d78b63          	beq	a5,a3,ffffffffc02019a6 <slob_alloc.constprop.0+0x4e>
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201994:	6780                	ld	s0,8(a5)
		if (cur->units >= units + delta)
ffffffffc0201996:	4018                	lw	a4,0(s0)
ffffffffc0201998:	02975a63          	bge	a4,s1,ffffffffc02019cc <slob_alloc.constprop.0+0x74>
		if (cur == slobfree)
ffffffffc020199c:	00093683          	ld	a3,0(s2)
ffffffffc02019a0:	87a2                	mv	a5,s0
ffffffffc02019a2:	fed799e3          	bne	a5,a3,ffffffffc0201994 <slob_alloc.constprop.0+0x3c>
    if (flag) {
ffffffffc02019a6:	ee31                	bnez	a2,ffffffffc0201a02 <slob_alloc.constprop.0+0xaa>
			cur = (slob_t *)__slob_get_free_page(gfp);
ffffffffc02019a8:	4501                	li	a0,0
ffffffffc02019aa:	f4bff0ef          	jal	ra,ffffffffc02018f4 <__slob_get_free_pages.constprop.0>
ffffffffc02019ae:	842a                	mv	s0,a0
			if (!cur)
ffffffffc02019b0:	cd05                	beqz	a0,ffffffffc02019e8 <slob_alloc.constprop.0+0x90>
			slob_free(cur, PAGE_SIZE);
ffffffffc02019b2:	6585                	lui	a1,0x1
ffffffffc02019b4:	e8dff0ef          	jal	ra,ffffffffc0201840 <slob_free>
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc02019b8:	10002673          	csrr	a2,sstatus
ffffffffc02019bc:	8a09                	andi	a2,a2,2
ffffffffc02019be:	ee05                	bnez	a2,ffffffffc02019f6 <slob_alloc.constprop.0+0x9e>
			cur = slobfree;
ffffffffc02019c0:	00093783          	ld	a5,0(s2)
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc02019c4:	6780                	ld	s0,8(a5)
		if (cur->units >= units + delta)
ffffffffc02019c6:	4018                	lw	a4,0(s0)
ffffffffc02019c8:	fc974ae3          	blt	a4,s1,ffffffffc020199c <slob_alloc.constprop.0+0x44>
			if (cur->units == units)	/* exact fit? */
ffffffffc02019cc:	04e48763          	beq	s1,a4,ffffffffc0201a1a <slob_alloc.constprop.0+0xc2>
				prev->next = cur + units;
ffffffffc02019d0:	00449693          	slli	a3,s1,0x4
ffffffffc02019d4:	96a2                	add	a3,a3,s0
ffffffffc02019d6:	e794                	sd	a3,8(a5)
				prev->next->next = cur->next;
ffffffffc02019d8:	640c                	ld	a1,8(s0)
				prev->next->units = cur->units - units;
ffffffffc02019da:	9f05                	subw	a4,a4,s1
ffffffffc02019dc:	c298                	sw	a4,0(a3)
				prev->next->next = cur->next;
ffffffffc02019de:	e68c                	sd	a1,8(a3)
				cur->units = units;
ffffffffc02019e0:	c004                	sw	s1,0(s0)
			slobfree = prev;
ffffffffc02019e2:	00f93023          	sd	a5,0(s2)
    if (flag) {
ffffffffc02019e6:	e20d                	bnez	a2,ffffffffc0201a08 <slob_alloc.constprop.0+0xb0>
}
ffffffffc02019e8:	60e2                	ld	ra,24(sp)
ffffffffc02019ea:	8522                	mv	a0,s0
ffffffffc02019ec:	6442                	ld	s0,16(sp)
ffffffffc02019ee:	64a2                	ld	s1,8(sp)
ffffffffc02019f0:	6902                	ld	s2,0(sp)
ffffffffc02019f2:	6105                	addi	sp,sp,32
ffffffffc02019f4:	8082                	ret
        intr_disable();
ffffffffc02019f6:	f3bfe0ef          	jal	ra,ffffffffc0200930 <intr_disable>
			cur = slobfree;
ffffffffc02019fa:	00093783          	ld	a5,0(s2)
        return 1;
ffffffffc02019fe:	4605                	li	a2,1
ffffffffc0201a00:	b7d1                	j	ffffffffc02019c4 <slob_alloc.constprop.0+0x6c>
        intr_enable();
ffffffffc0201a02:	f29fe0ef          	jal	ra,ffffffffc020092a <intr_enable>
ffffffffc0201a06:	b74d                	j	ffffffffc02019a8 <slob_alloc.constprop.0+0x50>
ffffffffc0201a08:	f23fe0ef          	jal	ra,ffffffffc020092a <intr_enable>
}
ffffffffc0201a0c:	60e2                	ld	ra,24(sp)
ffffffffc0201a0e:	8522                	mv	a0,s0
ffffffffc0201a10:	6442                	ld	s0,16(sp)
ffffffffc0201a12:	64a2                	ld	s1,8(sp)
ffffffffc0201a14:	6902                	ld	s2,0(sp)
ffffffffc0201a16:	6105                	addi	sp,sp,32
ffffffffc0201a18:	8082                	ret
				prev->next = cur->next; /* unlink */
ffffffffc0201a1a:	6418                	ld	a4,8(s0)
ffffffffc0201a1c:	e798                	sd	a4,8(a5)
ffffffffc0201a1e:	b7d1                	j	ffffffffc02019e2 <slob_alloc.constprop.0+0x8a>
        intr_disable();
ffffffffc0201a20:	f11fe0ef          	jal	ra,ffffffffc0200930 <intr_disable>
        return 1;
ffffffffc0201a24:	4605                	li	a2,1
ffffffffc0201a26:	bf99                	j	ffffffffc020197c <slob_alloc.constprop.0+0x24>
		if (cur->units >= units + delta)
ffffffffc0201a28:	843e                	mv	s0,a5
ffffffffc0201a2a:	87b6                	mv	a5,a3
ffffffffc0201a2c:	b745                	j	ffffffffc02019cc <slob_alloc.constprop.0+0x74>
	assert((size + SLOB_UNIT) < PAGE_SIZE);
ffffffffc0201a2e:	00003697          	auipc	a3,0x3
ffffffffc0201a32:	1ea68693          	addi	a3,a3,490 # ffffffffc0204c18 <default_pmm_manager+0x70>
ffffffffc0201a36:	00003617          	auipc	a2,0x3
ffffffffc0201a3a:	dc260613          	addi	a2,a2,-574 # ffffffffc02047f8 <commands+0x718>
ffffffffc0201a3e:	06300593          	li	a1,99
ffffffffc0201a42:	00003517          	auipc	a0,0x3
ffffffffc0201a46:	1f650513          	addi	a0,a0,502 # ffffffffc0204c38 <default_pmm_manager+0x90>
ffffffffc0201a4a:	a11fe0ef          	jal	ra,ffffffffc020045a <__panic>

ffffffffc0201a4e <kmalloc_init>:
	cprintf("use SLOB allocator\n");
}

inline void
kmalloc_init(void)
{
ffffffffc0201a4e:	1141                	addi	sp,sp,-16
	cprintf("use SLOB allocator\n");
ffffffffc0201a50:	00003517          	auipc	a0,0x3
ffffffffc0201a54:	20050513          	addi	a0,a0,512 # ffffffffc0204c50 <default_pmm_manager+0xa8>
{
ffffffffc0201a58:	e406                	sd	ra,8(sp)
	cprintf("use SLOB allocator\n");
ffffffffc0201a5a:	f3afe0ef          	jal	ra,ffffffffc0200194 <cprintf>
	slob_init();
	cprintf("kmalloc_init() succeeded!\n");
}
ffffffffc0201a5e:	60a2                	ld	ra,8(sp)
	cprintf("kmalloc_init() succeeded!\n");
ffffffffc0201a60:	00003517          	auipc	a0,0x3
ffffffffc0201a64:	20850513          	addi	a0,a0,520 # ffffffffc0204c68 <default_pmm_manager+0xc0>
}
ffffffffc0201a68:	0141                	addi	sp,sp,16
	cprintf("kmalloc_init() succeeded!\n");
ffffffffc0201a6a:	f2afe06f          	j	ffffffffc0200194 <cprintf>

ffffffffc0201a6e <kmalloc>:
	return 0;
}

void *
kmalloc(size_t size)
{
ffffffffc0201a6e:	1101                	addi	sp,sp,-32
ffffffffc0201a70:	e04a                	sd	s2,0(sp)
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201a72:	6905                	lui	s2,0x1
{
ffffffffc0201a74:	e822                	sd	s0,16(sp)
ffffffffc0201a76:	ec06                	sd	ra,24(sp)
ffffffffc0201a78:	e426                	sd	s1,8(sp)
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201a7a:	fef90793          	addi	a5,s2,-17 # fef <kern_entry-0xffffffffc01ff011>
{
ffffffffc0201a7e:	842a                	mv	s0,a0
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201a80:	04a7f963          	bgeu	a5,a0,ffffffffc0201ad2 <kmalloc+0x64>
	bb = slob_alloc(sizeof(bigblock_t), gfp, 0);
ffffffffc0201a84:	4561                	li	a0,24
ffffffffc0201a86:	ed3ff0ef          	jal	ra,ffffffffc0201958 <slob_alloc.constprop.0>
ffffffffc0201a8a:	84aa                	mv	s1,a0
	if (!bb)
ffffffffc0201a8c:	c929                	beqz	a0,ffffffffc0201ade <kmalloc+0x70>
	bb->order = find_order(size);
ffffffffc0201a8e:	0004079b          	sext.w	a5,s0
	int order = 0;
ffffffffc0201a92:	4501                	li	a0,0
	for (; size > 4096; size >>= 1)
ffffffffc0201a94:	00f95763          	bge	s2,a5,ffffffffc0201aa2 <kmalloc+0x34>
ffffffffc0201a98:	6705                	lui	a4,0x1
ffffffffc0201a9a:	8785                	srai	a5,a5,0x1
		order++;
ffffffffc0201a9c:	2505                	addiw	a0,a0,1
	for (; size > 4096; size >>= 1)
ffffffffc0201a9e:	fef74ee3          	blt	a4,a5,ffffffffc0201a9a <kmalloc+0x2c>
	bb->order = find_order(size);
ffffffffc0201aa2:	c088                	sw	a0,0(s1)
	bb->pages = (void *)__slob_get_free_pages(gfp, bb->order);
ffffffffc0201aa4:	e51ff0ef          	jal	ra,ffffffffc02018f4 <__slob_get_free_pages.constprop.0>
ffffffffc0201aa8:	e488                	sd	a0,8(s1)
ffffffffc0201aaa:	842a                	mv	s0,a0
	if (bb->pages)
ffffffffc0201aac:	c525                	beqz	a0,ffffffffc0201b14 <kmalloc+0xa6>
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc0201aae:	100027f3          	csrr	a5,sstatus
ffffffffc0201ab2:	8b89                	andi	a5,a5,2
ffffffffc0201ab4:	ef8d                	bnez	a5,ffffffffc0201aee <kmalloc+0x80>
		bb->next = bigblocks;
ffffffffc0201ab6:	0000c797          	auipc	a5,0xc
ffffffffc0201aba:	9e278793          	addi	a5,a5,-1566 # ffffffffc020d498 <bigblocks>
ffffffffc0201abe:	6398                	ld	a4,0(a5)
		bigblocks = bb;
ffffffffc0201ac0:	e384                	sd	s1,0(a5)
		bb->next = bigblocks;
ffffffffc0201ac2:	e898                	sd	a4,16(s1)
	return __kmalloc(size, 0);
}
ffffffffc0201ac4:	60e2                	ld	ra,24(sp)
ffffffffc0201ac6:	8522                	mv	a0,s0
ffffffffc0201ac8:	6442                	ld	s0,16(sp)
ffffffffc0201aca:	64a2                	ld	s1,8(sp)
ffffffffc0201acc:	6902                	ld	s2,0(sp)
ffffffffc0201ace:	6105                	addi	sp,sp,32
ffffffffc0201ad0:	8082                	ret
		m = slob_alloc(size + SLOB_UNIT, gfp, 0);
ffffffffc0201ad2:	0541                	addi	a0,a0,16
ffffffffc0201ad4:	e85ff0ef          	jal	ra,ffffffffc0201958 <slob_alloc.constprop.0>
		return m ? (void *)(m + 1) : 0;
ffffffffc0201ad8:	01050413          	addi	s0,a0,16
ffffffffc0201adc:	f565                	bnez	a0,ffffffffc0201ac4 <kmalloc+0x56>
ffffffffc0201ade:	4401                	li	s0,0
}
ffffffffc0201ae0:	60e2                	ld	ra,24(sp)
ffffffffc0201ae2:	8522                	mv	a0,s0
ffffffffc0201ae4:	6442                	ld	s0,16(sp)
ffffffffc0201ae6:	64a2                	ld	s1,8(sp)
ffffffffc0201ae8:	6902                	ld	s2,0(sp)
ffffffffc0201aea:	6105                	addi	sp,sp,32
ffffffffc0201aec:	8082                	ret
        intr_disable();
ffffffffc0201aee:	e43fe0ef          	jal	ra,ffffffffc0200930 <intr_disable>
		bb->next = bigblocks;
ffffffffc0201af2:	0000c797          	auipc	a5,0xc
ffffffffc0201af6:	9a678793          	addi	a5,a5,-1626 # ffffffffc020d498 <bigblocks>
ffffffffc0201afa:	6398                	ld	a4,0(a5)
		bigblocks = bb;
ffffffffc0201afc:	e384                	sd	s1,0(a5)
		bb->next = bigblocks;
ffffffffc0201afe:	e898                	sd	a4,16(s1)
        intr_enable();
ffffffffc0201b00:	e2bfe0ef          	jal	ra,ffffffffc020092a <intr_enable>
		return bb->pages;
ffffffffc0201b04:	6480                	ld	s0,8(s1)
}
ffffffffc0201b06:	60e2                	ld	ra,24(sp)
ffffffffc0201b08:	64a2                	ld	s1,8(sp)
ffffffffc0201b0a:	8522                	mv	a0,s0
ffffffffc0201b0c:	6442                	ld	s0,16(sp)
ffffffffc0201b0e:	6902                	ld	s2,0(sp)
ffffffffc0201b10:	6105                	addi	sp,sp,32
ffffffffc0201b12:	8082                	ret
	slob_free(bb, sizeof(bigblock_t));
ffffffffc0201b14:	45e1                	li	a1,24
ffffffffc0201b16:	8526                	mv	a0,s1
ffffffffc0201b18:	d29ff0ef          	jal	ra,ffffffffc0201840 <slob_free>
	return __kmalloc(size, 0);
ffffffffc0201b1c:	b765                	j	ffffffffc0201ac4 <kmalloc+0x56>

ffffffffc0201b1e <kfree>:
void kfree(void *block)
{
	bigblock_t *bb, **last = &bigblocks;
	unsigned long flags;

	if (!block)
ffffffffc0201b1e:	c169                	beqz	a0,ffffffffc0201be0 <kfree+0xc2>
{
ffffffffc0201b20:	1101                	addi	sp,sp,-32
ffffffffc0201b22:	e822                	sd	s0,16(sp)
ffffffffc0201b24:	ec06                	sd	ra,24(sp)
ffffffffc0201b26:	e426                	sd	s1,8(sp)
		return;

	if (!((unsigned long)block & (PAGE_SIZE - 1)))
ffffffffc0201b28:	03451793          	slli	a5,a0,0x34
ffffffffc0201b2c:	842a                	mv	s0,a0
ffffffffc0201b2e:	e3d9                	bnez	a5,ffffffffc0201bb4 <kfree+0x96>
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc0201b30:	100027f3          	csrr	a5,sstatus
ffffffffc0201b34:	8b89                	andi	a5,a5,2
ffffffffc0201b36:	e7d9                	bnez	a5,ffffffffc0201bc4 <kfree+0xa6>
	{
		/* might be on the big block list */
		spin_lock_irqsave(&block_lock, flags);
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0201b38:	0000c797          	auipc	a5,0xc
ffffffffc0201b3c:	9607b783          	ld	a5,-1696(a5) # ffffffffc020d498 <bigblocks>
    return 0;
ffffffffc0201b40:	4601                	li	a2,0
ffffffffc0201b42:	cbad                	beqz	a5,ffffffffc0201bb4 <kfree+0x96>
	bigblock_t *bb, **last = &bigblocks;
ffffffffc0201b44:	0000c697          	auipc	a3,0xc
ffffffffc0201b48:	95468693          	addi	a3,a3,-1708 # ffffffffc020d498 <bigblocks>
ffffffffc0201b4c:	a021                	j	ffffffffc0201b54 <kfree+0x36>
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0201b4e:	01048693          	addi	a3,s1,16
ffffffffc0201b52:	c3a5                	beqz	a5,ffffffffc0201bb2 <kfree+0x94>
		{
			if (bb->pages == block)
ffffffffc0201b54:	6798                	ld	a4,8(a5)
ffffffffc0201b56:	84be                	mv	s1,a5
			{
				*last = bb->next;
ffffffffc0201b58:	6b9c                	ld	a5,16(a5)
			if (bb->pages == block)
ffffffffc0201b5a:	fe871ae3          	bne	a4,s0,ffffffffc0201b4e <kfree+0x30>
				*last = bb->next;
ffffffffc0201b5e:	e29c                	sd	a5,0(a3)
    if (flag) {
ffffffffc0201b60:	ee2d                	bnez	a2,ffffffffc0201bda <kfree+0xbc>
    return pa2page(PADDR(kva));
ffffffffc0201b62:	c02007b7          	lui	a5,0xc0200
				spin_unlock_irqrestore(&block_lock, flags);
				__slob_free_pages((unsigned long)block, bb->order);
ffffffffc0201b66:	4098                	lw	a4,0(s1)
ffffffffc0201b68:	08f46963          	bltu	s0,a5,ffffffffc0201bfa <kfree+0xdc>
ffffffffc0201b6c:	0000c697          	auipc	a3,0xc
ffffffffc0201b70:	95c6b683          	ld	a3,-1700(a3) # ffffffffc020d4c8 <va_pa_offset>
ffffffffc0201b74:	8c15                	sub	s0,s0,a3
    if (PPN(pa) >= npage)
ffffffffc0201b76:	8031                	srli	s0,s0,0xc
ffffffffc0201b78:	0000c797          	auipc	a5,0xc
ffffffffc0201b7c:	9387b783          	ld	a5,-1736(a5) # ffffffffc020d4b0 <npage>
ffffffffc0201b80:	06f47163          	bgeu	s0,a5,ffffffffc0201be2 <kfree+0xc4>
    return &pages[PPN(pa) - nbase];
ffffffffc0201b84:	00004517          	auipc	a0,0x4
ffffffffc0201b88:	d3c53503          	ld	a0,-708(a0) # ffffffffc02058c0 <nbase>
ffffffffc0201b8c:	8c09                	sub	s0,s0,a0
ffffffffc0201b8e:	041a                	slli	s0,s0,0x6
	free_pages(kva2page(kva), 1 << order);
ffffffffc0201b90:	0000c517          	auipc	a0,0xc
ffffffffc0201b94:	92853503          	ld	a0,-1752(a0) # ffffffffc020d4b8 <pages>
ffffffffc0201b98:	4585                	li	a1,1
ffffffffc0201b9a:	9522                	add	a0,a0,s0
ffffffffc0201b9c:	00e595bb          	sllw	a1,a1,a4
ffffffffc0201ba0:	0ea000ef          	jal	ra,ffffffffc0201c8a <free_pages>
		spin_unlock_irqrestore(&block_lock, flags);
	}

	slob_free((slob_t *)block - 1, 0);
	return;
}
ffffffffc0201ba4:	6442                	ld	s0,16(sp)
ffffffffc0201ba6:	60e2                	ld	ra,24(sp)
				slob_free(bb, sizeof(bigblock_t));
ffffffffc0201ba8:	8526                	mv	a0,s1
}
ffffffffc0201baa:	64a2                	ld	s1,8(sp)
				slob_free(bb, sizeof(bigblock_t));
ffffffffc0201bac:	45e1                	li	a1,24
}
ffffffffc0201bae:	6105                	addi	sp,sp,32
	slob_free((slob_t *)block - 1, 0);
ffffffffc0201bb0:	b941                	j	ffffffffc0201840 <slob_free>
ffffffffc0201bb2:	e20d                	bnez	a2,ffffffffc0201bd4 <kfree+0xb6>
ffffffffc0201bb4:	ff040513          	addi	a0,s0,-16
}
ffffffffc0201bb8:	6442                	ld	s0,16(sp)
ffffffffc0201bba:	60e2                	ld	ra,24(sp)
ffffffffc0201bbc:	64a2                	ld	s1,8(sp)
	slob_free((slob_t *)block - 1, 0);
ffffffffc0201bbe:	4581                	li	a1,0
}
ffffffffc0201bc0:	6105                	addi	sp,sp,32
	slob_free((slob_t *)block - 1, 0);
ffffffffc0201bc2:	b9bd                	j	ffffffffc0201840 <slob_free>
        intr_disable();
ffffffffc0201bc4:	d6dfe0ef          	jal	ra,ffffffffc0200930 <intr_disable>
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0201bc8:	0000c797          	auipc	a5,0xc
ffffffffc0201bcc:	8d07b783          	ld	a5,-1840(a5) # ffffffffc020d498 <bigblocks>
        return 1;
ffffffffc0201bd0:	4605                	li	a2,1
ffffffffc0201bd2:	fbad                	bnez	a5,ffffffffc0201b44 <kfree+0x26>
        intr_enable();
ffffffffc0201bd4:	d57fe0ef          	jal	ra,ffffffffc020092a <intr_enable>
ffffffffc0201bd8:	bff1                	j	ffffffffc0201bb4 <kfree+0x96>
ffffffffc0201bda:	d51fe0ef          	jal	ra,ffffffffc020092a <intr_enable>
ffffffffc0201bde:	b751                	j	ffffffffc0201b62 <kfree+0x44>
ffffffffc0201be0:	8082                	ret
        panic("pa2page called with invalid pa");
ffffffffc0201be2:	00003617          	auipc	a2,0x3
ffffffffc0201be6:	0ce60613          	addi	a2,a2,206 # ffffffffc0204cb0 <default_pmm_manager+0x108>
ffffffffc0201bea:	06f00593          	li	a1,111
ffffffffc0201bee:	00003517          	auipc	a0,0x3
ffffffffc0201bf2:	01a50513          	addi	a0,a0,26 # ffffffffc0204c08 <default_pmm_manager+0x60>
ffffffffc0201bf6:	865fe0ef          	jal	ra,ffffffffc020045a <__panic>
    return pa2page(PADDR(kva));
ffffffffc0201bfa:	86a2                	mv	a3,s0
ffffffffc0201bfc:	00003617          	auipc	a2,0x3
ffffffffc0201c00:	08c60613          	addi	a2,a2,140 # ffffffffc0204c88 <default_pmm_manager+0xe0>
ffffffffc0201c04:	07d00593          	li	a1,125
ffffffffc0201c08:	00003517          	auipc	a0,0x3
ffffffffc0201c0c:	00050513          	mv	a0,a0
ffffffffc0201c10:	84bfe0ef          	jal	ra,ffffffffc020045a <__panic>

ffffffffc0201c14 <pa2page.part.0>:
pa2page(uintptr_t pa)
ffffffffc0201c14:	1141                	addi	sp,sp,-16
        panic("pa2page called with invalid pa");
ffffffffc0201c16:	00003617          	auipc	a2,0x3
ffffffffc0201c1a:	09a60613          	addi	a2,a2,154 # ffffffffc0204cb0 <default_pmm_manager+0x108>
ffffffffc0201c1e:	06f00593          	li	a1,111
ffffffffc0201c22:	00003517          	auipc	a0,0x3
ffffffffc0201c26:	fe650513          	addi	a0,a0,-26 # ffffffffc0204c08 <default_pmm_manager+0x60>
pa2page(uintptr_t pa)
ffffffffc0201c2a:	e406                	sd	ra,8(sp)
        panic("pa2page called with invalid pa");
ffffffffc0201c2c:	82ffe0ef          	jal	ra,ffffffffc020045a <__panic>

ffffffffc0201c30 <pte2page.part.0>:
pte2page(pte_t pte)
ffffffffc0201c30:	1141                	addi	sp,sp,-16
        panic("pte2page called with invalid pte");
ffffffffc0201c32:	00003617          	auipc	a2,0x3
ffffffffc0201c36:	09e60613          	addi	a2,a2,158 # ffffffffc0204cd0 <default_pmm_manager+0x128>
ffffffffc0201c3a:	08500593          	li	a1,133
ffffffffc0201c3e:	00003517          	auipc	a0,0x3
ffffffffc0201c42:	fca50513          	addi	a0,a0,-54 # ffffffffc0204c08 <default_pmm_manager+0x60>
pte2page(pte_t pte)
ffffffffc0201c46:	e406                	sd	ra,8(sp)
        panic("pte2page called with invalid pte");
ffffffffc0201c48:	813fe0ef          	jal	ra,ffffffffc020045a <__panic>

ffffffffc0201c4c <alloc_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc0201c4c:	100027f3          	csrr	a5,sstatus
ffffffffc0201c50:	8b89                	andi	a5,a5,2
ffffffffc0201c52:	e799                	bnez	a5,ffffffffc0201c60 <alloc_pages+0x14>
{
    struct Page *page = NULL;
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        page = pmm_manager->alloc_pages(n);
ffffffffc0201c54:	0000c797          	auipc	a5,0xc
ffffffffc0201c58:	86c7b783          	ld	a5,-1940(a5) # ffffffffc020d4c0 <pmm_manager>
ffffffffc0201c5c:	6f9c                	ld	a5,24(a5)
ffffffffc0201c5e:	8782                	jr	a5
{
ffffffffc0201c60:	1141                	addi	sp,sp,-16
ffffffffc0201c62:	e406                	sd	ra,8(sp)
ffffffffc0201c64:	e022                	sd	s0,0(sp)
ffffffffc0201c66:	842a                	mv	s0,a0
        intr_disable();
ffffffffc0201c68:	cc9fe0ef          	jal	ra,ffffffffc0200930 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201c6c:	0000c797          	auipc	a5,0xc
ffffffffc0201c70:	8547b783          	ld	a5,-1964(a5) # ffffffffc020d4c0 <pmm_manager>
ffffffffc0201c74:	6f9c                	ld	a5,24(a5)
ffffffffc0201c76:	8522                	mv	a0,s0
ffffffffc0201c78:	9782                	jalr	a5
ffffffffc0201c7a:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0201c7c:	caffe0ef          	jal	ra,ffffffffc020092a <intr_enable>
    }
    local_intr_restore(intr_flag);
    return page;
}
ffffffffc0201c80:	60a2                	ld	ra,8(sp)
ffffffffc0201c82:	8522                	mv	a0,s0
ffffffffc0201c84:	6402                	ld	s0,0(sp)
ffffffffc0201c86:	0141                	addi	sp,sp,16
ffffffffc0201c88:	8082                	ret

ffffffffc0201c8a <free_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc0201c8a:	100027f3          	csrr	a5,sstatus
ffffffffc0201c8e:	8b89                	andi	a5,a5,2
ffffffffc0201c90:	e799                	bnez	a5,ffffffffc0201c9e <free_pages+0x14>
void free_pages(struct Page *base, size_t n)
{
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        pmm_manager->free_pages(base, n);
ffffffffc0201c92:	0000c797          	auipc	a5,0xc
ffffffffc0201c96:	82e7b783          	ld	a5,-2002(a5) # ffffffffc020d4c0 <pmm_manager>
ffffffffc0201c9a:	739c                	ld	a5,32(a5)
ffffffffc0201c9c:	8782                	jr	a5
{
ffffffffc0201c9e:	1101                	addi	sp,sp,-32
ffffffffc0201ca0:	ec06                	sd	ra,24(sp)
ffffffffc0201ca2:	e822                	sd	s0,16(sp)
ffffffffc0201ca4:	e426                	sd	s1,8(sp)
ffffffffc0201ca6:	842a                	mv	s0,a0
ffffffffc0201ca8:	84ae                	mv	s1,a1
        intr_disable();
ffffffffc0201caa:	c87fe0ef          	jal	ra,ffffffffc0200930 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0201cae:	0000c797          	auipc	a5,0xc
ffffffffc0201cb2:	8127b783          	ld	a5,-2030(a5) # ffffffffc020d4c0 <pmm_manager>
ffffffffc0201cb6:	739c                	ld	a5,32(a5)
ffffffffc0201cb8:	85a6                	mv	a1,s1
ffffffffc0201cba:	8522                	mv	a0,s0
ffffffffc0201cbc:	9782                	jalr	a5
    }
    local_intr_restore(intr_flag);
}
ffffffffc0201cbe:	6442                	ld	s0,16(sp)
ffffffffc0201cc0:	60e2                	ld	ra,24(sp)
ffffffffc0201cc2:	64a2                	ld	s1,8(sp)
ffffffffc0201cc4:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc0201cc6:	c65fe06f          	j	ffffffffc020092a <intr_enable>

ffffffffc0201cca <nr_free_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc0201cca:	100027f3          	csrr	a5,sstatus
ffffffffc0201cce:	8b89                	andi	a5,a5,2
ffffffffc0201cd0:	e799                	bnez	a5,ffffffffc0201cde <nr_free_pages+0x14>
{
    size_t ret;
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        ret = pmm_manager->nr_free_pages();
ffffffffc0201cd2:	0000b797          	auipc	a5,0xb
ffffffffc0201cd6:	7ee7b783          	ld	a5,2030(a5) # ffffffffc020d4c0 <pmm_manager>
ffffffffc0201cda:	779c                	ld	a5,40(a5)
ffffffffc0201cdc:	8782                	jr	a5
{
ffffffffc0201cde:	1141                	addi	sp,sp,-16
ffffffffc0201ce0:	e406                	sd	ra,8(sp)
ffffffffc0201ce2:	e022                	sd	s0,0(sp)
        intr_disable();
ffffffffc0201ce4:	c4dfe0ef          	jal	ra,ffffffffc0200930 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0201ce8:	0000b797          	auipc	a5,0xb
ffffffffc0201cec:	7d87b783          	ld	a5,2008(a5) # ffffffffc020d4c0 <pmm_manager>
ffffffffc0201cf0:	779c                	ld	a5,40(a5)
ffffffffc0201cf2:	9782                	jalr	a5
ffffffffc0201cf4:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0201cf6:	c35fe0ef          	jal	ra,ffffffffc020092a <intr_enable>
    }
    local_intr_restore(intr_flag);
    return ret;
}
ffffffffc0201cfa:	60a2                	ld	ra,8(sp)
ffffffffc0201cfc:	8522                	mv	a0,s0
ffffffffc0201cfe:	6402                	ld	s0,0(sp)
ffffffffc0201d00:	0141                	addi	sp,sp,16
ffffffffc0201d02:	8082                	ret

ffffffffc0201d04 <get_pte>:
//  la:     the linear address need to map
//  create: a logical value to decide if alloc a page for PT
// return vaule: the kernel virtual address of this pte
pte_t *get_pte(pde_t *pgdir, uintptr_t la, bool create)
{
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0201d04:	01e5d793          	srli	a5,a1,0x1e
ffffffffc0201d08:	1ff7f793          	andi	a5,a5,511
{
ffffffffc0201d0c:	7139                	addi	sp,sp,-64
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0201d0e:	078e                	slli	a5,a5,0x3
{
ffffffffc0201d10:	f426                	sd	s1,40(sp)
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0201d12:	00f504b3          	add	s1,a0,a5
    if (!(*pdep1 & PTE_V))
ffffffffc0201d16:	6094                	ld	a3,0(s1)
{
ffffffffc0201d18:	f04a                	sd	s2,32(sp)
ffffffffc0201d1a:	ec4e                	sd	s3,24(sp)
ffffffffc0201d1c:	e852                	sd	s4,16(sp)
ffffffffc0201d1e:	fc06                	sd	ra,56(sp)
ffffffffc0201d20:	f822                	sd	s0,48(sp)
ffffffffc0201d22:	e456                	sd	s5,8(sp)
ffffffffc0201d24:	e05a                	sd	s6,0(sp)
    if (!(*pdep1 & PTE_V))
ffffffffc0201d26:	0016f793          	andi	a5,a3,1
{
ffffffffc0201d2a:	892e                	mv	s2,a1
ffffffffc0201d2c:	8a32                	mv	s4,a2
ffffffffc0201d2e:	0000b997          	auipc	s3,0xb
ffffffffc0201d32:	78298993          	addi	s3,s3,1922 # ffffffffc020d4b0 <npage>
    if (!(*pdep1 & PTE_V))
ffffffffc0201d36:	efbd                	bnez	a5,ffffffffc0201db4 <get_pte+0xb0>
    {
        struct Page *page;
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201d38:	14060c63          	beqz	a2,ffffffffc0201e90 <get_pte+0x18c>
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc0201d3c:	100027f3          	csrr	a5,sstatus
ffffffffc0201d40:	8b89                	andi	a5,a5,2
ffffffffc0201d42:	14079963          	bnez	a5,ffffffffc0201e94 <get_pte+0x190>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201d46:	0000b797          	auipc	a5,0xb
ffffffffc0201d4a:	77a7b783          	ld	a5,1914(a5) # ffffffffc020d4c0 <pmm_manager>
ffffffffc0201d4e:	6f9c                	ld	a5,24(a5)
ffffffffc0201d50:	4505                	li	a0,1
ffffffffc0201d52:	9782                	jalr	a5
ffffffffc0201d54:	842a                	mv	s0,a0
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201d56:	12040d63          	beqz	s0,ffffffffc0201e90 <get_pte+0x18c>
    return page - pages + nbase;
ffffffffc0201d5a:	0000bb17          	auipc	s6,0xb
ffffffffc0201d5e:	75eb0b13          	addi	s6,s6,1886 # ffffffffc020d4b8 <pages>
ffffffffc0201d62:	000b3503          	ld	a0,0(s6)
ffffffffc0201d66:	00080ab7          	lui	s5,0x80
        {
            return NULL;
        }
        set_page_ref(page, 1);
        uintptr_t pa = page2pa(page);
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0201d6a:	0000b997          	auipc	s3,0xb
ffffffffc0201d6e:	74698993          	addi	s3,s3,1862 # ffffffffc020d4b0 <npage>
ffffffffc0201d72:	40a40533          	sub	a0,s0,a0
ffffffffc0201d76:	8519                	srai	a0,a0,0x6
ffffffffc0201d78:	9556                	add	a0,a0,s5
ffffffffc0201d7a:	0009b703          	ld	a4,0(s3)
ffffffffc0201d7e:	00c51793          	slli	a5,a0,0xc
    page->ref = val;
ffffffffc0201d82:	4685                	li	a3,1
ffffffffc0201d84:	c014                	sw	a3,0(s0)
ffffffffc0201d86:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0201d88:	0532                	slli	a0,a0,0xc
ffffffffc0201d8a:	16e7f763          	bgeu	a5,a4,ffffffffc0201ef8 <get_pte+0x1f4>
ffffffffc0201d8e:	0000b797          	auipc	a5,0xb
ffffffffc0201d92:	73a7b783          	ld	a5,1850(a5) # ffffffffc020d4c8 <va_pa_offset>
ffffffffc0201d96:	6605                	lui	a2,0x1
ffffffffc0201d98:	4581                	li	a1,0
ffffffffc0201d9a:	953e                	add	a0,a0,a5
ffffffffc0201d9c:	08e020ef          	jal	ra,ffffffffc0203e2a <memset>
    return page - pages + nbase;
ffffffffc0201da0:	000b3683          	ld	a3,0(s6)
ffffffffc0201da4:	40d406b3          	sub	a3,s0,a3
ffffffffc0201da8:	8699                	srai	a3,a3,0x6
ffffffffc0201daa:	96d6                	add	a3,a3,s5
}

// construct PTE from a page and permission bits
static inline pte_t pte_create(uintptr_t ppn, int type)
{
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc0201dac:	06aa                	slli	a3,a3,0xa
ffffffffc0201dae:	0116e693          	ori	a3,a3,17
        *pdep1 = pte_create(page2ppn(page), PTE_U | PTE_V);
ffffffffc0201db2:	e094                	sd	a3,0(s1)
    }
    pde_t *pdep0 = &((pte_t *)KADDR(PDE_ADDR(*pdep1)))[PDX0(la)];
ffffffffc0201db4:	77fd                	lui	a5,0xfffff
ffffffffc0201db6:	068a                	slli	a3,a3,0x2
ffffffffc0201db8:	0009b703          	ld	a4,0(s3)
ffffffffc0201dbc:	8efd                	and	a3,a3,a5
ffffffffc0201dbe:	00c6d793          	srli	a5,a3,0xc
ffffffffc0201dc2:	10e7ff63          	bgeu	a5,a4,ffffffffc0201ee0 <get_pte+0x1dc>
ffffffffc0201dc6:	0000ba97          	auipc	s5,0xb
ffffffffc0201dca:	702a8a93          	addi	s5,s5,1794 # ffffffffc020d4c8 <va_pa_offset>
ffffffffc0201dce:	000ab403          	ld	s0,0(s5)
ffffffffc0201dd2:	01595793          	srli	a5,s2,0x15
ffffffffc0201dd6:	1ff7f793          	andi	a5,a5,511
ffffffffc0201dda:	96a2                	add	a3,a3,s0
ffffffffc0201ddc:	00379413          	slli	s0,a5,0x3
ffffffffc0201de0:	9436                	add	s0,s0,a3
    if (!(*pdep0 & PTE_V))
ffffffffc0201de2:	6014                	ld	a3,0(s0)
ffffffffc0201de4:	0016f793          	andi	a5,a3,1
ffffffffc0201de8:	ebad                	bnez	a5,ffffffffc0201e5a <get_pte+0x156>
    {
        struct Page *page;
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201dea:	0a0a0363          	beqz	s4,ffffffffc0201e90 <get_pte+0x18c>
ffffffffc0201dee:	100027f3          	csrr	a5,sstatus
ffffffffc0201df2:	8b89                	andi	a5,a5,2
ffffffffc0201df4:	efcd                	bnez	a5,ffffffffc0201eae <get_pte+0x1aa>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201df6:	0000b797          	auipc	a5,0xb
ffffffffc0201dfa:	6ca7b783          	ld	a5,1738(a5) # ffffffffc020d4c0 <pmm_manager>
ffffffffc0201dfe:	6f9c                	ld	a5,24(a5)
ffffffffc0201e00:	4505                	li	a0,1
ffffffffc0201e02:	9782                	jalr	a5
ffffffffc0201e04:	84aa                	mv	s1,a0
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201e06:	c4c9                	beqz	s1,ffffffffc0201e90 <get_pte+0x18c>
    return page - pages + nbase;
ffffffffc0201e08:	0000bb17          	auipc	s6,0xb
ffffffffc0201e0c:	6b0b0b13          	addi	s6,s6,1712 # ffffffffc020d4b8 <pages>
ffffffffc0201e10:	000b3503          	ld	a0,0(s6)
ffffffffc0201e14:	00080a37          	lui	s4,0x80
        {
            return NULL;
        }
        set_page_ref(page, 1);
        uintptr_t pa = page2pa(page);
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0201e18:	0009b703          	ld	a4,0(s3)
ffffffffc0201e1c:	40a48533          	sub	a0,s1,a0
ffffffffc0201e20:	8519                	srai	a0,a0,0x6
ffffffffc0201e22:	9552                	add	a0,a0,s4
ffffffffc0201e24:	00c51793          	slli	a5,a0,0xc
    page->ref = val;
ffffffffc0201e28:	4685                	li	a3,1
ffffffffc0201e2a:	c094                	sw	a3,0(s1)
ffffffffc0201e2c:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0201e2e:	0532                	slli	a0,a0,0xc
ffffffffc0201e30:	0ee7f163          	bgeu	a5,a4,ffffffffc0201f12 <get_pte+0x20e>
ffffffffc0201e34:	000ab783          	ld	a5,0(s5)
ffffffffc0201e38:	6605                	lui	a2,0x1
ffffffffc0201e3a:	4581                	li	a1,0
ffffffffc0201e3c:	953e                	add	a0,a0,a5
ffffffffc0201e3e:	7ed010ef          	jal	ra,ffffffffc0203e2a <memset>
    return page - pages + nbase;
ffffffffc0201e42:	000b3683          	ld	a3,0(s6)
ffffffffc0201e46:	40d486b3          	sub	a3,s1,a3
ffffffffc0201e4a:	8699                	srai	a3,a3,0x6
ffffffffc0201e4c:	96d2                	add	a3,a3,s4
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc0201e4e:	06aa                	slli	a3,a3,0xa
ffffffffc0201e50:	0116e693          	ori	a3,a3,17
        *pdep0 = pte_create(page2ppn(page), PTE_U | PTE_V);
ffffffffc0201e54:	e014                	sd	a3,0(s0)
    }
    return &((pte_t *)KADDR(PDE_ADDR(*pdep0)))[PTX(la)];
ffffffffc0201e56:	0009b703          	ld	a4,0(s3)
ffffffffc0201e5a:	068a                	slli	a3,a3,0x2
ffffffffc0201e5c:	757d                	lui	a0,0xfffff
ffffffffc0201e5e:	8ee9                	and	a3,a3,a0
ffffffffc0201e60:	00c6d793          	srli	a5,a3,0xc
ffffffffc0201e64:	06e7f263          	bgeu	a5,a4,ffffffffc0201ec8 <get_pte+0x1c4>
ffffffffc0201e68:	000ab503          	ld	a0,0(s5)
ffffffffc0201e6c:	00c95913          	srli	s2,s2,0xc
ffffffffc0201e70:	1ff97913          	andi	s2,s2,511
ffffffffc0201e74:	96aa                	add	a3,a3,a0
ffffffffc0201e76:	00391513          	slli	a0,s2,0x3
ffffffffc0201e7a:	9536                	add	a0,a0,a3
}
ffffffffc0201e7c:	70e2                	ld	ra,56(sp)
ffffffffc0201e7e:	7442                	ld	s0,48(sp)
ffffffffc0201e80:	74a2                	ld	s1,40(sp)
ffffffffc0201e82:	7902                	ld	s2,32(sp)
ffffffffc0201e84:	69e2                	ld	s3,24(sp)
ffffffffc0201e86:	6a42                	ld	s4,16(sp)
ffffffffc0201e88:	6aa2                	ld	s5,8(sp)
ffffffffc0201e8a:	6b02                	ld	s6,0(sp)
ffffffffc0201e8c:	6121                	addi	sp,sp,64
ffffffffc0201e8e:	8082                	ret
            return NULL;
ffffffffc0201e90:	4501                	li	a0,0
ffffffffc0201e92:	b7ed                	j	ffffffffc0201e7c <get_pte+0x178>
        intr_disable();
ffffffffc0201e94:	a9dfe0ef          	jal	ra,ffffffffc0200930 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201e98:	0000b797          	auipc	a5,0xb
ffffffffc0201e9c:	6287b783          	ld	a5,1576(a5) # ffffffffc020d4c0 <pmm_manager>
ffffffffc0201ea0:	6f9c                	ld	a5,24(a5)
ffffffffc0201ea2:	4505                	li	a0,1
ffffffffc0201ea4:	9782                	jalr	a5
ffffffffc0201ea6:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0201ea8:	a83fe0ef          	jal	ra,ffffffffc020092a <intr_enable>
ffffffffc0201eac:	b56d                	j	ffffffffc0201d56 <get_pte+0x52>
        intr_disable();
ffffffffc0201eae:	a83fe0ef          	jal	ra,ffffffffc0200930 <intr_disable>
ffffffffc0201eb2:	0000b797          	auipc	a5,0xb
ffffffffc0201eb6:	60e7b783          	ld	a5,1550(a5) # ffffffffc020d4c0 <pmm_manager>
ffffffffc0201eba:	6f9c                	ld	a5,24(a5)
ffffffffc0201ebc:	4505                	li	a0,1
ffffffffc0201ebe:	9782                	jalr	a5
ffffffffc0201ec0:	84aa                	mv	s1,a0
        intr_enable();
ffffffffc0201ec2:	a69fe0ef          	jal	ra,ffffffffc020092a <intr_enable>
ffffffffc0201ec6:	b781                	j	ffffffffc0201e06 <get_pte+0x102>
    return &((pte_t *)KADDR(PDE_ADDR(*pdep0)))[PTX(la)];
ffffffffc0201ec8:	00003617          	auipc	a2,0x3
ffffffffc0201ecc:	d1860613          	addi	a2,a2,-744 # ffffffffc0204be0 <default_pmm_manager+0x38>
ffffffffc0201ed0:	0fb00593          	li	a1,251
ffffffffc0201ed4:	00003517          	auipc	a0,0x3
ffffffffc0201ed8:	e2450513          	addi	a0,a0,-476 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0201edc:	d7efe0ef          	jal	ra,ffffffffc020045a <__panic>
    pde_t *pdep0 = &((pte_t *)KADDR(PDE_ADDR(*pdep1)))[PDX0(la)];
ffffffffc0201ee0:	00003617          	auipc	a2,0x3
ffffffffc0201ee4:	d0060613          	addi	a2,a2,-768 # ffffffffc0204be0 <default_pmm_manager+0x38>
ffffffffc0201ee8:	0ee00593          	li	a1,238
ffffffffc0201eec:	00003517          	auipc	a0,0x3
ffffffffc0201ef0:	e0c50513          	addi	a0,a0,-500 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0201ef4:	d66fe0ef          	jal	ra,ffffffffc020045a <__panic>
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0201ef8:	86aa                	mv	a3,a0
ffffffffc0201efa:	00003617          	auipc	a2,0x3
ffffffffc0201efe:	ce660613          	addi	a2,a2,-794 # ffffffffc0204be0 <default_pmm_manager+0x38>
ffffffffc0201f02:	0eb00593          	li	a1,235
ffffffffc0201f06:	00003517          	auipc	a0,0x3
ffffffffc0201f0a:	df250513          	addi	a0,a0,-526 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0201f0e:	d4cfe0ef          	jal	ra,ffffffffc020045a <__panic>
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0201f12:	86aa                	mv	a3,a0
ffffffffc0201f14:	00003617          	auipc	a2,0x3
ffffffffc0201f18:	ccc60613          	addi	a2,a2,-820 # ffffffffc0204be0 <default_pmm_manager+0x38>
ffffffffc0201f1c:	0f800593          	li	a1,248
ffffffffc0201f20:	00003517          	auipc	a0,0x3
ffffffffc0201f24:	dd850513          	addi	a0,a0,-552 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0201f28:	d32fe0ef          	jal	ra,ffffffffc020045a <__panic>

ffffffffc0201f2c <get_page>:

// get_page - get related Page struct for linear address la using PDT pgdir
struct Page *get_page(pde_t *pgdir, uintptr_t la, pte_t **ptep_store)
{
ffffffffc0201f2c:	1141                	addi	sp,sp,-16
ffffffffc0201f2e:	e022                	sd	s0,0(sp)
ffffffffc0201f30:	8432                	mv	s0,a2
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc0201f32:	4601                	li	a2,0
{
ffffffffc0201f34:	e406                	sd	ra,8(sp)
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc0201f36:	dcfff0ef          	jal	ra,ffffffffc0201d04 <get_pte>
    if (ptep_store != NULL)
ffffffffc0201f3a:	c011                	beqz	s0,ffffffffc0201f3e <get_page+0x12>
    {
        *ptep_store = ptep;
ffffffffc0201f3c:	e008                	sd	a0,0(s0)
    }
    if (ptep != NULL && *ptep & PTE_V)
ffffffffc0201f3e:	c511                	beqz	a0,ffffffffc0201f4a <get_page+0x1e>
ffffffffc0201f40:	611c                	ld	a5,0(a0)
    {
        return pte2page(*ptep);
    }
    return NULL;
ffffffffc0201f42:	4501                	li	a0,0
    if (ptep != NULL && *ptep & PTE_V)
ffffffffc0201f44:	0017f713          	andi	a4,a5,1
ffffffffc0201f48:	e709                	bnez	a4,ffffffffc0201f52 <get_page+0x26>
}
ffffffffc0201f4a:	60a2                	ld	ra,8(sp)
ffffffffc0201f4c:	6402                	ld	s0,0(sp)
ffffffffc0201f4e:	0141                	addi	sp,sp,16
ffffffffc0201f50:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc0201f52:	078a                	slli	a5,a5,0x2
ffffffffc0201f54:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0201f56:	0000b717          	auipc	a4,0xb
ffffffffc0201f5a:	55a73703          	ld	a4,1370(a4) # ffffffffc020d4b0 <npage>
ffffffffc0201f5e:	00e7ff63          	bgeu	a5,a4,ffffffffc0201f7c <get_page+0x50>
ffffffffc0201f62:	60a2                	ld	ra,8(sp)
ffffffffc0201f64:	6402                	ld	s0,0(sp)
    return &pages[PPN(pa) - nbase];
ffffffffc0201f66:	fff80537          	lui	a0,0xfff80
ffffffffc0201f6a:	97aa                	add	a5,a5,a0
ffffffffc0201f6c:	079a                	slli	a5,a5,0x6
ffffffffc0201f6e:	0000b517          	auipc	a0,0xb
ffffffffc0201f72:	54a53503          	ld	a0,1354(a0) # ffffffffc020d4b8 <pages>
ffffffffc0201f76:	953e                	add	a0,a0,a5
ffffffffc0201f78:	0141                	addi	sp,sp,16
ffffffffc0201f7a:	8082                	ret
ffffffffc0201f7c:	c99ff0ef          	jal	ra,ffffffffc0201c14 <pa2page.part.0>

ffffffffc0201f80 <page_remove>:
}

// page_remove - free an Page which is related linear address la and has an
// validated pte
void page_remove(pde_t *pgdir, uintptr_t la)
{
ffffffffc0201f80:	7179                	addi	sp,sp,-48
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc0201f82:	4601                	li	a2,0
{
ffffffffc0201f84:	ec26                	sd	s1,24(sp)
ffffffffc0201f86:	f406                	sd	ra,40(sp)
ffffffffc0201f88:	f022                	sd	s0,32(sp)
ffffffffc0201f8a:	84ae                	mv	s1,a1
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc0201f8c:	d79ff0ef          	jal	ra,ffffffffc0201d04 <get_pte>
    if (ptep != NULL)
ffffffffc0201f90:	c511                	beqz	a0,ffffffffc0201f9c <page_remove+0x1c>
    if (*ptep & PTE_V)
ffffffffc0201f92:	611c                	ld	a5,0(a0)
ffffffffc0201f94:	842a                	mv	s0,a0
ffffffffc0201f96:	0017f713          	andi	a4,a5,1
ffffffffc0201f9a:	e711                	bnez	a4,ffffffffc0201fa6 <page_remove+0x26>
    {
        page_remove_pte(pgdir, la, ptep);
    }
}
ffffffffc0201f9c:	70a2                	ld	ra,40(sp)
ffffffffc0201f9e:	7402                	ld	s0,32(sp)
ffffffffc0201fa0:	64e2                	ld	s1,24(sp)
ffffffffc0201fa2:	6145                	addi	sp,sp,48
ffffffffc0201fa4:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc0201fa6:	078a                	slli	a5,a5,0x2
ffffffffc0201fa8:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0201faa:	0000b717          	auipc	a4,0xb
ffffffffc0201fae:	50673703          	ld	a4,1286(a4) # ffffffffc020d4b0 <npage>
ffffffffc0201fb2:	06e7f363          	bgeu	a5,a4,ffffffffc0202018 <page_remove+0x98>
    return &pages[PPN(pa) - nbase];
ffffffffc0201fb6:	fff80537          	lui	a0,0xfff80
ffffffffc0201fba:	97aa                	add	a5,a5,a0
ffffffffc0201fbc:	079a                	slli	a5,a5,0x6
ffffffffc0201fbe:	0000b517          	auipc	a0,0xb
ffffffffc0201fc2:	4fa53503          	ld	a0,1274(a0) # ffffffffc020d4b8 <pages>
ffffffffc0201fc6:	953e                	add	a0,a0,a5
    page->ref -= 1;
ffffffffc0201fc8:	411c                	lw	a5,0(a0)
ffffffffc0201fca:	fff7871b          	addiw	a4,a5,-1
ffffffffc0201fce:	c118                	sw	a4,0(a0)
        if (page_ref(page) ==
ffffffffc0201fd0:	cb11                	beqz	a4,ffffffffc0201fe4 <page_remove+0x64>
        *ptep = 0;                 //(5) clear second page table entry
ffffffffc0201fd2:	00043023          	sd	zero,0(s0)
// edited are the ones currently in use by the processor.
void tlb_invalidate(pde_t *pgdir, uintptr_t la)
{
    // flush_tlb();
    // The flush_tlb flush the entire TLB, is there any better way?
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc0201fd6:	12048073          	sfence.vma	s1
}
ffffffffc0201fda:	70a2                	ld	ra,40(sp)
ffffffffc0201fdc:	7402                	ld	s0,32(sp)
ffffffffc0201fde:	64e2                	ld	s1,24(sp)
ffffffffc0201fe0:	6145                	addi	sp,sp,48
ffffffffc0201fe2:	8082                	ret
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc0201fe4:	100027f3          	csrr	a5,sstatus
ffffffffc0201fe8:	8b89                	andi	a5,a5,2
ffffffffc0201fea:	eb89                	bnez	a5,ffffffffc0201ffc <page_remove+0x7c>
        pmm_manager->free_pages(base, n);
ffffffffc0201fec:	0000b797          	auipc	a5,0xb
ffffffffc0201ff0:	4d47b783          	ld	a5,1236(a5) # ffffffffc020d4c0 <pmm_manager>
ffffffffc0201ff4:	739c                	ld	a5,32(a5)
ffffffffc0201ff6:	4585                	li	a1,1
ffffffffc0201ff8:	9782                	jalr	a5
    if (flag) {
ffffffffc0201ffa:	bfe1                	j	ffffffffc0201fd2 <page_remove+0x52>
        intr_disable();
ffffffffc0201ffc:	e42a                	sd	a0,8(sp)
ffffffffc0201ffe:	933fe0ef          	jal	ra,ffffffffc0200930 <intr_disable>
ffffffffc0202002:	0000b797          	auipc	a5,0xb
ffffffffc0202006:	4be7b783          	ld	a5,1214(a5) # ffffffffc020d4c0 <pmm_manager>
ffffffffc020200a:	739c                	ld	a5,32(a5)
ffffffffc020200c:	6522                	ld	a0,8(sp)
ffffffffc020200e:	4585                	li	a1,1
ffffffffc0202010:	9782                	jalr	a5
        intr_enable();
ffffffffc0202012:	919fe0ef          	jal	ra,ffffffffc020092a <intr_enable>
ffffffffc0202016:	bf75                	j	ffffffffc0201fd2 <page_remove+0x52>
ffffffffc0202018:	bfdff0ef          	jal	ra,ffffffffc0201c14 <pa2page.part.0>

ffffffffc020201c <page_insert>:
{
ffffffffc020201c:	7139                	addi	sp,sp,-64
ffffffffc020201e:	e852                	sd	s4,16(sp)
ffffffffc0202020:	8a32                	mv	s4,a2
ffffffffc0202022:	f822                	sd	s0,48(sp)
    pte_t *ptep = get_pte(pgdir, la, 1);
ffffffffc0202024:	4605                	li	a2,1
{
ffffffffc0202026:	842e                	mv	s0,a1
    pte_t *ptep = get_pte(pgdir, la, 1);
ffffffffc0202028:	85d2                	mv	a1,s4
{
ffffffffc020202a:	f426                	sd	s1,40(sp)
ffffffffc020202c:	fc06                	sd	ra,56(sp)
ffffffffc020202e:	f04a                	sd	s2,32(sp)
ffffffffc0202030:	ec4e                	sd	s3,24(sp)
ffffffffc0202032:	e456                	sd	s5,8(sp)
ffffffffc0202034:	84b6                	mv	s1,a3
    pte_t *ptep = get_pte(pgdir, la, 1);
ffffffffc0202036:	ccfff0ef          	jal	ra,ffffffffc0201d04 <get_pte>
    if (ptep == NULL)
ffffffffc020203a:	c961                	beqz	a0,ffffffffc020210a <page_insert+0xee>
    page->ref += 1;
ffffffffc020203c:	4014                	lw	a3,0(s0)
    if (*ptep & PTE_V)
ffffffffc020203e:	611c                	ld	a5,0(a0)
ffffffffc0202040:	89aa                	mv	s3,a0
ffffffffc0202042:	0016871b          	addiw	a4,a3,1
ffffffffc0202046:	c018                	sw	a4,0(s0)
ffffffffc0202048:	0017f713          	andi	a4,a5,1
ffffffffc020204c:	ef05                	bnez	a4,ffffffffc0202084 <page_insert+0x68>
    return page - pages + nbase;
ffffffffc020204e:	0000b717          	auipc	a4,0xb
ffffffffc0202052:	46a73703          	ld	a4,1130(a4) # ffffffffc020d4b8 <pages>
ffffffffc0202056:	8c19                	sub	s0,s0,a4
ffffffffc0202058:	000807b7          	lui	a5,0x80
ffffffffc020205c:	8419                	srai	s0,s0,0x6
ffffffffc020205e:	943e                	add	s0,s0,a5
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc0202060:	042a                	slli	s0,s0,0xa
ffffffffc0202062:	8cc1                	or	s1,s1,s0
ffffffffc0202064:	0014e493          	ori	s1,s1,1
    *ptep = pte_create(page2ppn(page), PTE_V | perm);
ffffffffc0202068:	0099b023          	sd	s1,0(s3)
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc020206c:	120a0073          	sfence.vma	s4
    return 0;
ffffffffc0202070:	4501                	li	a0,0
}
ffffffffc0202072:	70e2                	ld	ra,56(sp)
ffffffffc0202074:	7442                	ld	s0,48(sp)
ffffffffc0202076:	74a2                	ld	s1,40(sp)
ffffffffc0202078:	7902                	ld	s2,32(sp)
ffffffffc020207a:	69e2                	ld	s3,24(sp)
ffffffffc020207c:	6a42                	ld	s4,16(sp)
ffffffffc020207e:	6aa2                	ld	s5,8(sp)
ffffffffc0202080:	6121                	addi	sp,sp,64
ffffffffc0202082:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc0202084:	078a                	slli	a5,a5,0x2
ffffffffc0202086:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202088:	0000b717          	auipc	a4,0xb
ffffffffc020208c:	42873703          	ld	a4,1064(a4) # ffffffffc020d4b0 <npage>
ffffffffc0202090:	06e7ff63          	bgeu	a5,a4,ffffffffc020210e <page_insert+0xf2>
    return &pages[PPN(pa) - nbase];
ffffffffc0202094:	0000ba97          	auipc	s5,0xb
ffffffffc0202098:	424a8a93          	addi	s5,s5,1060 # ffffffffc020d4b8 <pages>
ffffffffc020209c:	000ab703          	ld	a4,0(s5)
ffffffffc02020a0:	fff80937          	lui	s2,0xfff80
ffffffffc02020a4:	993e                	add	s2,s2,a5
ffffffffc02020a6:	091a                	slli	s2,s2,0x6
ffffffffc02020a8:	993a                	add	s2,s2,a4
        if (p == page)
ffffffffc02020aa:	01240c63          	beq	s0,s2,ffffffffc02020c2 <page_insert+0xa6>
    page->ref -= 1;
ffffffffc02020ae:	00092783          	lw	a5,0(s2) # fffffffffff80000 <end+0x3fd72b14>
ffffffffc02020b2:	fff7869b          	addiw	a3,a5,-1
ffffffffc02020b6:	00d92023          	sw	a3,0(s2)
        if (page_ref(page) ==
ffffffffc02020ba:	c691                	beqz	a3,ffffffffc02020c6 <page_insert+0xaa>
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc02020bc:	120a0073          	sfence.vma	s4
}
ffffffffc02020c0:	bf59                	j	ffffffffc0202056 <page_insert+0x3a>
ffffffffc02020c2:	c014                	sw	a3,0(s0)
    return page->ref;
ffffffffc02020c4:	bf49                	j	ffffffffc0202056 <page_insert+0x3a>
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc02020c6:	100027f3          	csrr	a5,sstatus
ffffffffc02020ca:	8b89                	andi	a5,a5,2
ffffffffc02020cc:	ef91                	bnez	a5,ffffffffc02020e8 <page_insert+0xcc>
        pmm_manager->free_pages(base, n);
ffffffffc02020ce:	0000b797          	auipc	a5,0xb
ffffffffc02020d2:	3f27b783          	ld	a5,1010(a5) # ffffffffc020d4c0 <pmm_manager>
ffffffffc02020d6:	739c                	ld	a5,32(a5)
ffffffffc02020d8:	4585                	li	a1,1
ffffffffc02020da:	854a                	mv	a0,s2
ffffffffc02020dc:	9782                	jalr	a5
    return page - pages + nbase;
ffffffffc02020de:	000ab703          	ld	a4,0(s5)
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc02020e2:	120a0073          	sfence.vma	s4
ffffffffc02020e6:	bf85                	j	ffffffffc0202056 <page_insert+0x3a>
        intr_disable();
ffffffffc02020e8:	849fe0ef          	jal	ra,ffffffffc0200930 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc02020ec:	0000b797          	auipc	a5,0xb
ffffffffc02020f0:	3d47b783          	ld	a5,980(a5) # ffffffffc020d4c0 <pmm_manager>
ffffffffc02020f4:	739c                	ld	a5,32(a5)
ffffffffc02020f6:	4585                	li	a1,1
ffffffffc02020f8:	854a                	mv	a0,s2
ffffffffc02020fa:	9782                	jalr	a5
        intr_enable();
ffffffffc02020fc:	82ffe0ef          	jal	ra,ffffffffc020092a <intr_enable>
ffffffffc0202100:	000ab703          	ld	a4,0(s5)
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc0202104:	120a0073          	sfence.vma	s4
ffffffffc0202108:	b7b9                	j	ffffffffc0202056 <page_insert+0x3a>
        return -E_NO_MEM;
ffffffffc020210a:	5571                	li	a0,-4
ffffffffc020210c:	b79d                	j	ffffffffc0202072 <page_insert+0x56>
ffffffffc020210e:	b07ff0ef          	jal	ra,ffffffffc0201c14 <pa2page.part.0>

ffffffffc0202112 <pmm_init>:
    pmm_manager = &default_pmm_manager;
ffffffffc0202112:	00003797          	auipc	a5,0x3
ffffffffc0202116:	a9678793          	addi	a5,a5,-1386 # ffffffffc0204ba8 <default_pmm_manager>
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc020211a:	638c                	ld	a1,0(a5)
{
ffffffffc020211c:	7159                	addi	sp,sp,-112
ffffffffc020211e:	f85a                	sd	s6,48(sp)
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc0202120:	00003517          	auipc	a0,0x3
ffffffffc0202124:	be850513          	addi	a0,a0,-1048 # ffffffffc0204d08 <default_pmm_manager+0x160>
    pmm_manager = &default_pmm_manager;
ffffffffc0202128:	0000bb17          	auipc	s6,0xb
ffffffffc020212c:	398b0b13          	addi	s6,s6,920 # ffffffffc020d4c0 <pmm_manager>
{
ffffffffc0202130:	f486                	sd	ra,104(sp)
ffffffffc0202132:	e8ca                	sd	s2,80(sp)
ffffffffc0202134:	e4ce                	sd	s3,72(sp)
ffffffffc0202136:	f0a2                	sd	s0,96(sp)
ffffffffc0202138:	eca6                	sd	s1,88(sp)
ffffffffc020213a:	e0d2                	sd	s4,64(sp)
ffffffffc020213c:	fc56                	sd	s5,56(sp)
ffffffffc020213e:	f45e                	sd	s7,40(sp)
ffffffffc0202140:	f062                	sd	s8,32(sp)
ffffffffc0202142:	ec66                	sd	s9,24(sp)
    pmm_manager = &default_pmm_manager;
ffffffffc0202144:	00fb3023          	sd	a5,0(s6)
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc0202148:	84cfe0ef          	jal	ra,ffffffffc0200194 <cprintf>
    pmm_manager->init();
ffffffffc020214c:	000b3783          	ld	a5,0(s6)
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc0202150:	0000b997          	auipc	s3,0xb
ffffffffc0202154:	37898993          	addi	s3,s3,888 # ffffffffc020d4c8 <va_pa_offset>
    pmm_manager->init();
ffffffffc0202158:	679c                	ld	a5,8(a5)
ffffffffc020215a:	9782                	jalr	a5
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc020215c:	57f5                	li	a5,-3
ffffffffc020215e:	07fa                	slli	a5,a5,0x1e
ffffffffc0202160:	00f9b023          	sd	a5,0(s3)
    uint64_t mem_begin = get_memory_base();
ffffffffc0202164:	fb2fe0ef          	jal	ra,ffffffffc0200916 <get_memory_base>
ffffffffc0202168:	892a                	mv	s2,a0
    uint64_t mem_size  = get_memory_size();
ffffffffc020216a:	fb6fe0ef          	jal	ra,ffffffffc0200920 <get_memory_size>
    if (mem_size == 0) {
ffffffffc020216e:	200505e3          	beqz	a0,ffffffffc0202b78 <pmm_init+0xa66>
    uint64_t mem_end   = mem_begin + mem_size;
ffffffffc0202172:	84aa                	mv	s1,a0
    cprintf("physcial memory map:\n");
ffffffffc0202174:	00003517          	auipc	a0,0x3
ffffffffc0202178:	bcc50513          	addi	a0,a0,-1076 # ffffffffc0204d40 <default_pmm_manager+0x198>
ffffffffc020217c:	818fe0ef          	jal	ra,ffffffffc0200194 <cprintf>
    uint64_t mem_end   = mem_begin + mem_size;
ffffffffc0202180:	00990433          	add	s0,s2,s1
    cprintf("  memory: 0x%08lx, [0x%08lx, 0x%08lx].\n", mem_size, mem_begin,
ffffffffc0202184:	fff40693          	addi	a3,s0,-1
ffffffffc0202188:	864a                	mv	a2,s2
ffffffffc020218a:	85a6                	mv	a1,s1
ffffffffc020218c:	00003517          	auipc	a0,0x3
ffffffffc0202190:	bcc50513          	addi	a0,a0,-1076 # ffffffffc0204d58 <default_pmm_manager+0x1b0>
ffffffffc0202194:	800fe0ef          	jal	ra,ffffffffc0200194 <cprintf>
    npage = maxpa / PGSIZE;
ffffffffc0202198:	c8000737          	lui	a4,0xc8000
ffffffffc020219c:	87a2                	mv	a5,s0
ffffffffc020219e:	54876163          	bltu	a4,s0,ffffffffc02026e0 <pmm_init+0x5ce>
ffffffffc02021a2:	757d                	lui	a0,0xfffff
ffffffffc02021a4:	0000c617          	auipc	a2,0xc
ffffffffc02021a8:	34760613          	addi	a2,a2,839 # ffffffffc020e4eb <end+0xfff>
ffffffffc02021ac:	8e69                	and	a2,a2,a0
ffffffffc02021ae:	0000b497          	auipc	s1,0xb
ffffffffc02021b2:	30248493          	addi	s1,s1,770 # ffffffffc020d4b0 <npage>
ffffffffc02021b6:	00c7d513          	srli	a0,a5,0xc
    pages = (struct Page *)ROUNDUP((void *)end, PGSIZE);
ffffffffc02021ba:	0000bb97          	auipc	s7,0xb
ffffffffc02021be:	2feb8b93          	addi	s7,s7,766 # ffffffffc020d4b8 <pages>
    npage = maxpa / PGSIZE;
ffffffffc02021c2:	e088                	sd	a0,0(s1)
    pages = (struct Page *)ROUNDUP((void *)end, PGSIZE);
ffffffffc02021c4:	00cbb023          	sd	a2,0(s7)
    for (size_t i = 0; i < npage - nbase; i++)
ffffffffc02021c8:	000807b7          	lui	a5,0x80
    pages = (struct Page *)ROUNDUP((void *)end, PGSIZE);
ffffffffc02021cc:	86b2                	mv	a3,a2
    for (size_t i = 0; i < npage - nbase; i++)
ffffffffc02021ce:	02f50863          	beq	a0,a5,ffffffffc02021fe <pmm_init+0xec>
ffffffffc02021d2:	4781                	li	a5,0
ffffffffc02021d4:	4585                	li	a1,1
ffffffffc02021d6:	fff806b7          	lui	a3,0xfff80
        SetPageReserved(pages + i);
ffffffffc02021da:	00679513          	slli	a0,a5,0x6
ffffffffc02021de:	9532                	add	a0,a0,a2
ffffffffc02021e0:	00850713          	addi	a4,a0,8 # fffffffffffff008 <end+0x3fdf1b1c>
ffffffffc02021e4:	40b7302f          	amoor.d	zero,a1,(a4)
    for (size_t i = 0; i < npage - nbase; i++)
ffffffffc02021e8:	6088                	ld	a0,0(s1)
ffffffffc02021ea:	0785                	addi	a5,a5,1
        SetPageReserved(pages + i);
ffffffffc02021ec:	000bb603          	ld	a2,0(s7)
    for (size_t i = 0; i < npage - nbase; i++)
ffffffffc02021f0:	00d50733          	add	a4,a0,a3
ffffffffc02021f4:	fee7e3e3          	bltu	a5,a4,ffffffffc02021da <pmm_init+0xc8>
    uintptr_t freemem = PADDR((uintptr_t)pages + sizeof(struct Page) * (npage - nbase));
ffffffffc02021f8:	071a                	slli	a4,a4,0x6
ffffffffc02021fa:	00e606b3          	add	a3,a2,a4
ffffffffc02021fe:	c02007b7          	lui	a5,0xc0200
ffffffffc0202202:	2ef6ece3          	bltu	a3,a5,ffffffffc0202cfa <pmm_init+0xbe8>
ffffffffc0202206:	0009b583          	ld	a1,0(s3)
    mem_end = ROUNDDOWN(mem_end, PGSIZE);
ffffffffc020220a:	77fd                	lui	a5,0xfffff
ffffffffc020220c:	8c7d                	and	s0,s0,a5
    uintptr_t freemem = PADDR((uintptr_t)pages + sizeof(struct Page) * (npage - nbase));
ffffffffc020220e:	8e8d                	sub	a3,a3,a1
    if (freemem < mem_end)
ffffffffc0202210:	5086eb63          	bltu	a3,s0,ffffffffc0202726 <pmm_init+0x614>
    cprintf("vapaofset is %llu\n", va_pa_offset);
ffffffffc0202214:	00003517          	auipc	a0,0x3
ffffffffc0202218:	b6c50513          	addi	a0,a0,-1172 # ffffffffc0204d80 <default_pmm_manager+0x1d8>
ffffffffc020221c:	f79fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
}

static void check_alloc_page(void)
{
    pmm_manager->check();
ffffffffc0202220:	000b3783          	ld	a5,0(s6)
    boot_pgdir_va = (pte_t *)boot_page_table_sv39;
ffffffffc0202224:	0000b917          	auipc	s2,0xb
ffffffffc0202228:	28490913          	addi	s2,s2,644 # ffffffffc020d4a8 <boot_pgdir_va>
    pmm_manager->check();
ffffffffc020222c:	7b9c                	ld	a5,48(a5)
ffffffffc020222e:	9782                	jalr	a5
    cprintf("check_alloc_page() succeeded!\n");
ffffffffc0202230:	00003517          	auipc	a0,0x3
ffffffffc0202234:	b6850513          	addi	a0,a0,-1176 # ffffffffc0204d98 <default_pmm_manager+0x1f0>
ffffffffc0202238:	f5dfd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    boot_pgdir_va = (pte_t *)boot_page_table_sv39;
ffffffffc020223c:	00006697          	auipc	a3,0x6
ffffffffc0202240:	dc468693          	addi	a3,a3,-572 # ffffffffc0208000 <boot_page_table_sv39>
ffffffffc0202244:	00d93023          	sd	a3,0(s2)
    boot_pgdir_pa = PADDR(boot_pgdir_va);
ffffffffc0202248:	c02007b7          	lui	a5,0xc0200
ffffffffc020224c:	28f6ebe3          	bltu	a3,a5,ffffffffc0202ce2 <pmm_init+0xbd0>
ffffffffc0202250:	0009b783          	ld	a5,0(s3)
ffffffffc0202254:	8e9d                	sub	a3,a3,a5
ffffffffc0202256:	0000b797          	auipc	a5,0xb
ffffffffc020225a:	24d7b523          	sd	a3,586(a5) # ffffffffc020d4a0 <boot_pgdir_pa>
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc020225e:	100027f3          	csrr	a5,sstatus
ffffffffc0202262:	8b89                	andi	a5,a5,2
ffffffffc0202264:	4a079763          	bnez	a5,ffffffffc0202712 <pmm_init+0x600>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202268:	000b3783          	ld	a5,0(s6)
ffffffffc020226c:	779c                	ld	a5,40(a5)
ffffffffc020226e:	9782                	jalr	a5
ffffffffc0202270:	842a                	mv	s0,a0
    // so npage is always larger than KMEMSIZE / PGSIZE
    size_t nr_free_store;

    nr_free_store = nr_free_pages();

    assert(npage <= KERNTOP / PGSIZE);
ffffffffc0202272:	6098                	ld	a4,0(s1)
ffffffffc0202274:	c80007b7          	lui	a5,0xc8000
ffffffffc0202278:	83b1                	srli	a5,a5,0xc
ffffffffc020227a:	66e7e363          	bltu	a5,a4,ffffffffc02028e0 <pmm_init+0x7ce>
    assert(boot_pgdir_va != NULL && (uint32_t)PGOFF(boot_pgdir_va) == 0);
ffffffffc020227e:	00093503          	ld	a0,0(s2)
ffffffffc0202282:	62050f63          	beqz	a0,ffffffffc02028c0 <pmm_init+0x7ae>
ffffffffc0202286:	03451793          	slli	a5,a0,0x34
ffffffffc020228a:	62079b63          	bnez	a5,ffffffffc02028c0 <pmm_init+0x7ae>
    assert(get_page(boot_pgdir_va, 0x0, NULL) == NULL);
ffffffffc020228e:	4601                	li	a2,0
ffffffffc0202290:	4581                	li	a1,0
ffffffffc0202292:	c9bff0ef          	jal	ra,ffffffffc0201f2c <get_page>
ffffffffc0202296:	60051563          	bnez	a0,ffffffffc02028a0 <pmm_init+0x78e>
ffffffffc020229a:	100027f3          	csrr	a5,sstatus
ffffffffc020229e:	8b89                	andi	a5,a5,2
ffffffffc02022a0:	44079e63          	bnez	a5,ffffffffc02026fc <pmm_init+0x5ea>
        page = pmm_manager->alloc_pages(n);
ffffffffc02022a4:	000b3783          	ld	a5,0(s6)
ffffffffc02022a8:	4505                	li	a0,1
ffffffffc02022aa:	6f9c                	ld	a5,24(a5)
ffffffffc02022ac:	9782                	jalr	a5
ffffffffc02022ae:	8a2a                	mv	s4,a0

    struct Page *p1, *p2;
    p1 = alloc_page();
    assert(page_insert(boot_pgdir_va, p1, 0x0, 0) == 0);
ffffffffc02022b0:	00093503          	ld	a0,0(s2)
ffffffffc02022b4:	4681                	li	a3,0
ffffffffc02022b6:	4601                	li	a2,0
ffffffffc02022b8:	85d2                	mv	a1,s4
ffffffffc02022ba:	d63ff0ef          	jal	ra,ffffffffc020201c <page_insert>
ffffffffc02022be:	26051ae3          	bnez	a0,ffffffffc0202d32 <pmm_init+0xc20>

    pte_t *ptep;
    assert((ptep = get_pte(boot_pgdir_va, 0x0, 0)) != NULL);
ffffffffc02022c2:	00093503          	ld	a0,0(s2)
ffffffffc02022c6:	4601                	li	a2,0
ffffffffc02022c8:	4581                	li	a1,0
ffffffffc02022ca:	a3bff0ef          	jal	ra,ffffffffc0201d04 <get_pte>
ffffffffc02022ce:	240502e3          	beqz	a0,ffffffffc0202d12 <pmm_init+0xc00>
    assert(pte2page(*ptep) == p1);
ffffffffc02022d2:	611c                	ld	a5,0(a0)
    if (!(pte & PTE_V))
ffffffffc02022d4:	0017f713          	andi	a4,a5,1
ffffffffc02022d8:	5a070263          	beqz	a4,ffffffffc020287c <pmm_init+0x76a>
    if (PPN(pa) >= npage)
ffffffffc02022dc:	6098                	ld	a4,0(s1)
    return pa2page(PTE_ADDR(pte));
ffffffffc02022de:	078a                	slli	a5,a5,0x2
ffffffffc02022e0:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02022e2:	58e7fb63          	bgeu	a5,a4,ffffffffc0202878 <pmm_init+0x766>
    return &pages[PPN(pa) - nbase];
ffffffffc02022e6:	000bb683          	ld	a3,0(s7)
ffffffffc02022ea:	fff80637          	lui	a2,0xfff80
ffffffffc02022ee:	97b2                	add	a5,a5,a2
ffffffffc02022f0:	079a                	slli	a5,a5,0x6
ffffffffc02022f2:	97b6                	add	a5,a5,a3
ffffffffc02022f4:	14fa17e3          	bne	s4,a5,ffffffffc0202c42 <pmm_init+0xb30>
    assert(page_ref(p1) == 1);
ffffffffc02022f8:	000a2683          	lw	a3,0(s4) # 80000 <kern_entry-0xffffffffc0180000>
ffffffffc02022fc:	4785                	li	a5,1
ffffffffc02022fe:	12f692e3          	bne	a3,a5,ffffffffc0202c22 <pmm_init+0xb10>

    ptep = (pte_t *)KADDR(PDE_ADDR(boot_pgdir_va[0]));
ffffffffc0202302:	00093503          	ld	a0,0(s2)
ffffffffc0202306:	77fd                	lui	a5,0xfffff
ffffffffc0202308:	6114                	ld	a3,0(a0)
ffffffffc020230a:	068a                	slli	a3,a3,0x2
ffffffffc020230c:	8efd                	and	a3,a3,a5
ffffffffc020230e:	00c6d613          	srli	a2,a3,0xc
ffffffffc0202312:	0ee67ce3          	bgeu	a2,a4,ffffffffc0202c0a <pmm_init+0xaf8>
ffffffffc0202316:	0009bc03          	ld	s8,0(s3)
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc020231a:	96e2                	add	a3,a3,s8
ffffffffc020231c:	0006ba83          	ld	s5,0(a3)
ffffffffc0202320:	0a8a                	slli	s5,s5,0x2
ffffffffc0202322:	00fafab3          	and	s5,s5,a5
ffffffffc0202326:	00cad793          	srli	a5,s5,0xc
ffffffffc020232a:	0ce7f3e3          	bgeu	a5,a4,ffffffffc0202bf0 <pmm_init+0xade>
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc020232e:	4601                	li	a2,0
ffffffffc0202330:	6585                	lui	a1,0x1
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc0202332:	9ae2                	add	s5,s5,s8
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc0202334:	9d1ff0ef          	jal	ra,ffffffffc0201d04 <get_pte>
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc0202338:	0aa1                	addi	s5,s5,8
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc020233a:	55551363          	bne	a0,s5,ffffffffc0202880 <pmm_init+0x76e>
ffffffffc020233e:	100027f3          	csrr	a5,sstatus
ffffffffc0202342:	8b89                	andi	a5,a5,2
ffffffffc0202344:	3a079163          	bnez	a5,ffffffffc02026e6 <pmm_init+0x5d4>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202348:	000b3783          	ld	a5,0(s6)
ffffffffc020234c:	4505                	li	a0,1
ffffffffc020234e:	6f9c                	ld	a5,24(a5)
ffffffffc0202350:	9782                	jalr	a5
ffffffffc0202352:	8c2a                	mv	s8,a0

    p2 = alloc_page();
    assert(page_insert(boot_pgdir_va, p2, PGSIZE, PTE_U | PTE_W) == 0);
ffffffffc0202354:	00093503          	ld	a0,0(s2)
ffffffffc0202358:	46d1                	li	a3,20
ffffffffc020235a:	6605                	lui	a2,0x1
ffffffffc020235c:	85e2                	mv	a1,s8
ffffffffc020235e:	cbfff0ef          	jal	ra,ffffffffc020201c <page_insert>
ffffffffc0202362:	060517e3          	bnez	a0,ffffffffc0202bd0 <pmm_init+0xabe>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0202366:	00093503          	ld	a0,0(s2)
ffffffffc020236a:	4601                	li	a2,0
ffffffffc020236c:	6585                	lui	a1,0x1
ffffffffc020236e:	997ff0ef          	jal	ra,ffffffffc0201d04 <get_pte>
ffffffffc0202372:	02050fe3          	beqz	a0,ffffffffc0202bb0 <pmm_init+0xa9e>
    assert(*ptep & PTE_U);
ffffffffc0202376:	611c                	ld	a5,0(a0)
ffffffffc0202378:	0107f713          	andi	a4,a5,16
ffffffffc020237c:	7c070e63          	beqz	a4,ffffffffc0202b58 <pmm_init+0xa46>
    assert(*ptep & PTE_W);
ffffffffc0202380:	8b91                	andi	a5,a5,4
ffffffffc0202382:	7a078b63          	beqz	a5,ffffffffc0202b38 <pmm_init+0xa26>
    assert(boot_pgdir_va[0] & PTE_U);
ffffffffc0202386:	00093503          	ld	a0,0(s2)
ffffffffc020238a:	611c                	ld	a5,0(a0)
ffffffffc020238c:	8bc1                	andi	a5,a5,16
ffffffffc020238e:	78078563          	beqz	a5,ffffffffc0202b18 <pmm_init+0xa06>
    assert(page_ref(p2) == 1);
ffffffffc0202392:	000c2703          	lw	a4,0(s8) # ff0000 <kern_entry-0xffffffffbf210000>
ffffffffc0202396:	4785                	li	a5,1
ffffffffc0202398:	76f71063          	bne	a4,a5,ffffffffc0202af8 <pmm_init+0x9e6>

    assert(page_insert(boot_pgdir_va, p1, PGSIZE, 0) == 0);
ffffffffc020239c:	4681                	li	a3,0
ffffffffc020239e:	6605                	lui	a2,0x1
ffffffffc02023a0:	85d2                	mv	a1,s4
ffffffffc02023a2:	c7bff0ef          	jal	ra,ffffffffc020201c <page_insert>
ffffffffc02023a6:	72051963          	bnez	a0,ffffffffc0202ad8 <pmm_init+0x9c6>
    assert(page_ref(p1) == 2);
ffffffffc02023aa:	000a2703          	lw	a4,0(s4)
ffffffffc02023ae:	4789                	li	a5,2
ffffffffc02023b0:	70f71463          	bne	a4,a5,ffffffffc0202ab8 <pmm_init+0x9a6>
    assert(page_ref(p2) == 0);
ffffffffc02023b4:	000c2783          	lw	a5,0(s8)
ffffffffc02023b8:	6e079063          	bnez	a5,ffffffffc0202a98 <pmm_init+0x986>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc02023bc:	00093503          	ld	a0,0(s2)
ffffffffc02023c0:	4601                	li	a2,0
ffffffffc02023c2:	6585                	lui	a1,0x1
ffffffffc02023c4:	941ff0ef          	jal	ra,ffffffffc0201d04 <get_pte>
ffffffffc02023c8:	6a050863          	beqz	a0,ffffffffc0202a78 <pmm_init+0x966>
    assert(pte2page(*ptep) == p1);
ffffffffc02023cc:	6118                	ld	a4,0(a0)
    if (!(pte & PTE_V))
ffffffffc02023ce:	00177793          	andi	a5,a4,1
ffffffffc02023d2:	4a078563          	beqz	a5,ffffffffc020287c <pmm_init+0x76a>
    if (PPN(pa) >= npage)
ffffffffc02023d6:	6094                	ld	a3,0(s1)
    return pa2page(PTE_ADDR(pte));
ffffffffc02023d8:	00271793          	slli	a5,a4,0x2
ffffffffc02023dc:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02023de:	48d7fd63          	bgeu	a5,a3,ffffffffc0202878 <pmm_init+0x766>
    return &pages[PPN(pa) - nbase];
ffffffffc02023e2:	000bb683          	ld	a3,0(s7)
ffffffffc02023e6:	fff80ab7          	lui	s5,0xfff80
ffffffffc02023ea:	97d6                	add	a5,a5,s5
ffffffffc02023ec:	079a                	slli	a5,a5,0x6
ffffffffc02023ee:	97b6                	add	a5,a5,a3
ffffffffc02023f0:	66fa1463          	bne	s4,a5,ffffffffc0202a58 <pmm_init+0x946>
    assert((*ptep & PTE_U) == 0);
ffffffffc02023f4:	8b41                	andi	a4,a4,16
ffffffffc02023f6:	64071163          	bnez	a4,ffffffffc0202a38 <pmm_init+0x926>

    page_remove(boot_pgdir_va, 0x0);
ffffffffc02023fa:	00093503          	ld	a0,0(s2)
ffffffffc02023fe:	4581                	li	a1,0
ffffffffc0202400:	b81ff0ef          	jal	ra,ffffffffc0201f80 <page_remove>
    assert(page_ref(p1) == 1);
ffffffffc0202404:	000a2c83          	lw	s9,0(s4)
ffffffffc0202408:	4785                	li	a5,1
ffffffffc020240a:	60fc9763          	bne	s9,a5,ffffffffc0202a18 <pmm_init+0x906>
    assert(page_ref(p2) == 0);
ffffffffc020240e:	000c2783          	lw	a5,0(s8)
ffffffffc0202412:	5e079363          	bnez	a5,ffffffffc02029f8 <pmm_init+0x8e6>

    page_remove(boot_pgdir_va, PGSIZE);
ffffffffc0202416:	00093503          	ld	a0,0(s2)
ffffffffc020241a:	6585                	lui	a1,0x1
ffffffffc020241c:	b65ff0ef          	jal	ra,ffffffffc0201f80 <page_remove>
    assert(page_ref(p1) == 0);
ffffffffc0202420:	000a2783          	lw	a5,0(s4)
ffffffffc0202424:	52079a63          	bnez	a5,ffffffffc0202958 <pmm_init+0x846>
    assert(page_ref(p2) == 0);
ffffffffc0202428:	000c2783          	lw	a5,0(s8)
ffffffffc020242c:	50079663          	bnez	a5,ffffffffc0202938 <pmm_init+0x826>

    assert(page_ref(pde2page(boot_pgdir_va[0])) == 1);
ffffffffc0202430:	00093a03          	ld	s4,0(s2)
    if (PPN(pa) >= npage)
ffffffffc0202434:	608c                	ld	a1,0(s1)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202436:	000a3683          	ld	a3,0(s4)
ffffffffc020243a:	068a                	slli	a3,a3,0x2
ffffffffc020243c:	82b1                	srli	a3,a3,0xc
    if (PPN(pa) >= npage)
ffffffffc020243e:	42b6fd63          	bgeu	a3,a1,ffffffffc0202878 <pmm_init+0x766>
    return &pages[PPN(pa) - nbase];
ffffffffc0202442:	000bb503          	ld	a0,0(s7)
ffffffffc0202446:	96d6                	add	a3,a3,s5
ffffffffc0202448:	069a                	slli	a3,a3,0x6
    return page->ref;
ffffffffc020244a:	00d507b3          	add	a5,a0,a3
ffffffffc020244e:	439c                	lw	a5,0(a5)
ffffffffc0202450:	4d979463          	bne	a5,s9,ffffffffc0202918 <pmm_init+0x806>
    return page - pages + nbase;
ffffffffc0202454:	8699                	srai	a3,a3,0x6
ffffffffc0202456:	00080637          	lui	a2,0x80
ffffffffc020245a:	96b2                	add	a3,a3,a2
    return KADDR(page2pa(page));
ffffffffc020245c:	00c69713          	slli	a4,a3,0xc
ffffffffc0202460:	8331                	srli	a4,a4,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0202462:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0202464:	48b77e63          	bgeu	a4,a1,ffffffffc0202900 <pmm_init+0x7ee>

    pde_t *pd1 = boot_pgdir_va, *pd0 = page2kva(pde2page(boot_pgdir_va[0]));
    free_page(pde2page(pd0[0]));
ffffffffc0202468:	0009b703          	ld	a4,0(s3)
ffffffffc020246c:	96ba                	add	a3,a3,a4
    return pa2page(PDE_ADDR(pde));
ffffffffc020246e:	629c                	ld	a5,0(a3)
ffffffffc0202470:	078a                	slli	a5,a5,0x2
ffffffffc0202472:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202474:	40b7f263          	bgeu	a5,a1,ffffffffc0202878 <pmm_init+0x766>
    return &pages[PPN(pa) - nbase];
ffffffffc0202478:	8f91                	sub	a5,a5,a2
ffffffffc020247a:	079a                	slli	a5,a5,0x6
ffffffffc020247c:	953e                	add	a0,a0,a5
ffffffffc020247e:	100027f3          	csrr	a5,sstatus
ffffffffc0202482:	8b89                	andi	a5,a5,2
ffffffffc0202484:	30079963          	bnez	a5,ffffffffc0202796 <pmm_init+0x684>
        pmm_manager->free_pages(base, n);
ffffffffc0202488:	000b3783          	ld	a5,0(s6)
ffffffffc020248c:	4585                	li	a1,1
ffffffffc020248e:	739c                	ld	a5,32(a5)
ffffffffc0202490:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0202492:	000a3783          	ld	a5,0(s4)
    if (PPN(pa) >= npage)
ffffffffc0202496:	6098                	ld	a4,0(s1)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202498:	078a                	slli	a5,a5,0x2
ffffffffc020249a:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc020249c:	3ce7fe63          	bgeu	a5,a4,ffffffffc0202878 <pmm_init+0x766>
    return &pages[PPN(pa) - nbase];
ffffffffc02024a0:	000bb503          	ld	a0,0(s7)
ffffffffc02024a4:	fff80737          	lui	a4,0xfff80
ffffffffc02024a8:	97ba                	add	a5,a5,a4
ffffffffc02024aa:	079a                	slli	a5,a5,0x6
ffffffffc02024ac:	953e                	add	a0,a0,a5
ffffffffc02024ae:	100027f3          	csrr	a5,sstatus
ffffffffc02024b2:	8b89                	andi	a5,a5,2
ffffffffc02024b4:	2c079563          	bnez	a5,ffffffffc020277e <pmm_init+0x66c>
ffffffffc02024b8:	000b3783          	ld	a5,0(s6)
ffffffffc02024bc:	4585                	li	a1,1
ffffffffc02024be:	739c                	ld	a5,32(a5)
ffffffffc02024c0:	9782                	jalr	a5
    free_page(pde2page(pd1[0]));
    boot_pgdir_va[0] = 0;
ffffffffc02024c2:	00093783          	ld	a5,0(s2)
ffffffffc02024c6:	0007b023          	sd	zero,0(a5) # fffffffffffff000 <end+0x3fdf1b14>
    asm volatile("sfence.vma");
ffffffffc02024ca:	12000073          	sfence.vma
ffffffffc02024ce:	100027f3          	csrr	a5,sstatus
ffffffffc02024d2:	8b89                	andi	a5,a5,2
ffffffffc02024d4:	28079b63          	bnez	a5,ffffffffc020276a <pmm_init+0x658>
        ret = pmm_manager->nr_free_pages();
ffffffffc02024d8:	000b3783          	ld	a5,0(s6)
ffffffffc02024dc:	779c                	ld	a5,40(a5)
ffffffffc02024de:	9782                	jalr	a5
ffffffffc02024e0:	8a2a                	mv	s4,a0
    flush_tlb();

    assert(nr_free_store == nr_free_pages());
ffffffffc02024e2:	4b441b63          	bne	s0,s4,ffffffffc0202998 <pmm_init+0x886>

    cprintf("check_pgdir() succeeded!\n");
ffffffffc02024e6:	00003517          	auipc	a0,0x3
ffffffffc02024ea:	bda50513          	addi	a0,a0,-1062 # ffffffffc02050c0 <default_pmm_manager+0x518>
ffffffffc02024ee:	ca7fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc02024f2:	100027f3          	csrr	a5,sstatus
ffffffffc02024f6:	8b89                	andi	a5,a5,2
ffffffffc02024f8:	24079f63          	bnez	a5,ffffffffc0202756 <pmm_init+0x644>
        ret = pmm_manager->nr_free_pages();
ffffffffc02024fc:	000b3783          	ld	a5,0(s6)
ffffffffc0202500:	779c                	ld	a5,40(a5)
ffffffffc0202502:	9782                	jalr	a5
ffffffffc0202504:	8c2a                	mv	s8,a0
    pte_t *ptep;
    int i;

    nr_free_store = nr_free_pages();

    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc0202506:	6098                	ld	a4,0(s1)
ffffffffc0202508:	c0200437          	lui	s0,0xc0200
    {
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
        assert(PTE_ADDR(*ptep) == i);
ffffffffc020250c:	7afd                	lui	s5,0xfffff
    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc020250e:	00c71793          	slli	a5,a4,0xc
ffffffffc0202512:	6a05                	lui	s4,0x1
ffffffffc0202514:	02f47c63          	bgeu	s0,a5,ffffffffc020254c <pmm_init+0x43a>
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
ffffffffc0202518:	00c45793          	srli	a5,s0,0xc
ffffffffc020251c:	00093503          	ld	a0,0(s2)
ffffffffc0202520:	2ee7ff63          	bgeu	a5,a4,ffffffffc020281e <pmm_init+0x70c>
ffffffffc0202524:	0009b583          	ld	a1,0(s3)
ffffffffc0202528:	4601                	li	a2,0
ffffffffc020252a:	95a2                	add	a1,a1,s0
ffffffffc020252c:	fd8ff0ef          	jal	ra,ffffffffc0201d04 <get_pte>
ffffffffc0202530:	32050463          	beqz	a0,ffffffffc0202858 <pmm_init+0x746>
        assert(PTE_ADDR(*ptep) == i);
ffffffffc0202534:	611c                	ld	a5,0(a0)
ffffffffc0202536:	078a                	slli	a5,a5,0x2
ffffffffc0202538:	0157f7b3          	and	a5,a5,s5
ffffffffc020253c:	2e879e63          	bne	a5,s0,ffffffffc0202838 <pmm_init+0x726>
    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc0202540:	6098                	ld	a4,0(s1)
ffffffffc0202542:	9452                	add	s0,s0,s4
ffffffffc0202544:	00c71793          	slli	a5,a4,0xc
ffffffffc0202548:	fcf468e3          	bltu	s0,a5,ffffffffc0202518 <pmm_init+0x406>
    }

    assert(boot_pgdir_va[0] == 0);
ffffffffc020254c:	00093783          	ld	a5,0(s2)
ffffffffc0202550:	639c                	ld	a5,0(a5)
ffffffffc0202552:	42079363          	bnez	a5,ffffffffc0202978 <pmm_init+0x866>
ffffffffc0202556:	100027f3          	csrr	a5,sstatus
ffffffffc020255a:	8b89                	andi	a5,a5,2
ffffffffc020255c:	24079963          	bnez	a5,ffffffffc02027ae <pmm_init+0x69c>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202560:	000b3783          	ld	a5,0(s6)
ffffffffc0202564:	4505                	li	a0,1
ffffffffc0202566:	6f9c                	ld	a5,24(a5)
ffffffffc0202568:	9782                	jalr	a5
ffffffffc020256a:	8a2a                	mv	s4,a0

    struct Page *p;
    p = alloc_page();
    assert(page_insert(boot_pgdir_va, p, 0x100, PTE_W | PTE_R) == 0);
ffffffffc020256c:	00093503          	ld	a0,0(s2)
ffffffffc0202570:	4699                	li	a3,6
ffffffffc0202572:	10000613          	li	a2,256
ffffffffc0202576:	85d2                	mv	a1,s4
ffffffffc0202578:	aa5ff0ef          	jal	ra,ffffffffc020201c <page_insert>
ffffffffc020257c:	44051e63          	bnez	a0,ffffffffc02029d8 <pmm_init+0x8c6>
    assert(page_ref(p) == 1);
ffffffffc0202580:	000a2703          	lw	a4,0(s4) # 1000 <kern_entry-0xffffffffc01ff000>
ffffffffc0202584:	4785                	li	a5,1
ffffffffc0202586:	42f71963          	bne	a4,a5,ffffffffc02029b8 <pmm_init+0x8a6>
    assert(page_insert(boot_pgdir_va, p, 0x100 + PGSIZE, PTE_W | PTE_R) == 0);
ffffffffc020258a:	00093503          	ld	a0,0(s2)
ffffffffc020258e:	6405                	lui	s0,0x1
ffffffffc0202590:	4699                	li	a3,6
ffffffffc0202592:	10040613          	addi	a2,s0,256 # 1100 <kern_entry-0xffffffffc01fef00>
ffffffffc0202596:	85d2                	mv	a1,s4
ffffffffc0202598:	a85ff0ef          	jal	ra,ffffffffc020201c <page_insert>
ffffffffc020259c:	72051363          	bnez	a0,ffffffffc0202cc2 <pmm_init+0xbb0>
    assert(page_ref(p) == 2);
ffffffffc02025a0:	000a2703          	lw	a4,0(s4)
ffffffffc02025a4:	4789                	li	a5,2
ffffffffc02025a6:	6ef71e63          	bne	a4,a5,ffffffffc0202ca2 <pmm_init+0xb90>

    const char *str = "ucore: Hello world!!";
    strcpy((void *)0x100, str);
ffffffffc02025aa:	00003597          	auipc	a1,0x3
ffffffffc02025ae:	c5e58593          	addi	a1,a1,-930 # ffffffffc0205208 <default_pmm_manager+0x660>
ffffffffc02025b2:	10000513          	li	a0,256
ffffffffc02025b6:	009010ef          	jal	ra,ffffffffc0203dbe <strcpy>
    assert(strcmp((void *)0x100, (void *)(0x100 + PGSIZE)) == 0);
ffffffffc02025ba:	10040593          	addi	a1,s0,256
ffffffffc02025be:	10000513          	li	a0,256
ffffffffc02025c2:	00f010ef          	jal	ra,ffffffffc0203dd0 <strcmp>
ffffffffc02025c6:	6a051e63          	bnez	a0,ffffffffc0202c82 <pmm_init+0xb70>
    return page - pages + nbase;
ffffffffc02025ca:	000bb683          	ld	a3,0(s7)
ffffffffc02025ce:	00080737          	lui	a4,0x80
    return KADDR(page2pa(page));
ffffffffc02025d2:	547d                	li	s0,-1
    return page - pages + nbase;
ffffffffc02025d4:	40da06b3          	sub	a3,s4,a3
ffffffffc02025d8:	8699                	srai	a3,a3,0x6
    return KADDR(page2pa(page));
ffffffffc02025da:	609c                	ld	a5,0(s1)
    return page - pages + nbase;
ffffffffc02025dc:	96ba                	add	a3,a3,a4
    return KADDR(page2pa(page));
ffffffffc02025de:	8031                	srli	s0,s0,0xc
ffffffffc02025e0:	0086f733          	and	a4,a3,s0
    return page2ppn(page) << PGSHIFT;
ffffffffc02025e4:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc02025e6:	30f77d63          	bgeu	a4,a5,ffffffffc0202900 <pmm_init+0x7ee>

    *(char *)(page2kva(p) + 0x100) = '\0';
ffffffffc02025ea:	0009b783          	ld	a5,0(s3)
    assert(strlen((const char *)0x100) == 0);
ffffffffc02025ee:	10000513          	li	a0,256
    *(char *)(page2kva(p) + 0x100) = '\0';
ffffffffc02025f2:	96be                	add	a3,a3,a5
ffffffffc02025f4:	10068023          	sb	zero,256(a3)
    assert(strlen((const char *)0x100) == 0);
ffffffffc02025f8:	790010ef          	jal	ra,ffffffffc0203d88 <strlen>
ffffffffc02025fc:	66051363          	bnez	a0,ffffffffc0202c62 <pmm_init+0xb50>

    pde_t *pd1 = boot_pgdir_va, *pd0 = page2kva(pde2page(boot_pgdir_va[0]));
ffffffffc0202600:	00093a83          	ld	s5,0(s2)
    if (PPN(pa) >= npage)
ffffffffc0202604:	609c                	ld	a5,0(s1)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202606:	000ab683          	ld	a3,0(s5) # fffffffffffff000 <end+0x3fdf1b14>
ffffffffc020260a:	068a                	slli	a3,a3,0x2
ffffffffc020260c:	82b1                	srli	a3,a3,0xc
    if (PPN(pa) >= npage)
ffffffffc020260e:	26f6f563          	bgeu	a3,a5,ffffffffc0202878 <pmm_init+0x766>
    return KADDR(page2pa(page));
ffffffffc0202612:	8c75                	and	s0,s0,a3
    return page2ppn(page) << PGSHIFT;
ffffffffc0202614:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0202616:	2ef47563          	bgeu	s0,a5,ffffffffc0202900 <pmm_init+0x7ee>
ffffffffc020261a:	0009b403          	ld	s0,0(s3)
ffffffffc020261e:	9436                	add	s0,s0,a3
ffffffffc0202620:	100027f3          	csrr	a5,sstatus
ffffffffc0202624:	8b89                	andi	a5,a5,2
ffffffffc0202626:	1e079163          	bnez	a5,ffffffffc0202808 <pmm_init+0x6f6>
        pmm_manager->free_pages(base, n);
ffffffffc020262a:	000b3783          	ld	a5,0(s6)
ffffffffc020262e:	4585                	li	a1,1
ffffffffc0202630:	8552                	mv	a0,s4
ffffffffc0202632:	739c                	ld	a5,32(a5)
ffffffffc0202634:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0202636:	601c                	ld	a5,0(s0)
    if (PPN(pa) >= npage)
ffffffffc0202638:	6098                	ld	a4,0(s1)
    return pa2page(PDE_ADDR(pde));
ffffffffc020263a:	078a                	slli	a5,a5,0x2
ffffffffc020263c:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc020263e:	22e7fd63          	bgeu	a5,a4,ffffffffc0202878 <pmm_init+0x766>
    return &pages[PPN(pa) - nbase];
ffffffffc0202642:	000bb503          	ld	a0,0(s7)
ffffffffc0202646:	fff80737          	lui	a4,0xfff80
ffffffffc020264a:	97ba                	add	a5,a5,a4
ffffffffc020264c:	079a                	slli	a5,a5,0x6
ffffffffc020264e:	953e                	add	a0,a0,a5
ffffffffc0202650:	100027f3          	csrr	a5,sstatus
ffffffffc0202654:	8b89                	andi	a5,a5,2
ffffffffc0202656:	18079d63          	bnez	a5,ffffffffc02027f0 <pmm_init+0x6de>
ffffffffc020265a:	000b3783          	ld	a5,0(s6)
ffffffffc020265e:	4585                	li	a1,1
ffffffffc0202660:	739c                	ld	a5,32(a5)
ffffffffc0202662:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0202664:	000ab783          	ld	a5,0(s5)
    if (PPN(pa) >= npage)
ffffffffc0202668:	6098                	ld	a4,0(s1)
    return pa2page(PDE_ADDR(pde));
ffffffffc020266a:	078a                	slli	a5,a5,0x2
ffffffffc020266c:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc020266e:	20e7f563          	bgeu	a5,a4,ffffffffc0202878 <pmm_init+0x766>
    return &pages[PPN(pa) - nbase];
ffffffffc0202672:	000bb503          	ld	a0,0(s7)
ffffffffc0202676:	fff80737          	lui	a4,0xfff80
ffffffffc020267a:	97ba                	add	a5,a5,a4
ffffffffc020267c:	079a                	slli	a5,a5,0x6
ffffffffc020267e:	953e                	add	a0,a0,a5
ffffffffc0202680:	100027f3          	csrr	a5,sstatus
ffffffffc0202684:	8b89                	andi	a5,a5,2
ffffffffc0202686:	14079963          	bnez	a5,ffffffffc02027d8 <pmm_init+0x6c6>
ffffffffc020268a:	000b3783          	ld	a5,0(s6)
ffffffffc020268e:	4585                	li	a1,1
ffffffffc0202690:	739c                	ld	a5,32(a5)
ffffffffc0202692:	9782                	jalr	a5
    free_page(p);
    free_page(pde2page(pd0[0]));
    free_page(pde2page(pd1[0]));
    boot_pgdir_va[0] = 0;
ffffffffc0202694:	00093783          	ld	a5,0(s2)
ffffffffc0202698:	0007b023          	sd	zero,0(a5)
    asm volatile("sfence.vma");
ffffffffc020269c:	12000073          	sfence.vma
ffffffffc02026a0:	100027f3          	csrr	a5,sstatus
ffffffffc02026a4:	8b89                	andi	a5,a5,2
ffffffffc02026a6:	10079f63          	bnez	a5,ffffffffc02027c4 <pmm_init+0x6b2>
        ret = pmm_manager->nr_free_pages();
ffffffffc02026aa:	000b3783          	ld	a5,0(s6)
ffffffffc02026ae:	779c                	ld	a5,40(a5)
ffffffffc02026b0:	9782                	jalr	a5
ffffffffc02026b2:	842a                	mv	s0,a0
    flush_tlb();

    assert(nr_free_store == nr_free_pages());
ffffffffc02026b4:	4c8c1e63          	bne	s8,s0,ffffffffc0202b90 <pmm_init+0xa7e>

    cprintf("check_boot_pgdir() succeeded!\n");
ffffffffc02026b8:	00003517          	auipc	a0,0x3
ffffffffc02026bc:	bc850513          	addi	a0,a0,-1080 # ffffffffc0205280 <default_pmm_manager+0x6d8>
ffffffffc02026c0:	ad5fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
}
ffffffffc02026c4:	7406                	ld	s0,96(sp)
ffffffffc02026c6:	70a6                	ld	ra,104(sp)
ffffffffc02026c8:	64e6                	ld	s1,88(sp)
ffffffffc02026ca:	6946                	ld	s2,80(sp)
ffffffffc02026cc:	69a6                	ld	s3,72(sp)
ffffffffc02026ce:	6a06                	ld	s4,64(sp)
ffffffffc02026d0:	7ae2                	ld	s5,56(sp)
ffffffffc02026d2:	7b42                	ld	s6,48(sp)
ffffffffc02026d4:	7ba2                	ld	s7,40(sp)
ffffffffc02026d6:	7c02                	ld	s8,32(sp)
ffffffffc02026d8:	6ce2                	ld	s9,24(sp)
ffffffffc02026da:	6165                	addi	sp,sp,112
    kmalloc_init();
ffffffffc02026dc:	b72ff06f          	j	ffffffffc0201a4e <kmalloc_init>
    npage = maxpa / PGSIZE;
ffffffffc02026e0:	c80007b7          	lui	a5,0xc8000
ffffffffc02026e4:	bc7d                	j	ffffffffc02021a2 <pmm_init+0x90>
        intr_disable();
ffffffffc02026e6:	a4afe0ef          	jal	ra,ffffffffc0200930 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc02026ea:	000b3783          	ld	a5,0(s6)
ffffffffc02026ee:	4505                	li	a0,1
ffffffffc02026f0:	6f9c                	ld	a5,24(a5)
ffffffffc02026f2:	9782                	jalr	a5
ffffffffc02026f4:	8c2a                	mv	s8,a0
        intr_enable();
ffffffffc02026f6:	a34fe0ef          	jal	ra,ffffffffc020092a <intr_enable>
ffffffffc02026fa:	b9a9                	j	ffffffffc0202354 <pmm_init+0x242>
        intr_disable();
ffffffffc02026fc:	a34fe0ef          	jal	ra,ffffffffc0200930 <intr_disable>
ffffffffc0202700:	000b3783          	ld	a5,0(s6)
ffffffffc0202704:	4505                	li	a0,1
ffffffffc0202706:	6f9c                	ld	a5,24(a5)
ffffffffc0202708:	9782                	jalr	a5
ffffffffc020270a:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc020270c:	a1efe0ef          	jal	ra,ffffffffc020092a <intr_enable>
ffffffffc0202710:	b645                	j	ffffffffc02022b0 <pmm_init+0x19e>
        intr_disable();
ffffffffc0202712:	a1efe0ef          	jal	ra,ffffffffc0200930 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202716:	000b3783          	ld	a5,0(s6)
ffffffffc020271a:	779c                	ld	a5,40(a5)
ffffffffc020271c:	9782                	jalr	a5
ffffffffc020271e:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0202720:	a0afe0ef          	jal	ra,ffffffffc020092a <intr_enable>
ffffffffc0202724:	b6b9                	j	ffffffffc0202272 <pmm_init+0x160>
    mem_begin = ROUNDUP(freemem, PGSIZE);
ffffffffc0202726:	6705                	lui	a4,0x1
ffffffffc0202728:	177d                	addi	a4,a4,-1
ffffffffc020272a:	96ba                	add	a3,a3,a4
ffffffffc020272c:	8ff5                	and	a5,a5,a3
    if (PPN(pa) >= npage)
ffffffffc020272e:	00c7d713          	srli	a4,a5,0xc
ffffffffc0202732:	14a77363          	bgeu	a4,a0,ffffffffc0202878 <pmm_init+0x766>
    pmm_manager->init_memmap(base, n);
ffffffffc0202736:	000b3683          	ld	a3,0(s6)
    return &pages[PPN(pa) - nbase];
ffffffffc020273a:	fff80537          	lui	a0,0xfff80
ffffffffc020273e:	972a                	add	a4,a4,a0
ffffffffc0202740:	6a94                	ld	a3,16(a3)
        init_memmap(pa2page(mem_begin), (mem_end - mem_begin) / PGSIZE);
ffffffffc0202742:	8c1d                	sub	s0,s0,a5
ffffffffc0202744:	00671513          	slli	a0,a4,0x6
    pmm_manager->init_memmap(base, n);
ffffffffc0202748:	00c45593          	srli	a1,s0,0xc
ffffffffc020274c:	9532                	add	a0,a0,a2
ffffffffc020274e:	9682                	jalr	a3
    cprintf("vapaofset is %llu\n", va_pa_offset);
ffffffffc0202750:	0009b583          	ld	a1,0(s3)
}
ffffffffc0202754:	b4c1                	j	ffffffffc0202214 <pmm_init+0x102>
        intr_disable();
ffffffffc0202756:	9dafe0ef          	jal	ra,ffffffffc0200930 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc020275a:	000b3783          	ld	a5,0(s6)
ffffffffc020275e:	779c                	ld	a5,40(a5)
ffffffffc0202760:	9782                	jalr	a5
ffffffffc0202762:	8c2a                	mv	s8,a0
        intr_enable();
ffffffffc0202764:	9c6fe0ef          	jal	ra,ffffffffc020092a <intr_enable>
ffffffffc0202768:	bb79                	j	ffffffffc0202506 <pmm_init+0x3f4>
        intr_disable();
ffffffffc020276a:	9c6fe0ef          	jal	ra,ffffffffc0200930 <intr_disable>
ffffffffc020276e:	000b3783          	ld	a5,0(s6)
ffffffffc0202772:	779c                	ld	a5,40(a5)
ffffffffc0202774:	9782                	jalr	a5
ffffffffc0202776:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc0202778:	9b2fe0ef          	jal	ra,ffffffffc020092a <intr_enable>
ffffffffc020277c:	b39d                	j	ffffffffc02024e2 <pmm_init+0x3d0>
ffffffffc020277e:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0202780:	9b0fe0ef          	jal	ra,ffffffffc0200930 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202784:	000b3783          	ld	a5,0(s6)
ffffffffc0202788:	6522                	ld	a0,8(sp)
ffffffffc020278a:	4585                	li	a1,1
ffffffffc020278c:	739c                	ld	a5,32(a5)
ffffffffc020278e:	9782                	jalr	a5
        intr_enable();
ffffffffc0202790:	99afe0ef          	jal	ra,ffffffffc020092a <intr_enable>
ffffffffc0202794:	b33d                	j	ffffffffc02024c2 <pmm_init+0x3b0>
ffffffffc0202796:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0202798:	998fe0ef          	jal	ra,ffffffffc0200930 <intr_disable>
ffffffffc020279c:	000b3783          	ld	a5,0(s6)
ffffffffc02027a0:	6522                	ld	a0,8(sp)
ffffffffc02027a2:	4585                	li	a1,1
ffffffffc02027a4:	739c                	ld	a5,32(a5)
ffffffffc02027a6:	9782                	jalr	a5
        intr_enable();
ffffffffc02027a8:	982fe0ef          	jal	ra,ffffffffc020092a <intr_enable>
ffffffffc02027ac:	b1dd                	j	ffffffffc0202492 <pmm_init+0x380>
        intr_disable();
ffffffffc02027ae:	982fe0ef          	jal	ra,ffffffffc0200930 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc02027b2:	000b3783          	ld	a5,0(s6)
ffffffffc02027b6:	4505                	li	a0,1
ffffffffc02027b8:	6f9c                	ld	a5,24(a5)
ffffffffc02027ba:	9782                	jalr	a5
ffffffffc02027bc:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc02027be:	96cfe0ef          	jal	ra,ffffffffc020092a <intr_enable>
ffffffffc02027c2:	b36d                	j	ffffffffc020256c <pmm_init+0x45a>
        intr_disable();
ffffffffc02027c4:	96cfe0ef          	jal	ra,ffffffffc0200930 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc02027c8:	000b3783          	ld	a5,0(s6)
ffffffffc02027cc:	779c                	ld	a5,40(a5)
ffffffffc02027ce:	9782                	jalr	a5
ffffffffc02027d0:	842a                	mv	s0,a0
        intr_enable();
ffffffffc02027d2:	958fe0ef          	jal	ra,ffffffffc020092a <intr_enable>
ffffffffc02027d6:	bdf9                	j	ffffffffc02026b4 <pmm_init+0x5a2>
ffffffffc02027d8:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc02027da:	956fe0ef          	jal	ra,ffffffffc0200930 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc02027de:	000b3783          	ld	a5,0(s6)
ffffffffc02027e2:	6522                	ld	a0,8(sp)
ffffffffc02027e4:	4585                	li	a1,1
ffffffffc02027e6:	739c                	ld	a5,32(a5)
ffffffffc02027e8:	9782                	jalr	a5
        intr_enable();
ffffffffc02027ea:	940fe0ef          	jal	ra,ffffffffc020092a <intr_enable>
ffffffffc02027ee:	b55d                	j	ffffffffc0202694 <pmm_init+0x582>
ffffffffc02027f0:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc02027f2:	93efe0ef          	jal	ra,ffffffffc0200930 <intr_disable>
ffffffffc02027f6:	000b3783          	ld	a5,0(s6)
ffffffffc02027fa:	6522                	ld	a0,8(sp)
ffffffffc02027fc:	4585                	li	a1,1
ffffffffc02027fe:	739c                	ld	a5,32(a5)
ffffffffc0202800:	9782                	jalr	a5
        intr_enable();
ffffffffc0202802:	928fe0ef          	jal	ra,ffffffffc020092a <intr_enable>
ffffffffc0202806:	bdb9                	j	ffffffffc0202664 <pmm_init+0x552>
        intr_disable();
ffffffffc0202808:	928fe0ef          	jal	ra,ffffffffc0200930 <intr_disable>
ffffffffc020280c:	000b3783          	ld	a5,0(s6)
ffffffffc0202810:	4585                	li	a1,1
ffffffffc0202812:	8552                	mv	a0,s4
ffffffffc0202814:	739c                	ld	a5,32(a5)
ffffffffc0202816:	9782                	jalr	a5
        intr_enable();
ffffffffc0202818:	912fe0ef          	jal	ra,ffffffffc020092a <intr_enable>
ffffffffc020281c:	bd29                	j	ffffffffc0202636 <pmm_init+0x524>
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
ffffffffc020281e:	86a2                	mv	a3,s0
ffffffffc0202820:	00002617          	auipc	a2,0x2
ffffffffc0202824:	3c060613          	addi	a2,a2,960 # ffffffffc0204be0 <default_pmm_manager+0x38>
ffffffffc0202828:	1a400593          	li	a1,420
ffffffffc020282c:	00002517          	auipc	a0,0x2
ffffffffc0202830:	4cc50513          	addi	a0,a0,1228 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202834:	c27fd0ef          	jal	ra,ffffffffc020045a <__panic>
        assert(PTE_ADDR(*ptep) == i);
ffffffffc0202838:	00003697          	auipc	a3,0x3
ffffffffc020283c:	8e868693          	addi	a3,a3,-1816 # ffffffffc0205120 <default_pmm_manager+0x578>
ffffffffc0202840:	00002617          	auipc	a2,0x2
ffffffffc0202844:	fb860613          	addi	a2,a2,-72 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202848:	1a500593          	li	a1,421
ffffffffc020284c:	00002517          	auipc	a0,0x2
ffffffffc0202850:	4ac50513          	addi	a0,a0,1196 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202854:	c07fd0ef          	jal	ra,ffffffffc020045a <__panic>
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
ffffffffc0202858:	00003697          	auipc	a3,0x3
ffffffffc020285c:	88868693          	addi	a3,a3,-1912 # ffffffffc02050e0 <default_pmm_manager+0x538>
ffffffffc0202860:	00002617          	auipc	a2,0x2
ffffffffc0202864:	f9860613          	addi	a2,a2,-104 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202868:	1a400593          	li	a1,420
ffffffffc020286c:	00002517          	auipc	a0,0x2
ffffffffc0202870:	48c50513          	addi	a0,a0,1164 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202874:	be7fd0ef          	jal	ra,ffffffffc020045a <__panic>
ffffffffc0202878:	b9cff0ef          	jal	ra,ffffffffc0201c14 <pa2page.part.0>
ffffffffc020287c:	bb4ff0ef          	jal	ra,ffffffffc0201c30 <pte2page.part.0>
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc0202880:	00002697          	auipc	a3,0x2
ffffffffc0202884:	65868693          	addi	a3,a3,1624 # ffffffffc0204ed8 <default_pmm_manager+0x330>
ffffffffc0202888:	00002617          	auipc	a2,0x2
ffffffffc020288c:	f7060613          	addi	a2,a2,-144 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202890:	17400593          	li	a1,372
ffffffffc0202894:	00002517          	auipc	a0,0x2
ffffffffc0202898:	46450513          	addi	a0,a0,1124 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc020289c:	bbffd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(get_page(boot_pgdir_va, 0x0, NULL) == NULL);
ffffffffc02028a0:	00002697          	auipc	a3,0x2
ffffffffc02028a4:	57868693          	addi	a3,a3,1400 # ffffffffc0204e18 <default_pmm_manager+0x270>
ffffffffc02028a8:	00002617          	auipc	a2,0x2
ffffffffc02028ac:	f5060613          	addi	a2,a2,-176 # ffffffffc02047f8 <commands+0x718>
ffffffffc02028b0:	16700593          	li	a1,359
ffffffffc02028b4:	00002517          	auipc	a0,0x2
ffffffffc02028b8:	44450513          	addi	a0,a0,1092 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc02028bc:	b9ffd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(boot_pgdir_va != NULL && (uint32_t)PGOFF(boot_pgdir_va) == 0);
ffffffffc02028c0:	00002697          	auipc	a3,0x2
ffffffffc02028c4:	51868693          	addi	a3,a3,1304 # ffffffffc0204dd8 <default_pmm_manager+0x230>
ffffffffc02028c8:	00002617          	auipc	a2,0x2
ffffffffc02028cc:	f3060613          	addi	a2,a2,-208 # ffffffffc02047f8 <commands+0x718>
ffffffffc02028d0:	16600593          	li	a1,358
ffffffffc02028d4:	00002517          	auipc	a0,0x2
ffffffffc02028d8:	42450513          	addi	a0,a0,1060 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc02028dc:	b7ffd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(npage <= KERNTOP / PGSIZE);
ffffffffc02028e0:	00002697          	auipc	a3,0x2
ffffffffc02028e4:	4d868693          	addi	a3,a3,1240 # ffffffffc0204db8 <default_pmm_manager+0x210>
ffffffffc02028e8:	00002617          	auipc	a2,0x2
ffffffffc02028ec:	f1060613          	addi	a2,a2,-240 # ffffffffc02047f8 <commands+0x718>
ffffffffc02028f0:	16500593          	li	a1,357
ffffffffc02028f4:	00002517          	auipc	a0,0x2
ffffffffc02028f8:	40450513          	addi	a0,a0,1028 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc02028fc:	b5ffd0ef          	jal	ra,ffffffffc020045a <__panic>
    return KADDR(page2pa(page));
ffffffffc0202900:	00002617          	auipc	a2,0x2
ffffffffc0202904:	2e060613          	addi	a2,a2,736 # ffffffffc0204be0 <default_pmm_manager+0x38>
ffffffffc0202908:	07700593          	li	a1,119
ffffffffc020290c:	00002517          	auipc	a0,0x2
ffffffffc0202910:	2fc50513          	addi	a0,a0,764 # ffffffffc0204c08 <default_pmm_manager+0x60>
ffffffffc0202914:	b47fd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(page_ref(pde2page(boot_pgdir_va[0])) == 1);
ffffffffc0202918:	00002697          	auipc	a3,0x2
ffffffffc020291c:	75068693          	addi	a3,a3,1872 # ffffffffc0205068 <default_pmm_manager+0x4c0>
ffffffffc0202920:	00002617          	auipc	a2,0x2
ffffffffc0202924:	ed860613          	addi	a2,a2,-296 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202928:	18d00593          	li	a1,397
ffffffffc020292c:	00002517          	auipc	a0,0x2
ffffffffc0202930:	3cc50513          	addi	a0,a0,972 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202934:	b27fd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(page_ref(p2) == 0);
ffffffffc0202938:	00002697          	auipc	a3,0x2
ffffffffc020293c:	6e868693          	addi	a3,a3,1768 # ffffffffc0205020 <default_pmm_manager+0x478>
ffffffffc0202940:	00002617          	auipc	a2,0x2
ffffffffc0202944:	eb860613          	addi	a2,a2,-328 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202948:	18b00593          	li	a1,395
ffffffffc020294c:	00002517          	auipc	a0,0x2
ffffffffc0202950:	3ac50513          	addi	a0,a0,940 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202954:	b07fd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(page_ref(p1) == 0);
ffffffffc0202958:	00002697          	auipc	a3,0x2
ffffffffc020295c:	6f868693          	addi	a3,a3,1784 # ffffffffc0205050 <default_pmm_manager+0x4a8>
ffffffffc0202960:	00002617          	auipc	a2,0x2
ffffffffc0202964:	e9860613          	addi	a2,a2,-360 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202968:	18a00593          	li	a1,394
ffffffffc020296c:	00002517          	auipc	a0,0x2
ffffffffc0202970:	38c50513          	addi	a0,a0,908 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202974:	ae7fd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(boot_pgdir_va[0] == 0);
ffffffffc0202978:	00002697          	auipc	a3,0x2
ffffffffc020297c:	7c068693          	addi	a3,a3,1984 # ffffffffc0205138 <default_pmm_manager+0x590>
ffffffffc0202980:	00002617          	auipc	a2,0x2
ffffffffc0202984:	e7860613          	addi	a2,a2,-392 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202988:	1a800593          	li	a1,424
ffffffffc020298c:	00002517          	auipc	a0,0x2
ffffffffc0202990:	36c50513          	addi	a0,a0,876 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202994:	ac7fd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(nr_free_store == nr_free_pages());
ffffffffc0202998:	00002697          	auipc	a3,0x2
ffffffffc020299c:	70068693          	addi	a3,a3,1792 # ffffffffc0205098 <default_pmm_manager+0x4f0>
ffffffffc02029a0:	00002617          	auipc	a2,0x2
ffffffffc02029a4:	e5860613          	addi	a2,a2,-424 # ffffffffc02047f8 <commands+0x718>
ffffffffc02029a8:	19500593          	li	a1,405
ffffffffc02029ac:	00002517          	auipc	a0,0x2
ffffffffc02029b0:	34c50513          	addi	a0,a0,844 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc02029b4:	aa7fd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(page_ref(p) == 1);
ffffffffc02029b8:	00002697          	auipc	a3,0x2
ffffffffc02029bc:	7d868693          	addi	a3,a3,2008 # ffffffffc0205190 <default_pmm_manager+0x5e8>
ffffffffc02029c0:	00002617          	auipc	a2,0x2
ffffffffc02029c4:	e3860613          	addi	a2,a2,-456 # ffffffffc02047f8 <commands+0x718>
ffffffffc02029c8:	1ad00593          	li	a1,429
ffffffffc02029cc:	00002517          	auipc	a0,0x2
ffffffffc02029d0:	32c50513          	addi	a0,a0,812 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc02029d4:	a87fd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(page_insert(boot_pgdir_va, p, 0x100, PTE_W | PTE_R) == 0);
ffffffffc02029d8:	00002697          	auipc	a3,0x2
ffffffffc02029dc:	77868693          	addi	a3,a3,1912 # ffffffffc0205150 <default_pmm_manager+0x5a8>
ffffffffc02029e0:	00002617          	auipc	a2,0x2
ffffffffc02029e4:	e1860613          	addi	a2,a2,-488 # ffffffffc02047f8 <commands+0x718>
ffffffffc02029e8:	1ac00593          	li	a1,428
ffffffffc02029ec:	00002517          	auipc	a0,0x2
ffffffffc02029f0:	30c50513          	addi	a0,a0,780 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc02029f4:	a67fd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(page_ref(p2) == 0);
ffffffffc02029f8:	00002697          	auipc	a3,0x2
ffffffffc02029fc:	62868693          	addi	a3,a3,1576 # ffffffffc0205020 <default_pmm_manager+0x478>
ffffffffc0202a00:	00002617          	auipc	a2,0x2
ffffffffc0202a04:	df860613          	addi	a2,a2,-520 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202a08:	18700593          	li	a1,391
ffffffffc0202a0c:	00002517          	auipc	a0,0x2
ffffffffc0202a10:	2ec50513          	addi	a0,a0,748 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202a14:	a47fd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(page_ref(p1) == 1);
ffffffffc0202a18:	00002697          	auipc	a3,0x2
ffffffffc0202a1c:	4a868693          	addi	a3,a3,1192 # ffffffffc0204ec0 <default_pmm_manager+0x318>
ffffffffc0202a20:	00002617          	auipc	a2,0x2
ffffffffc0202a24:	dd860613          	addi	a2,a2,-552 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202a28:	18600593          	li	a1,390
ffffffffc0202a2c:	00002517          	auipc	a0,0x2
ffffffffc0202a30:	2cc50513          	addi	a0,a0,716 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202a34:	a27fd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert((*ptep & PTE_U) == 0);
ffffffffc0202a38:	00002697          	auipc	a3,0x2
ffffffffc0202a3c:	60068693          	addi	a3,a3,1536 # ffffffffc0205038 <default_pmm_manager+0x490>
ffffffffc0202a40:	00002617          	auipc	a2,0x2
ffffffffc0202a44:	db860613          	addi	a2,a2,-584 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202a48:	18300593          	li	a1,387
ffffffffc0202a4c:	00002517          	auipc	a0,0x2
ffffffffc0202a50:	2ac50513          	addi	a0,a0,684 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202a54:	a07fd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(pte2page(*ptep) == p1);
ffffffffc0202a58:	00002697          	auipc	a3,0x2
ffffffffc0202a5c:	45068693          	addi	a3,a3,1104 # ffffffffc0204ea8 <default_pmm_manager+0x300>
ffffffffc0202a60:	00002617          	auipc	a2,0x2
ffffffffc0202a64:	d9860613          	addi	a2,a2,-616 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202a68:	18200593          	li	a1,386
ffffffffc0202a6c:	00002517          	auipc	a0,0x2
ffffffffc0202a70:	28c50513          	addi	a0,a0,652 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202a74:	9e7fd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0202a78:	00002697          	auipc	a3,0x2
ffffffffc0202a7c:	4d068693          	addi	a3,a3,1232 # ffffffffc0204f48 <default_pmm_manager+0x3a0>
ffffffffc0202a80:	00002617          	auipc	a2,0x2
ffffffffc0202a84:	d7860613          	addi	a2,a2,-648 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202a88:	18100593          	li	a1,385
ffffffffc0202a8c:	00002517          	auipc	a0,0x2
ffffffffc0202a90:	26c50513          	addi	a0,a0,620 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202a94:	9c7fd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(page_ref(p2) == 0);
ffffffffc0202a98:	00002697          	auipc	a3,0x2
ffffffffc0202a9c:	58868693          	addi	a3,a3,1416 # ffffffffc0205020 <default_pmm_manager+0x478>
ffffffffc0202aa0:	00002617          	auipc	a2,0x2
ffffffffc0202aa4:	d5860613          	addi	a2,a2,-680 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202aa8:	18000593          	li	a1,384
ffffffffc0202aac:	00002517          	auipc	a0,0x2
ffffffffc0202ab0:	24c50513          	addi	a0,a0,588 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202ab4:	9a7fd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(page_ref(p1) == 2);
ffffffffc0202ab8:	00002697          	auipc	a3,0x2
ffffffffc0202abc:	55068693          	addi	a3,a3,1360 # ffffffffc0205008 <default_pmm_manager+0x460>
ffffffffc0202ac0:	00002617          	auipc	a2,0x2
ffffffffc0202ac4:	d3860613          	addi	a2,a2,-712 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202ac8:	17f00593          	li	a1,383
ffffffffc0202acc:	00002517          	auipc	a0,0x2
ffffffffc0202ad0:	22c50513          	addi	a0,a0,556 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202ad4:	987fd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(page_insert(boot_pgdir_va, p1, PGSIZE, 0) == 0);
ffffffffc0202ad8:	00002697          	auipc	a3,0x2
ffffffffc0202adc:	50068693          	addi	a3,a3,1280 # ffffffffc0204fd8 <default_pmm_manager+0x430>
ffffffffc0202ae0:	00002617          	auipc	a2,0x2
ffffffffc0202ae4:	d1860613          	addi	a2,a2,-744 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202ae8:	17e00593          	li	a1,382
ffffffffc0202aec:	00002517          	auipc	a0,0x2
ffffffffc0202af0:	20c50513          	addi	a0,a0,524 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202af4:	967fd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(page_ref(p2) == 1);
ffffffffc0202af8:	00002697          	auipc	a3,0x2
ffffffffc0202afc:	4c868693          	addi	a3,a3,1224 # ffffffffc0204fc0 <default_pmm_manager+0x418>
ffffffffc0202b00:	00002617          	auipc	a2,0x2
ffffffffc0202b04:	cf860613          	addi	a2,a2,-776 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202b08:	17c00593          	li	a1,380
ffffffffc0202b0c:	00002517          	auipc	a0,0x2
ffffffffc0202b10:	1ec50513          	addi	a0,a0,492 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202b14:	947fd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(boot_pgdir_va[0] & PTE_U);
ffffffffc0202b18:	00002697          	auipc	a3,0x2
ffffffffc0202b1c:	48868693          	addi	a3,a3,1160 # ffffffffc0204fa0 <default_pmm_manager+0x3f8>
ffffffffc0202b20:	00002617          	auipc	a2,0x2
ffffffffc0202b24:	cd860613          	addi	a2,a2,-808 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202b28:	17b00593          	li	a1,379
ffffffffc0202b2c:	00002517          	auipc	a0,0x2
ffffffffc0202b30:	1cc50513          	addi	a0,a0,460 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202b34:	927fd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(*ptep & PTE_W);
ffffffffc0202b38:	00002697          	auipc	a3,0x2
ffffffffc0202b3c:	45868693          	addi	a3,a3,1112 # ffffffffc0204f90 <default_pmm_manager+0x3e8>
ffffffffc0202b40:	00002617          	auipc	a2,0x2
ffffffffc0202b44:	cb860613          	addi	a2,a2,-840 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202b48:	17a00593          	li	a1,378
ffffffffc0202b4c:	00002517          	auipc	a0,0x2
ffffffffc0202b50:	1ac50513          	addi	a0,a0,428 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202b54:	907fd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(*ptep & PTE_U);
ffffffffc0202b58:	00002697          	auipc	a3,0x2
ffffffffc0202b5c:	42868693          	addi	a3,a3,1064 # ffffffffc0204f80 <default_pmm_manager+0x3d8>
ffffffffc0202b60:	00002617          	auipc	a2,0x2
ffffffffc0202b64:	c9860613          	addi	a2,a2,-872 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202b68:	17900593          	li	a1,377
ffffffffc0202b6c:	00002517          	auipc	a0,0x2
ffffffffc0202b70:	18c50513          	addi	a0,a0,396 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202b74:	8e7fd0ef          	jal	ra,ffffffffc020045a <__panic>
        panic("DTB memory info not available");
ffffffffc0202b78:	00002617          	auipc	a2,0x2
ffffffffc0202b7c:	1a860613          	addi	a2,a2,424 # ffffffffc0204d20 <default_pmm_manager+0x178>
ffffffffc0202b80:	06400593          	li	a1,100
ffffffffc0202b84:	00002517          	auipc	a0,0x2
ffffffffc0202b88:	17450513          	addi	a0,a0,372 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202b8c:	8cffd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(nr_free_store == nr_free_pages());
ffffffffc0202b90:	00002697          	auipc	a3,0x2
ffffffffc0202b94:	50868693          	addi	a3,a3,1288 # ffffffffc0205098 <default_pmm_manager+0x4f0>
ffffffffc0202b98:	00002617          	auipc	a2,0x2
ffffffffc0202b9c:	c6060613          	addi	a2,a2,-928 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202ba0:	1bf00593          	li	a1,447
ffffffffc0202ba4:	00002517          	auipc	a0,0x2
ffffffffc0202ba8:	15450513          	addi	a0,a0,340 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202bac:	8affd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0202bb0:	00002697          	auipc	a3,0x2
ffffffffc0202bb4:	39868693          	addi	a3,a3,920 # ffffffffc0204f48 <default_pmm_manager+0x3a0>
ffffffffc0202bb8:	00002617          	auipc	a2,0x2
ffffffffc0202bbc:	c4060613          	addi	a2,a2,-960 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202bc0:	17800593          	li	a1,376
ffffffffc0202bc4:	00002517          	auipc	a0,0x2
ffffffffc0202bc8:	13450513          	addi	a0,a0,308 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202bcc:	88ffd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(page_insert(boot_pgdir_va, p2, PGSIZE, PTE_U | PTE_W) == 0);
ffffffffc0202bd0:	00002697          	auipc	a3,0x2
ffffffffc0202bd4:	33868693          	addi	a3,a3,824 # ffffffffc0204f08 <default_pmm_manager+0x360>
ffffffffc0202bd8:	00002617          	auipc	a2,0x2
ffffffffc0202bdc:	c2060613          	addi	a2,a2,-992 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202be0:	17700593          	li	a1,375
ffffffffc0202be4:	00002517          	auipc	a0,0x2
ffffffffc0202be8:	11450513          	addi	a0,a0,276 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202bec:	86ffd0ef          	jal	ra,ffffffffc020045a <__panic>
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc0202bf0:	86d6                	mv	a3,s5
ffffffffc0202bf2:	00002617          	auipc	a2,0x2
ffffffffc0202bf6:	fee60613          	addi	a2,a2,-18 # ffffffffc0204be0 <default_pmm_manager+0x38>
ffffffffc0202bfa:	17300593          	li	a1,371
ffffffffc0202bfe:	00002517          	auipc	a0,0x2
ffffffffc0202c02:	0fa50513          	addi	a0,a0,250 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202c06:	855fd0ef          	jal	ra,ffffffffc020045a <__panic>
    ptep = (pte_t *)KADDR(PDE_ADDR(boot_pgdir_va[0]));
ffffffffc0202c0a:	00002617          	auipc	a2,0x2
ffffffffc0202c0e:	fd660613          	addi	a2,a2,-42 # ffffffffc0204be0 <default_pmm_manager+0x38>
ffffffffc0202c12:	17200593          	li	a1,370
ffffffffc0202c16:	00002517          	auipc	a0,0x2
ffffffffc0202c1a:	0e250513          	addi	a0,a0,226 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202c1e:	83dfd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(page_ref(p1) == 1);
ffffffffc0202c22:	00002697          	auipc	a3,0x2
ffffffffc0202c26:	29e68693          	addi	a3,a3,670 # ffffffffc0204ec0 <default_pmm_manager+0x318>
ffffffffc0202c2a:	00002617          	auipc	a2,0x2
ffffffffc0202c2e:	bce60613          	addi	a2,a2,-1074 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202c32:	17000593          	li	a1,368
ffffffffc0202c36:	00002517          	auipc	a0,0x2
ffffffffc0202c3a:	0c250513          	addi	a0,a0,194 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202c3e:	81dfd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(pte2page(*ptep) == p1);
ffffffffc0202c42:	00002697          	auipc	a3,0x2
ffffffffc0202c46:	26668693          	addi	a3,a3,614 # ffffffffc0204ea8 <default_pmm_manager+0x300>
ffffffffc0202c4a:	00002617          	auipc	a2,0x2
ffffffffc0202c4e:	bae60613          	addi	a2,a2,-1106 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202c52:	16f00593          	li	a1,367
ffffffffc0202c56:	00002517          	auipc	a0,0x2
ffffffffc0202c5a:	0a250513          	addi	a0,a0,162 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202c5e:	ffcfd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(strlen((const char *)0x100) == 0);
ffffffffc0202c62:	00002697          	auipc	a3,0x2
ffffffffc0202c66:	5f668693          	addi	a3,a3,1526 # ffffffffc0205258 <default_pmm_manager+0x6b0>
ffffffffc0202c6a:	00002617          	auipc	a2,0x2
ffffffffc0202c6e:	b8e60613          	addi	a2,a2,-1138 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202c72:	1b600593          	li	a1,438
ffffffffc0202c76:	00002517          	auipc	a0,0x2
ffffffffc0202c7a:	08250513          	addi	a0,a0,130 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202c7e:	fdcfd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(strcmp((void *)0x100, (void *)(0x100 + PGSIZE)) == 0);
ffffffffc0202c82:	00002697          	auipc	a3,0x2
ffffffffc0202c86:	59e68693          	addi	a3,a3,1438 # ffffffffc0205220 <default_pmm_manager+0x678>
ffffffffc0202c8a:	00002617          	auipc	a2,0x2
ffffffffc0202c8e:	b6e60613          	addi	a2,a2,-1170 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202c92:	1b300593          	li	a1,435
ffffffffc0202c96:	00002517          	auipc	a0,0x2
ffffffffc0202c9a:	06250513          	addi	a0,a0,98 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202c9e:	fbcfd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(page_ref(p) == 2);
ffffffffc0202ca2:	00002697          	auipc	a3,0x2
ffffffffc0202ca6:	54e68693          	addi	a3,a3,1358 # ffffffffc02051f0 <default_pmm_manager+0x648>
ffffffffc0202caa:	00002617          	auipc	a2,0x2
ffffffffc0202cae:	b4e60613          	addi	a2,a2,-1202 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202cb2:	1af00593          	li	a1,431
ffffffffc0202cb6:	00002517          	auipc	a0,0x2
ffffffffc0202cba:	04250513          	addi	a0,a0,66 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202cbe:	f9cfd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(page_insert(boot_pgdir_va, p, 0x100 + PGSIZE, PTE_W | PTE_R) == 0);
ffffffffc0202cc2:	00002697          	auipc	a3,0x2
ffffffffc0202cc6:	4e668693          	addi	a3,a3,1254 # ffffffffc02051a8 <default_pmm_manager+0x600>
ffffffffc0202cca:	00002617          	auipc	a2,0x2
ffffffffc0202cce:	b2e60613          	addi	a2,a2,-1234 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202cd2:	1ae00593          	li	a1,430
ffffffffc0202cd6:	00002517          	auipc	a0,0x2
ffffffffc0202cda:	02250513          	addi	a0,a0,34 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202cde:	f7cfd0ef          	jal	ra,ffffffffc020045a <__panic>
    boot_pgdir_pa = PADDR(boot_pgdir_va);
ffffffffc0202ce2:	00002617          	auipc	a2,0x2
ffffffffc0202ce6:	fa660613          	addi	a2,a2,-90 # ffffffffc0204c88 <default_pmm_manager+0xe0>
ffffffffc0202cea:	0cb00593          	li	a1,203
ffffffffc0202cee:	00002517          	auipc	a0,0x2
ffffffffc0202cf2:	00a50513          	addi	a0,a0,10 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202cf6:	f64fd0ef          	jal	ra,ffffffffc020045a <__panic>
    uintptr_t freemem = PADDR((uintptr_t)pages + sizeof(struct Page) * (npage - nbase));
ffffffffc0202cfa:	00002617          	auipc	a2,0x2
ffffffffc0202cfe:	f8e60613          	addi	a2,a2,-114 # ffffffffc0204c88 <default_pmm_manager+0xe0>
ffffffffc0202d02:	08000593          	li	a1,128
ffffffffc0202d06:	00002517          	auipc	a0,0x2
ffffffffc0202d0a:	ff250513          	addi	a0,a0,-14 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202d0e:	f4cfd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert((ptep = get_pte(boot_pgdir_va, 0x0, 0)) != NULL);
ffffffffc0202d12:	00002697          	auipc	a3,0x2
ffffffffc0202d16:	16668693          	addi	a3,a3,358 # ffffffffc0204e78 <default_pmm_manager+0x2d0>
ffffffffc0202d1a:	00002617          	auipc	a2,0x2
ffffffffc0202d1e:	ade60613          	addi	a2,a2,-1314 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202d22:	16e00593          	li	a1,366
ffffffffc0202d26:	00002517          	auipc	a0,0x2
ffffffffc0202d2a:	fd250513          	addi	a0,a0,-46 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202d2e:	f2cfd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(page_insert(boot_pgdir_va, p1, 0x0, 0) == 0);
ffffffffc0202d32:	00002697          	auipc	a3,0x2
ffffffffc0202d36:	11668693          	addi	a3,a3,278 # ffffffffc0204e48 <default_pmm_manager+0x2a0>
ffffffffc0202d3a:	00002617          	auipc	a2,0x2
ffffffffc0202d3e:	abe60613          	addi	a2,a2,-1346 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202d42:	16b00593          	li	a1,363
ffffffffc0202d46:	00002517          	auipc	a0,0x2
ffffffffc0202d4a:	fb250513          	addi	a0,a0,-78 # ffffffffc0204cf8 <default_pmm_manager+0x150>
ffffffffc0202d4e:	f0cfd0ef          	jal	ra,ffffffffc020045a <__panic>

ffffffffc0202d52 <check_vma_overlap.part.0>:
    return vma;
}

// check_vma_overlap - check if vma1 overlaps vma2 ?
static inline void
check_vma_overlap(struct vma_struct *prev, struct vma_struct *next)
ffffffffc0202d52:	1141                	addi	sp,sp,-16
{
    assert(prev->vm_start < prev->vm_end);
    assert(prev->vm_end <= next->vm_start);
    assert(next->vm_start < next->vm_end);
ffffffffc0202d54:	00002697          	auipc	a3,0x2
ffffffffc0202d58:	54c68693          	addi	a3,a3,1356 # ffffffffc02052a0 <default_pmm_manager+0x6f8>
ffffffffc0202d5c:	00002617          	auipc	a2,0x2
ffffffffc0202d60:	a9c60613          	addi	a2,a2,-1380 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202d64:	08800593          	li	a1,136
ffffffffc0202d68:	00002517          	auipc	a0,0x2
ffffffffc0202d6c:	55850513          	addi	a0,a0,1368 # ffffffffc02052c0 <default_pmm_manager+0x718>
check_vma_overlap(struct vma_struct *prev, struct vma_struct *next)
ffffffffc0202d70:	e406                	sd	ra,8(sp)
    assert(next->vm_start < next->vm_end);
ffffffffc0202d72:	ee8fd0ef          	jal	ra,ffffffffc020045a <__panic>

ffffffffc0202d76 <find_vma>:
{
ffffffffc0202d76:	86aa                	mv	a3,a0
    if (mm != NULL)
ffffffffc0202d78:	c505                	beqz	a0,ffffffffc0202da0 <find_vma+0x2a>
        vma = mm->mmap_cache;
ffffffffc0202d7a:	6908                	ld	a0,16(a0)
        if (!(vma != NULL && vma->vm_start <= addr && vma->vm_end > addr))
ffffffffc0202d7c:	c501                	beqz	a0,ffffffffc0202d84 <find_vma+0xe>
ffffffffc0202d7e:	651c                	ld	a5,8(a0)
ffffffffc0202d80:	02f5f263          	bgeu	a1,a5,ffffffffc0202da4 <find_vma+0x2e>
    return listelm->next;
ffffffffc0202d84:	669c                	ld	a5,8(a3)
            while ((le = list_next(le)) != list)
ffffffffc0202d86:	00f68d63          	beq	a3,a5,ffffffffc0202da0 <find_vma+0x2a>
                if (vma->vm_start <= addr && addr < vma->vm_end)
ffffffffc0202d8a:	fe87b703          	ld	a4,-24(a5) # ffffffffc7ffffe8 <end+0x7df2afc>
ffffffffc0202d8e:	00e5e663          	bltu	a1,a4,ffffffffc0202d9a <find_vma+0x24>
ffffffffc0202d92:	ff07b703          	ld	a4,-16(a5)
ffffffffc0202d96:	00e5ec63          	bltu	a1,a4,ffffffffc0202dae <find_vma+0x38>
ffffffffc0202d9a:	679c                	ld	a5,8(a5)
            while ((le = list_next(le)) != list)
ffffffffc0202d9c:	fef697e3          	bne	a3,a5,ffffffffc0202d8a <find_vma+0x14>
    struct vma_struct *vma = NULL;
ffffffffc0202da0:	4501                	li	a0,0
}
ffffffffc0202da2:	8082                	ret
        if (!(vma != NULL && vma->vm_start <= addr && vma->vm_end > addr))
ffffffffc0202da4:	691c                	ld	a5,16(a0)
ffffffffc0202da6:	fcf5ffe3          	bgeu	a1,a5,ffffffffc0202d84 <find_vma+0xe>
            mm->mmap_cache = vma;
ffffffffc0202daa:	ea88                	sd	a0,16(a3)
ffffffffc0202dac:	8082                	ret
                vma = le2vma(le, list_link);
ffffffffc0202dae:	fe078513          	addi	a0,a5,-32
            mm->mmap_cache = vma;
ffffffffc0202db2:	ea88                	sd	a0,16(a3)
ffffffffc0202db4:	8082                	ret

ffffffffc0202db6 <insert_vma_struct>:
}

// insert_vma_struct -insert vma in mm's list link
void insert_vma_struct(struct mm_struct *mm, struct vma_struct *vma)
{
    assert(vma->vm_start < vma->vm_end);
ffffffffc0202db6:	6590                	ld	a2,8(a1)
ffffffffc0202db8:	0105b803          	ld	a6,16(a1)
{
ffffffffc0202dbc:	1141                	addi	sp,sp,-16
ffffffffc0202dbe:	e406                	sd	ra,8(sp)
ffffffffc0202dc0:	87aa                	mv	a5,a0
    assert(vma->vm_start < vma->vm_end);
ffffffffc0202dc2:	01066763          	bltu	a2,a6,ffffffffc0202dd0 <insert_vma_struct+0x1a>
ffffffffc0202dc6:	a085                	j	ffffffffc0202e26 <insert_vma_struct+0x70>

    list_entry_t *le = list;
    while ((le = list_next(le)) != list)
    {
        struct vma_struct *mmap_prev = le2vma(le, list_link);
        if (mmap_prev->vm_start > vma->vm_start)
ffffffffc0202dc8:	fe87b703          	ld	a4,-24(a5)
ffffffffc0202dcc:	04e66863          	bltu	a2,a4,ffffffffc0202e1c <insert_vma_struct+0x66>
ffffffffc0202dd0:	86be                	mv	a3,a5
ffffffffc0202dd2:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != list)
ffffffffc0202dd4:	fef51ae3          	bne	a0,a5,ffffffffc0202dc8 <insert_vma_struct+0x12>
    }

    le_next = list_next(le_prev);

    /* check overlap */
    if (le_prev != list)
ffffffffc0202dd8:	02a68463          	beq	a3,a0,ffffffffc0202e00 <insert_vma_struct+0x4a>
    {
        check_vma_overlap(le2vma(le_prev, list_link), vma);
ffffffffc0202ddc:	ff06b703          	ld	a4,-16(a3)
    assert(prev->vm_start < prev->vm_end);
ffffffffc0202de0:	fe86b883          	ld	a7,-24(a3)
ffffffffc0202de4:	08e8f163          	bgeu	a7,a4,ffffffffc0202e66 <insert_vma_struct+0xb0>
    assert(prev->vm_end <= next->vm_start);
ffffffffc0202de8:	04e66f63          	bltu	a2,a4,ffffffffc0202e46 <insert_vma_struct+0x90>
    }
    if (le_next != list)
ffffffffc0202dec:	00f50a63          	beq	a0,a5,ffffffffc0202e00 <insert_vma_struct+0x4a>
        if (mmap_prev->vm_start > vma->vm_start)
ffffffffc0202df0:	fe87b703          	ld	a4,-24(a5)
    assert(prev->vm_end <= next->vm_start);
ffffffffc0202df4:	05076963          	bltu	a4,a6,ffffffffc0202e46 <insert_vma_struct+0x90>
    assert(next->vm_start < next->vm_end);
ffffffffc0202df8:	ff07b603          	ld	a2,-16(a5)
ffffffffc0202dfc:	02c77363          	bgeu	a4,a2,ffffffffc0202e22 <insert_vma_struct+0x6c>
    }

    vma->vm_mm = mm;
    list_add_after(le_prev, &(vma->list_link));

    mm->map_count++;
ffffffffc0202e00:	5118                	lw	a4,32(a0)
    vma->vm_mm = mm;
ffffffffc0202e02:	e188                	sd	a0,0(a1)
    list_add_after(le_prev, &(vma->list_link));
ffffffffc0202e04:	02058613          	addi	a2,a1,32
    prev->next = next->prev = elm;
ffffffffc0202e08:	e390                	sd	a2,0(a5)
ffffffffc0202e0a:	e690                	sd	a2,8(a3)
}
ffffffffc0202e0c:	60a2                	ld	ra,8(sp)
    elm->next = next;
ffffffffc0202e0e:	f59c                	sd	a5,40(a1)
    elm->prev = prev;
ffffffffc0202e10:	f194                	sd	a3,32(a1)
    mm->map_count++;
ffffffffc0202e12:	0017079b          	addiw	a5,a4,1
ffffffffc0202e16:	d11c                	sw	a5,32(a0)
}
ffffffffc0202e18:	0141                	addi	sp,sp,16
ffffffffc0202e1a:	8082                	ret
    if (le_prev != list)
ffffffffc0202e1c:	fca690e3          	bne	a3,a0,ffffffffc0202ddc <insert_vma_struct+0x26>
ffffffffc0202e20:	bfd1                	j	ffffffffc0202df4 <insert_vma_struct+0x3e>
ffffffffc0202e22:	f31ff0ef          	jal	ra,ffffffffc0202d52 <check_vma_overlap.part.0>
    assert(vma->vm_start < vma->vm_end);
ffffffffc0202e26:	00002697          	auipc	a3,0x2
ffffffffc0202e2a:	4aa68693          	addi	a3,a3,1194 # ffffffffc02052d0 <default_pmm_manager+0x728>
ffffffffc0202e2e:	00002617          	auipc	a2,0x2
ffffffffc0202e32:	9ca60613          	addi	a2,a2,-1590 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202e36:	08e00593          	li	a1,142
ffffffffc0202e3a:	00002517          	auipc	a0,0x2
ffffffffc0202e3e:	48650513          	addi	a0,a0,1158 # ffffffffc02052c0 <default_pmm_manager+0x718>
ffffffffc0202e42:	e18fd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(prev->vm_end <= next->vm_start);
ffffffffc0202e46:	00002697          	auipc	a3,0x2
ffffffffc0202e4a:	4ca68693          	addi	a3,a3,1226 # ffffffffc0205310 <default_pmm_manager+0x768>
ffffffffc0202e4e:	00002617          	auipc	a2,0x2
ffffffffc0202e52:	9aa60613          	addi	a2,a2,-1622 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202e56:	08700593          	li	a1,135
ffffffffc0202e5a:	00002517          	auipc	a0,0x2
ffffffffc0202e5e:	46650513          	addi	a0,a0,1126 # ffffffffc02052c0 <default_pmm_manager+0x718>
ffffffffc0202e62:	df8fd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(prev->vm_start < prev->vm_end);
ffffffffc0202e66:	00002697          	auipc	a3,0x2
ffffffffc0202e6a:	48a68693          	addi	a3,a3,1162 # ffffffffc02052f0 <default_pmm_manager+0x748>
ffffffffc0202e6e:	00002617          	auipc	a2,0x2
ffffffffc0202e72:	98a60613          	addi	a2,a2,-1654 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202e76:	08600593          	li	a1,134
ffffffffc0202e7a:	00002517          	auipc	a0,0x2
ffffffffc0202e7e:	44650513          	addi	a0,a0,1094 # ffffffffc02052c0 <default_pmm_manager+0x718>
ffffffffc0202e82:	dd8fd0ef          	jal	ra,ffffffffc020045a <__panic>

ffffffffc0202e86 <vmm_init>:
}

// vmm_init - initialize virtual memory management
//          - now just call check_vmm to check correctness of vmm
void vmm_init(void)
{
ffffffffc0202e86:	7139                	addi	sp,sp,-64
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0202e88:	03000513          	li	a0,48
{
ffffffffc0202e8c:	fc06                	sd	ra,56(sp)
ffffffffc0202e8e:	f822                	sd	s0,48(sp)
ffffffffc0202e90:	f426                	sd	s1,40(sp)
ffffffffc0202e92:	f04a                	sd	s2,32(sp)
ffffffffc0202e94:	ec4e                	sd	s3,24(sp)
ffffffffc0202e96:	e852                	sd	s4,16(sp)
ffffffffc0202e98:	e456                	sd	s5,8(sp)
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0202e9a:	bd5fe0ef          	jal	ra,ffffffffc0201a6e <kmalloc>
    if (mm != NULL)
ffffffffc0202e9e:	2e050f63          	beqz	a0,ffffffffc020319c <vmm_init+0x316>
ffffffffc0202ea2:	84aa                	mv	s1,a0
    elm->prev = elm->next = elm;
ffffffffc0202ea4:	e508                	sd	a0,8(a0)
ffffffffc0202ea6:	e108                	sd	a0,0(a0)
        mm->mmap_cache = NULL;
ffffffffc0202ea8:	00053823          	sd	zero,16(a0)
        mm->pgdir = NULL;
ffffffffc0202eac:	00053c23          	sd	zero,24(a0)
        mm->map_count = 0;
ffffffffc0202eb0:	02052023          	sw	zero,32(a0)
        mm->sm_priv = NULL;
ffffffffc0202eb4:	02053423          	sd	zero,40(a0)
ffffffffc0202eb8:	03200413          	li	s0,50
ffffffffc0202ebc:	a811                	j	ffffffffc0202ed0 <vmm_init+0x4a>
        vma->vm_start = vm_start;
ffffffffc0202ebe:	e500                	sd	s0,8(a0)
        vma->vm_end = vm_end;
ffffffffc0202ec0:	e91c                	sd	a5,16(a0)
        vma->vm_flags = vm_flags;
ffffffffc0202ec2:	00052c23          	sw	zero,24(a0)
    assert(mm != NULL);

    int step1 = 10, step2 = step1 * 10;

    int i;
    for (i = step1; i >= 1; i--)
ffffffffc0202ec6:	146d                	addi	s0,s0,-5
    {
        struct vma_struct *vma = vma_create(i * 5, i * 5 + 2, 0);
        assert(vma != NULL);
        insert_vma_struct(mm, vma);
ffffffffc0202ec8:	8526                	mv	a0,s1
ffffffffc0202eca:	eedff0ef          	jal	ra,ffffffffc0202db6 <insert_vma_struct>
    for (i = step1; i >= 1; i--)
ffffffffc0202ece:	c80d                	beqz	s0,ffffffffc0202f00 <vmm_init+0x7a>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0202ed0:	03000513          	li	a0,48
ffffffffc0202ed4:	b9bfe0ef          	jal	ra,ffffffffc0201a6e <kmalloc>
ffffffffc0202ed8:	85aa                	mv	a1,a0
ffffffffc0202eda:	00240793          	addi	a5,s0,2
    if (vma != NULL)
ffffffffc0202ede:	f165                	bnez	a0,ffffffffc0202ebe <vmm_init+0x38>
        assert(vma != NULL);
ffffffffc0202ee0:	00002697          	auipc	a3,0x2
ffffffffc0202ee4:	5c868693          	addi	a3,a3,1480 # ffffffffc02054a8 <default_pmm_manager+0x900>
ffffffffc0202ee8:	00002617          	auipc	a2,0x2
ffffffffc0202eec:	91060613          	addi	a2,a2,-1776 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202ef0:	0da00593          	li	a1,218
ffffffffc0202ef4:	00002517          	auipc	a0,0x2
ffffffffc0202ef8:	3cc50513          	addi	a0,a0,972 # ffffffffc02052c0 <default_pmm_manager+0x718>
ffffffffc0202efc:	d5efd0ef          	jal	ra,ffffffffc020045a <__panic>
ffffffffc0202f00:	03700413          	li	s0,55
    }

    for (i = step1 + 1; i <= step2; i++)
ffffffffc0202f04:	1f900913          	li	s2,505
ffffffffc0202f08:	a819                	j	ffffffffc0202f1e <vmm_init+0x98>
        vma->vm_start = vm_start;
ffffffffc0202f0a:	e500                	sd	s0,8(a0)
        vma->vm_end = vm_end;
ffffffffc0202f0c:	e91c                	sd	a5,16(a0)
        vma->vm_flags = vm_flags;
ffffffffc0202f0e:	00052c23          	sw	zero,24(a0)
    for (i = step1 + 1; i <= step2; i++)
ffffffffc0202f12:	0415                	addi	s0,s0,5
    {
        struct vma_struct *vma = vma_create(i * 5, i * 5 + 2, 0);
        assert(vma != NULL);
        insert_vma_struct(mm, vma);
ffffffffc0202f14:	8526                	mv	a0,s1
ffffffffc0202f16:	ea1ff0ef          	jal	ra,ffffffffc0202db6 <insert_vma_struct>
    for (i = step1 + 1; i <= step2; i++)
ffffffffc0202f1a:	03240a63          	beq	s0,s2,ffffffffc0202f4e <vmm_init+0xc8>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0202f1e:	03000513          	li	a0,48
ffffffffc0202f22:	b4dfe0ef          	jal	ra,ffffffffc0201a6e <kmalloc>
ffffffffc0202f26:	85aa                	mv	a1,a0
ffffffffc0202f28:	00240793          	addi	a5,s0,2
    if (vma != NULL)
ffffffffc0202f2c:	fd79                	bnez	a0,ffffffffc0202f0a <vmm_init+0x84>
        assert(vma != NULL);
ffffffffc0202f2e:	00002697          	auipc	a3,0x2
ffffffffc0202f32:	57a68693          	addi	a3,a3,1402 # ffffffffc02054a8 <default_pmm_manager+0x900>
ffffffffc0202f36:	00002617          	auipc	a2,0x2
ffffffffc0202f3a:	8c260613          	addi	a2,a2,-1854 # ffffffffc02047f8 <commands+0x718>
ffffffffc0202f3e:	0e100593          	li	a1,225
ffffffffc0202f42:	00002517          	auipc	a0,0x2
ffffffffc0202f46:	37e50513          	addi	a0,a0,894 # ffffffffc02052c0 <default_pmm_manager+0x718>
ffffffffc0202f4a:	d10fd0ef          	jal	ra,ffffffffc020045a <__panic>
    return listelm->next;
ffffffffc0202f4e:	649c                	ld	a5,8(s1)
ffffffffc0202f50:	471d                	li	a4,7
    }

    list_entry_t *le = list_next(&(mm->mmap_list));

    for (i = 1; i <= step2; i++)
ffffffffc0202f52:	1fb00593          	li	a1,507
    {
        assert(le != &(mm->mmap_list));
ffffffffc0202f56:	18f48363          	beq	s1,a5,ffffffffc02030dc <vmm_init+0x256>
        struct vma_struct *mmap = le2vma(le, list_link);
        assert(mmap->vm_start == i * 5 && mmap->vm_end == i * 5 + 2);
ffffffffc0202f5a:	fe87b603          	ld	a2,-24(a5)
ffffffffc0202f5e:	ffe70693          	addi	a3,a4,-2 # ffe <kern_entry-0xffffffffc01ff002>
ffffffffc0202f62:	10d61d63          	bne	a2,a3,ffffffffc020307c <vmm_init+0x1f6>
ffffffffc0202f66:	ff07b683          	ld	a3,-16(a5)
ffffffffc0202f6a:	10e69963          	bne	a3,a4,ffffffffc020307c <vmm_init+0x1f6>
    for (i = 1; i <= step2; i++)
ffffffffc0202f6e:	0715                	addi	a4,a4,5
ffffffffc0202f70:	679c                	ld	a5,8(a5)
ffffffffc0202f72:	feb712e3          	bne	a4,a1,ffffffffc0202f56 <vmm_init+0xd0>
ffffffffc0202f76:	4a1d                	li	s4,7
ffffffffc0202f78:	4415                	li	s0,5
        le = list_next(le);
    }

    for (i = 5; i <= 5 * step2; i += 5)
ffffffffc0202f7a:	1f900a93          	li	s5,505
    {
        struct vma_struct *vma1 = find_vma(mm, i);
ffffffffc0202f7e:	85a2                	mv	a1,s0
ffffffffc0202f80:	8526                	mv	a0,s1
ffffffffc0202f82:	df5ff0ef          	jal	ra,ffffffffc0202d76 <find_vma>
ffffffffc0202f86:	892a                	mv	s2,a0
        assert(vma1 != NULL);
ffffffffc0202f88:	18050a63          	beqz	a0,ffffffffc020311c <vmm_init+0x296>
        struct vma_struct *vma2 = find_vma(mm, i + 1);
ffffffffc0202f8c:	00140593          	addi	a1,s0,1
ffffffffc0202f90:	8526                	mv	a0,s1
ffffffffc0202f92:	de5ff0ef          	jal	ra,ffffffffc0202d76 <find_vma>
ffffffffc0202f96:	89aa                	mv	s3,a0
        assert(vma2 != NULL);
ffffffffc0202f98:	16050263          	beqz	a0,ffffffffc02030fc <vmm_init+0x276>
        struct vma_struct *vma3 = find_vma(mm, i + 2);
ffffffffc0202f9c:	85d2                	mv	a1,s4
ffffffffc0202f9e:	8526                	mv	a0,s1
ffffffffc0202fa0:	dd7ff0ef          	jal	ra,ffffffffc0202d76 <find_vma>
        assert(vma3 == NULL);
ffffffffc0202fa4:	18051c63          	bnez	a0,ffffffffc020313c <vmm_init+0x2b6>
        struct vma_struct *vma4 = find_vma(mm, i + 3);
ffffffffc0202fa8:	00340593          	addi	a1,s0,3
ffffffffc0202fac:	8526                	mv	a0,s1
ffffffffc0202fae:	dc9ff0ef          	jal	ra,ffffffffc0202d76 <find_vma>
        assert(vma4 == NULL);
ffffffffc0202fb2:	1c051563          	bnez	a0,ffffffffc020317c <vmm_init+0x2f6>
        struct vma_struct *vma5 = find_vma(mm, i + 4);
ffffffffc0202fb6:	00440593          	addi	a1,s0,4
ffffffffc0202fba:	8526                	mv	a0,s1
ffffffffc0202fbc:	dbbff0ef          	jal	ra,ffffffffc0202d76 <find_vma>
        assert(vma5 == NULL);
ffffffffc0202fc0:	18051e63          	bnez	a0,ffffffffc020315c <vmm_init+0x2d6>

        assert(vma1->vm_start == i && vma1->vm_end == i + 2);
ffffffffc0202fc4:	00893783          	ld	a5,8(s2)
ffffffffc0202fc8:	0c879a63          	bne	a5,s0,ffffffffc020309c <vmm_init+0x216>
ffffffffc0202fcc:	01093783          	ld	a5,16(s2)
ffffffffc0202fd0:	0d479663          	bne	a5,s4,ffffffffc020309c <vmm_init+0x216>
        assert(vma2->vm_start == i && vma2->vm_end == i + 2);
ffffffffc0202fd4:	0089b783          	ld	a5,8(s3)
ffffffffc0202fd8:	0e879263          	bne	a5,s0,ffffffffc02030bc <vmm_init+0x236>
ffffffffc0202fdc:	0109b783          	ld	a5,16(s3)
ffffffffc0202fe0:	0d479e63          	bne	a5,s4,ffffffffc02030bc <vmm_init+0x236>
    for (i = 5; i <= 5 * step2; i += 5)
ffffffffc0202fe4:	0415                	addi	s0,s0,5
ffffffffc0202fe6:	0a15                	addi	s4,s4,5
ffffffffc0202fe8:	f9541be3          	bne	s0,s5,ffffffffc0202f7e <vmm_init+0xf8>
ffffffffc0202fec:	4411                	li	s0,4
    }

    for (i = 4; i >= 0; i--)
ffffffffc0202fee:	597d                	li	s2,-1
    {
        struct vma_struct *vma_below_5 = find_vma(mm, i);
ffffffffc0202ff0:	85a2                	mv	a1,s0
ffffffffc0202ff2:	8526                	mv	a0,s1
ffffffffc0202ff4:	d83ff0ef          	jal	ra,ffffffffc0202d76 <find_vma>
ffffffffc0202ff8:	0004059b          	sext.w	a1,s0
        if (vma_below_5 != NULL)
ffffffffc0202ffc:	c90d                	beqz	a0,ffffffffc020302e <vmm_init+0x1a8>
        {
            cprintf("vma_below_5: i %x, start %x, end %x\n", i, vma_below_5->vm_start, vma_below_5->vm_end);
ffffffffc0202ffe:	6914                	ld	a3,16(a0)
ffffffffc0203000:	6510                	ld	a2,8(a0)
ffffffffc0203002:	00002517          	auipc	a0,0x2
ffffffffc0203006:	42e50513          	addi	a0,a0,1070 # ffffffffc0205430 <default_pmm_manager+0x888>
ffffffffc020300a:	98afd0ef          	jal	ra,ffffffffc0200194 <cprintf>
        }
        assert(vma_below_5 == NULL);
ffffffffc020300e:	00002697          	auipc	a3,0x2
ffffffffc0203012:	44a68693          	addi	a3,a3,1098 # ffffffffc0205458 <default_pmm_manager+0x8b0>
ffffffffc0203016:	00001617          	auipc	a2,0x1
ffffffffc020301a:	7e260613          	addi	a2,a2,2018 # ffffffffc02047f8 <commands+0x718>
ffffffffc020301e:	10700593          	li	a1,263
ffffffffc0203022:	00002517          	auipc	a0,0x2
ffffffffc0203026:	29e50513          	addi	a0,a0,670 # ffffffffc02052c0 <default_pmm_manager+0x718>
ffffffffc020302a:	c30fd0ef          	jal	ra,ffffffffc020045a <__panic>
    for (i = 4; i >= 0; i--)
ffffffffc020302e:	147d                	addi	s0,s0,-1
ffffffffc0203030:	fd2410e3          	bne	s0,s2,ffffffffc0202ff0 <vmm_init+0x16a>
ffffffffc0203034:	6488                	ld	a0,8(s1)
    while ((le = list_next(list)) != list)
ffffffffc0203036:	00a48c63          	beq	s1,a0,ffffffffc020304e <vmm_init+0x1c8>
    __list_del(listelm->prev, listelm->next);
ffffffffc020303a:	6118                	ld	a4,0(a0)
ffffffffc020303c:	651c                	ld	a5,8(a0)
        kfree(le2vma(le, list_link)); // kfree vma
ffffffffc020303e:	1501                	addi	a0,a0,-32
    prev->next = next;
ffffffffc0203040:	e71c                	sd	a5,8(a4)
    next->prev = prev;
ffffffffc0203042:	e398                	sd	a4,0(a5)
ffffffffc0203044:	adbfe0ef          	jal	ra,ffffffffc0201b1e <kfree>
    return listelm->next;
ffffffffc0203048:	6488                	ld	a0,8(s1)
    while ((le = list_next(list)) != list)
ffffffffc020304a:	fea498e3          	bne	s1,a0,ffffffffc020303a <vmm_init+0x1b4>
    kfree(mm); // kfree mm
ffffffffc020304e:	8526                	mv	a0,s1
ffffffffc0203050:	acffe0ef          	jal	ra,ffffffffc0201b1e <kfree>
    }

    mm_destroy(mm);

    cprintf("check_vma_struct() succeeded!\n");
ffffffffc0203054:	00002517          	auipc	a0,0x2
ffffffffc0203058:	41c50513          	addi	a0,a0,1052 # ffffffffc0205470 <default_pmm_manager+0x8c8>
ffffffffc020305c:	938fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
}
ffffffffc0203060:	7442                	ld	s0,48(sp)
ffffffffc0203062:	70e2                	ld	ra,56(sp)
ffffffffc0203064:	74a2                	ld	s1,40(sp)
ffffffffc0203066:	7902                	ld	s2,32(sp)
ffffffffc0203068:	69e2                	ld	s3,24(sp)
ffffffffc020306a:	6a42                	ld	s4,16(sp)
ffffffffc020306c:	6aa2                	ld	s5,8(sp)
    cprintf("check_vmm() succeeded.\n");
ffffffffc020306e:	00002517          	auipc	a0,0x2
ffffffffc0203072:	42250513          	addi	a0,a0,1058 # ffffffffc0205490 <default_pmm_manager+0x8e8>
}
ffffffffc0203076:	6121                	addi	sp,sp,64
    cprintf("check_vmm() succeeded.\n");
ffffffffc0203078:	91cfd06f          	j	ffffffffc0200194 <cprintf>
        assert(mmap->vm_start == i * 5 && mmap->vm_end == i * 5 + 2);
ffffffffc020307c:	00002697          	auipc	a3,0x2
ffffffffc0203080:	2cc68693          	addi	a3,a3,716 # ffffffffc0205348 <default_pmm_manager+0x7a0>
ffffffffc0203084:	00001617          	auipc	a2,0x1
ffffffffc0203088:	77460613          	addi	a2,a2,1908 # ffffffffc02047f8 <commands+0x718>
ffffffffc020308c:	0eb00593          	li	a1,235
ffffffffc0203090:	00002517          	auipc	a0,0x2
ffffffffc0203094:	23050513          	addi	a0,a0,560 # ffffffffc02052c0 <default_pmm_manager+0x718>
ffffffffc0203098:	bc2fd0ef          	jal	ra,ffffffffc020045a <__panic>
        assert(vma1->vm_start == i && vma1->vm_end == i + 2);
ffffffffc020309c:	00002697          	auipc	a3,0x2
ffffffffc02030a0:	33468693          	addi	a3,a3,820 # ffffffffc02053d0 <default_pmm_manager+0x828>
ffffffffc02030a4:	00001617          	auipc	a2,0x1
ffffffffc02030a8:	75460613          	addi	a2,a2,1876 # ffffffffc02047f8 <commands+0x718>
ffffffffc02030ac:	0fc00593          	li	a1,252
ffffffffc02030b0:	00002517          	auipc	a0,0x2
ffffffffc02030b4:	21050513          	addi	a0,a0,528 # ffffffffc02052c0 <default_pmm_manager+0x718>
ffffffffc02030b8:	ba2fd0ef          	jal	ra,ffffffffc020045a <__panic>
        assert(vma2->vm_start == i && vma2->vm_end == i + 2);
ffffffffc02030bc:	00002697          	auipc	a3,0x2
ffffffffc02030c0:	34468693          	addi	a3,a3,836 # ffffffffc0205400 <default_pmm_manager+0x858>
ffffffffc02030c4:	00001617          	auipc	a2,0x1
ffffffffc02030c8:	73460613          	addi	a2,a2,1844 # ffffffffc02047f8 <commands+0x718>
ffffffffc02030cc:	0fd00593          	li	a1,253
ffffffffc02030d0:	00002517          	auipc	a0,0x2
ffffffffc02030d4:	1f050513          	addi	a0,a0,496 # ffffffffc02052c0 <default_pmm_manager+0x718>
ffffffffc02030d8:	b82fd0ef          	jal	ra,ffffffffc020045a <__panic>
        assert(le != &(mm->mmap_list));
ffffffffc02030dc:	00002697          	auipc	a3,0x2
ffffffffc02030e0:	25468693          	addi	a3,a3,596 # ffffffffc0205330 <default_pmm_manager+0x788>
ffffffffc02030e4:	00001617          	auipc	a2,0x1
ffffffffc02030e8:	71460613          	addi	a2,a2,1812 # ffffffffc02047f8 <commands+0x718>
ffffffffc02030ec:	0e900593          	li	a1,233
ffffffffc02030f0:	00002517          	auipc	a0,0x2
ffffffffc02030f4:	1d050513          	addi	a0,a0,464 # ffffffffc02052c0 <default_pmm_manager+0x718>
ffffffffc02030f8:	b62fd0ef          	jal	ra,ffffffffc020045a <__panic>
        assert(vma2 != NULL);
ffffffffc02030fc:	00002697          	auipc	a3,0x2
ffffffffc0203100:	29468693          	addi	a3,a3,660 # ffffffffc0205390 <default_pmm_manager+0x7e8>
ffffffffc0203104:	00001617          	auipc	a2,0x1
ffffffffc0203108:	6f460613          	addi	a2,a2,1780 # ffffffffc02047f8 <commands+0x718>
ffffffffc020310c:	0f400593          	li	a1,244
ffffffffc0203110:	00002517          	auipc	a0,0x2
ffffffffc0203114:	1b050513          	addi	a0,a0,432 # ffffffffc02052c0 <default_pmm_manager+0x718>
ffffffffc0203118:	b42fd0ef          	jal	ra,ffffffffc020045a <__panic>
        assert(vma1 != NULL);
ffffffffc020311c:	00002697          	auipc	a3,0x2
ffffffffc0203120:	26468693          	addi	a3,a3,612 # ffffffffc0205380 <default_pmm_manager+0x7d8>
ffffffffc0203124:	00001617          	auipc	a2,0x1
ffffffffc0203128:	6d460613          	addi	a2,a2,1748 # ffffffffc02047f8 <commands+0x718>
ffffffffc020312c:	0f200593          	li	a1,242
ffffffffc0203130:	00002517          	auipc	a0,0x2
ffffffffc0203134:	19050513          	addi	a0,a0,400 # ffffffffc02052c0 <default_pmm_manager+0x718>
ffffffffc0203138:	b22fd0ef          	jal	ra,ffffffffc020045a <__panic>
        assert(vma3 == NULL);
ffffffffc020313c:	00002697          	auipc	a3,0x2
ffffffffc0203140:	26468693          	addi	a3,a3,612 # ffffffffc02053a0 <default_pmm_manager+0x7f8>
ffffffffc0203144:	00001617          	auipc	a2,0x1
ffffffffc0203148:	6b460613          	addi	a2,a2,1716 # ffffffffc02047f8 <commands+0x718>
ffffffffc020314c:	0f600593          	li	a1,246
ffffffffc0203150:	00002517          	auipc	a0,0x2
ffffffffc0203154:	17050513          	addi	a0,a0,368 # ffffffffc02052c0 <default_pmm_manager+0x718>
ffffffffc0203158:	b02fd0ef          	jal	ra,ffffffffc020045a <__panic>
        assert(vma5 == NULL);
ffffffffc020315c:	00002697          	auipc	a3,0x2
ffffffffc0203160:	26468693          	addi	a3,a3,612 # ffffffffc02053c0 <default_pmm_manager+0x818>
ffffffffc0203164:	00001617          	auipc	a2,0x1
ffffffffc0203168:	69460613          	addi	a2,a2,1684 # ffffffffc02047f8 <commands+0x718>
ffffffffc020316c:	0fa00593          	li	a1,250
ffffffffc0203170:	00002517          	auipc	a0,0x2
ffffffffc0203174:	15050513          	addi	a0,a0,336 # ffffffffc02052c0 <default_pmm_manager+0x718>
ffffffffc0203178:	ae2fd0ef          	jal	ra,ffffffffc020045a <__panic>
        assert(vma4 == NULL);
ffffffffc020317c:	00002697          	auipc	a3,0x2
ffffffffc0203180:	23468693          	addi	a3,a3,564 # ffffffffc02053b0 <default_pmm_manager+0x808>
ffffffffc0203184:	00001617          	auipc	a2,0x1
ffffffffc0203188:	67460613          	addi	a2,a2,1652 # ffffffffc02047f8 <commands+0x718>
ffffffffc020318c:	0f800593          	li	a1,248
ffffffffc0203190:	00002517          	auipc	a0,0x2
ffffffffc0203194:	13050513          	addi	a0,a0,304 # ffffffffc02052c0 <default_pmm_manager+0x718>
ffffffffc0203198:	ac2fd0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(mm != NULL);
ffffffffc020319c:	00002697          	auipc	a3,0x2
ffffffffc02031a0:	31c68693          	addi	a3,a3,796 # ffffffffc02054b8 <default_pmm_manager+0x910>
ffffffffc02031a4:	00001617          	auipc	a2,0x1
ffffffffc02031a8:	65460613          	addi	a2,a2,1620 # ffffffffc02047f8 <commands+0x718>
ffffffffc02031ac:	0d200593          	li	a1,210
ffffffffc02031b0:	00002517          	auipc	a0,0x2
ffffffffc02031b4:	11050513          	addi	a0,a0,272 # ffffffffc02052c0 <default_pmm_manager+0x718>
ffffffffc02031b8:	aa2fd0ef          	jal	ra,ffffffffc020045a <__panic>

ffffffffc02031bc <kernel_thread_entry>:
.text
.globl kernel_thread_entry
kernel_thread_entry:        # void kernel_thread(void)
	move a0, s1
ffffffffc02031bc:	8526                	mv	a0,s1
	jalr s0
ffffffffc02031be:	9402                	jalr	s0

	jal do_exit
ffffffffc02031c0:	42e000ef          	jal	ra,ffffffffc02035ee <do_exit>

ffffffffc02031c4 <alloc_proc>:
void switch_to(struct context *from, struct context *to);

// alloc_proc - alloc a proc_struct and init all fields of proc_struct
static struct proc_struct *
alloc_proc(void)
{
ffffffffc02031c4:	1141                	addi	sp,sp,-16
    struct proc_struct *proc = kmalloc(sizeof(struct proc_struct));
ffffffffc02031c6:	0e800513          	li	a0,232
{
ffffffffc02031ca:	e022                	sd	s0,0(sp)
ffffffffc02031cc:	e406                	sd	ra,8(sp)
    struct proc_struct *proc = kmalloc(sizeof(struct proc_struct));
ffffffffc02031ce:	8a1fe0ef          	jal	ra,ffffffffc0201a6e <kmalloc>
ffffffffc02031d2:	842a                	mv	s0,a0
    if (proc != NULL)
ffffffffc02031d4:	c929                	beqz	a0,ffffffffc0203226 <alloc_proc+0x62>
    {
        // LAB4:EXERCISE1 YOUR CODE
        proc->state = PROC_UNINIT;    // 进程状态为未初始化
ffffffffc02031d6:	57fd                	li	a5,-1
ffffffffc02031d8:	1782                	slli	a5,a5,0x20
ffffffffc02031da:	e11c                	sd	a5,0(a0)
        proc->runs = 0;               // 运行次数初始化为0
        proc->kstack = 0;             // 内核栈初始为0
        proc->need_resched = 0;       // 不需要调度
        proc->parent = NULL;          // 父进程为空
        proc->mm = NULL;              // 内存管理结构为空
        memset(&(proc->context), 0, sizeof(struct context)); // 上下文清零
ffffffffc02031dc:	07000613          	li	a2,112
ffffffffc02031e0:	4581                	li	a1,0
        proc->runs = 0;               // 运行次数初始化为0
ffffffffc02031e2:	00052423          	sw	zero,8(a0)
        proc->kstack = 0;             // 内核栈初始为0
ffffffffc02031e6:	00053823          	sd	zero,16(a0)
        proc->need_resched = 0;       // 不需要调度
ffffffffc02031ea:	00052c23          	sw	zero,24(a0)
        proc->parent = NULL;          // 父进程为空
ffffffffc02031ee:	02053023          	sd	zero,32(a0)
        proc->mm = NULL;              // 内存管理结构为空
ffffffffc02031f2:	02053423          	sd	zero,40(a0)
        memset(&(proc->context), 0, sizeof(struct context)); // 上下文清零
ffffffffc02031f6:	03050513          	addi	a0,a0,48
ffffffffc02031fa:	431000ef          	jal	ra,ffffffffc0203e2a <memset>
        proc->tf = NULL;              // 陷阱帧为空
        proc->pgdir = 0;              // 页目录为空，使用0而不是NULL
        proc->flags = 0;              // 标志位清零
        memset(proc->name, 0, PROC_NAME_LEN); // 进程名清零
ffffffffc02031fe:	463d                	li	a2,15
        proc->tf = NULL;              // 陷阱帧为空
ffffffffc0203200:	0a043023          	sd	zero,160(s0)
        proc->pgdir = 0;              // 页目录为空，使用0而不是NULL
ffffffffc0203204:	0a043423          	sd	zero,168(s0)
        proc->flags = 0;              // 标志位清零
ffffffffc0203208:	0a042823          	sw	zero,176(s0)
        memset(proc->name, 0, PROC_NAME_LEN); // 进程名清零
ffffffffc020320c:	4581                	li	a1,0
ffffffffc020320e:	0b440513          	addi	a0,s0,180
ffffffffc0203212:	419000ef          	jal	ra,ffffffffc0203e2a <memset>
        list_init(&(proc->list_link));
ffffffffc0203216:	0c840713          	addi	a4,s0,200
        list_init(&(proc->hash_link));
ffffffffc020321a:	0d840793          	addi	a5,s0,216
    elm->prev = elm->next = elm;
ffffffffc020321e:	e878                	sd	a4,208(s0)
ffffffffc0203220:	e478                	sd	a4,200(s0)
ffffffffc0203222:	f07c                	sd	a5,224(s0)
ffffffffc0203224:	ec7c                	sd	a5,216(s0)
    }
    return proc;
}
ffffffffc0203226:	60a2                	ld	ra,8(sp)
ffffffffc0203228:	8522                	mv	a0,s0
ffffffffc020322a:	6402                	ld	s0,0(sp)
ffffffffc020322c:	0141                	addi	sp,sp,16
ffffffffc020322e:	8082                	ret

ffffffffc0203230 <forkret>:
// NOTE: the addr of forkret is setted in copy_thread function
//       after switch_to, the current proc will execute here.
static void
forkret(void)
{
    forkrets(current->tf);
ffffffffc0203230:	0000a797          	auipc	a5,0xa
ffffffffc0203234:	2a07b783          	ld	a5,672(a5) # ffffffffc020d4d0 <current>
ffffffffc0203238:	73c8                	ld	a0,160(a5)
ffffffffc020323a:	b55fd06f          	j	ffffffffc0200d8e <forkrets>

ffffffffc020323e <init_main>:
}

// init_main - the second kernel thread used to create user_main kernel threads
static int
init_main(void *arg)
{
ffffffffc020323e:	7179                	addi	sp,sp,-48
ffffffffc0203240:	ec26                	sd	s1,24(sp)
    memset(name, 0, sizeof(name));
ffffffffc0203242:	0000a497          	auipc	s1,0xa
ffffffffc0203246:	20648493          	addi	s1,s1,518 # ffffffffc020d448 <name.2>
{
ffffffffc020324a:	f022                	sd	s0,32(sp)
ffffffffc020324c:	e84a                	sd	s2,16(sp)
ffffffffc020324e:	842a                	mv	s0,a0
    cprintf("this initproc, pid = %d, name = \"%s\"\n", current->pid, get_proc_name(current));
ffffffffc0203250:	0000a917          	auipc	s2,0xa
ffffffffc0203254:	28093903          	ld	s2,640(s2) # ffffffffc020d4d0 <current>
    memset(name, 0, sizeof(name));
ffffffffc0203258:	4641                	li	a2,16
ffffffffc020325a:	4581                	li	a1,0
ffffffffc020325c:	8526                	mv	a0,s1
{
ffffffffc020325e:	f406                	sd	ra,40(sp)
ffffffffc0203260:	e44e                	sd	s3,8(sp)
    cprintf("this initproc, pid = %d, name = \"%s\"\n", current->pid, get_proc_name(current));
ffffffffc0203262:	00492983          	lw	s3,4(s2)
    memset(name, 0, sizeof(name));
ffffffffc0203266:	3c5000ef          	jal	ra,ffffffffc0203e2a <memset>
    return memcpy(name, proc->name, PROC_NAME_LEN);
ffffffffc020326a:	0b490593          	addi	a1,s2,180
ffffffffc020326e:	463d                	li	a2,15
ffffffffc0203270:	8526                	mv	a0,s1
ffffffffc0203272:	3cb000ef          	jal	ra,ffffffffc0203e3c <memcpy>
ffffffffc0203276:	862a                	mv	a2,a0
    cprintf("this initproc, pid = %d, name = \"%s\"\n", current->pid, get_proc_name(current));
ffffffffc0203278:	85ce                	mv	a1,s3
ffffffffc020327a:	00002517          	auipc	a0,0x2
ffffffffc020327e:	24e50513          	addi	a0,a0,590 # ffffffffc02054c8 <default_pmm_manager+0x920>
ffffffffc0203282:	f13fc0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("To U: \"%s\".\n", (const char *)arg);
ffffffffc0203286:	85a2                	mv	a1,s0
ffffffffc0203288:	00002517          	auipc	a0,0x2
ffffffffc020328c:	26850513          	addi	a0,a0,616 # ffffffffc02054f0 <default_pmm_manager+0x948>
ffffffffc0203290:	f05fc0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("To U: \"en.., Bye, Bye. :)\"\n");
ffffffffc0203294:	00002517          	auipc	a0,0x2
ffffffffc0203298:	26c50513          	addi	a0,a0,620 # ffffffffc0205500 <default_pmm_manager+0x958>
ffffffffc020329c:	ef9fc0ef          	jal	ra,ffffffffc0200194 <cprintf>
    return 0;
}
ffffffffc02032a0:	70a2                	ld	ra,40(sp)
ffffffffc02032a2:	7402                	ld	s0,32(sp)
ffffffffc02032a4:	64e2                	ld	s1,24(sp)
ffffffffc02032a6:	6942                	ld	s2,16(sp)
ffffffffc02032a8:	69a2                	ld	s3,8(sp)
ffffffffc02032aa:	4501                	li	a0,0
ffffffffc02032ac:	6145                	addi	sp,sp,48
ffffffffc02032ae:	8082                	ret

ffffffffc02032b0 <proc_run>:
{
ffffffffc02032b0:	7179                	addi	sp,sp,-48
ffffffffc02032b2:	ec26                	sd	s1,24(sp)
    if (proc != current)
ffffffffc02032b4:	0000a497          	auipc	s1,0xa
ffffffffc02032b8:	21c48493          	addi	s1,s1,540 # ffffffffc020d4d0 <current>
ffffffffc02032bc:	609c                	ld	a5,0(s1)
{
ffffffffc02032be:	f406                	sd	ra,40(sp)
ffffffffc02032c0:	f022                	sd	s0,32(sp)
    if (proc != current)
ffffffffc02032c2:	02a78a63          	beq	a5,a0,ffffffffc02032f6 <proc_run+0x46>
ffffffffc02032c6:	842a                	mv	s0,a0
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc02032c8:	10002773          	csrr	a4,sstatus
ffffffffc02032cc:	8b09                	andi	a4,a4,2
            switch_to(&(prev->context), &(next->context));
ffffffffc02032ce:	03078513          	addi	a0,a5,48
ffffffffc02032d2:	03040593          	addi	a1,s0,48
ffffffffc02032d6:	eb15                	bnez	a4,ffffffffc020330a <proc_run+0x5a>
            if (next->pgdir != 0) {
ffffffffc02032d8:	745c                	ld	a5,168(s0)
            current = proc;
ffffffffc02032da:	e080                	sd	s0,0(s1)
            if (next->pgdir != 0) {
ffffffffc02032dc:	c395                	beqz	a5,ffffffffc0203300 <proc_run+0x50>
    return 0;
ffffffffc02032de:	4401                	li	s0,0
    asm volatile ("csrw satp, %0" :: "r"((cr3 >> 12) | (1UL << 63)));
ffffffffc02032e0:	577d                	li	a4,-1
ffffffffc02032e2:	177e                	slli	a4,a4,0x3f
ffffffffc02032e4:	83b1                	srli	a5,a5,0xc
ffffffffc02032e6:	8fd9                	or	a5,a5,a4
ffffffffc02032e8:	18079073          	csrw	satp,a5
    asm volatile ("sfence.vma" ::: "memory");  // 刷新 TLB
ffffffffc02032ec:	12000073          	sfence.vma
            switch_to(&(prev->context), &(next->context));
ffffffffc02032f0:	564000ef          	jal	ra,ffffffffc0203854 <switch_to>
    if (flag) {
ffffffffc02032f4:	e41d                	bnez	s0,ffffffffc0203322 <proc_run+0x72>
}
ffffffffc02032f6:	70a2                	ld	ra,40(sp)
ffffffffc02032f8:	7402                	ld	s0,32(sp)
ffffffffc02032fa:	64e2                	ld	s1,24(sp)
ffffffffc02032fc:	6145                	addi	sp,sp,48
ffffffffc02032fe:	8082                	ret
ffffffffc0203300:	7402                	ld	s0,32(sp)
ffffffffc0203302:	70a2                	ld	ra,40(sp)
ffffffffc0203304:	64e2                	ld	s1,24(sp)
ffffffffc0203306:	6145                	addi	sp,sp,48
            switch_to(&(prev->context), &(next->context));
ffffffffc0203308:	a3b1                	j	ffffffffc0203854 <switch_to>
ffffffffc020330a:	e42a                	sd	a0,8(sp)
ffffffffc020330c:	e02e                	sd	a1,0(sp)
        intr_disable();
ffffffffc020330e:	e22fd0ef          	jal	ra,ffffffffc0200930 <intr_disable>
            if (next->pgdir != 0) {
ffffffffc0203312:	745c                	ld	a5,168(s0)
            current = proc;
ffffffffc0203314:	e080                	sd	s0,0(s1)
            if (next->pgdir != 0) {
ffffffffc0203316:	6582                	ld	a1,0(sp)
ffffffffc0203318:	6522                	ld	a0,8(sp)
        return 1;
ffffffffc020331a:	4405                	li	s0,1
ffffffffc020331c:	f3f1                	bnez	a5,ffffffffc02032e0 <proc_run+0x30>
            switch_to(&(prev->context), &(next->context));
ffffffffc020331e:	536000ef          	jal	ra,ffffffffc0203854 <switch_to>
}
ffffffffc0203322:	7402                	ld	s0,32(sp)
ffffffffc0203324:	70a2                	ld	ra,40(sp)
ffffffffc0203326:	64e2                	ld	s1,24(sp)
ffffffffc0203328:	6145                	addi	sp,sp,48
        intr_enable();
ffffffffc020332a:	e00fd06f          	j	ffffffffc020092a <intr_enable>

ffffffffc020332e <do_fork>:
{
ffffffffc020332e:	7179                	addi	sp,sp,-48
ffffffffc0203330:	ec26                	sd	s1,24(sp)
    if (nr_process >= MAX_PROCESS)
ffffffffc0203332:	0000a497          	auipc	s1,0xa
ffffffffc0203336:	1b648493          	addi	s1,s1,438 # ffffffffc020d4e8 <nr_process>
ffffffffc020333a:	4098                	lw	a4,0(s1)
{
ffffffffc020333c:	f406                	sd	ra,40(sp)
ffffffffc020333e:	f022                	sd	s0,32(sp)
ffffffffc0203340:	e84a                	sd	s2,16(sp)
ffffffffc0203342:	e44e                	sd	s3,8(sp)
    if (nr_process >= MAX_PROCESS)
ffffffffc0203344:	6785                	lui	a5,0x1
ffffffffc0203346:	20f75963          	bge	a4,a5,ffffffffc0203558 <do_fork+0x22a>
ffffffffc020334a:	892e                	mv	s2,a1
ffffffffc020334c:	8432                	mv	s0,a2
    if ((proc = alloc_proc()) == NULL) {
ffffffffc020334e:	e77ff0ef          	jal	ra,ffffffffc02031c4 <alloc_proc>
ffffffffc0203352:	89aa                	mv	s3,a0
ffffffffc0203354:	20050763          	beqz	a0,ffffffffc0203562 <do_fork+0x234>
    struct Page *page = alloc_pages(KSTACKPAGE);
ffffffffc0203358:	4509                	li	a0,2
ffffffffc020335a:	8f3fe0ef          	jal	ra,ffffffffc0201c4c <alloc_pages>
    if (page != NULL)
ffffffffc020335e:	1e050863          	beqz	a0,ffffffffc020354e <do_fork+0x220>
    return page - pages + nbase;
ffffffffc0203362:	0000a697          	auipc	a3,0xa
ffffffffc0203366:	1566b683          	ld	a3,342(a3) # ffffffffc020d4b8 <pages>
ffffffffc020336a:	40d506b3          	sub	a3,a0,a3
ffffffffc020336e:	8699                	srai	a3,a3,0x6
ffffffffc0203370:	00002517          	auipc	a0,0x2
ffffffffc0203374:	55053503          	ld	a0,1360(a0) # ffffffffc02058c0 <nbase>
ffffffffc0203378:	96aa                	add	a3,a3,a0
    return KADDR(page2pa(page));
ffffffffc020337a:	00c69793          	slli	a5,a3,0xc
ffffffffc020337e:	83b1                	srli	a5,a5,0xc
ffffffffc0203380:	0000a717          	auipc	a4,0xa
ffffffffc0203384:	13073703          	ld	a4,304(a4) # ffffffffc020d4b0 <npage>
    return page2ppn(page) << PGSHIFT;
ffffffffc0203388:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc020338a:	1ee7fe63          	bgeu	a5,a4,ffffffffc0203586 <do_fork+0x258>
    assert(current->mm == NULL);
ffffffffc020338e:	0000a797          	auipc	a5,0xa
ffffffffc0203392:	1427b783          	ld	a5,322(a5) # ffffffffc020d4d0 <current>
ffffffffc0203396:	779c                	ld	a5,40(a5)
ffffffffc0203398:	0000a717          	auipc	a4,0xa
ffffffffc020339c:	13073703          	ld	a4,304(a4) # ffffffffc020d4c8 <va_pa_offset>
ffffffffc02033a0:	96ba                	add	a3,a3,a4
        proc->kstack = (uintptr_t)page2kva(page);
ffffffffc02033a2:	00d9b823          	sd	a3,16(s3)
    assert(current->mm == NULL);
ffffffffc02033a6:	1c079063          	bnez	a5,ffffffffc0203566 <do_fork+0x238>
    proc->tf = (struct trapframe *)(proc->kstack + KSTACKSIZE - sizeof(struct trapframe));
ffffffffc02033aa:	6789                	lui	a5,0x2
ffffffffc02033ac:	ee078793          	addi	a5,a5,-288 # 1ee0 <kern_entry-0xffffffffc01fe120>
ffffffffc02033b0:	96be                	add	a3,a3,a5
    *(proc->tf) = *tf;
ffffffffc02033b2:	8622                	mv	a2,s0
    proc->tf = (struct trapframe *)(proc->kstack + KSTACKSIZE - sizeof(struct trapframe));
ffffffffc02033b4:	0ad9b023          	sd	a3,160(s3)
    *(proc->tf) = *tf;
ffffffffc02033b8:	87b6                	mv	a5,a3
ffffffffc02033ba:	12040893          	addi	a7,s0,288
ffffffffc02033be:	00063803          	ld	a6,0(a2)
ffffffffc02033c2:	6608                	ld	a0,8(a2)
ffffffffc02033c4:	6a0c                	ld	a1,16(a2)
ffffffffc02033c6:	6e18                	ld	a4,24(a2)
ffffffffc02033c8:	0107b023          	sd	a6,0(a5)
ffffffffc02033cc:	e788                	sd	a0,8(a5)
ffffffffc02033ce:	eb8c                	sd	a1,16(a5)
ffffffffc02033d0:	ef98                	sd	a4,24(a5)
ffffffffc02033d2:	02060613          	addi	a2,a2,32
ffffffffc02033d6:	02078793          	addi	a5,a5,32
ffffffffc02033da:	ff1612e3          	bne	a2,a7,ffffffffc02033be <do_fork+0x90>
    proc->tf->gpr.a0 = 0;
ffffffffc02033de:	0406b823          	sd	zero,80(a3)
    proc->tf->gpr.sp = (esp == 0) ? (uintptr_t)proc->tf : esp;
ffffffffc02033e2:	12090463          	beqz	s2,ffffffffc020350a <do_fork+0x1dc>
ffffffffc02033e6:	0126b823          	sd	s2,16(a3)
    proc->context.ra = (uintptr_t)forkret;
ffffffffc02033ea:	00000797          	auipc	a5,0x0
ffffffffc02033ee:	e4678793          	addi	a5,a5,-442 # ffffffffc0203230 <forkret>
ffffffffc02033f2:	02f9b823          	sd	a5,48(s3)
    proc->context.sp = (uintptr_t)(proc->tf);
ffffffffc02033f6:	02d9bc23          	sd	a3,56(s3)
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc02033fa:	100027f3          	csrr	a5,sstatus
ffffffffc02033fe:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0203400:	4901                	li	s2,0
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc0203402:	12079563          	bnez	a5,ffffffffc020352c <do_fork+0x1fe>
    if (++last_pid >= MAX_PID)
ffffffffc0203406:	00006817          	auipc	a6,0x6
ffffffffc020340a:	c2280813          	addi	a6,a6,-990 # ffffffffc0209028 <last_pid.1>
ffffffffc020340e:	00082783          	lw	a5,0(a6)
ffffffffc0203412:	6709                	lui	a4,0x2
ffffffffc0203414:	0017851b          	addiw	a0,a5,1
ffffffffc0203418:	00a82023          	sw	a0,0(a6)
ffffffffc020341c:	08e55063          	bge	a0,a4,ffffffffc020349c <do_fork+0x16e>
    if (last_pid >= next_safe)
ffffffffc0203420:	00006317          	auipc	t1,0x6
ffffffffc0203424:	c0c30313          	addi	t1,t1,-1012 # ffffffffc020902c <next_safe.0>
ffffffffc0203428:	00032783          	lw	a5,0(t1)
ffffffffc020342c:	0000a417          	auipc	s0,0xa
ffffffffc0203430:	02c40413          	addi	s0,s0,44 # ffffffffc020d458 <proc_list>
ffffffffc0203434:	06f55c63          	bge	a0,a5,ffffffffc02034ac <do_fork+0x17e>
        proc->pid = get_pid();
ffffffffc0203438:	00a9a223          	sw	a0,4(s3)
    list_add(hash_list + pid_hashfn(proc->pid), &(proc->hash_link));
ffffffffc020343c:	45a9                	li	a1,10
ffffffffc020343e:	2501                	sext.w	a0,a0
ffffffffc0203440:	544000ef          	jal	ra,ffffffffc0203984 <hash32>
ffffffffc0203444:	02051793          	slli	a5,a0,0x20
ffffffffc0203448:	01c7d513          	srli	a0,a5,0x1c
ffffffffc020344c:	00006797          	auipc	a5,0x6
ffffffffc0203450:	ffc78793          	addi	a5,a5,-4 # ffffffffc0209448 <hash_list>
ffffffffc0203454:	953e                	add	a0,a0,a5
    __list_add(elm, listelm, listelm->next);
ffffffffc0203456:	6510                	ld	a2,8(a0)
ffffffffc0203458:	0d898793          	addi	a5,s3,216
ffffffffc020345c:	6414                	ld	a3,8(s0)
        nr_process++;
ffffffffc020345e:	4098                	lw	a4,0(s1)
    prev->next = next->prev = elm;
ffffffffc0203460:	e21c                	sd	a5,0(a2)
ffffffffc0203462:	e51c                	sd	a5,8(a0)
    elm->next = next;
ffffffffc0203464:	0ec9b023          	sd	a2,224(s3)
        list_add(&proc_list, &(proc->list_link));
ffffffffc0203468:	0c898793          	addi	a5,s3,200
    elm->prev = prev;
ffffffffc020346c:	0ca9bc23          	sd	a0,216(s3)
    prev->next = next->prev = elm;
ffffffffc0203470:	e29c                	sd	a5,0(a3)
        nr_process++;
ffffffffc0203472:	2705                	addiw	a4,a4,1
ffffffffc0203474:	e41c                	sd	a5,8(s0)
    elm->next = next;
ffffffffc0203476:	0cd9b823          	sd	a3,208(s3)
    elm->prev = prev;
ffffffffc020347a:	0c89b423          	sd	s0,200(s3)
ffffffffc020347e:	c098                	sw	a4,0(s1)
    if (flag) {
ffffffffc0203480:	0a091a63          	bnez	s2,ffffffffc0203534 <do_fork+0x206>
    wakeup_proc(proc);
ffffffffc0203484:	854e                	mv	a0,s3
ffffffffc0203486:	438000ef          	jal	ra,ffffffffc02038be <wakeup_proc>
    ret = proc->pid;
ffffffffc020348a:	0049a503          	lw	a0,4(s3)
}
ffffffffc020348e:	70a2                	ld	ra,40(sp)
ffffffffc0203490:	7402                	ld	s0,32(sp)
ffffffffc0203492:	64e2                	ld	s1,24(sp)
ffffffffc0203494:	6942                	ld	s2,16(sp)
ffffffffc0203496:	69a2                	ld	s3,8(sp)
ffffffffc0203498:	6145                	addi	sp,sp,48
ffffffffc020349a:	8082                	ret
        last_pid = 1;
ffffffffc020349c:	4785                	li	a5,1
ffffffffc020349e:	00f82023          	sw	a5,0(a6)
        goto inside;
ffffffffc02034a2:	4505                	li	a0,1
ffffffffc02034a4:	00006317          	auipc	t1,0x6
ffffffffc02034a8:	b8830313          	addi	t1,t1,-1144 # ffffffffc020902c <next_safe.0>
    return listelm->next;
ffffffffc02034ac:	0000a417          	auipc	s0,0xa
ffffffffc02034b0:	fac40413          	addi	s0,s0,-84 # ffffffffc020d458 <proc_list>
ffffffffc02034b4:	00843e03          	ld	t3,8(s0)
        next_safe = MAX_PID;
ffffffffc02034b8:	6789                	lui	a5,0x2
ffffffffc02034ba:	00f32023          	sw	a5,0(t1)
ffffffffc02034be:	86aa                	mv	a3,a0
ffffffffc02034c0:	4581                	li	a1,0
        while ((le = list_next(le)) != list)
ffffffffc02034c2:	6e89                	lui	t4,0x2
ffffffffc02034c4:	088e0063          	beq	t3,s0,ffffffffc0203544 <do_fork+0x216>
ffffffffc02034c8:	88ae                	mv	a7,a1
ffffffffc02034ca:	87f2                	mv	a5,t3
ffffffffc02034cc:	6609                	lui	a2,0x2
ffffffffc02034ce:	a811                	j	ffffffffc02034e2 <do_fork+0x1b4>
            else if (proc->pid > last_pid && next_safe > proc->pid)
ffffffffc02034d0:	00e6d663          	bge	a3,a4,ffffffffc02034dc <do_fork+0x1ae>
ffffffffc02034d4:	00c75463          	bge	a4,a2,ffffffffc02034dc <do_fork+0x1ae>
ffffffffc02034d8:	863a                	mv	a2,a4
ffffffffc02034da:	4885                	li	a7,1
ffffffffc02034dc:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc02034de:	00878d63          	beq	a5,s0,ffffffffc02034f8 <do_fork+0x1ca>
            if (proc->pid == last_pid)
ffffffffc02034e2:	f3c7a703          	lw	a4,-196(a5) # 1f3c <kern_entry-0xffffffffc01fe0c4>
ffffffffc02034e6:	fed715e3          	bne	a4,a3,ffffffffc02034d0 <do_fork+0x1a2>
                if (++last_pid >= next_safe)
ffffffffc02034ea:	2685                	addiw	a3,a3,1
ffffffffc02034ec:	04c6d763          	bge	a3,a2,ffffffffc020353a <do_fork+0x20c>
ffffffffc02034f0:	679c                	ld	a5,8(a5)
ffffffffc02034f2:	4585                	li	a1,1
        while ((le = list_next(le)) != list)
ffffffffc02034f4:	fe8797e3          	bne	a5,s0,ffffffffc02034e2 <do_fork+0x1b4>
ffffffffc02034f8:	c581                	beqz	a1,ffffffffc0203500 <do_fork+0x1d2>
ffffffffc02034fa:	00d82023          	sw	a3,0(a6)
ffffffffc02034fe:	8536                	mv	a0,a3
ffffffffc0203500:	f2088ce3          	beqz	a7,ffffffffc0203438 <do_fork+0x10a>
ffffffffc0203504:	00c32023          	sw	a2,0(t1)
ffffffffc0203508:	bf05                	j	ffffffffc0203438 <do_fork+0x10a>
    proc->tf->gpr.sp = (esp == 0) ? (uintptr_t)proc->tf : esp;
ffffffffc020350a:	8936                	mv	s2,a3
ffffffffc020350c:	0126b823          	sd	s2,16(a3)
    proc->context.ra = (uintptr_t)forkret;
ffffffffc0203510:	00000797          	auipc	a5,0x0
ffffffffc0203514:	d2078793          	addi	a5,a5,-736 # ffffffffc0203230 <forkret>
ffffffffc0203518:	02f9b823          	sd	a5,48(s3)
    proc->context.sp = (uintptr_t)(proc->tf);
ffffffffc020351c:	02d9bc23          	sd	a3,56(s3)
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc0203520:	100027f3          	csrr	a5,sstatus
ffffffffc0203524:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0203526:	4901                	li	s2,0
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc0203528:	ec078fe3          	beqz	a5,ffffffffc0203406 <do_fork+0xd8>
        intr_disable();
ffffffffc020352c:	c04fd0ef          	jal	ra,ffffffffc0200930 <intr_disable>
        return 1;
ffffffffc0203530:	4905                	li	s2,1
ffffffffc0203532:	bdd1                	j	ffffffffc0203406 <do_fork+0xd8>
        intr_enable();
ffffffffc0203534:	bf6fd0ef          	jal	ra,ffffffffc020092a <intr_enable>
ffffffffc0203538:	b7b1                	j	ffffffffc0203484 <do_fork+0x156>
                    if (last_pid >= MAX_PID)
ffffffffc020353a:	01d6c363          	blt	a3,t4,ffffffffc0203540 <do_fork+0x212>
                        last_pid = 1;
ffffffffc020353e:	4685                	li	a3,1
                    goto repeat;
ffffffffc0203540:	4585                	li	a1,1
ffffffffc0203542:	b749                	j	ffffffffc02034c4 <do_fork+0x196>
ffffffffc0203544:	cd81                	beqz	a1,ffffffffc020355c <do_fork+0x22e>
ffffffffc0203546:	00d82023          	sw	a3,0(a6)
    return last_pid;
ffffffffc020354a:	8536                	mv	a0,a3
ffffffffc020354c:	b5f5                	j	ffffffffc0203438 <do_fork+0x10a>
    kfree(proc);
ffffffffc020354e:	854e                	mv	a0,s3
ffffffffc0203550:	dcefe0ef          	jal	ra,ffffffffc0201b1e <kfree>
    ret = -E_NO_MEM;
ffffffffc0203554:	5571                	li	a0,-4
    goto fork_out;
ffffffffc0203556:	bf25                	j	ffffffffc020348e <do_fork+0x160>
    int ret = -E_NO_FREE_PROC;
ffffffffc0203558:	556d                	li	a0,-5
ffffffffc020355a:	bf15                	j	ffffffffc020348e <do_fork+0x160>
    return last_pid;
ffffffffc020355c:	00082503          	lw	a0,0(a6)
ffffffffc0203560:	bde1                	j	ffffffffc0203438 <do_fork+0x10a>
    ret = -E_NO_MEM;
ffffffffc0203562:	5571                	li	a0,-4
    return ret;
ffffffffc0203564:	b72d                	j	ffffffffc020348e <do_fork+0x160>
    assert(current->mm == NULL);
ffffffffc0203566:	00002697          	auipc	a3,0x2
ffffffffc020356a:	fba68693          	addi	a3,a3,-70 # ffffffffc0205520 <default_pmm_manager+0x978>
ffffffffc020356e:	00001617          	auipc	a2,0x1
ffffffffc0203572:	28a60613          	addi	a2,a2,650 # ffffffffc02047f8 <commands+0x718>
ffffffffc0203576:	11200593          	li	a1,274
ffffffffc020357a:	00002517          	auipc	a0,0x2
ffffffffc020357e:	fbe50513          	addi	a0,a0,-66 # ffffffffc0205538 <default_pmm_manager+0x990>
ffffffffc0203582:	ed9fc0ef          	jal	ra,ffffffffc020045a <__panic>
ffffffffc0203586:	00001617          	auipc	a2,0x1
ffffffffc020358a:	65a60613          	addi	a2,a2,1626 # ffffffffc0204be0 <default_pmm_manager+0x38>
ffffffffc020358e:	07700593          	li	a1,119
ffffffffc0203592:	00001517          	auipc	a0,0x1
ffffffffc0203596:	67650513          	addi	a0,a0,1654 # ffffffffc0204c08 <default_pmm_manager+0x60>
ffffffffc020359a:	ec1fc0ef          	jal	ra,ffffffffc020045a <__panic>

ffffffffc020359e <kernel_thread>:
{
ffffffffc020359e:	7129                	addi	sp,sp,-320
ffffffffc02035a0:	fa22                	sd	s0,304(sp)
ffffffffc02035a2:	f626                	sd	s1,296(sp)
ffffffffc02035a4:	f24a                	sd	s2,288(sp)
ffffffffc02035a6:	84ae                	mv	s1,a1
ffffffffc02035a8:	892a                	mv	s2,a0
ffffffffc02035aa:	8432                	mv	s0,a2
    memset(&tf, 0, sizeof(struct trapframe));
ffffffffc02035ac:	4581                	li	a1,0
ffffffffc02035ae:	12000613          	li	a2,288
ffffffffc02035b2:	850a                	mv	a0,sp
{
ffffffffc02035b4:	fe06                	sd	ra,312(sp)
    memset(&tf, 0, sizeof(struct trapframe));
ffffffffc02035b6:	075000ef          	jal	ra,ffffffffc0203e2a <memset>
    tf.gpr.s0 = (uintptr_t)fn;
ffffffffc02035ba:	e0ca                	sd	s2,64(sp)
    tf.gpr.s1 = (uintptr_t)arg;
ffffffffc02035bc:	e4a6                	sd	s1,72(sp)
    tf.status = (read_csr(sstatus) | SSTATUS_SPP | SSTATUS_SPIE) & ~SSTATUS_SIE;
ffffffffc02035be:	100027f3          	csrr	a5,sstatus
ffffffffc02035c2:	edd7f793          	andi	a5,a5,-291
ffffffffc02035c6:	1207e793          	ori	a5,a5,288
ffffffffc02035ca:	e23e                	sd	a5,256(sp)
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc02035cc:	860a                	mv	a2,sp
ffffffffc02035ce:	10046513          	ori	a0,s0,256
    tf.epc = (uintptr_t)kernel_thread_entry;
ffffffffc02035d2:	00000797          	auipc	a5,0x0
ffffffffc02035d6:	bea78793          	addi	a5,a5,-1046 # ffffffffc02031bc <kernel_thread_entry>
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc02035da:	4581                	li	a1,0
    tf.epc = (uintptr_t)kernel_thread_entry;
ffffffffc02035dc:	e63e                	sd	a5,264(sp)
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc02035de:	d51ff0ef          	jal	ra,ffffffffc020332e <do_fork>
}
ffffffffc02035e2:	70f2                	ld	ra,312(sp)
ffffffffc02035e4:	7452                	ld	s0,304(sp)
ffffffffc02035e6:	74b2                	ld	s1,296(sp)
ffffffffc02035e8:	7912                	ld	s2,288(sp)
ffffffffc02035ea:	6131                	addi	sp,sp,320
ffffffffc02035ec:	8082                	ret

ffffffffc02035ee <do_exit>:
{
ffffffffc02035ee:	1141                	addi	sp,sp,-16
    panic("process exit!!.\n");
ffffffffc02035f0:	00002617          	auipc	a2,0x2
ffffffffc02035f4:	f6060613          	addi	a2,a2,-160 # ffffffffc0205550 <default_pmm_manager+0x9a8>
ffffffffc02035f8:	16a00593          	li	a1,362
ffffffffc02035fc:	00002517          	auipc	a0,0x2
ffffffffc0203600:	f3c50513          	addi	a0,a0,-196 # ffffffffc0205538 <default_pmm_manager+0x990>
{
ffffffffc0203604:	e406                	sd	ra,8(sp)
    panic("process exit!!.\n");
ffffffffc0203606:	e55fc0ef          	jal	ra,ffffffffc020045a <__panic>

ffffffffc020360a <proc_init>:

// proc_init - set up the first kernel thread idleproc "idle" by itself and
//           - create the second kernel thread init_main
void proc_init(void)
{
ffffffffc020360a:	1101                	addi	sp,sp,-32
ffffffffc020360c:	e426                	sd	s1,8(sp)
    elm->prev = elm->next = elm;
ffffffffc020360e:	0000a797          	auipc	a5,0xa
ffffffffc0203612:	e4a78793          	addi	a5,a5,-438 # ffffffffc020d458 <proc_list>
ffffffffc0203616:	ec06                	sd	ra,24(sp)
ffffffffc0203618:	e822                	sd	s0,16(sp)
ffffffffc020361a:	e04a                	sd	s2,0(sp)
ffffffffc020361c:	00006497          	auipc	s1,0x6
ffffffffc0203620:	e2c48493          	addi	s1,s1,-468 # ffffffffc0209448 <hash_list>
ffffffffc0203624:	e79c                	sd	a5,8(a5)
ffffffffc0203626:	e39c                	sd	a5,0(a5)
    int i;

    list_init(&proc_list);
    for (i = 0; i < HASH_LIST_SIZE; i++)
ffffffffc0203628:	0000a717          	auipc	a4,0xa
ffffffffc020362c:	e2070713          	addi	a4,a4,-480 # ffffffffc020d448 <name.2>
ffffffffc0203630:	87a6                	mv	a5,s1
ffffffffc0203632:	e79c                	sd	a5,8(a5)
ffffffffc0203634:	e39c                	sd	a5,0(a5)
ffffffffc0203636:	07c1                	addi	a5,a5,16
ffffffffc0203638:	fef71de3          	bne	a4,a5,ffffffffc0203632 <proc_init+0x28>
    {
        list_init(hash_list + i);
    }

    if ((idleproc = alloc_proc()) == NULL)
ffffffffc020363c:	b89ff0ef          	jal	ra,ffffffffc02031c4 <alloc_proc>
ffffffffc0203640:	0000a917          	auipc	s2,0xa
ffffffffc0203644:	e9890913          	addi	s2,s2,-360 # ffffffffc020d4d8 <idleproc>
ffffffffc0203648:	00a93023          	sd	a0,0(s2)
ffffffffc020364c:	16050e63          	beqz	a0,ffffffffc02037c8 <proc_init+0x1be>
    {
        panic("cannot alloc idleproc.\n");
    }

    // check the proc structure
    int *context_mem = (int *)kmalloc(sizeof(struct context));
ffffffffc0203650:	07000513          	li	a0,112
ffffffffc0203654:	c1afe0ef          	jal	ra,ffffffffc0201a6e <kmalloc>
    memset(context_mem, 0, sizeof(struct context));
ffffffffc0203658:	07000613          	li	a2,112
ffffffffc020365c:	4581                	li	a1,0
    int *context_mem = (int *)kmalloc(sizeof(struct context));
ffffffffc020365e:	842a                	mv	s0,a0
    memset(context_mem, 0, sizeof(struct context));
ffffffffc0203660:	7ca000ef          	jal	ra,ffffffffc0203e2a <memset>
    int context_init_flag = memcmp(&(idleproc->context), context_mem, sizeof(struct context));
ffffffffc0203664:	00093503          	ld	a0,0(s2)
ffffffffc0203668:	85a2                	mv	a1,s0
ffffffffc020366a:	07000613          	li	a2,112
ffffffffc020366e:	03050513          	addi	a0,a0,48
ffffffffc0203672:	7e2000ef          	jal	ra,ffffffffc0203e54 <memcmp>

    int *proc_name_mem = (int *)kmalloc(PROC_NAME_LEN);
ffffffffc0203676:	453d                	li	a0,15
ffffffffc0203678:	bf6fe0ef          	jal	ra,ffffffffc0201a6e <kmalloc>
    memset(proc_name_mem, 0, PROC_NAME_LEN);
ffffffffc020367c:	463d                	li	a2,15
ffffffffc020367e:	4581                	li	a1,0
    int *proc_name_mem = (int *)kmalloc(PROC_NAME_LEN);
ffffffffc0203680:	842a                	mv	s0,a0
    memset(proc_name_mem, 0, PROC_NAME_LEN);
ffffffffc0203682:	7a8000ef          	jal	ra,ffffffffc0203e2a <memset>
    int proc_name_flag = memcmp(&(idleproc->name), proc_name_mem, PROC_NAME_LEN);
ffffffffc0203686:	00093503          	ld	a0,0(s2)
ffffffffc020368a:	463d                	li	a2,15
ffffffffc020368c:	85a2                	mv	a1,s0
ffffffffc020368e:	0b450513          	addi	a0,a0,180
ffffffffc0203692:	7c2000ef          	jal	ra,ffffffffc0203e54 <memcmp>

    if (idleproc->state == PROC_UNINIT && idleproc->pid == -1 && idleproc->runs == 0 && idleproc->kstack == 0 && idleproc->need_resched == 0 && idleproc->parent == NULL && idleproc->mm == NULL && idleproc->flags == 0 && !proc_name_flag)
ffffffffc0203696:	00093783          	ld	a5,0(s2)
ffffffffc020369a:	577d                	li	a4,-1
ffffffffc020369c:	1702                	slli	a4,a4,0x20
ffffffffc020369e:	6394                	ld	a3,0(a5)
ffffffffc02036a0:	0ee68363          	beq	a3,a4,ffffffffc0203786 <proc_init+0x17c>
    {
        cprintf("alloc_proc() correct!\n");
    }

    idleproc->pid = 0;
    idleproc->state = PROC_RUNNABLE;
ffffffffc02036a4:	4709                	li	a4,2
ffffffffc02036a6:	e398                	sd	a4,0(a5)
    idleproc->kstack = (uintptr_t)bootstack;
ffffffffc02036a8:	00003717          	auipc	a4,0x3
ffffffffc02036ac:	95870713          	addi	a4,a4,-1704 # ffffffffc0206000 <bootstack>
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc02036b0:	0b478413          	addi	s0,a5,180
    idleproc->kstack = (uintptr_t)bootstack;
ffffffffc02036b4:	eb98                	sd	a4,16(a5)
    idleproc->need_resched = 1;
ffffffffc02036b6:	4705                	li	a4,1
ffffffffc02036b8:	cf98                	sw	a4,24(a5)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc02036ba:	4641                	li	a2,16
ffffffffc02036bc:	4581                	li	a1,0
ffffffffc02036be:	8522                	mv	a0,s0
ffffffffc02036c0:	76a000ef          	jal	ra,ffffffffc0203e2a <memset>
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc02036c4:	463d                	li	a2,15
ffffffffc02036c6:	00002597          	auipc	a1,0x2
ffffffffc02036ca:	ed258593          	addi	a1,a1,-302 # ffffffffc0205598 <default_pmm_manager+0x9f0>
ffffffffc02036ce:	8522                	mv	a0,s0
ffffffffc02036d0:	76c000ef          	jal	ra,ffffffffc0203e3c <memcpy>
    set_proc_name(idleproc, "idle");
    nr_process++;
ffffffffc02036d4:	0000a717          	auipc	a4,0xa
ffffffffc02036d8:	e1470713          	addi	a4,a4,-492 # ffffffffc020d4e8 <nr_process>
ffffffffc02036dc:	431c                	lw	a5,0(a4)

    current = idleproc;
ffffffffc02036de:	00093683          	ld	a3,0(s2)

    int pid = kernel_thread(init_main, "Hello world!!", 0);
ffffffffc02036e2:	4601                	li	a2,0
    nr_process++;
ffffffffc02036e4:	2785                	addiw	a5,a5,1
    int pid = kernel_thread(init_main, "Hello world!!", 0);
ffffffffc02036e6:	00002597          	auipc	a1,0x2
ffffffffc02036ea:	eba58593          	addi	a1,a1,-326 # ffffffffc02055a0 <default_pmm_manager+0x9f8>
ffffffffc02036ee:	00000517          	auipc	a0,0x0
ffffffffc02036f2:	b5050513          	addi	a0,a0,-1200 # ffffffffc020323e <init_main>
    nr_process++;
ffffffffc02036f6:	c31c                	sw	a5,0(a4)
    current = idleproc;
ffffffffc02036f8:	0000a797          	auipc	a5,0xa
ffffffffc02036fc:	dcd7bc23          	sd	a3,-552(a5) # ffffffffc020d4d0 <current>
    int pid = kernel_thread(init_main, "Hello world!!", 0);
ffffffffc0203700:	e9fff0ef          	jal	ra,ffffffffc020359e <kernel_thread>
ffffffffc0203704:	842a                	mv	s0,a0
    if (pid <= 0)
ffffffffc0203706:	0ca05d63          	blez	a0,ffffffffc02037e0 <proc_init+0x1d6>
    if (0 < pid && pid < MAX_PID)
ffffffffc020370a:	6789                	lui	a5,0x2
ffffffffc020370c:	fff5071b          	addiw	a4,a0,-1
ffffffffc0203710:	17f9                	addi	a5,a5,-2
ffffffffc0203712:	2501                	sext.w	a0,a0
ffffffffc0203714:	02e7e363          	bltu	a5,a4,ffffffffc020373a <proc_init+0x130>
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc0203718:	45a9                	li	a1,10
ffffffffc020371a:	26a000ef          	jal	ra,ffffffffc0203984 <hash32>
ffffffffc020371e:	02051793          	slli	a5,a0,0x20
ffffffffc0203722:	01c7d693          	srli	a3,a5,0x1c
ffffffffc0203726:	96a6                	add	a3,a3,s1
ffffffffc0203728:	87b6                	mv	a5,a3
        while ((le = list_next(le)) != list)
ffffffffc020372a:	a029                	j	ffffffffc0203734 <proc_init+0x12a>
            if (proc->pid == pid)
ffffffffc020372c:	f2c7a703          	lw	a4,-212(a5) # 1f2c <kern_entry-0xffffffffc01fe0d4>
ffffffffc0203730:	08870963          	beq	a4,s0,ffffffffc02037c2 <proc_init+0x1b8>
    return listelm->next;
ffffffffc0203734:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc0203736:	fef69be3          	bne	a3,a5,ffffffffc020372c <proc_init+0x122>
    return NULL;
ffffffffc020373a:	4781                	li	a5,0
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc020373c:	0b478493          	addi	s1,a5,180
ffffffffc0203740:	4641                	li	a2,16
ffffffffc0203742:	4581                	li	a1,0
    {
        panic("create init_main failed.\n");
    }

    initproc = find_proc(pid);
ffffffffc0203744:	0000a417          	auipc	s0,0xa
ffffffffc0203748:	d9c40413          	addi	s0,s0,-612 # ffffffffc020d4e0 <initproc>
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc020374c:	8526                	mv	a0,s1
    initproc = find_proc(pid);
ffffffffc020374e:	e01c                	sd	a5,0(s0)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0203750:	6da000ef          	jal	ra,ffffffffc0203e2a <memset>
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc0203754:	463d                	li	a2,15
ffffffffc0203756:	00002597          	auipc	a1,0x2
ffffffffc020375a:	e7a58593          	addi	a1,a1,-390 # ffffffffc02055d0 <default_pmm_manager+0xa28>
ffffffffc020375e:	8526                	mv	a0,s1
ffffffffc0203760:	6dc000ef          	jal	ra,ffffffffc0203e3c <memcpy>
    set_proc_name(initproc, "init");

    assert(idleproc != NULL && idleproc->pid == 0);
ffffffffc0203764:	00093783          	ld	a5,0(s2)
ffffffffc0203768:	cbc5                	beqz	a5,ffffffffc0203818 <proc_init+0x20e>
ffffffffc020376a:	43dc                	lw	a5,4(a5)
ffffffffc020376c:	e7d5                	bnez	a5,ffffffffc0203818 <proc_init+0x20e>
    assert(initproc != NULL && initproc->pid == 1);
ffffffffc020376e:	601c                	ld	a5,0(s0)
ffffffffc0203770:	c7c1                	beqz	a5,ffffffffc02037f8 <proc_init+0x1ee>
ffffffffc0203772:	43d8                	lw	a4,4(a5)
ffffffffc0203774:	4785                	li	a5,1
ffffffffc0203776:	08f71163          	bne	a4,a5,ffffffffc02037f8 <proc_init+0x1ee>
}
ffffffffc020377a:	60e2                	ld	ra,24(sp)
ffffffffc020377c:	6442                	ld	s0,16(sp)
ffffffffc020377e:	64a2                	ld	s1,8(sp)
ffffffffc0203780:	6902                	ld	s2,0(sp)
ffffffffc0203782:	6105                	addi	sp,sp,32
ffffffffc0203784:	8082                	ret
    if (idleproc->state == PROC_UNINIT && idleproc->pid == -1 && idleproc->runs == 0 && idleproc->kstack == 0 && idleproc->need_resched == 0 && idleproc->parent == NULL && idleproc->mm == NULL && idleproc->flags == 0 && !proc_name_flag)
ffffffffc0203786:	4798                	lw	a4,8(a5)
ffffffffc0203788:	ff11                	bnez	a4,ffffffffc02036a4 <proc_init+0x9a>
ffffffffc020378a:	6b98                	ld	a4,16(a5)
ffffffffc020378c:	ff01                	bnez	a4,ffffffffc02036a4 <proc_init+0x9a>
ffffffffc020378e:	4f98                	lw	a4,24(a5)
ffffffffc0203790:	2701                	sext.w	a4,a4
ffffffffc0203792:	f00719e3          	bnez	a4,ffffffffc02036a4 <proc_init+0x9a>
ffffffffc0203796:	7398                	ld	a4,32(a5)
ffffffffc0203798:	f00716e3          	bnez	a4,ffffffffc02036a4 <proc_init+0x9a>
ffffffffc020379c:	7798                	ld	a4,40(a5)
ffffffffc020379e:	f00713e3          	bnez	a4,ffffffffc02036a4 <proc_init+0x9a>
ffffffffc02037a2:	0b07a703          	lw	a4,176(a5)
ffffffffc02037a6:	8d59                	or	a0,a0,a4
ffffffffc02037a8:	0005071b          	sext.w	a4,a0
ffffffffc02037ac:	ee071ce3          	bnez	a4,ffffffffc02036a4 <proc_init+0x9a>
        cprintf("alloc_proc() correct!\n");
ffffffffc02037b0:	00002517          	auipc	a0,0x2
ffffffffc02037b4:	dd050513          	addi	a0,a0,-560 # ffffffffc0205580 <default_pmm_manager+0x9d8>
ffffffffc02037b8:	9ddfc0ef          	jal	ra,ffffffffc0200194 <cprintf>
    idleproc->pid = 0;
ffffffffc02037bc:	00093783          	ld	a5,0(s2)
ffffffffc02037c0:	b5d5                	j	ffffffffc02036a4 <proc_init+0x9a>
            struct proc_struct *proc = le2proc(le, hash_link);
ffffffffc02037c2:	f2878793          	addi	a5,a5,-216
ffffffffc02037c6:	bf9d                	j	ffffffffc020373c <proc_init+0x132>
        panic("cannot alloc idleproc.\n");
ffffffffc02037c8:	00002617          	auipc	a2,0x2
ffffffffc02037cc:	da060613          	addi	a2,a2,-608 # ffffffffc0205568 <default_pmm_manager+0x9c0>
ffffffffc02037d0:	18500593          	li	a1,389
ffffffffc02037d4:	00002517          	auipc	a0,0x2
ffffffffc02037d8:	d6450513          	addi	a0,a0,-668 # ffffffffc0205538 <default_pmm_manager+0x990>
ffffffffc02037dc:	c7ffc0ef          	jal	ra,ffffffffc020045a <__panic>
        panic("create init_main failed.\n");
ffffffffc02037e0:	00002617          	auipc	a2,0x2
ffffffffc02037e4:	dd060613          	addi	a2,a2,-560 # ffffffffc02055b0 <default_pmm_manager+0xa08>
ffffffffc02037e8:	1a200593          	li	a1,418
ffffffffc02037ec:	00002517          	auipc	a0,0x2
ffffffffc02037f0:	d4c50513          	addi	a0,a0,-692 # ffffffffc0205538 <default_pmm_manager+0x990>
ffffffffc02037f4:	c67fc0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(initproc != NULL && initproc->pid == 1);
ffffffffc02037f8:	00002697          	auipc	a3,0x2
ffffffffc02037fc:	e0868693          	addi	a3,a3,-504 # ffffffffc0205600 <default_pmm_manager+0xa58>
ffffffffc0203800:	00001617          	auipc	a2,0x1
ffffffffc0203804:	ff860613          	addi	a2,a2,-8 # ffffffffc02047f8 <commands+0x718>
ffffffffc0203808:	1a900593          	li	a1,425
ffffffffc020380c:	00002517          	auipc	a0,0x2
ffffffffc0203810:	d2c50513          	addi	a0,a0,-724 # ffffffffc0205538 <default_pmm_manager+0x990>
ffffffffc0203814:	c47fc0ef          	jal	ra,ffffffffc020045a <__panic>
    assert(idleproc != NULL && idleproc->pid == 0);
ffffffffc0203818:	00002697          	auipc	a3,0x2
ffffffffc020381c:	dc068693          	addi	a3,a3,-576 # ffffffffc02055d8 <default_pmm_manager+0xa30>
ffffffffc0203820:	00001617          	auipc	a2,0x1
ffffffffc0203824:	fd860613          	addi	a2,a2,-40 # ffffffffc02047f8 <commands+0x718>
ffffffffc0203828:	1a800593          	li	a1,424
ffffffffc020382c:	00002517          	auipc	a0,0x2
ffffffffc0203830:	d0c50513          	addi	a0,a0,-756 # ffffffffc0205538 <default_pmm_manager+0x990>
ffffffffc0203834:	c27fc0ef          	jal	ra,ffffffffc020045a <__panic>

ffffffffc0203838 <cpu_idle>:

// cpu_idle - at the end of kern_init, the first kernel thread idleproc will do below works
void cpu_idle(void)
{
ffffffffc0203838:	1141                	addi	sp,sp,-16
ffffffffc020383a:	e022                	sd	s0,0(sp)
ffffffffc020383c:	e406                	sd	ra,8(sp)
ffffffffc020383e:	0000a417          	auipc	s0,0xa
ffffffffc0203842:	c9240413          	addi	s0,s0,-878 # ffffffffc020d4d0 <current>
    while (1)
    {
        if (current->need_resched)
ffffffffc0203846:	6018                	ld	a4,0(s0)
ffffffffc0203848:	4f1c                	lw	a5,24(a4)
ffffffffc020384a:	2781                	sext.w	a5,a5
ffffffffc020384c:	dff5                	beqz	a5,ffffffffc0203848 <cpu_idle+0x10>
        {
            schedule();
ffffffffc020384e:	0a2000ef          	jal	ra,ffffffffc02038f0 <schedule>
ffffffffc0203852:	bfd5                	j	ffffffffc0203846 <cpu_idle+0xe>

ffffffffc0203854 <switch_to>:
.text
# void switch_to(struct proc_struct* from, struct proc_struct* to)
.globl switch_to
switch_to:
    # save from's registers
    STORE ra, 0*REGBYTES(a0)
ffffffffc0203854:	00153023          	sd	ra,0(a0)
    STORE sp, 1*REGBYTES(a0)
ffffffffc0203858:	00253423          	sd	sp,8(a0)
    STORE s0, 2*REGBYTES(a0)
ffffffffc020385c:	e900                	sd	s0,16(a0)
    STORE s1, 3*REGBYTES(a0)
ffffffffc020385e:	ed04                	sd	s1,24(a0)
    STORE s2, 4*REGBYTES(a0)
ffffffffc0203860:	03253023          	sd	s2,32(a0)
    STORE s3, 5*REGBYTES(a0)
ffffffffc0203864:	03353423          	sd	s3,40(a0)
    STORE s4, 6*REGBYTES(a0)
ffffffffc0203868:	03453823          	sd	s4,48(a0)
    STORE s5, 7*REGBYTES(a0)
ffffffffc020386c:	03553c23          	sd	s5,56(a0)
    STORE s6, 8*REGBYTES(a0)
ffffffffc0203870:	05653023          	sd	s6,64(a0)
    STORE s7, 9*REGBYTES(a0)
ffffffffc0203874:	05753423          	sd	s7,72(a0)
    STORE s8, 10*REGBYTES(a0)
ffffffffc0203878:	05853823          	sd	s8,80(a0)
    STORE s9, 11*REGBYTES(a0)
ffffffffc020387c:	05953c23          	sd	s9,88(a0)
    STORE s10, 12*REGBYTES(a0)
ffffffffc0203880:	07a53023          	sd	s10,96(a0)
    STORE s11, 13*REGBYTES(a0)
ffffffffc0203884:	07b53423          	sd	s11,104(a0)

    # restore to's registers
    LOAD ra, 0*REGBYTES(a1)
ffffffffc0203888:	0005b083          	ld	ra,0(a1)
    LOAD sp, 1*REGBYTES(a1)
ffffffffc020388c:	0085b103          	ld	sp,8(a1)
    LOAD s0, 2*REGBYTES(a1)
ffffffffc0203890:	6980                	ld	s0,16(a1)
    LOAD s1, 3*REGBYTES(a1)
ffffffffc0203892:	6d84                	ld	s1,24(a1)
    LOAD s2, 4*REGBYTES(a1)
ffffffffc0203894:	0205b903          	ld	s2,32(a1)
    LOAD s3, 5*REGBYTES(a1)
ffffffffc0203898:	0285b983          	ld	s3,40(a1)
    LOAD s4, 6*REGBYTES(a1)
ffffffffc020389c:	0305ba03          	ld	s4,48(a1)
    LOAD s5, 7*REGBYTES(a1)
ffffffffc02038a0:	0385ba83          	ld	s5,56(a1)
    LOAD s6, 8*REGBYTES(a1)
ffffffffc02038a4:	0405bb03          	ld	s6,64(a1)
    LOAD s7, 9*REGBYTES(a1)
ffffffffc02038a8:	0485bb83          	ld	s7,72(a1)
    LOAD s8, 10*REGBYTES(a1)
ffffffffc02038ac:	0505bc03          	ld	s8,80(a1)
    LOAD s9, 11*REGBYTES(a1)
ffffffffc02038b0:	0585bc83          	ld	s9,88(a1)
    LOAD s10, 12*REGBYTES(a1)
ffffffffc02038b4:	0605bd03          	ld	s10,96(a1)
    LOAD s11, 13*REGBYTES(a1)
ffffffffc02038b8:	0685bd83          	ld	s11,104(a1)

    ret
ffffffffc02038bc:	8082                	ret

ffffffffc02038be <wakeup_proc>:
#include <sched.h>
#include <assert.h>

void
wakeup_proc(struct proc_struct *proc) {
    assert(proc->state != PROC_ZOMBIE && proc->state != PROC_RUNNABLE);
ffffffffc02038be:	411c                	lw	a5,0(a0)
ffffffffc02038c0:	4705                	li	a4,1
ffffffffc02038c2:	37f9                	addiw	a5,a5,-2
ffffffffc02038c4:	00f77563          	bgeu	a4,a5,ffffffffc02038ce <wakeup_proc+0x10>
    proc->state = PROC_RUNNABLE;
ffffffffc02038c8:	4789                	li	a5,2
ffffffffc02038ca:	c11c                	sw	a5,0(a0)
ffffffffc02038cc:	8082                	ret
wakeup_proc(struct proc_struct *proc) {
ffffffffc02038ce:	1141                	addi	sp,sp,-16
    assert(proc->state != PROC_ZOMBIE && proc->state != PROC_RUNNABLE);
ffffffffc02038d0:	00002697          	auipc	a3,0x2
ffffffffc02038d4:	d5868693          	addi	a3,a3,-680 # ffffffffc0205628 <default_pmm_manager+0xa80>
ffffffffc02038d8:	00001617          	auipc	a2,0x1
ffffffffc02038dc:	f2060613          	addi	a2,a2,-224 # ffffffffc02047f8 <commands+0x718>
ffffffffc02038e0:	45a5                	li	a1,9
ffffffffc02038e2:	00002517          	auipc	a0,0x2
ffffffffc02038e6:	d8650513          	addi	a0,a0,-634 # ffffffffc0205668 <default_pmm_manager+0xac0>
wakeup_proc(struct proc_struct *proc) {
ffffffffc02038ea:	e406                	sd	ra,8(sp)
    assert(proc->state != PROC_ZOMBIE && proc->state != PROC_RUNNABLE);
ffffffffc02038ec:	b6ffc0ef          	jal	ra,ffffffffc020045a <__panic>

ffffffffc02038f0 <schedule>:
}

void
schedule(void) {
ffffffffc02038f0:	1141                	addi	sp,sp,-16
ffffffffc02038f2:	e406                	sd	ra,8(sp)
ffffffffc02038f4:	e022                	sd	s0,0(sp)
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc02038f6:	100027f3          	csrr	a5,sstatus
ffffffffc02038fa:	8b89                	andi	a5,a5,2
ffffffffc02038fc:	4401                	li	s0,0
ffffffffc02038fe:	efbd                	bnez	a5,ffffffffc020397c <schedule+0x8c>
    bool intr_flag;
    list_entry_t *le, *last;
    struct proc_struct *next = NULL;
    local_intr_save(intr_flag);
    {
        current->need_resched = 0;
ffffffffc0203900:	0000a897          	auipc	a7,0xa
ffffffffc0203904:	bd08b883          	ld	a7,-1072(a7) # ffffffffc020d4d0 <current>
ffffffffc0203908:	0008ac23          	sw	zero,24(a7)
        last = (current == idleproc) ? &proc_list : &(current->list_link);
ffffffffc020390c:	0000a517          	auipc	a0,0xa
ffffffffc0203910:	bcc53503          	ld	a0,-1076(a0) # ffffffffc020d4d8 <idleproc>
ffffffffc0203914:	04a88e63          	beq	a7,a0,ffffffffc0203970 <schedule+0x80>
ffffffffc0203918:	0c888693          	addi	a3,a7,200
ffffffffc020391c:	0000a617          	auipc	a2,0xa
ffffffffc0203920:	b3c60613          	addi	a2,a2,-1220 # ffffffffc020d458 <proc_list>
        le = last;
ffffffffc0203924:	87b6                	mv	a5,a3
    struct proc_struct *next = NULL;
ffffffffc0203926:	4581                	li	a1,0
        do {
            if ((le = list_next(le)) != &proc_list) {
                next = le2proc(le, list_link);
                if (next->state == PROC_RUNNABLE) {
ffffffffc0203928:	4809                	li	a6,2
ffffffffc020392a:	679c                	ld	a5,8(a5)
            if ((le = list_next(le)) != &proc_list) {
ffffffffc020392c:	00c78863          	beq	a5,a2,ffffffffc020393c <schedule+0x4c>
                if (next->state == PROC_RUNNABLE) {
ffffffffc0203930:	f387a703          	lw	a4,-200(a5)
                next = le2proc(le, list_link);
ffffffffc0203934:	f3878593          	addi	a1,a5,-200
                if (next->state == PROC_RUNNABLE) {
ffffffffc0203938:	03070163          	beq	a4,a6,ffffffffc020395a <schedule+0x6a>
                    break;
                }
            }
        } while (le != last);
ffffffffc020393c:	fef697e3          	bne	a3,a5,ffffffffc020392a <schedule+0x3a>
        if (next == NULL || next->state != PROC_RUNNABLE) {
ffffffffc0203940:	ed89                	bnez	a1,ffffffffc020395a <schedule+0x6a>
            next = idleproc;
        }
        next->runs ++;
ffffffffc0203942:	451c                	lw	a5,8(a0)
ffffffffc0203944:	2785                	addiw	a5,a5,1
ffffffffc0203946:	c51c                	sw	a5,8(a0)
        if (next != current) {
ffffffffc0203948:	00a88463          	beq	a7,a0,ffffffffc0203950 <schedule+0x60>
            proc_run(next);
ffffffffc020394c:	965ff0ef          	jal	ra,ffffffffc02032b0 <proc_run>
    if (flag) {
ffffffffc0203950:	e819                	bnez	s0,ffffffffc0203966 <schedule+0x76>
        }
    }
    local_intr_restore(intr_flag);
}
ffffffffc0203952:	60a2                	ld	ra,8(sp)
ffffffffc0203954:	6402                	ld	s0,0(sp)
ffffffffc0203956:	0141                	addi	sp,sp,16
ffffffffc0203958:	8082                	ret
        if (next == NULL || next->state != PROC_RUNNABLE) {
ffffffffc020395a:	4198                	lw	a4,0(a1)
ffffffffc020395c:	4789                	li	a5,2
ffffffffc020395e:	fef712e3          	bne	a4,a5,ffffffffc0203942 <schedule+0x52>
ffffffffc0203962:	852e                	mv	a0,a1
ffffffffc0203964:	bff9                	j	ffffffffc0203942 <schedule+0x52>
}
ffffffffc0203966:	6402                	ld	s0,0(sp)
ffffffffc0203968:	60a2                	ld	ra,8(sp)
ffffffffc020396a:	0141                	addi	sp,sp,16
        intr_enable();
ffffffffc020396c:	fbffc06f          	j	ffffffffc020092a <intr_enable>
        last = (current == idleproc) ? &proc_list : &(current->list_link);
ffffffffc0203970:	0000a617          	auipc	a2,0xa
ffffffffc0203974:	ae860613          	addi	a2,a2,-1304 # ffffffffc020d458 <proc_list>
ffffffffc0203978:	86b2                	mv	a3,a2
ffffffffc020397a:	b76d                	j	ffffffffc0203924 <schedule+0x34>
        intr_disable();
ffffffffc020397c:	fb5fc0ef          	jal	ra,ffffffffc0200930 <intr_disable>
        return 1;
ffffffffc0203980:	4405                	li	s0,1
ffffffffc0203982:	bfbd                	j	ffffffffc0203900 <schedule+0x10>

ffffffffc0203984 <hash32>:
 *
 * High bits are more random, so we use them.
 * */
uint32_t
hash32(uint32_t val, unsigned int bits) {
    uint32_t hash = val * GOLDEN_RATIO_PRIME_32;
ffffffffc0203984:	9e3707b7          	lui	a5,0x9e370
ffffffffc0203988:	2785                	addiw	a5,a5,1
ffffffffc020398a:	02a7853b          	mulw	a0,a5,a0
    return (hash >> (32 - bits));
ffffffffc020398e:	02000793          	li	a5,32
ffffffffc0203992:	9f8d                	subw	a5,a5,a1
}
ffffffffc0203994:	00f5553b          	srlw	a0,a0,a5
ffffffffc0203998:	8082                	ret

ffffffffc020399a <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
ffffffffc020399a:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc020399e:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
ffffffffc02039a0:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc02039a4:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
ffffffffc02039a6:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc02039aa:	f022                	sd	s0,32(sp)
ffffffffc02039ac:	ec26                	sd	s1,24(sp)
ffffffffc02039ae:	e84a                	sd	s2,16(sp)
ffffffffc02039b0:	f406                	sd	ra,40(sp)
ffffffffc02039b2:	e44e                	sd	s3,8(sp)
ffffffffc02039b4:	84aa                	mv	s1,a0
ffffffffc02039b6:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
ffffffffc02039b8:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
ffffffffc02039bc:	2a01                	sext.w	s4,s4
    if (num >= base) {
ffffffffc02039be:	03067e63          	bgeu	a2,a6,ffffffffc02039fa <printnum+0x60>
ffffffffc02039c2:	89be                	mv	s3,a5
        while (-- width > 0)
ffffffffc02039c4:	00805763          	blez	s0,ffffffffc02039d2 <printnum+0x38>
ffffffffc02039c8:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
ffffffffc02039ca:	85ca                	mv	a1,s2
ffffffffc02039cc:	854e                	mv	a0,s3
ffffffffc02039ce:	9482                	jalr	s1
        while (-- width > 0)
ffffffffc02039d0:	fc65                	bnez	s0,ffffffffc02039c8 <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
ffffffffc02039d2:	1a02                	slli	s4,s4,0x20
ffffffffc02039d4:	00002797          	auipc	a5,0x2
ffffffffc02039d8:	cac78793          	addi	a5,a5,-852 # ffffffffc0205680 <default_pmm_manager+0xad8>
ffffffffc02039dc:	020a5a13          	srli	s4,s4,0x20
ffffffffc02039e0:	9a3e                	add	s4,s4,a5
}
ffffffffc02039e2:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
ffffffffc02039e4:	000a4503          	lbu	a0,0(s4)
}
ffffffffc02039e8:	70a2                	ld	ra,40(sp)
ffffffffc02039ea:	69a2                	ld	s3,8(sp)
ffffffffc02039ec:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
ffffffffc02039ee:	85ca                	mv	a1,s2
ffffffffc02039f0:	87a6                	mv	a5,s1
}
ffffffffc02039f2:	6942                	ld	s2,16(sp)
ffffffffc02039f4:	64e2                	ld	s1,24(sp)
ffffffffc02039f6:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
ffffffffc02039f8:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
ffffffffc02039fa:	03065633          	divu	a2,a2,a6
ffffffffc02039fe:	8722                	mv	a4,s0
ffffffffc0203a00:	f9bff0ef          	jal	ra,ffffffffc020399a <printnum>
ffffffffc0203a04:	b7f9                	j	ffffffffc02039d2 <printnum+0x38>

ffffffffc0203a06 <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
ffffffffc0203a06:	7119                	addi	sp,sp,-128
ffffffffc0203a08:	f4a6                	sd	s1,104(sp)
ffffffffc0203a0a:	f0ca                	sd	s2,96(sp)
ffffffffc0203a0c:	ecce                	sd	s3,88(sp)
ffffffffc0203a0e:	e8d2                	sd	s4,80(sp)
ffffffffc0203a10:	e4d6                	sd	s5,72(sp)
ffffffffc0203a12:	e0da                	sd	s6,64(sp)
ffffffffc0203a14:	fc5e                	sd	s7,56(sp)
ffffffffc0203a16:	f06a                	sd	s10,32(sp)
ffffffffc0203a18:	fc86                	sd	ra,120(sp)
ffffffffc0203a1a:	f8a2                	sd	s0,112(sp)
ffffffffc0203a1c:	f862                	sd	s8,48(sp)
ffffffffc0203a1e:	f466                	sd	s9,40(sp)
ffffffffc0203a20:	ec6e                	sd	s11,24(sp)
ffffffffc0203a22:	892a                	mv	s2,a0
ffffffffc0203a24:	84ae                	mv	s1,a1
ffffffffc0203a26:	8d32                	mv	s10,a2
ffffffffc0203a28:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0203a2a:	02500993          	li	s3,37
            putch(ch, putdat);
        }

        // Process a %-escape sequence
        char padc = ' ';
        width = precision = -1;
ffffffffc0203a2e:	5b7d                	li	s6,-1
ffffffffc0203a30:	00002a97          	auipc	s5,0x2
ffffffffc0203a34:	c7ca8a93          	addi	s5,s5,-900 # ffffffffc02056ac <default_pmm_manager+0xb04>
        case 'e':
            err = va_arg(ap, int);
            if (err < 0) {
                err = -err;
            }
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc0203a38:	00002b97          	auipc	s7,0x2
ffffffffc0203a3c:	e50b8b93          	addi	s7,s7,-432 # ffffffffc0205888 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0203a40:	000d4503          	lbu	a0,0(s10)
ffffffffc0203a44:	001d0413          	addi	s0,s10,1
ffffffffc0203a48:	01350a63          	beq	a0,s3,ffffffffc0203a5c <vprintfmt+0x56>
            if (ch == '\0') {
ffffffffc0203a4c:	c121                	beqz	a0,ffffffffc0203a8c <vprintfmt+0x86>
            putch(ch, putdat);
ffffffffc0203a4e:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0203a50:	0405                	addi	s0,s0,1
            putch(ch, putdat);
ffffffffc0203a52:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0203a54:	fff44503          	lbu	a0,-1(s0)
ffffffffc0203a58:	ff351ae3          	bne	a0,s3,ffffffffc0203a4c <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0203a5c:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
ffffffffc0203a60:	02000793          	li	a5,32
        lflag = altflag = 0;
ffffffffc0203a64:	4c81                	li	s9,0
ffffffffc0203a66:	4881                	li	a7,0
        width = precision = -1;
ffffffffc0203a68:	5c7d                	li	s8,-1
ffffffffc0203a6a:	5dfd                	li	s11,-1
ffffffffc0203a6c:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
ffffffffc0203a70:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0203a72:	fdd6059b          	addiw	a1,a2,-35
ffffffffc0203a76:	0ff5f593          	zext.b	a1,a1
ffffffffc0203a7a:	00140d13          	addi	s10,s0,1
ffffffffc0203a7e:	04b56263          	bltu	a0,a1,ffffffffc0203ac2 <vprintfmt+0xbc>
ffffffffc0203a82:	058a                	slli	a1,a1,0x2
ffffffffc0203a84:	95d6                	add	a1,a1,s5
ffffffffc0203a86:	4194                	lw	a3,0(a1)
ffffffffc0203a88:	96d6                	add	a3,a3,s5
ffffffffc0203a8a:	8682                	jr	a3
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
ffffffffc0203a8c:	70e6                	ld	ra,120(sp)
ffffffffc0203a8e:	7446                	ld	s0,112(sp)
ffffffffc0203a90:	74a6                	ld	s1,104(sp)
ffffffffc0203a92:	7906                	ld	s2,96(sp)
ffffffffc0203a94:	69e6                	ld	s3,88(sp)
ffffffffc0203a96:	6a46                	ld	s4,80(sp)
ffffffffc0203a98:	6aa6                	ld	s5,72(sp)
ffffffffc0203a9a:	6b06                	ld	s6,64(sp)
ffffffffc0203a9c:	7be2                	ld	s7,56(sp)
ffffffffc0203a9e:	7c42                	ld	s8,48(sp)
ffffffffc0203aa0:	7ca2                	ld	s9,40(sp)
ffffffffc0203aa2:	7d02                	ld	s10,32(sp)
ffffffffc0203aa4:	6de2                	ld	s11,24(sp)
ffffffffc0203aa6:	6109                	addi	sp,sp,128
ffffffffc0203aa8:	8082                	ret
            padc = '0';
ffffffffc0203aaa:	87b2                	mv	a5,a2
            goto reswitch;
ffffffffc0203aac:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0203ab0:	846a                	mv	s0,s10
ffffffffc0203ab2:	00140d13          	addi	s10,s0,1
ffffffffc0203ab6:	fdd6059b          	addiw	a1,a2,-35
ffffffffc0203aba:	0ff5f593          	zext.b	a1,a1
ffffffffc0203abe:	fcb572e3          	bgeu	a0,a1,ffffffffc0203a82 <vprintfmt+0x7c>
            putch('%', putdat);
ffffffffc0203ac2:	85a6                	mv	a1,s1
ffffffffc0203ac4:	02500513          	li	a0,37
ffffffffc0203ac8:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
ffffffffc0203aca:	fff44783          	lbu	a5,-1(s0)
ffffffffc0203ace:	8d22                	mv	s10,s0
ffffffffc0203ad0:	f73788e3          	beq	a5,s3,ffffffffc0203a40 <vprintfmt+0x3a>
ffffffffc0203ad4:	ffed4783          	lbu	a5,-2(s10)
ffffffffc0203ad8:	1d7d                	addi	s10,s10,-1
ffffffffc0203ada:	ff379de3          	bne	a5,s3,ffffffffc0203ad4 <vprintfmt+0xce>
ffffffffc0203ade:	b78d                	j	ffffffffc0203a40 <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
ffffffffc0203ae0:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
ffffffffc0203ae4:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0203ae8:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
ffffffffc0203aea:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
ffffffffc0203aee:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
ffffffffc0203af2:	02d86463          	bltu	a6,a3,ffffffffc0203b1a <vprintfmt+0x114>
                ch = *fmt;
ffffffffc0203af6:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
ffffffffc0203afa:	002c169b          	slliw	a3,s8,0x2
ffffffffc0203afe:	0186873b          	addw	a4,a3,s8
ffffffffc0203b02:	0017171b          	slliw	a4,a4,0x1
ffffffffc0203b06:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
ffffffffc0203b08:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
ffffffffc0203b0c:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
ffffffffc0203b0e:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
ffffffffc0203b12:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
ffffffffc0203b16:	fed870e3          	bgeu	a6,a3,ffffffffc0203af6 <vprintfmt+0xf0>
            if (width < 0)
ffffffffc0203b1a:	f40ddce3          	bgez	s11,ffffffffc0203a72 <vprintfmt+0x6c>
                width = precision, precision = -1;
ffffffffc0203b1e:	8de2                	mv	s11,s8
ffffffffc0203b20:	5c7d                	li	s8,-1
ffffffffc0203b22:	bf81                	j	ffffffffc0203a72 <vprintfmt+0x6c>
            if (width < 0)
ffffffffc0203b24:	fffdc693          	not	a3,s11
ffffffffc0203b28:	96fd                	srai	a3,a3,0x3f
ffffffffc0203b2a:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0203b2e:	00144603          	lbu	a2,1(s0)
ffffffffc0203b32:	2d81                	sext.w	s11,s11
ffffffffc0203b34:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc0203b36:	bf35                	j	ffffffffc0203a72 <vprintfmt+0x6c>
            precision = va_arg(ap, int);
ffffffffc0203b38:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0203b3c:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
ffffffffc0203b40:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0203b42:	846a                	mv	s0,s10
            goto process_precision;
ffffffffc0203b44:	bfd9                	j	ffffffffc0203b1a <vprintfmt+0x114>
    if (lflag >= 2) {
ffffffffc0203b46:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0203b48:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc0203b4c:	01174463          	blt	a4,a7,ffffffffc0203b54 <vprintfmt+0x14e>
    else if (lflag) {
ffffffffc0203b50:	1a088e63          	beqz	a7,ffffffffc0203d0c <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
ffffffffc0203b54:	000a3603          	ld	a2,0(s4)
ffffffffc0203b58:	46c1                	li	a3,16
ffffffffc0203b5a:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
ffffffffc0203b5c:	2781                	sext.w	a5,a5
ffffffffc0203b5e:	876e                	mv	a4,s11
ffffffffc0203b60:	85a6                	mv	a1,s1
ffffffffc0203b62:	854a                	mv	a0,s2
ffffffffc0203b64:	e37ff0ef          	jal	ra,ffffffffc020399a <printnum>
            break;
ffffffffc0203b68:	bde1                	j	ffffffffc0203a40 <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
ffffffffc0203b6a:	000a2503          	lw	a0,0(s4)
ffffffffc0203b6e:	85a6                	mv	a1,s1
ffffffffc0203b70:	0a21                	addi	s4,s4,8
ffffffffc0203b72:	9902                	jalr	s2
            break;
ffffffffc0203b74:	b5f1                	j	ffffffffc0203a40 <vprintfmt+0x3a>
    if (lflag >= 2) {
ffffffffc0203b76:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0203b78:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc0203b7c:	01174463          	blt	a4,a7,ffffffffc0203b84 <vprintfmt+0x17e>
    else if (lflag) {
ffffffffc0203b80:	18088163          	beqz	a7,ffffffffc0203d02 <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
ffffffffc0203b84:	000a3603          	ld	a2,0(s4)
ffffffffc0203b88:	46a9                	li	a3,10
ffffffffc0203b8a:	8a2e                	mv	s4,a1
ffffffffc0203b8c:	bfc1                	j	ffffffffc0203b5c <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0203b8e:	00144603          	lbu	a2,1(s0)
            altflag = 1;
ffffffffc0203b92:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0203b94:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc0203b96:	bdf1                	j	ffffffffc0203a72 <vprintfmt+0x6c>
            putch(ch, putdat);
ffffffffc0203b98:	85a6                	mv	a1,s1
ffffffffc0203b9a:	02500513          	li	a0,37
ffffffffc0203b9e:	9902                	jalr	s2
            break;
ffffffffc0203ba0:	b545                	j	ffffffffc0203a40 <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0203ba2:	00144603          	lbu	a2,1(s0)
            lflag ++;
ffffffffc0203ba6:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0203ba8:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc0203baa:	b5e1                	j	ffffffffc0203a72 <vprintfmt+0x6c>
    if (lflag >= 2) {
ffffffffc0203bac:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0203bae:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc0203bb2:	01174463          	blt	a4,a7,ffffffffc0203bba <vprintfmt+0x1b4>
    else if (lflag) {
ffffffffc0203bb6:	14088163          	beqz	a7,ffffffffc0203cf8 <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
ffffffffc0203bba:	000a3603          	ld	a2,0(s4)
ffffffffc0203bbe:	46a1                	li	a3,8
ffffffffc0203bc0:	8a2e                	mv	s4,a1
ffffffffc0203bc2:	bf69                	j	ffffffffc0203b5c <vprintfmt+0x156>
            putch('0', putdat);
ffffffffc0203bc4:	03000513          	li	a0,48
ffffffffc0203bc8:	85a6                	mv	a1,s1
ffffffffc0203bca:	e03e                	sd	a5,0(sp)
ffffffffc0203bcc:	9902                	jalr	s2
            putch('x', putdat);
ffffffffc0203bce:	85a6                	mv	a1,s1
ffffffffc0203bd0:	07800513          	li	a0,120
ffffffffc0203bd4:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
ffffffffc0203bd6:	0a21                	addi	s4,s4,8
            goto number;
ffffffffc0203bd8:	6782                	ld	a5,0(sp)
ffffffffc0203bda:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
ffffffffc0203bdc:	ff8a3603          	ld	a2,-8(s4)
            goto number;
ffffffffc0203be0:	bfb5                	j	ffffffffc0203b5c <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc0203be2:	000a3403          	ld	s0,0(s4)
ffffffffc0203be6:	008a0713          	addi	a4,s4,8
ffffffffc0203bea:	e03a                	sd	a4,0(sp)
ffffffffc0203bec:	14040263          	beqz	s0,ffffffffc0203d30 <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
ffffffffc0203bf0:	0fb05763          	blez	s11,ffffffffc0203cde <vprintfmt+0x2d8>
ffffffffc0203bf4:	02d00693          	li	a3,45
ffffffffc0203bf8:	0cd79163          	bne	a5,a3,ffffffffc0203cba <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0203bfc:	00044783          	lbu	a5,0(s0)
ffffffffc0203c00:	0007851b          	sext.w	a0,a5
ffffffffc0203c04:	cf85                	beqz	a5,ffffffffc0203c3c <vprintfmt+0x236>
ffffffffc0203c06:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc0203c0a:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0203c0e:	000c4563          	bltz	s8,ffffffffc0203c18 <vprintfmt+0x212>
ffffffffc0203c12:	3c7d                	addiw	s8,s8,-1
ffffffffc0203c14:	036c0263          	beq	s8,s6,ffffffffc0203c38 <vprintfmt+0x232>
                    putch('?', putdat);
ffffffffc0203c18:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc0203c1a:	0e0c8e63          	beqz	s9,ffffffffc0203d16 <vprintfmt+0x310>
ffffffffc0203c1e:	3781                	addiw	a5,a5,-32
ffffffffc0203c20:	0ef47b63          	bgeu	s0,a5,ffffffffc0203d16 <vprintfmt+0x310>
                    putch('?', putdat);
ffffffffc0203c24:	03f00513          	li	a0,63
ffffffffc0203c28:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0203c2a:	000a4783          	lbu	a5,0(s4)
ffffffffc0203c2e:	3dfd                	addiw	s11,s11,-1
ffffffffc0203c30:	0a05                	addi	s4,s4,1
ffffffffc0203c32:	0007851b          	sext.w	a0,a5
ffffffffc0203c36:	ffe1                	bnez	a5,ffffffffc0203c0e <vprintfmt+0x208>
            for (; width > 0; width --) {
ffffffffc0203c38:	01b05963          	blez	s11,ffffffffc0203c4a <vprintfmt+0x244>
ffffffffc0203c3c:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
ffffffffc0203c3e:	85a6                	mv	a1,s1
ffffffffc0203c40:	02000513          	li	a0,32
ffffffffc0203c44:	9902                	jalr	s2
            for (; width > 0; width --) {
ffffffffc0203c46:	fe0d9be3          	bnez	s11,ffffffffc0203c3c <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc0203c4a:	6a02                	ld	s4,0(sp)
ffffffffc0203c4c:	bbd5                	j	ffffffffc0203a40 <vprintfmt+0x3a>
    if (lflag >= 2) {
ffffffffc0203c4e:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0203c50:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
ffffffffc0203c54:	01174463          	blt	a4,a7,ffffffffc0203c5c <vprintfmt+0x256>
    else if (lflag) {
ffffffffc0203c58:	08088d63          	beqz	a7,ffffffffc0203cf2 <vprintfmt+0x2ec>
        return va_arg(*ap, long);
ffffffffc0203c5c:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
ffffffffc0203c60:	0a044d63          	bltz	s0,ffffffffc0203d1a <vprintfmt+0x314>
            num = getint(&ap, lflag);
ffffffffc0203c64:	8622                	mv	a2,s0
ffffffffc0203c66:	8a66                	mv	s4,s9
ffffffffc0203c68:	46a9                	li	a3,10
ffffffffc0203c6a:	bdcd                	j	ffffffffc0203b5c <vprintfmt+0x156>
            err = va_arg(ap, int);
ffffffffc0203c6c:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc0203c70:	4719                	li	a4,6
            err = va_arg(ap, int);
ffffffffc0203c72:	0a21                	addi	s4,s4,8
            if (err < 0) {
ffffffffc0203c74:	41f7d69b          	sraiw	a3,a5,0x1f
ffffffffc0203c78:	8fb5                	xor	a5,a5,a3
ffffffffc0203c7a:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc0203c7e:	02d74163          	blt	a4,a3,ffffffffc0203ca0 <vprintfmt+0x29a>
ffffffffc0203c82:	00369793          	slli	a5,a3,0x3
ffffffffc0203c86:	97de                	add	a5,a5,s7
ffffffffc0203c88:	639c                	ld	a5,0(a5)
ffffffffc0203c8a:	cb99                	beqz	a5,ffffffffc0203ca0 <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
ffffffffc0203c8c:	86be                	mv	a3,a5
ffffffffc0203c8e:	00000617          	auipc	a2,0x0
ffffffffc0203c92:	21260613          	addi	a2,a2,530 # ffffffffc0203ea0 <etext+0x28>
ffffffffc0203c96:	85a6                	mv	a1,s1
ffffffffc0203c98:	854a                	mv	a0,s2
ffffffffc0203c9a:	0ce000ef          	jal	ra,ffffffffc0203d68 <printfmt>
ffffffffc0203c9e:	b34d                	j	ffffffffc0203a40 <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
ffffffffc0203ca0:	00002617          	auipc	a2,0x2
ffffffffc0203ca4:	a0060613          	addi	a2,a2,-1536 # ffffffffc02056a0 <default_pmm_manager+0xaf8>
ffffffffc0203ca8:	85a6                	mv	a1,s1
ffffffffc0203caa:	854a                	mv	a0,s2
ffffffffc0203cac:	0bc000ef          	jal	ra,ffffffffc0203d68 <printfmt>
ffffffffc0203cb0:	bb41                	j	ffffffffc0203a40 <vprintfmt+0x3a>
                p = "(null)";
ffffffffc0203cb2:	00002417          	auipc	s0,0x2
ffffffffc0203cb6:	9e640413          	addi	s0,s0,-1562 # ffffffffc0205698 <default_pmm_manager+0xaf0>
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc0203cba:	85e2                	mv	a1,s8
ffffffffc0203cbc:	8522                	mv	a0,s0
ffffffffc0203cbe:	e43e                	sd	a5,8(sp)
ffffffffc0203cc0:	0e2000ef          	jal	ra,ffffffffc0203da2 <strnlen>
ffffffffc0203cc4:	40ad8dbb          	subw	s11,s11,a0
ffffffffc0203cc8:	01b05b63          	blez	s11,ffffffffc0203cde <vprintfmt+0x2d8>
                    putch(padc, putdat);
ffffffffc0203ccc:	67a2                	ld	a5,8(sp)
ffffffffc0203cce:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc0203cd2:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
ffffffffc0203cd4:	85a6                	mv	a1,s1
ffffffffc0203cd6:	8552                	mv	a0,s4
ffffffffc0203cd8:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc0203cda:	fe0d9ce3          	bnez	s11,ffffffffc0203cd2 <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0203cde:	00044783          	lbu	a5,0(s0)
ffffffffc0203ce2:	00140a13          	addi	s4,s0,1
ffffffffc0203ce6:	0007851b          	sext.w	a0,a5
ffffffffc0203cea:	d3a5                	beqz	a5,ffffffffc0203c4a <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc0203cec:	05e00413          	li	s0,94
ffffffffc0203cf0:	bf39                	j	ffffffffc0203c0e <vprintfmt+0x208>
        return va_arg(*ap, int);
ffffffffc0203cf2:	000a2403          	lw	s0,0(s4)
ffffffffc0203cf6:	b7ad                	j	ffffffffc0203c60 <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
ffffffffc0203cf8:	000a6603          	lwu	a2,0(s4)
ffffffffc0203cfc:	46a1                	li	a3,8
ffffffffc0203cfe:	8a2e                	mv	s4,a1
ffffffffc0203d00:	bdb1                	j	ffffffffc0203b5c <vprintfmt+0x156>
ffffffffc0203d02:	000a6603          	lwu	a2,0(s4)
ffffffffc0203d06:	46a9                	li	a3,10
ffffffffc0203d08:	8a2e                	mv	s4,a1
ffffffffc0203d0a:	bd89                	j	ffffffffc0203b5c <vprintfmt+0x156>
ffffffffc0203d0c:	000a6603          	lwu	a2,0(s4)
ffffffffc0203d10:	46c1                	li	a3,16
ffffffffc0203d12:	8a2e                	mv	s4,a1
ffffffffc0203d14:	b5a1                	j	ffffffffc0203b5c <vprintfmt+0x156>
                    putch(ch, putdat);
ffffffffc0203d16:	9902                	jalr	s2
ffffffffc0203d18:	bf09                	j	ffffffffc0203c2a <vprintfmt+0x224>
                putch('-', putdat);
ffffffffc0203d1a:	85a6                	mv	a1,s1
ffffffffc0203d1c:	02d00513          	li	a0,45
ffffffffc0203d20:	e03e                	sd	a5,0(sp)
ffffffffc0203d22:	9902                	jalr	s2
                num = -(long long)num;
ffffffffc0203d24:	6782                	ld	a5,0(sp)
ffffffffc0203d26:	8a66                	mv	s4,s9
ffffffffc0203d28:	40800633          	neg	a2,s0
ffffffffc0203d2c:	46a9                	li	a3,10
ffffffffc0203d2e:	b53d                	j	ffffffffc0203b5c <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
ffffffffc0203d30:	03b05163          	blez	s11,ffffffffc0203d52 <vprintfmt+0x34c>
ffffffffc0203d34:	02d00693          	li	a3,45
ffffffffc0203d38:	f6d79de3          	bne	a5,a3,ffffffffc0203cb2 <vprintfmt+0x2ac>
                p = "(null)";
ffffffffc0203d3c:	00002417          	auipc	s0,0x2
ffffffffc0203d40:	95c40413          	addi	s0,s0,-1700 # ffffffffc0205698 <default_pmm_manager+0xaf0>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0203d44:	02800793          	li	a5,40
ffffffffc0203d48:	02800513          	li	a0,40
ffffffffc0203d4c:	00140a13          	addi	s4,s0,1
ffffffffc0203d50:	bd6d                	j	ffffffffc0203c0a <vprintfmt+0x204>
ffffffffc0203d52:	00002a17          	auipc	s4,0x2
ffffffffc0203d56:	947a0a13          	addi	s4,s4,-1721 # ffffffffc0205699 <default_pmm_manager+0xaf1>
ffffffffc0203d5a:	02800513          	li	a0,40
ffffffffc0203d5e:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc0203d62:	05e00413          	li	s0,94
ffffffffc0203d66:	b565                	j	ffffffffc0203c0e <vprintfmt+0x208>

ffffffffc0203d68 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0203d68:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
ffffffffc0203d6a:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0203d6e:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
ffffffffc0203d70:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0203d72:	ec06                	sd	ra,24(sp)
ffffffffc0203d74:	f83a                	sd	a4,48(sp)
ffffffffc0203d76:	fc3e                	sd	a5,56(sp)
ffffffffc0203d78:	e0c2                	sd	a6,64(sp)
ffffffffc0203d7a:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
ffffffffc0203d7c:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
ffffffffc0203d7e:	c89ff0ef          	jal	ra,ffffffffc0203a06 <vprintfmt>
}
ffffffffc0203d82:	60e2                	ld	ra,24(sp)
ffffffffc0203d84:	6161                	addi	sp,sp,80
ffffffffc0203d86:	8082                	ret

ffffffffc0203d88 <strlen>:
 * The strlen() function returns the length of string @s.
 * */
size_t
strlen(const char *s) {
    size_t cnt = 0;
    while (*s ++ != '\0') {
ffffffffc0203d88:	00054783          	lbu	a5,0(a0)
strlen(const char *s) {
ffffffffc0203d8c:	872a                	mv	a4,a0
    size_t cnt = 0;
ffffffffc0203d8e:	4501                	li	a0,0
    while (*s ++ != '\0') {
ffffffffc0203d90:	cb81                	beqz	a5,ffffffffc0203da0 <strlen+0x18>
        cnt ++;
ffffffffc0203d92:	0505                	addi	a0,a0,1
    while (*s ++ != '\0') {
ffffffffc0203d94:	00a707b3          	add	a5,a4,a0
ffffffffc0203d98:	0007c783          	lbu	a5,0(a5)
ffffffffc0203d9c:	fbfd                	bnez	a5,ffffffffc0203d92 <strlen+0xa>
ffffffffc0203d9e:	8082                	ret
    }
    return cnt;
}
ffffffffc0203da0:	8082                	ret

ffffffffc0203da2 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
ffffffffc0203da2:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
ffffffffc0203da4:	e589                	bnez	a1,ffffffffc0203dae <strnlen+0xc>
ffffffffc0203da6:	a811                	j	ffffffffc0203dba <strnlen+0x18>
        cnt ++;
ffffffffc0203da8:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
ffffffffc0203daa:	00f58863          	beq	a1,a5,ffffffffc0203dba <strnlen+0x18>
ffffffffc0203dae:	00f50733          	add	a4,a0,a5
ffffffffc0203db2:	00074703          	lbu	a4,0(a4)
ffffffffc0203db6:	fb6d                	bnez	a4,ffffffffc0203da8 <strnlen+0x6>
ffffffffc0203db8:	85be                	mv	a1,a5
    }
    return cnt;
}
ffffffffc0203dba:	852e                	mv	a0,a1
ffffffffc0203dbc:	8082                	ret

ffffffffc0203dbe <strcpy>:
char *
strcpy(char *dst, const char *src) {
#ifdef __HAVE_ARCH_STRCPY
    return __strcpy(dst, src);
#else
    char *p = dst;
ffffffffc0203dbe:	87aa                	mv	a5,a0
    while ((*p ++ = *src ++) != '\0')
ffffffffc0203dc0:	0005c703          	lbu	a4,0(a1)
ffffffffc0203dc4:	0785                	addi	a5,a5,1
ffffffffc0203dc6:	0585                	addi	a1,a1,1
ffffffffc0203dc8:	fee78fa3          	sb	a4,-1(a5)
ffffffffc0203dcc:	fb75                	bnez	a4,ffffffffc0203dc0 <strcpy+0x2>
        /* nothing */;
    return dst;
#endif /* __HAVE_ARCH_STRCPY */
}
ffffffffc0203dce:	8082                	ret

ffffffffc0203dd0 <strcmp>:
int
strcmp(const char *s1, const char *s2) {
#ifdef __HAVE_ARCH_STRCMP
    return __strcmp(s1, s2);
#else
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc0203dd0:	00054783          	lbu	a5,0(a0)
        s1 ++, s2 ++;
    }
    return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0203dd4:	0005c703          	lbu	a4,0(a1)
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc0203dd8:	cb89                	beqz	a5,ffffffffc0203dea <strcmp+0x1a>
        s1 ++, s2 ++;
ffffffffc0203dda:	0505                	addi	a0,a0,1
ffffffffc0203ddc:	0585                	addi	a1,a1,1
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc0203dde:	fee789e3          	beq	a5,a4,ffffffffc0203dd0 <strcmp>
    return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0203de2:	0007851b          	sext.w	a0,a5
#endif /* __HAVE_ARCH_STRCMP */
}
ffffffffc0203de6:	9d19                	subw	a0,a0,a4
ffffffffc0203de8:	8082                	ret
ffffffffc0203dea:	4501                	li	a0,0
ffffffffc0203dec:	bfed                	j	ffffffffc0203de6 <strcmp+0x16>

ffffffffc0203dee <strncmp>:
 * the characters differ, until a terminating null-character is reached, or
 * until @n characters match in both strings, whichever happens first.
 * */
int
strncmp(const char *s1, const char *s2, size_t n) {
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc0203dee:	c20d                	beqz	a2,ffffffffc0203e10 <strncmp+0x22>
ffffffffc0203df0:	962e                	add	a2,a2,a1
ffffffffc0203df2:	a031                	j	ffffffffc0203dfe <strncmp+0x10>
        n --, s1 ++, s2 ++;
ffffffffc0203df4:	0505                	addi	a0,a0,1
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc0203df6:	00e79a63          	bne	a5,a4,ffffffffc0203e0a <strncmp+0x1c>
ffffffffc0203dfa:	00b60b63          	beq	a2,a1,ffffffffc0203e10 <strncmp+0x22>
ffffffffc0203dfe:	00054783          	lbu	a5,0(a0)
        n --, s1 ++, s2 ++;
ffffffffc0203e02:	0585                	addi	a1,a1,1
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc0203e04:	fff5c703          	lbu	a4,-1(a1)
ffffffffc0203e08:	f7f5                	bnez	a5,ffffffffc0203df4 <strncmp+0x6>
    }
    return (n == 0) ? 0 : (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0203e0a:	40e7853b          	subw	a0,a5,a4
}
ffffffffc0203e0e:	8082                	ret
    return (n == 0) ? 0 : (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0203e10:	4501                	li	a0,0
ffffffffc0203e12:	8082                	ret

ffffffffc0203e14 <strchr>:
 * The strchr() function returns a pointer to the first occurrence of
 * character in @s. If the value is not found, the function returns 'NULL'.
 * */
char *
strchr(const char *s, char c) {
    while (*s != '\0') {
ffffffffc0203e14:	00054783          	lbu	a5,0(a0)
ffffffffc0203e18:	c799                	beqz	a5,ffffffffc0203e26 <strchr+0x12>
        if (*s == c) {
ffffffffc0203e1a:	00f58763          	beq	a1,a5,ffffffffc0203e28 <strchr+0x14>
    while (*s != '\0') {
ffffffffc0203e1e:	00154783          	lbu	a5,1(a0)
            return (char *)s;
        }
        s ++;
ffffffffc0203e22:	0505                	addi	a0,a0,1
    while (*s != '\0') {
ffffffffc0203e24:	fbfd                	bnez	a5,ffffffffc0203e1a <strchr+0x6>
    }
    return NULL;
ffffffffc0203e26:	4501                	li	a0,0
}
ffffffffc0203e28:	8082                	ret

ffffffffc0203e2a <memset>:
memset(void *s, char c, size_t n) {
#ifdef __HAVE_ARCH_MEMSET
    return __memset(s, c, n);
#else
    char *p = s;
    while (n -- > 0) {
ffffffffc0203e2a:	ca01                	beqz	a2,ffffffffc0203e3a <memset+0x10>
ffffffffc0203e2c:	962a                	add	a2,a2,a0
    char *p = s;
ffffffffc0203e2e:	87aa                	mv	a5,a0
        *p ++ = c;
ffffffffc0203e30:	0785                	addi	a5,a5,1
ffffffffc0203e32:	feb78fa3          	sb	a1,-1(a5)
    while (n -- > 0) {
ffffffffc0203e36:	fec79de3          	bne	a5,a2,ffffffffc0203e30 <memset+0x6>
    }
    return s;
#endif /* __HAVE_ARCH_MEMSET */
}
ffffffffc0203e3a:	8082                	ret

ffffffffc0203e3c <memcpy>:
#ifdef __HAVE_ARCH_MEMCPY
    return __memcpy(dst, src, n);
#else
    const char *s = src;
    char *d = dst;
    while (n -- > 0) {
ffffffffc0203e3c:	ca19                	beqz	a2,ffffffffc0203e52 <memcpy+0x16>
ffffffffc0203e3e:	962e                	add	a2,a2,a1
    char *d = dst;
ffffffffc0203e40:	87aa                	mv	a5,a0
        *d ++ = *s ++;
ffffffffc0203e42:	0005c703          	lbu	a4,0(a1)
ffffffffc0203e46:	0585                	addi	a1,a1,1
ffffffffc0203e48:	0785                	addi	a5,a5,1
ffffffffc0203e4a:	fee78fa3          	sb	a4,-1(a5)
    while (n -- > 0) {
ffffffffc0203e4e:	fec59ae3          	bne	a1,a2,ffffffffc0203e42 <memcpy+0x6>
    }
    return dst;
#endif /* __HAVE_ARCH_MEMCPY */
}
ffffffffc0203e52:	8082                	ret

ffffffffc0203e54 <memcmp>:
 * */
int
memcmp(const void *v1, const void *v2, size_t n) {
    const char *s1 = (const char *)v1;
    const char *s2 = (const char *)v2;
    while (n -- > 0) {
ffffffffc0203e54:	c205                	beqz	a2,ffffffffc0203e74 <memcmp+0x20>
ffffffffc0203e56:	962e                	add	a2,a2,a1
ffffffffc0203e58:	a019                	j	ffffffffc0203e5e <memcmp+0xa>
ffffffffc0203e5a:	00c58d63          	beq	a1,a2,ffffffffc0203e74 <memcmp+0x20>
        if (*s1 != *s2) {
ffffffffc0203e5e:	00054783          	lbu	a5,0(a0)
ffffffffc0203e62:	0005c703          	lbu	a4,0(a1)
            return (int)((unsigned char)*s1 - (unsigned char)*s2);
        }
        s1 ++, s2 ++;
ffffffffc0203e66:	0505                	addi	a0,a0,1
ffffffffc0203e68:	0585                	addi	a1,a1,1
        if (*s1 != *s2) {
ffffffffc0203e6a:	fee788e3          	beq	a5,a4,ffffffffc0203e5a <memcmp+0x6>
            return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0203e6e:	40e7853b          	subw	a0,a5,a4
ffffffffc0203e72:	8082                	ret
    }
    return 0;
ffffffffc0203e74:	4501                	li	a0,0
}
ffffffffc0203e76:	8082                	ret
