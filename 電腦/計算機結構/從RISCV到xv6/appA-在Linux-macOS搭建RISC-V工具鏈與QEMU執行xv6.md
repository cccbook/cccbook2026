# 附錄 A：在 Linux / macOS 搭建 RISC-V 工具鏈與 QEMU 執行 xv6

## A.0 目標：半小時內看到 `$`

```bash
# 安裝依賴
# macOS：
brew install riscv-tools qemu        # 或 brew tap riscv-software-src/riscv
# Ubuntu/Debian：
sudo apt install build-essential gdb-multiarch qemu-system-misc \
     gcc-riscv64-unknown-elf binutils-riscv64-unknown-elf

# 取得 xv6
git clone git://github.com/mit-pdos/xv6-riscv.git
cd xv6-riscv

# 編譯並執行
make qemu
# → 成功的話：出現 xv6 kernel is booting → sh → $
ls                       # 試試！
qemu + Ctrl-a x          # 離開 QEMU（先按 Ctrl-a 再按 x）
```

## A.1 環境檢查與常見問題

```bash
riscv64-unknown-elf-gcc --version   # 工具鏈在 PATH？
qemu-system-riscv64 --version       # QEMU 支援 riscv64？
```

| 問題 | 解法 |
|------|------|
| 找不到 riscv64-gcc | macOS 用 `brew install riscv64-elf-gcc`；或從官方 releases 下載工具鏈 |
| QEMU 版本太舊 | xv6 需要 ≥5.1 的 qemu-system-riscv64 |
| make 報大量錯誤 | 檢查 Makefile 的編譯器路徑變數 |
| 編譯成功但 QEMU 黑屏 | 確認 `make qemu`（不是 run）；加 `CPUS=2 make qemu` 測多核 |

## A.2 專案結構導覽（源碼地圖）

```text
xv6-riscv/
├── kernel/                 ★ 核心本體（全書的領土）
│   ├── main.c              ← main()（4.2 節）
│   ├── start.c             ← start()（4.2~4.3 節）
│   ├── entry.S / swtch.S   ← 組語入口與切換（4.2、8.1 節）
│   ├── vm.c                ← 分頁：kvmmap/uvmcreate（第 5~6 章）
│   ├── kalloc.c            ← 頁配置器（6.1 節）
│   ├── proc.c              ← 行程：fork/exec/sched（第 7~8 章）
│   ├── trap.c / traps.S    ← trap 處理（第 3、9 章）
│   ├── syscall.c           ← 分派表（9.2 節）
│   ├── spinlock.c          ← 自旋鎖（10.2 節）
│   ├── pipe.c / console.c  ← pipe 與 console（第 11 章）
│   ├── fs.c / bio.c / log.c← 檔案系統（第 12 章）
│   └── uart.c              ← UART 驅動（11.2 節）
├── user/                   使用者程式（sh、ls、cat...）
├── Makefile                ← make qemu / make clean / make grade
└── ...
```

## A.3 修改與重編

```bash
# 改一點東西試試（例如 kernel/main.c 加一行 printf）
make qemu
# 編譯錯誤 → 看完整路徑與行號 → 修 → 重跑
# 核心崩潰 → panic 訊息 + backtrace（1.1 節幀鏈）→ 附錄 B
```

## A.4 建議的學習節奏（對應本書）

| 本書進度 | 建議實作 |
|----------|----------|
| 第一部（1~3 章）| 用附錄 B 的 GDB 看 trap 前後的暫存器 |
| 第二部（4~6 章）| 實驗：頁表內容傾印（lab pgtbl）|
| 第三部（7~9 章）| labs：系統呼叫追蹤、COW、延遲配置 |
| 第四部（10~12 章）| labs：鎖、檔案系統、日誌 |
