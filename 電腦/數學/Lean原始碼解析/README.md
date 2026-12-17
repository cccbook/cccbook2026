# Lean 原始碼解析：從語法剖析、依賴型別核心到執行階段的故事

> 一份原始碼，兩個世界：Lean 4 的前端由 Lean 自己編寫（自舉），而 Kernel 與 Runtime 由 C++ 實作——「可讀的高層語意」與「可信的低層根基」如何協作，正是本書要拆解的謎題。

## 前言：當「證明助理」同時也是一門系統程式語言

* [0.1-為什麼要讀 Lean 的原始碼？從「會用 tactic」走向「看懂引擎」](00.1-為什麼要讀Lean的原始碼-從會用tactic走向看懂引擎.md)
* [0.2-自舉與 C++ 底層的雙重世界：前端是 Lean 自舉的，Kernel 與 Runtime 是 C++ 實作的](00.2-自舉與C++底層的雙重世界.md)
* [0.3-版本基準說明：本書以 Lean 4 現行架構為準，並區分舊編譯器（C++）與新編譯器管線（LCNF）的現況](00.3-版本基準說明.md)
* [0.4-閱讀地圖：從「`Syntax` 與 `Expr`」走向「核心型別檢查與 `lean_object`」](00.4-閱讀地圖.md)

## 第一部：文字變成語法樹——剖析器與巨集系統

* 第1章-原始碼的第一站——`Parser` 與 `Syntax` 樹
    * [1.1-`Syntax` 資料結構：`node`、`atom`、`ident`、`missing` 與來源位置（`SourceInfo`）](01.1-Syntax資料結構-node-atom-ident-missing與SourceInfo.md)
    * [1.2-Pratt 剖析器與可擴充語法表：使用者定義的新語法如何加入剖析器？](01.2-Pratt剖析器與可擴充語法表.md)
    * [1.3-模組標頭、匯入機制與 `.olean` 載入：檔案與宣告如何在環境中串起？](01.3-模組標頭-匯入機制與olean載入.md)

* 第2章-語法變形記——巨集（Macro）與衛生性（Hygiene）
    * [2.1-`MacroM` 與語法展開：巨集如何在繁化之前改寫 `Syntax`？](02.1-MacroM與語法展開.md)
    * [2.2-語法衛生性（Syntax Hygiene）與作用域標記：為什麼巨集裡的變數不會誤傷外部？](02.2-語法衛生性與作用域標記.md)
    * [2.3-指令關鍵字 `elab` 與分派屬性（`@[term_elab]`、`@[command_elab]`、`@[tactic]` 等）：語法如何找到對應的繁化函式？](02.3-elab指令與分派屬性.md)

## 第二部：從模糊意圖到精確項——繁化器（Elaborator）與 `MetaM`

* 第3章-`Expr` 的世界——依賴型別的內部表示
    * [3.1-`Expr` 的建構子：`bvar`、`fvar`、`mvar`、`sort`、`const`、`app`、`lam`、`forallE`、`letE`、`lit`、`mdata` 與 `proj`](03.1-Expr的建構子.md)
    * [3.2-De Bruijn 索引與自由變數：綁定變數與區域脈絡怎麼精準維護？](03.2-DeBruijn索引與自由變數.md)
    * [3.3-宇宙層級（`Level`）：zero、succ、max、imax 與宇宙多型；`sort` 如何對應 `Type` 與 `Prop`](03.3-宇宙層級Level與sort.md)

* 第4章-`MetaM` 與元變數（Metavariable）引擎
    * [4.1-什麼是元變數？隱含引數、底線 `_` 與待解目標的共同載體](04.1-什麼是元變數.md)
    * [4.2-`MetavarContext`、`LocalContext` 與合一（Unification）：`isDefEq` 如何對齊拼圖碎片，又如何在失敗時回溯？](04.2-MetavarContext與合一Unification.md)
    * [4.3-`synthInstance` 與型別類別（Typeclass）搜尋：幕後怎麼替你找到實例？](04.3-synthInstance與型別類別搜尋.md)

* 第5章-繁化管線與 Tactic 單子（`TacticM`）
    * [5.1-從 `Syntax` 到 `Expr`：`ElabTerm` 如何處理多載解析、型別推斷與強制轉型（Coercion）](05.1-從Syntax到Expr-ElabTerm.md)
    * [5.2-宣告繁化：Inductive 型別、結構體、定理與遞迴定義如何展開成核心宣告？](05.2-宣告繁化.md)
    * [5.3-遞迴終止性檢查：結構遞迴、良基遞迴與 decreasing_by 在繁化階段如何完成，最後如何轉成 Kernel 可接受的項？](05.3-遞迴終止性檢查.md)
    * [5.4-`TacticM` 狀態機：目標清單（Goals）、子目標生成與 simp / grind 等策略的骨架](05.4-TacticM狀態機.md)

