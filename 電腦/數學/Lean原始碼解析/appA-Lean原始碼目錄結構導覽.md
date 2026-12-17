# 附錄 A：Lean 原始碼目錄結構導覽（src/Lean、src/kernel、src/library、src/lake、src/runtime 等核心區域對照）

## A.0 取得源碼

```bash
git clone https://github.com/leanprover/lean4.git
cd lean4
# 本書的版本基準：master 分支（0.3 節）
```

## A.1 頂層目錄

```text
lean4/
├── src/
│   ├── Lean/          ★ 前端（Lean 寫的——自舉部分）
│   ├── kernel/        ★ Kernel（C++——可信計算基）
│   ├── runtime/       ★ Runtime（C++——lean_object/GC/線程池）
│   ├── library/       舊編譯器（C++）與工具
│   ├── lake/          Lake 建置系統（Lean 寫的）
│   ├── include/       C API 標頭（FFI 介面）
│   └── shell/         命令行入口（lean 執行檔的 main）
├── src/Init/          基礎庫（Nat/List/Option——Lean 寫的）
├── stage0/ ~ stage1/  自舉的階段（0.2 節）
├── tests/             測試
└── doc/               文檔
```

## A.2 src/Lean（前端——Lean 自舉部分）

| 子目錄/檔案 | 內容 | 本書章節 |
|-------------|------|----------|
| `Lean/Parser/` | 剖析器與語法表 | 1.1~1.2 |
| `Lean/Elab/` | 繁化器（term/command/tactic）| 5.1~5.4 |
| `Lean/Meta/` | MetaM、合一、實例搜尋 | 4.1~4.3 |
| `Lean/Server/` | LSP 語言伺服器 | 10.1~10.2 |
| `Lean/Compiler/` | 新 LCNF 編譯器 | 8.2 |
| `Lean/Util/` | 工具（快取、路徑...）| —— |
| `Lean/Widget/` | IDE 的互動 widget | 10.2 |

## A.3 src/kernel（Kernel——C++ TCB）

| 檔案 | 內容 | 本書章節 |
|------|------|----------|
| `expr.cpp/h` | Expr 的 C++ 表示 | 3.1、6.2 |
| `type_checker.cpp` | 型別檢查與 isDefEq | 7.2 |
| `environment.cpp` | Environment 與 addDecl | 6.3~6.4 |
| `inductive.cpp` | inductive 檢查（正性/宇宙）| 7.3 |
| `quot.cpp` | Quot 原語 | 6.1 |
| `whnf.cpp` | 弱首範式 | 7.1 |
| `util.cpp` | 工具 | —— |

## A.4 src/runtime（Runtime——C++）

| 檔案 | 內容 | 本書章節 |
|------|------|----------|
| `object.cpp/h` | lean_object、RC、裝箱 | 9.1 |
| `alloc.cpp/h` | 記憶體分配與頁管理 | 9.1 |
| `thread.cpp` | 執行緒池 | 9.3 |
| `io.cpp` | IO 原語 | —— |
| `signal.cpp` | 信號處理 | —— |

## A.5 src/library 與 src/lake

| 路徑 | 內容 | 本書章節 |
|------|------|----------|
| `src/library/compiler/` | 舊編譯器（C++——IR/VM/C 生成）| 8.2~8.4 |
| `src/lake/` | Lake 建置系統（Lean）| 11.1 |

## A.6 走讀的建議順序

```text
第 1 天：src/Lean/Parser（1.1~1.2）—— 看語法怎麼被解析
第 2 天：src/Lean/Elab（5.1~5.2）—— 看 term 怎麼繁化
第 3 天：src/Lean/Meta（4.1~4.3）—— 看合一與實例搜尋
第 4 天：src/kernel（6~7 章）—— 看型別檢查與歸約
第 5 天：src/runtime（9 章）—— 看 lean_object 與 RC
第 6 天：src/Lean/Compiler + src/library/compiler（8 章）—— 看編譯管線
→ 「六天走完一個完整的語言實現」——
   「每天的目標：找出本書對應的函式與資料結構」
```
