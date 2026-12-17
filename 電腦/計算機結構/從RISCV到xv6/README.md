# 從 RISC-V 到 xv6：精簡指令集與現代作業系統核心的故事

> 從一顆精簡指令集處理器的暫存器與指令編碼出發，穿過特權模式切換、虛擬記憶體分頁與中斷陷阱，一路走進 xv6 作業系統的行程排程、系統呼叫、檔案系統與同步機制——看懂作業系統如何把裸機變成可運作的多工世界。

## 前言：從一顆裸晶片到第一個「Hello, xv6」

* [0.1-為什麼選 RISC-V 搭配 xv6 讀懂作業系統？](00.1-為什麼選RISCV搭配xv6讀懂作業系統.md)
* [0.2-硬體契約與軟體抽象：ISA 如何成為作業系統的翻譯官](00.2-硬體契約與軟體抽象-ISA如何成為作業系統的翻譯官.md)
* [0.3-本書閱讀地圖：從「機器指令與暫存器」走向「行程、檔案與鎖」](00.3-本書閱讀地圖-從機器指令與暫存器走向行程-檔案與鎖.md)

## 第一部：硬體的語言——RISC-V 架構與特權世界

* 第1章-精簡指令集的哲學——RV32I / RV64I 與暫存器
    * [1.1-32 個通用暫存器與呼叫慣例（Calling Convention）：ra、sp、a0-a7 與 s0-s11 的分工](01.1-32個通用暫存器與呼叫慣例-ra-sp-a0a7與s0s11的分工.md)
    * [1.2-指令格式與立即數解碼：R-type、I-type、S-type、B-type、U-type 與 J-type](01.2-指令格式與立即數解碼-R-type-I-type-S-type-B-type-U-type與J-type.md)
    * [1.3-算術邏輯、分支跳轉與載入儲存：沒有複雜定址模式的世界如何寫程式？](01.3-算術邏輯-分支跳轉與載入儲存-沒有複雜定址模式的世界如何寫程式.md)

* 第2章-特權級別與控制狀態暫存器（CSR）
    * [2.1-三種特權模式：Machine（M-mode）、Supervisor（S-mode）與 User（U-mode）](02.1-三種特權模式-Machine-Supervisor與User.md)
    * [2.2-關鍵 CSR 暫存器：mstatus、sstatus、sepc、scause、stvec 與 satp](02.2-關鍵CSR暫存器-mstatus-sstatus-sepc-scause-stvec與satp.md)
    * [2.3-實體記憶體保護（PMP）與硬體邊界：為什麼使用者程式不能直接碰核心？](02.3-實體記憶體保護PMP與硬體邊界-為什麼使用者程式不能直接碰核心.md)

* 第3章-陷阱、例外與中斷——從硬體事件走進核心入口
    * [3.1-同步例外（Exception）與非同步中斷（Interrupt）：系統呼叫、缺頁與時鐘滴答的差異](03.1-同步例外與非同步中斷-系統呼叫-缺頁與時鐘滴答的差異.md)
    * [3.2-Trap 向量與 trapframe：跳進核心前，哪些暫存器必須立刻存起來？](03.2-Trap向量與trapframe-跳進核心前哪些暫存器必須立刻存起來.md)
    * [3.3-ecall 與 sret：使用者態與核心態之間的一去一回](03.3-ecall與sret-使用者態與核心態之間的一去一回.md)

## 第二部：喚醒裸機——開機引導與記憶體分頁

* 第4章-上電第一秒——QEMU 模擬器、BootROM 與 _entry
    * [4.1-機器重置後程式從哪裡開始？記憶體位址空間與周邊裝置映射（MMIO）](04.1-機器重置後程式從哪裡開始-記憶體位址空間與周邊裝置映射MMIO.md)
    * [4.2-組合語言與 C 的交接：建立初始堆疊與跳轉到 start() / main()](04.2-組合語言與C的交接-建立初始堆疊與跳轉到start-main.md)
    * [4.3-委派中斷與初始化：從 M-mode 切換到 S-mode 的交棒儀式](04.3-委派中斷與初始化-從M-mode切換到S-mode的交棒儀式.md)

* 第5章-Sv39 分頁機制與虛擬位址翻譯
    * [5.1-三級頁表（Sv39）：39 位元虛擬位址如何拆解成 VPN[2]、VPN[1]、VPN[0] 與偏移量？](05.1-三級頁表Sv39-39位元虛擬位址如何拆解.md)
    * [5.2-頁表項目（PTE）旗標位元：V、R、W、X、U 與 satp 暫存器](05.2-頁表項目PTE旗標位元-V-R-W-X-U與satp暫存器.md)
    * [5.3-TLB（轉譯後備緩衝區）與 sfence.vma：為什麼改完頁表還要刷 TLB？](05.3-TLB與sfencevma-為什麼改完頁表還要刷TLB.md)

* 第6章-xv6 的記憶體版圖——實體頁配置器與核心頁表
    * [6.1-kalloc() 與 kfree()：用閒置頁面串列管理 PHYSTOP 前的實體記憶體](06.1-kalloc與kfree-用閒置頁面串列管理PHYSTOP前的實體記憶體.md)
    * [6.2-核心頁表（Kernel Page Table）與 Trampoline 頁面：高低位址交界處的巧妙設計](06.2-核心頁表與Trampoline頁面-高低位址交界處的巧妙設計.md)
    * [6.3-每個行程獨立的 User Page Table 與位址空間隔離](06.3-每個行程獨立的UserPageTable與位址空間隔離.md)

