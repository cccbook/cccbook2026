# 附錄 C：關鍵型別、Monad 與資料結構速查表

## C.1 資料結構（管線中的形態）

| 名稱 | 層級 | 用途 | 節 |
|------|------|------|-----|
| **String** | 文字 | 原始碼 | 1.1 |
| **Syntax** | 語法樹 | node/atom/ident/missing + SourceInfo | 1.1 |
| **Name** | 名稱 | 字串陣列（命名空間層級）| 1.3 |
| **Expr** | 依賴型別項 | bvar/fvar/mvar/sort/... | 3.1 |
| **Level** | 宇宙層級 | zero/succ/max/imax + 參數 | 3.3 |
| **LocalContext** | 區域脈絡 | fvar → 型別的映射 | 3.2、4.2 |
| **MetavarContext** | 元變數狀態 | mvar 的賦值/型別/深度 | 4.2 |
| **Environment** | 環境 | 名稱 → ConstantInfo（不可變）| 6.3 |
| **ConstantInfo** | 宣告 | decl/thm/opaque/ctor/inductive/quot | 6.3 |
| **Declaration** | 宣告（待加入）| addDecl 的輸入 | 6.4 |
| **Snapshot** | 快照 | 增量編譯的檢查點 | 10.1 |
| **lean_object** | 執行期物件 | 標頭 + 資料（RC + 裝箱）| 9.1 |

## C.2 Monad 疊層

| Monad | 加什麼 | 用途 | 節 |
|-------|--------|------|-----|
| **IO** | 基礎（副作用）| 最底層 | —— |
| **EIO** | 錯誤通道 | IO + 錯誤 | —— |
| **CoreM** | Environment + 選項 + 錯誤 | 核心操作的環境 | 4.2 |
| **MetaM** | + MetavarContext + LocalContext | 元變數引擎 | 4.2 |
| **TermElabM** | + 期望型別 + 合成資訊 | term 繁化 | 5.1 |
| **CommandElabM** | + 命令範圍 | 命令繁化 | 2.3 |
| **TacticM** | + 目標清單 + meta-scope | tactic 執行 | 5.4 |
| **MacroM** | + 巨集環境 | 巨集展開 | 2.1 |

* **「單子疊加的方向」**：**IO 最底、TacticM 最上**——**「每層加一種能力」——**「能力的疊加」**（與 5.4 節《從瀏覽器到伺服器》的單子疊加同構——**功能的分層**）。

## C.3 Kernel 的核心概念

| 概念 | 意義 | 節 |
|------|------|-----|
| **TCB** | 可信計算基（Kernel 的 C++ 代碼）| 6.1 |
| **addDecl** | 宣告加入（多關卡安檢）| 6.4 |
| **WHNF** | 弱首範式（歸約到 head）| 7.1 |
| **β/ζ/δ/ι/η/proj/Quot** | 七種歸約規則 | 7.1 |
| **isDefEq (Kernel)** | 定義相等性（無 mvar、確定性）| 7.2 |
| **Positivity** | 正性檢查（負位置禁止）| 7.3 |
| **三公理** | propext / Classical.choice / Quot.sound | 6.1 |

## C.4 執行階段概念

| 概念 | 意義 | 節 |
|------|------|-----|
| **Erasure** | 抹除（證明/型別消失）| 8.1 |
| **LCNF** | 新編譯器的中間形式 | 8.2 |
| **Borrow/Owned** | 借用/擁有權標註（RC 優化）| 8.3 |
| **lean_object** | 執行期物件（RC + 裝箱）| 9.1 |
| **Scalar Boxing** | 純量裝箱（tagged pointer）| 9.1 |
| **Reset/Reuse** | 破壞性更新（RC=1 原地改）| 9.2 |
| **Task** | 輕量任務（執行緒池）| 9.3 |
| **extern** | FFI 標註 | 9.3 |

## C.5 過程與管線

| 過程 | 輸入 → 輸出 | 節 |
|------|-------------|-----|
| **Parser** | String → Syntax | 1.1~1.2 |
| **Macro expansion** | Syntax → Syntax | 2.1 |
| **Elaboration** | Syntax → Expr + Declaration | 5.1~5.3 |
| **Tactic** | 目標 → 證明 Expr | 5.4 |
| **Kernel check** | Declaration → 承認/拒絕 | 6.4 |
| **Compilation** | Expr → IR → C/位元組碼 | 8 章 |
| **Execution** | 位元組碼/機器碼 → 結果 | 8.4、9 章 |

* **速查表的使用**——**「遇到不認識的名字 → 回來查 → 找到章節 → 重讀」——**「本書的索引功能」**。

**全書完。** 從一個 `theorem` 的文字，到 C++ Kernel 的蓋章、到 `lean_object` 的執行——願你看懂了 Lean 的每一層，也看懂了**「可信任的軟體是怎麼被建造的」**。
