# lab4实验报告
## Exercise1
1. 代码实现  
   ```
   alloc_proc(void)
   {
       struct proc_struct *proc = kmalloc(sizeof(struct proc_struct));
       if (proc != NULL)
       {
           // LAB4:EXERCISE1 2313265
           proc->state = PROC_UNINIT;    // 进程状态为未初始化
           proc->pid = -1;               // 初始pid设为-1，表示未分配
           proc->runs = 0;               // 运行次数初始化为0
           proc->kstack = 0;             // 内核栈初始为0
           proc->need_resched = 0;       // 不需要调度
           proc->parent = NULL;          // 父进程为空
           proc->mm = NULL;              // 内存管理结构为空
           memset(&(proc->context), 0, sizeof(struct context)); // 上下文清零
           proc->tf = NULL;              // 陷阱帧为空
           proc->pgdir = 0;              // 页目录为空，使用0而不是NULL
           proc->flags = 0;              // 标志位清零
           memset(proc->name, 0, PROC_NAME_LEN); // 进程名清零
           list_init(&(proc->list_link));
           list_init(&(proc->hash_link));
       }
       return proc;
   }
   ```   
2. 设计实现过程：
   - 内存分配：使用*kmalloc*分配*proc_struct*结构体大小的内存
   - 状态初始化：将进程状态设为*PROC_UNINIT*，表示进程尚未初始化完成
   - 标识符初始化：将*pid*设为-1，表示尚未分配有效进程ID
   - 运行统计：*runs*初始化为 0，记录进程运行次数
   - 内核栈：*kstack*设为 0，表示尚未分配内核栈
   - 调度标志：*need_resched*设为 0，表示不需要立即调度
   - 关系指针：*parent*设为 NULL，表示没有父进程
   - 内存管理：*mm*设为NULL，内核线程不管理用户空间内存
   - 上下文和陷阱帧：清零上下文结构，陷阱帧指针设为NULL
   - 页目录：*pgdir*设为 0，内核线程使用内核页表
   - 其他字段：标志位清零，进程名清零，初始化链表节点  
3. 请说明*proc_struct*中*struct context context*和*struct trapframe \*tf*成员变量含义和在本实验中的作用是啥？（提示通过看代码和编程调试可以判断出来）

   1. *struct context context*                       
      context是保存进程执行的上下文，也就是关键的几个寄存器的值。可用于在进程切换中还原之前的运行状态。在通过*proc_run*切换到CPU上运行时，需要调用*switch_to*将原进程的寄存器保存，以便下次切换回去时读出，保持之前的状态。
   
   
   2. *struct trapframe \*tf*   
      保存了进程的中断帧（32个通用寄存器、异常相关的寄存器）。在进程从用户空间跳转到内核空间时，系统调用会改变寄存器的值。我们可以通过调整中断帧来使的系统调用返回特定的值。比如可以利用s0和s1传递线程执行的函数和参数；在创建子线程时，会将中断帧中的a0设为0。

## Exercise2
1. 代码实现
    ```    
    // LAB4:EXERCISE2 2313265
    // 1. call alloc_proc to allocate a proc_struct
    if ((proc = alloc_proc()) == NULL) {
        goto fork_out;
    }
    
    // 2. call setup_kstack to allocate a kernel stack for child process
    if (setup_kstack(proc) != 0) {
        goto bad_fork_cleanup_proc;
    }
    
    // 3. call copy_mm to dup OR share mm according clone_flag
    if (copy_mm(clone_flags, proc) != 0) {
        goto bad_fork_cleanup_kstack;
    }
    
    // 4. call copy_thread to setup tf & context in proc_struct
    copy_thread(proc, stack, tf);
    
    // 5. insert proc_struct into hash_list && proc_list
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        proc->pid = get_pid();
        hash_proc(proc);
        list_add(&proc_list, &(proc->list_link));
        nr_process++;
    }
    local_intr_restore(intr_flag);
    
    // 6. call wakeup_proc to make the new child process RUNNABLE
    wakeup_proc(proc);
    
    // 7. set ret vaule using child proc's pid
    ret = proc->pid;
    ```
