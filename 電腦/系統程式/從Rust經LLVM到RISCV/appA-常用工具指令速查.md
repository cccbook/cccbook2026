# 附錄 A：常用 rustc、cargo 與 llvm 工具指令速查

## A.1 rustc：查看中間表示

```bash
# 產生 MIR（借用檢查的 IR——3.1 節）
rustc --emit=mir file.rs -o file.mir

# 產生 LLVM IR（5.1 節）
rustc --emit=llvm-ir file.rs -o file.ll
# 或：
cargo rustc -- --emit=llvm-ir

# 產生 Assembly（RISC-V——9.1 節）
rustc --emit=asm --target=riscv64gc-unknown-linux-gnu file.rs

# 產生全部
rustc --emit=mir,llvm-ir,asm,link file.rs

# 印出優化後的 LLVM IR（6 章的最佳化）
rustc -C opt-level=3 --emit=llvm-ir file.rs

# 指定目標架構
rustc --target riscv64gc-unknown-linux-elf -C opt-level=2 file.rs

# 顯示 MIR（更友善的格式）
rustc -Zunpretty=mir file.rs          # nightly only
rustc -Zunpretty=hir file.rs          # HIR 的印出

# 靜態 vs 動態連結
rustc -C prefer-dynamic=true file.rs  # 動態連結
rustc -C target-feature=+crt-static file.rs  # 靜態連結（10.3 節）
```

## A.2 cargo：建置與分析

```bash
cargo build --release              # -O3 等級（6.3 節）
cargo build --release --target riscv64gc-unknown-linux-gnu   # 交叉編譯

# 產生 LLVM IR（release 優化後）
cargo rustc --release -- --emit=llvm-ir

# 查看編譯時間
cargo build --release --timings

# 體積分析
cargo bloat --release              # 哪些函式佔了多少空間
cargo asm --release my_func        # 反組譯特定函式
```

## A.3 LLVM 工具鏈

```bash
# llvm-as：.ll → .bc（位元碼）
llvm-as file.ll -o file.bc

# llvm-dis：.bc → .ll（位元碼 → 文字）
llvm-dis file.bc -o file.ll

# llc：LLVM IR → 目標機器碼
llc file.ll -march=riscv64 -o file.s

# llvm-objdump：反組譯
llvm-objdump -d binary.elf          # 反組譯代碼段
llvm-objdump -d -S binary.elf      # 反組譯 + 對照源碼

# llvm-readobj / readelf：ELF 結構
llvm-readelf -h binary.elf          # ELF header
llvm-readelf -S binary.elf          # 區段列表
llvm-readelf -s binary.elf          # 符號表
llvm-readelf -r binary.elf          # 重定位資訊

# llvm-mca：機器碼分析（週期估算）
llvm-mca -mcpu=generic-rv64 file.s
```

## A.4 其他有用的工具

```bash
# objdump（GNU 工具鏈的版本）
riscv64-unknown-elf-objdump -d binary.elf

# nm：符號表
nm binary.elf                       # 列出所有符號
nm -C binary.elf                    # demangle（可讀名稱）

# size：各區段的大小
size binary.elf                     # text/data/bss 的大小

# strace：系統呼叫追蹤
strace ./my_program                 # 看有哪些系統呼叫

# perf：效能剖析
perf stat ./my_program              # 硬體計數器
perf record + perf report           # 熱點分析
```
