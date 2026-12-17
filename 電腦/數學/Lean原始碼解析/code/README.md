# 本書範例程式

依章節對應的範例程式將放置於此（Lean / Bash / GDB 腳本為主）：

* ch01：Syntax 樹傾印腳本（`#print syntax` 與自訂語法的 kind 觀察）
* ch02：巨集衛生性實驗（變數捕獲的對照——衛生 vs 非衛生）
* ch02：自訂 `elab` 與分派屬性的最小示例（term/command/tactic 各一）
* ch03：Expr 的建構與解構（quotation + `Expr` API 操作）
* ch03：De Bruijn 索引的 lift/instantiate 練習
* ch03：宇宙層級的檢查示例（`#check @List` 的宇宙參數）
* ch04：mvar 的觀察（`getMVars` 與 zonk 前後對照）
* ch04：isDefEq 的效能分析（trace.Meta.isDefEq 的輸出解讀）
* ch04：型別類別搜尋的追蹤（`set_option trace.synthInstance true`）
* ch05：TacticM 的最小 tactic 實作（自訂 tactic 的骨架）
* ch06：Kernel 驗證失敗的示例（故意產生錯誤證明——Kernel 拒絕）
* ch09：FFI 範例（Lean 呼叫 C 函式 + C 呼叫 Lean 函式）
* ch09：RC 與破壞性更新的觀察（lean_object 的計數變化）
* ch11：Lake 專案模板（最小 lakefile + 多模組建置）
* appB：GDB 斷點腳本（Kernel 的 isDefEq/addDecl 斷點）

> **提醒**：所有實驗在自己的環境中進行；`skipKernelTC` 僅用於除錯（附錄 B——不要在正式定理上使用）。