2. 实现步骤讲解  
   - 步骤1：分配进程控制块
   ```
   if ((proc = alloc_proc()) == NULL) {
       goto fork_out;
   }
   ```
   调用 alloc_proc() 分配并初始化进程控制块
   如果分配失败，直接返回错误码
   
   - 步骤2：分配内核栈
   ```
   if (setup_kstack(proc) != 0) {
       goto bad_fork_cleanup_proc;
   }
   ```
   调用 setup_kstack() 为子进程分配内核栈空间
   如果分配失败，跳转到清理代码释放进程控制块
   
   - 步骤3：复制内存管理信息
   ```
   if (copy_mm(clone_flags, proc) != 0) {
       goto bad_fork_cleanup_kstack;
   }
   ```
   根据 clone_flags 决定是共享还是复制内存管理结构
   对于内核线程，mm 为 NULL，实际上不执行操作
   如果失败，跳转到清理代码释放内核栈
   
   - 步骤4：设置陷阱帧和上下文
   ```
   copy_thread(proc, stack, tf);
   ```
   复制父进程的陷阱帧到子进程的内核栈顶
   设置子进程的上下文信息
   设置返回地址和栈指针
   
   - 步骤5：插入进程列表（原子操作）
   ```
   bool intr_flag;
   local_intr_save(intr_flag);
   {
       proc->pid = get_pid();
       hash_proc(proc);
       list_add(&proc_list, &(proc->list_link));
       nr_process++;
   }
   local_intr_restore(intr_flag);
   ```
   禁用中断确保操作的原子性
   调用*get_pid()*分配唯一进程ID
   将进程添加到哈希表和进程链表
   增加进程计数
   恢复中断
   
   - 步骤6：唤醒新进程
   ```
   wakeup_proc(proc);
   ```
   设置进程状态为*PROC_RUNNABLE*
   使新进程可以被调度器选择运行
   
   - 步骤7：返回进程ID
   ```
   ret = proc->pid;
   ```
   返回新创建进程的PID作为函数返回值

   错误处理机制
   ```
   bad_fork_cleanup_kstack:
       put_kstack(proc);
   bad_fork_cleanup_proc:
       kfree(proc);
       goto fork_out;
   ```
   提供两级清理机制：
   bad_fork_cleanup_kstack：释放内核栈
   bad_fork_cleanup_proc：释放进程控制块

3. ucore是否做到给每个新fork的线程一个唯一的id？请说明你的分析和理由。
   - *Get_pid*这个函数完成了对于pid的分配。分析其逻辑：
     *last_pid*是上一个分配的pid号，当*get_pid*函数被调用的时候，首先会检查是否*last_pid*超过了最大的pid值（*MAX_PID*）。如果超过了，将*last_pid*重新设置为1，从头开始分配。
   - 如果*last_pid*没有超过最大值，就进入内部的循环结构。在循环中，它遍历进程列表，检查是否有其他进程已经使用了当前的*last_pid*。如果发现有其他进程使用了相同的pid，就将*last_pid*递增，并继续检查。如果没有找到其他进程使用当前的 last_pid ，则说明*last_pid*是唯一的，函数返回该值。
   - 综上所述，该函数的主要流程为：遍历每一个pid号，找到第一个当前没有被其他进程使用的pid号，即为我们得到的pid号。这样可以保证我们每个新fork的线程都是唯一的id号。  

## Exercise3  
1. 代码实现
   ```
   void proc_run(struct proc_struct *proc)
   {
       if (proc != current)
       {
           // LAB4:EXERCISE3 2313265
           bool intr_flag;
           struct proc_struct *prev = current, *next = proc;
           
           // 禁用中断
           local_intr_save(intr_flag);
           {
               // 切换当前进程为要运行的进程
               current = proc;
               
               // 切换页表，使用新进程的地址空间
               // 注意：对于内核线程，pgdir 可能为0，这时不需要切换
               if (next->pgdir != 0) {
                   lcr3(next->pgdir);
               }
               
               // 实现上下文切换
               switch_to(&(prev->context), &(next->context));
           }
           // 允许中断
           local_intr_restore(intr_flag);
       }
   }
   ```
