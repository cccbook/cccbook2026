# 附錄 B：常用除錯選項與 Expr / Syntax 印出技巧（如 pp 選項與核心追蹤）

## B.1 印出選項（pp 選項）

```lean
set_option pp.all true          # 印出「全部」——包含宇宙、隱含引數、元資料
set_option pp.universes true    # 印出宇宙層級（3.3 節）
set_option pp.explicit true     # 顯式印出（含隱含引數）
set_option pp.coercions.types true  # 顯示 coercion 的型別
set_option pp.numericTypes true # 數字型別的細節
set_option pp.raw.maxDepth 100  # 印出的最大深度

# 效果（2+2=4 的 pp.all）：
# Eq.{1} (OfNat.ofNat.{0} (OfNat.ofNat.{0} 2 2) 2) (OfNat.ofNat.{0} 4 4)
# ← 宇宙層級、隱含引數、完整名稱全部展開
```

* **「pp.all 的用途」**——**「看清繁化器到底產生了什麼」**——**「隱含引數被塞了什麼」**——**「型別的精確形態」**——

## B.2 Trace 選項

```lean
set_option trace.profiler true    # 啟用效能剖析
set_option trace.profiler.threshold 1  # 門檻（ms）
# 執行後：.lake/build/lib/.../trace/ 下的火焰圖

set_option trace.Elab.step true   # 追蹤繁化步驟
set_option trace.Meta.isDefEq true # 追蹤 isDefEq（4.2 節）——效能除錯的神器！
set_option trace.synthInstance true # 追蹤實例搜尋（4.3 節）

# 效果：logcat 式的追蹤輸出——
# 「isDefEq 做了哪些歸約、在哪裡卡住」
# → 「繁化慢的定位」（4.2 節 isDefEq 的效能）
```

## B.3 Kernel 的除錯

```lean
set_option debug.skipKernelTC true  # ★ 跳過 Kernel 檢查（僅除錯！）
set_option pp.proofs true           # 印出證明項的完整形態
set_option maxRecDepth 10000        # 遞迴深度上限（Kernel 檢查的深度——7.1 節）
set_option maxHeartbeats 1000000    # 心跳數上限（Kernel 的步數限制）
```

* **「maxHeartbeats 的意義」**——**「Kernel 檢查的『心跳』——**防止無限歸約（7.1 節）**——**「心跳用完 → 錯誤」——**「證明太大時的調整」**——
* **「skipKernelTC 的危險」**——**「繞過 TCB——**僅用於除錯——**「不要在正式的定理上使用」**——**「TCB 的繞過 = 信任的放棄」**（6.1 節）——

## B.4 Expr 的操作（在 Lean 代碼中）

```lean
#eval show Lean.Expr from ...  -- 在 MetaM 中操作 Expr

-- 常用的 Expr 函式：
--  expr.instantiate   ← 實例化 mvar（4.1 節）
--  expr.abstract      ← fvar → bvar（3.2 節）
--  Expr.getAppArgs    ← 取 app 的參數
--  Expr.headBeta      ← WHNF 到 head（7.1 節）
--  Lean.Meta.whnf     ← WHNF（呼叫 C++ Kernel——6.2 節 FFI）
```

## B.5 診斷的流程

```text
Lean 除錯的流程（從使用者角度）：
  1. 錯誤訊息 → 看位置（SourceInfo——1.1 節）
  2. pp.all → 看精確形態（這裡到底變成了什麼）
  3. trace 選項 → 看內部過程（isDefEq/synthInstance 的軌跡）
  4. profile → 看效能瓶頸（哪個 tactic 最慢）
  5. skipKernelTC → 分離「繁化錯」vs「Kernel 拒絕」的問題
→ 「從外到內、從軟到硬」——
   「除錯的層次」——
   「與《從瀏覽器到伺服器》12 章的除錯方法論同構」
```
