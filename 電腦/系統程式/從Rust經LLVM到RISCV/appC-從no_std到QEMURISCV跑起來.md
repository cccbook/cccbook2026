# 附錄 C：從 no_std Rust 到 QEMU RISC-V 跑起第一段機器碼的最小實作指南

## C.0 目標

**從零開始**——**不使用 OS**——**在 QEMU 模擬的 RISC-V 上跑起你自己的機器碼**——**全書的知識的實踐**。

## C.1 專案結構

```text
minimal-rust-riscv/
├── Cargo.toml
├── .cargo/config.toml         ← 交叉編譯設定
├── src/
│   └── main.rs                ← no_std 入口
├── linker.ld                  ← 連結腳本（10.3 節）
└── build.rs                   ← 連結腳本的路徑
```

## C.2 Cargo.toml

```toml
[package]
name = "minimal"
version = "0.1.0"
edition = "2021"

[dependencies]
# 無依賴——最小化

[profile.dev]
panic = "abort"          # panic 直接中止（不回溯——no_std 無 unwind）
```

## C.3 .cargo/config.toml：交叉編譯設定

```toml
[build]
target = "riscv64gc-unknown-none-elf"   # RISC-V 64 位、無 OS

[target.riscv64gc-unknown-none-elf]
rustflags = [
    "-C", "link-arg=-Tlinker.ld",       # 使用我們的連結腳本
    "-C", "link-arg=-nostartfiles",      # 不要 C 的啟動代碼
]
```

## C.4 連結腳本（linker.ld）

```ld
/* 連結腳本——告訴連結器「記憶體的佈局」 */
OUTPUT_ARCH(riscv)
ENTRY(_start)

MEMORY {
    RAM : ORIGIN = 0x80000000, LENGTH = 128M
}

SECTIONS {
    .text : {
        *(.text._start)      /* _start 放最前面！ */
        *(.text*)
    } > RAM
    
    .rodata : { *(.rodata*) } > RAM
    .data : { *(.data*) } > RAM
    
    .bss : {
        __bss_start = .;
        *(.bss*)
        __bss_end = .;
    } > RAM
    
    .stack (NOLOAD) : {
        . = ALIGN(16);
        . += 64K;            /* 64KB 的堆疊 */
        __stack_top = .;
    } > RAM
}
```

* **「_start 放最前面」**——**入口點的位址**（**QEMU 從 0x80000000 開始執行**——4.1 節《從 RISC-V 到 xv6》的呼應）——
* **「堆疊的預留」**——**64KB 的空間**——**sp 要指向 __stack_top**——

## C.5 main.rs：no_std 的最小實現

```rust
#![no_std]
#![no_main]

use core::arch::asm;
use core::panic::PanicInfo;

/// 寫一個字元到 UART（MMIO——4.1 節《從 RISC-V 到 xv6》）
const UART0: *mut u8 = 0x10000000 as *mut u8;

fn putc(c: u8) {
    unsafe {
        UART0.write_volatile(c);   // volatile：不讓編譯器優化掉！
    }
}

fn puts(s: &str) {
    for b in s.bytes() {
        putc(b);
    }
}

/// 從 0x80000000 開始執行（QEMU 的入口）
#[no_mangle]
pub extern "C" fn _start() -> ! {
    // 初始化 sp（堆疊指標）
    unsafe {
        asm!(
            "la sp, __stack_top",   // 載入堆疊頂端位址
        );
    }
    
    // 設定 mtvec（M-mode 的 trap 向量——簡單處理）
    // ...（可省略——最小版不處理 trap）
    
    // ★ 你的第一行程式碼！
    puts("Hello from bare-metal Rust on RISC-V!\n");
    
    // 無限循環（沒有 OS 可以返回）
    loop {
        // busy loop——或 wfi（等待中斷）
        unsafe { asm!("wfi"); }
    }
}

#[panic_handler]
fn panic(_info: &PanicInfo) -> ! {
    puts("PANIC!\n");
    loop {}
}
```

* **`#![no_std]` + `#![no_main]`**——**10.3 節**：**「沒有標準函式庫、自訂入口」——
* **`UART0` 的 MMIO**——**4.1 節《從 RISC-V 到 xv6》的 UART0 位址——**「寫這個位址 = 發送字元」——
* **`write_volatile`**——**「不讓編譯器優化掉這次寫入」——**「MMIO 的必要」**（4.1 節《從瀏覽器到伺服器》volatile）——
* **`_start` 的 asm**——**「設定 sp——**組語的最後一跳**（4.2 節《從 RISC-V 到 xv6》）——

## C.6 編譯與執行

```bash
# 編譯
cargo build --release

# 產物：target/riscv64gc-unknown-none-elf/release/minimal
# 這是一個 ELF 執行檔——裸機的！

# 在 QEMU 中執行
qemu-system-riscv64 \
    -machine virt \
    -nographic \
    -bios none \
    -kernel target/riscv64gc-unknown-none-elf/release/minimal

# 預期輸出：
# Hello from bare-metal Rust on RISC-V!
```

* **`-bios none`**——**「不要 OpenSBI 韌體——**直接跑我們的核心**——
* **`-nographic`**——**「序列埠映射到終端機——**putc 的字元會出現在你的終端機**——
* **「Hello from bare-metal Rust」的出現 = 全書的實踐成果**——

## C.7 你做了什麼：回顧

```text
你剛剛完成了：
  1. no_std Rust（10.3 節）——脫離 OS
  2. 連結腳本（10.3 節）——定義記憶體地圖
  3. MMIO UART（4.1 節《從 RISC-V 到 xv6》）——硬體輸出
  4. 組語設定 sp（4.2 節《從瀏覽器到伺服器》）——堆疊初始化
  5. QEMU 載入 ELF（10.1 節）——模擬器執行
  
→ 「從 Rust 源碼到裸機執行的完整鏈——
   「沒有 OS、沒有框架——
   「只有 Rust + LLVM + RISC-V」——
   「全書知識的實踐」——
   
下一步：
  - 加入 trap 處理（從 RISC-V 到 xv6》3 章）
  - 加入 heap allocator（第九章的 lean_object 思想）
  - 加入簡單的 shell（從 RISC-V 到 xv6》的 shell）
  → 「你的 mini-OS 的起點」
```

## C.8 除錯

```bash
# GDB 連接 QEMU
qemu-system-riscv64 ... -s -S &
riscv64-unknown-elf-gdb target/.../minimal
(gdb) target remote localhost:1234
(gdb) b _start
(gdb) c
(gdb) info registers sp ra
(gdb) x/10i $pc           # 看當前的指令
→ 「與《從 RISC-V 到 xv6》附錄 B 的呼應——
   「單步追蹤——
   「親眼看見每一條指令的執行」——
   「編譯器輸出的機器碼在真實（模擬）硬體上運行」——
   「全書的閉環：Rust → LLVM → RISC-V → 執行」——
```