2. 实现过程
   1. 检查是否需要切换
   ```
   if (proc != current)
   ```
      - 目的：避免不必要的进程切换开销
      - 作用：如果要切换的进程就是当前正在运行的进程，直接返回
   
   2. 保存中断状态并禁用中断  
   ```
   bool intr_flag;
   local_intr_save(intr_flag);
   ```
      - 目的：确保进程切换的原子性
      - 作用：防止在切换过程中被中断打断，造成状态不一致
   
   3. 更新当前进程指针  
   ```
   current = proc;
   ```
      - 目的：更新全局当前进程指针
      - 作用：让系统知道现在哪个进程在运行
   
   4. 切换页表
   ```
   if (next->pgdir != 0) {
       lcr3(next->pgdir);
   }
   ```
      - 目的：切换地址空间
      - 设计考虑：
   内核线程的 pgdir 通常为 0，使用内核页表；
   只有用户进程才需要切换页表；
   避免不必要的页表切换开销。
   
   5. 执行上下文切换
   ```
   switch_to(&(prev->context), &(next->context));
   ```
      - 目的：保存当前进程状态，恢复新进程状态
      - 作用：
   保存 prev 进程的寄存器状态到其*context*中；
   从 next 进程的*context*恢复寄存器状态；
   实际切换发生在*switch_to*汇编函数中。
   
   6. 恢复中断  
   ```
   local_intr_restore(intr_flag);
   ```
      - 目的：恢复之前的中断状态
      - 作用：允许系统继续响应中断  
3. 在本实验的执行过程中，创建且运行了几个内核线程？  
   在本实验的执行过程中，创建且运行了2个内核线程：
   - *idleproc*：第一个内核进程，完成内核中各个子系统的初始化，之后立即调度，执行其他进程。
   - *initproc*：用于完成实验的功能而调度的内核进程。
## 实验结果  
```  
check_alloc_page() succeeded!
check_pgdir() succeeded!
check_boot_pgdir() succeeded!
use SLOB allocator
kmalloc_init() succeeded!
check_vma_struct() succeeded!
check_vmm() succeeded.
alloc_proc() correct!
++ setup timer interrupts
this initproc, pid = 1, name = "init"
To U: "Hello world!!".
To U: "en.., Bye, Bye. :)"
kernel panic at kern/process/proc.c:362:
    process exit!!.

Welcome to the kernel debug monitor!!
Type 'help' for a list of commands.  
```
```
riscv64-unknown-elf-ld: removing unused section '.text.strncpy' in file 'obj/libs/string.o'
riscv64-unknown-elf-ld: removing unused section '.text.strfind' in file 'obj/libs/string.o'
riscv64-unknown-elf-ld: removing unused section '.text.strtol' in file 'obj/libs/string.o'
riscv64-unknown-elf-ld: removing unused section '.text.memmove' in file 'obj/libs/string.o'
gmake[1]: Entering directory '/mnt/c/Users/黄子豪/Desktop/操作系统实验报告/labcode/labcode/lab4' + cc kern/init/entry.S + cc kern/init/init.c + cc kern/libs/readline.c + cc kern/libs/stdio.c + cc kern/debug/kdebug.c + cc kern/debug/kmonitor.c + cc kern/debug/panic.c + cc kern/driver/clock.c + cc kern/driver/console.c + cc kern/driver/dtb.c + cc kern/driver/intr.c + cc kern/driver/picirq.c + cc kern/trap/trap.c + cc kern/trap/trapentry.S + cc kern/mm/default_pmm.c + cc kern/mm/kmalloc.c + cc kern/mm/pmm.c + cc kern/mm/vmm.c + cc kern/process/entry.S + cc kern/process/proc.c + cc kern/process/switch.S + cc kern/schedule/sched.c + cc libs/hash.c + cc libs/printfmt.c + cc libs/string.c + ld bin/kernel riscv64-unknown-elf-objcopy bin/kernel --strip-all -O binary bin/ucore.img gmake[1]: Leaving directory '/mnt/c/Users/黄子豪/Desktop/操作系统实验报告/labcode/labcode/lab4'
  -check alloc proc:                         OK
  -check initproc:                           OK
Total Score: 30/30
```  
## Challenge