## 第三部：多工與排程——讓程式輪流使用 CPU

* 第7章-行程控制區塊（struct proc）與生命週期
    * [7.1-行程的六種狀態：UNUSED、USED、SLEEPING、RUNNABLE、RUNNING、ZOMBIE](07.1-行程的六種狀態-UNUSED-USED-SLEEPING-RUNNABLE-RUNNING-ZOMBIE.md)
    * [7.2-fork() 怎麼複製出一個子行程？寫入時複製與頁表拷貝的成本](07.2-fork怎麼複製出一個子行程-寫入時複製與頁表拷貝的成本.md)
    * [7.3-exec() 怎麼把新程式載入記憶體並重設使用者堆疊與參數？](07.3-exec怎麼把新程式載入記憶體並重設使用者堆疊與參數.md)

* 第8章-上下文切換（Context Switch）與排程器（Scheduler）
    * [8.1-swtch() 的秘密：儲存與還原被呼叫者儲存暫存器（Callee-saved Registers）](08.1-swtch的秘密-儲存與還原被呼叫者儲存暫存器.md)
    * [8.2-核心執行緒與使用者執行緒：切換到排程器迴圈時究竟發生了什麼？](08.2-核心執行緒與使用者執行緒-切換到排程器迴圈時究竟發生了什麼.md)
    * [8.3-時鐘中斷（Timer Interrupt）與搶佔式排程：防止單一迴圈餓死整個系統](08.3-時鐘中斷與搶佔式排程-防止單一迴圈餓死整個系統.md)

* 第9章-系統呼叫（System Call）的完整旅程
    * [9.1-使用者程式呼叫 write() 或 fork() 後，如何透過 ecall 進入核心？](09.1-使用者程式呼叫write或fork後如何透過ecall進入核心.md)
    * [9.2-系統呼叫分派表（syscall()）與引數擷取：argint()、argaddr() 與跨頁表複製](09.2-系統呼叫分派表與引數擷取-argint-argaddr與跨頁表複製.md)
    * [9.3-延遲配置（Lazy Allocation）與缺頁處理：先答應分配記憶體，用到時再真正給頁框](09.3-延遲配置與缺頁處理-先答應分配記憶體用到時再真正給頁框.md)

## 第四部：同步、通訊與資料持久化

* 第10章-多核心並發——自旋鎖、睡眠鎖與死鎖
    * [10.1-為什麼需要鎖？多核心同時修改共享資料結構的競爭危害](10.1-為什麼需要鎖-多核心同時修改共享資料結構的競爭危害.md)
    * [10.2-Spinlock（自旋鎖）與中斷開關：push_off() / pop_off() 如何避免中斷死鎖？](10.2-Spinlock與中斷開關-push_off-pop_off如何避免中斷死鎖.md)
    * [10.3-Sleep Lock（睡眠鎖）與 sleep() / wakeup()：等待 I/O 時為什麼不該空轉？](10.3-SleepLock與sleep-wakeup-等待IO時為什麼不該空轉.md)

* 第11章-行程間通訊——Pipe 與主控台輸出
    * [11.1-Pipe（管線）的環形緩衝區設計：piperead() 與 pipewrite() 的同步邏輯](11.1-Pipe的環形緩衝區設計-piperead與pipewrite的同步邏輯.md)
    * [11.2-UART 序列埠與 Console 驅動程式：字元如何從核心印到終端機螢幕？](11.2-UART序列埠與Console驅動程式-字元如何從核心印到終端機螢幕.md)
    * [11.3-檔案描述表（File Descriptor）與 dup()：一切皆檔案的抽象雛形](11.3-檔案描述表與dup-一切皆檔案的抽象雛形.md)

* 第12章-xv6 檔案系統——從磁碟區塊到目錄樹
    * [12.1-磁碟佈局：Boot 區塊、Superblock、Log 區、Inode 區、Bitmap 與 Data 區塊](12.1-磁碟佈局-Boot區塊-Superblock-Log區-Inode區-Bitmap與Data區塊.md)
    * [12.2-緩衝區快取（Buffer Cache / bcache）與 Inode 層：檔案路徑解析（namei()）如何運作？](12.2-緩衝區快取bcache與Inode層-檔案路徑解析namei如何運作.md)
    * [12.3-預寫式日誌（Logging / WAL）：突然斷電或當機時，如何避免檔案系統毀損？](12.3-預寫式日誌Logging-WAL-突然斷電或當機時如何避免檔案系統毀損.md)

## 附錄：動手編譯、除錯與延伸探索

* [附錄 A-在 Linux / macOS 搭建 RISC-V 工具鏈與 QEMU 執行 xv6](appA-在Linux-macOS搭建RISC-V工具鏈與QEMU執行xv6.md)
* [附錄 B-用 GDB 單步追蹤 swtch()、分頁翻譯與系統呼叫](appB-用GDB單步追蹤swtch-分頁翻譯與系統呼叫.md)
* [附錄 C-從 xv6 走向現代作業系統（Linux）：少了哪些機制，又該往哪裡深入？](appC-從xv6走向現代作業系統Linux-少了哪些機制又該往哪裡深入.md)

## 範例程式

本書的範例程式放在 [code/](code/) 資料夾下。