## 第三部：可信計算基（TCB）——核心（Kernel）型別檢查器

* 第6章-麻雀雖小卻決定一切——Kernel 的邊界與責任
    * [6.1-為什麼 Kernel 必須保持精簡？可信計算基（TCB）與公理（propext、Classical.choice、Quot.sound）](06.1-Kernel的邊界與TCB.md)
    * [6.2-Kernel 的實作語言：以 C++ 實作（位於 src/kernel/），透過 FFI 與 Lean 端的 Expr 對應；Kernel 不信任 Meta 層的結論，會自行重新檢查](06.2-Kernel的實作語言與不信任原則.md)
    * [6.3-`Environment` 與 `ConstantInfo`：常數、定理、歸納型別與 `Quot` 原語在環境中的樣貌](06.3-Environment與ConstantInfo.md)
    * [6.4-宣告加入流程（addDecl）：一個定義或定理要通過哪些關卡才能被承認？](06.4-宣告加入流程addDecl.md)

* 第7章-歸約（Reduction）、定義相等性與型別推論
    * [7.1-歸約規則全覽：β、ζ、δ、ι、η、投影（proj）與 Quot 歸約；弱首範式（WHNF）怎麼算出來？](07.1-歸約規則全覽.md)
    * [7.2-Kernel 的定義相等性檢查：不含元變數、獨立實作、作為可信的最終裁判](07.2-Kernel的定義相等性檢查.md)
    * [7.3-歸納型別正性檢查（Positivity）與宇宙層級約束：守住邏輯一致性的關鍵防線](07.3-正性檢查與宇宙層級約束.md)

## 第四部：把程式碼跑起來——虛擬機、編譯器與 Runtime

* 第8章-從核心項到執行期 IR（編譯器管線）
    * [8.1-抹除證明與型別資訊（Erasure）：為什麼執行期不需要保留所有的型別與證明項？](08.1-抹除證明與型別資訊Erasure.md)
    * [8.2-舊編譯器（C++，src/library/compiler/）與新 LCNF 管線的分工與現況比較](08.2-舊編譯器與新LCNF管線.md)
    * [8.3-Lean IR 的設計：基本區塊、呼叫慣例、借用（Borrow）與擁有權（Ownership）標註](08.3-LeanIR的設計.md)
    * [8.4-虛擬機（VM）與原生程式碼生成：位元組碼解釋器、C 程式碼輸出與最佳化 Pass](08.4-虛擬機與原生程式碼生成.md)

* 第9章-C/C++ 執行階段與 lean_object 記憶體模型
    * [9.1-lean_object 標頭與標籤：純量值（Scalar）裝箱（Boxing）、物件配置與參考計數（RC）](09.1-lean_object標頭與參考計數.md)
    * [9.2-破壞性更新（Reset / Reuse）：參考計數為 1 時如何原地複用記憶體避免分配？](09.2-破壞性更新Reset與Reuse.md)
    * [9.3-任務排程器（Task）、執行緒池與外部函式介面（FFI）](09.3-任務排程器Task與FFI.md)

## 第五部：互動體驗與生態協作——LSP、Lake 與實戰走讀

* 第10章-編輯器裡的即時回饋——語言伺服器（LSP）與增量檢查
    * [10.1-快照樹（Snapshot Tree）與背景增量處理任務：改一行程式碼時，哪些部分會被重新檢查？](10.1-快照樹與背景增量處理任務.md)
    * [10.2-資訊視窗（InfoView）與游標位置查詢：如何從 Syntax 反查型別、目標與跳轉定義？](10.2-InfoView與游標位置查詢.md)

* 第11章-建置系統 Lake 與原始碼實戰走讀路線
    * [11.1-Lake 建置圖與套件依賴：從設定檔到平行編譯 .olean 與原生執行檔](11.1-Lake建置圖與套件依賴.md)
    * [11.2-實戰走讀：追蹤一個 #check 或 theorem 從輸入文字到通過 Kernel 驗證的完整呼叫鏈](11.2-實戰走讀-從文字到Kernel驗證的完整呼叫鏈.md)

## 附錄：讀懂 Lean 原始碼的工具箱

* [附錄 A-Lean 原始碼目錄結構導覽（src/Lean、src/kernel、src/library、src/lake、src/runtime 等核心區域對照）](appA-Lean原始碼目錄結構導覽.md)
* [附錄 B-常用除錯選項與 Expr / Syntax 印出技巧（如 pp 選項與核心追蹤）](appB-常用除錯選項與印出技巧.md)
* [附錄 C-關鍵型別、Monad 與資料結構速查表](appC-關鍵型別Monad與資料結構速查表.md)

## 範例程式

本書的範例程式放在 [code/](code/) 資料夾下。