### 问题1
说明语句*local_intr_save(intr_flag);....local_intr_restore(intr_flag);*是如何实现开关中断的？  
  
   1. 背景：RISC-V 中断开关机制  

   RISC-V 通过*supervisor*模式的*sstatus CSR*寄存器控制中断开关，其中 SSTATUS_SIE 位用于控制是否允许中断：
   - SIE = 1 表示允许中断
   - SIE = 0 表示禁止中断
   
   *intr_disable()*会清除 SIE 位，从而关闭中断；*intr_enable()*会设置 SIE 位，从而开启中断。

   2. *local_intr_save*的实现机制
   
   *local_intr_save(x)*展开后调用 __intr_save()：  
   ```
   static inline bool __intr_save(void) {
       if (read_csr(sstatus) & SSTATUS_SIE) {
           intr_disable();
           return 1;
       }
       return 0;
   }
   ```

   它的行为是：
      1. 检查当前是否开启中断
      2. 若开启，则关闭中断并返回 1
      3. 若原本就关闭，则返回 0

   因此*local_intr_save*会关闭中断，并记录原来的中断状态。
   3. *local_intr_restore*的实现机制
   ```
   local_intr_restore(x) 展开为 __intr_restore(x)：
   static inline void __intr_restore(bool flag) {
       if (flag) {
           intr_enable();
       }
   }
   ```
   它的行为是：
      1. 如果 x=1，表示之前开启过中断，则重新打开中断
      2. 如果 x=0，表示之前中断就是关闭状态，则不执行任何操作  

   从而保证恢复的是“原本的状态”，不会破坏外层的中断屏蔽逻辑。
   4. *local_intr_save/restore* 实现的核心思想
   
   这两个函数共同实现了临界区的中断屏蔽：
      - 进入临界区前：*local_intr_save()* 关闭中断，但记录原状态
      - 离开临界区后：*local_intr_restore()* 恢复中断到之前的状态

   这样可以保证：
      - 临界区不会被中断打断
      - 若外层本来就关闭中断，它不会被意外打开  
### 问题2 
*get_pte()* 函数中有两段形式类似的代码，结合sv32，sv39，sv48的异同，解释这两段代码为什么如此相像。

1．为什么 get_pte() 里出现两段相似的代码？

   第一段：找到 PGD（第 1 级页表）项，必要时分配
   ```
   pde_t *pdep1 = &pgdir[PDX1(la)];
   if (!(*pdep1 & PTE_V)) {
       struct Page *page;
       if (!create || (page = alloc_page()) == NULL) {
           return NULL;
       }
       set_page_ref(page, 1);
       uintptr_t pa = page2pa(page);
       memset(KADDR(pa), 0, PGSIZE);
       *pdep1 = pte_create(page2ppn(page), PTE_U | PTE_V);
   }
   ```
   第二段：找到 PMD（第 2 级页表）项，必要时分配
   ```
   pde_t *pdep0 = &((pte_t *)KADDR(PDE_ADDR(*pdep1)))[PDX0(la)];
   if (!(*pdep0 & PTE_V)) {
       struct Page *page;
       if (!create || (page = alloc_page()) == NULL) {
           return NULL;
       }
       set_page_ref(page, 1);
       uintptr_t pa = page2pa(page);
       memset(KADDR(pa), 0, PGSIZE);
       *pdep0 = pte_create(page2ppn(page), PTE_U | PTE_V);
   }
   ```
2. 为什么两段代码结构如此相像？

因为 RISC-V 分页是“多级页表循环模板”

分页机制（SV32 / SV39 / SV48）虽然级数不同，但基本原理是一模一样的：它们全部是“多级页表”结构

|模式|虚拟地址长度|级数|每级索引位数|
|:-:|:-:|:-:|:-:|
|SV32|32 bits|2 级|10 + 10 + 12|
|SV39|39 bits|3 级|9 + 9 + 9 + 12|
|SV48|48 bits|4 级|9 + 9 + 9 + 9 + 12|

当前的*ucore-on-riscv*用的是 SV39（3 级页表），但为了简化，实验代码只实现了 后两级（L1 + L0）：PGD → PMD → PTE（最终页表项）

本质就是按虚拟地址分段索引多级页表

而每一级的处理逻辑完全一致：
1. 计算索引（PDX1、PDX0……）
2. 检查该级页表项是否有效
3. 无效且需要创建 → 分配物理页作为下一层页表
4. 清零并填写为有效项
5. 跳到下一层页表
因此你看到 两段代码几乎一样，只是：
- 第一段处理 第 1 级页表（PGD）
- 第二段处理 第 0 级页表（PMD）

如果是完整的 SV39/SV48，需要写出更多层，代码会有 3 段、4 段，而且全都长得一样。

3. SV32、SV39、SV48 为什么相似？

这是因为RISC-V 设计哲学是“扩展级数但保持相同结构”：
- 每一层都用 PPN（页号）指向下一层页表
- 每一层页表都是 4096B = 512 个项（SV39/SV48）或 1024 个项（SV32）
- 每一层的结构完全一样，只有级数不同

因此，无论你是 2 层 / 3 层 / 4 层，只要你要“下钻”一层页表，你都要重复同样的逻辑：
检查是否存在 → 分配页表页 → 清零 → 写入有效页表项 → 下一层
这就是为什么*get_pte()*的两段代码长得一样。
### 问题3  

目前*get_pte()*函数将页表项的查找和页表项的分配合并在一个函数里，你认为这种写法好吗？有没有必要把两个功能拆开？  

1. 当前写法的特点：查找 与 创建 合并在 get_pte() 中

pte_t *ptep = get_pte(pgdir, la, create);

- create = 0 ：只查找，不创建
+ create = 1 ：找不到就分配页表

2. 优点
   - 简洁：一个函数干完查找和必要分配。
   - 常见模式：Linux 中的 walk_page_range 也采用类似逻辑。
   - 减少重复代码：否则每次 page_insert / boot_map_segment 都要写额外逻辑。
3. 缺点
   - 函数职责不够单一：违反 Single Responsibility Principle
   - 难以调试：你有时只想查，但它可能会修改页表。
   - 无法独立遍历页表层级，造成某些高级功能实现困难（如页表检查、统计）。
4. 是否有必要拆分？（从工程角度分析）

可以拆分为两个函数：
1. 查找页表项（不创建）
pte_t *lookup_pte(pgdir, la);
2. 保证页表项存在（需要时创建）
pte_t *ensure_pte(pgdir, la);

5. 这样做的典型好处
- 页表遍历更加明确
- 便于实现 “只读页表遍历工具”
- 便于未来扩展 SV48、HugePage、按需加载（demand paging）

但是在教学/实验 OS 中不拆也完全没问题
ucore / xv6 / Pintos 等教学 OS 都喜欢把查找与创建放在同一个函数中：简化逻辑
## 知识点
### 重要知识点对比分析
1. 进程控制块
   1. 知识点
   - 进程表(process table)的概念
   - PCB包含程序计数器、堆栈指针、寄存器、进程状态等信息
   - 操作系统通过PCB管理和跟踪所有进程
   2. 实验实现：
   - struct proc_struct结构体作为PCB
   - 包含context（上下文）、tf（陷阱帧）、cr3（页表基址）等关键字段
   - alloc_proc函数负责PCB的分配和初始化
   3. 关系与差异：
   - 原理描述PCB的通用概念，实验实现具体的数据结构
   - 实验需要考虑RISC-V架构特定的寄存器布局
2. 进程创建
   1. 知识点
   - 进程创建是操作系统的基本功能
   - UNIX中使用fork创建新进程
   - 父进程与子进程的关系
   2. 实验实现：
   - do_fork函数实现进程创建
   - 分配内核栈、复制上下文、设置陷阱帧
   - 为每个新进程分配唯一的pid
   3. 关系与差异：
   - 原理关注fork的语义，实验关注具体实现细节
   - 实验中创建的是内核线程，而非完整的用户进程
3. 进程切换与上下文保存
   1. 知识点：
   - 进程状态转换（运行、就绪、阻塞）
   - 上下文切换的必要性：保存当前进程状态，恢复下一个进程状态
   2. 实验实现：
   - proc_run函数实现进程切换
   - switch_to汇编代码处理寄存器保存/恢复
   - 使用local_intr_save/restore保护关键代码段
   3. 关系与差异：
   - 原理描述为什么需要上下文切换，实验展示如何实现
   - 实验涉及架构特定的上下文保存格式
4. 分页机制与页表管理
   1. 知识点：
   - 虚拟地址到物理地址的转换
   - 页表的作用和结构
   2. 实验实现：
   - get_pte函数处理页表项查找和分配
   - 支持sv32/sv39/sv48等不同分页模式
   - 进程切换时切换页表（修改SATP寄存器）
   3. 关系与差异：
   - 原理讲解通用的分页概念，实验针对RISC-V架构实现
   - 实验需要处理多级页表的细节  
### 实验缺失知识点
1. 进程状态模型与状态转换
   1. 原理重要性：进程管理的核心概念
   2. 缺失内容：
   - 完整的进程状态：创建、就绪、运行、阻塞、终止
   - 状态转换的条件和时机
   - 进程阻塞和唤醒机制
2. 进程调度算法
   1. 原理重要性：决定系统性能和响应性的关键
   2. 缺失内容：
   - 调度策略（FCFS、轮转、优先级等）
   - 调度队列管理
   - 调度时机和调度器实现
3. 进程终止与资源回收
   1. 原理重要性：防止资源泄漏的关键
   2. 缺失内容：
   - 进程退出处理
   - 资源释放（内存、文件描述符等）
   - 僵尸进程处理和wait系统调用
4. 进程层次结构
   1. 原理重要性：UNIX-like系统的特征
   2. 缺失内容：
   - 进程树结构
   - 父子进程关系
   - 进程组和会话管理