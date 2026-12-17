# 從 Rust 經 LLVM 到 RISC-V

> 一段 `fn main()` 變成 `0x...` 的奇幻旅程——從所有權語意、最佳化中間碼，到精簡指令集的機器碼。這本書把整條編譯鏈拆開來，讓你看懂每一層的變形。

## 前言：一段 `fn main()` 變成 `0x...` 的奇幻旅程

* [0.1-為什麼選「Rust + LLVM + RISC-V」串起整條編譯鏈？](00.1-為什麼選Rust-LLVM-RISCV串起整條編譯鏈.md)
* [0.2-三重翻譯：從「所有權語意」、「最佳化中間碼」到「精簡指令集」](00.2-三重翻譯.md)
* [0.3-本書閱讀地圖：從「原始碼文字」走向「ELF / 二進位機器碼」](00.3-本書閱讀地圖.md)

## 第一部：讀懂程式碼——詞法、語法、型別與所有權

* 第1章-從字元到抽象語法樹（Lexer & Parser）
    * [1.1-詞法分析（Tokenization）：關鍵字、識別字、字面量與生命週期標記](01.1-詞法分析-Tokenization.md)
    * [1.2-語法分析與 AST：運算子優先級、模式比對與語法樹節點](01.2-語法分析與AST.md)
    * [1.3-巨集展開（Declarative & Procedural Macros）：在型別檢查前先生成程式碼](01.3-巨集展開.md)

* 第2章-名稱解析、型別推斷與 Trait 求解
    * [2.1-名稱解析（Name Resolution）與模組路徑：誰在作用域裡？](02.1-名稱解析與模組路徑.md)
    * [2.2-Hindley-Milner 風格型別推斷與泛型單態化（Monomorphization）](02.2-型別推斷與泛型單態化.md)
    * [2.3-Trait 解析與實作檢查：如何確認型別滿足約束？](02.3-Trait解析與實作檢查.md)

* 第3章-Rust 的靈魂——所有權、借用檢查與生命週期（MIR）
    * [3.1-為什麼需要 MIR（Mid-level IR）？控制流圖（CFG）與基本區塊](03.1-為什麼需要MIR.md)
    * [3.2-借用檢查器（Borrow Checker）：移動語意、共用參照與互斥可變參照](03.2-借用檢查器.md)
    * [3.3-非詞法生命週期（NLL）與 Dropping：變數什麼時候真正被釋放？](03.3-非詞法生命週期NLL與Dropping.md)

## 第二部：跨越語言邊界——從 Rust MIR 到 LLVM IR

* 第4章-降階與資料佈局——型別變成記憶體位址
    * [4.1-結構體、Enum（Tagged Union）與 Zero-Sized Types（ZST）的記憶體佈局](04.1-結構體-Enum與ZST的記憶體佈局.md)
    * [4.2-Fat Pointer（胖指標）：Slice、字串切片與 dyn Trait 虛表（vtable）](04.2-FatPointer-胖指標與vtable.md)
    * [4.3-呼叫慣例與 ABI：函式參數與回傳值怎麼放進暫存器或堆疊？](04.3-呼叫慣例與ABI.md)

* 第5章-走進 LLVM IR 的世界
    * [5.1-什麼是 LLVM IR？三種等價形式（記憶體、位元碼 .bc、文字 .ll）與 SSA 靜態單一賦值](05.1-什麼是LLVM-IR.md)
    * [5.2-型別、常數、全域變數與函式宣告：i32、ptr 與 getelementptr 指標算術](05.2-型別-常數與getelementptr.md)
    * [5.3-基本區塊、終結指令與 Phi 節點：分支與迴圈在 SSA 中怎麼表達？](05.3-基本區塊-終結指令與Phi節點.md)

* 第6章-LLVM 中端最佳化管線（Pass Pipeline）
    * [6.1-內聯（Inlining）、常數傳播、死碼消除與迴圈最佳化（LICM / Unroll）](06.1-內聯-常數傳播-死碼消除與迴圈最佳化.md)
    * [6.2-向量化（Loop / SLP Vectorization）與別名分析（Alias Analysis）](06.2-向量化與別名分析.md)
    * [6.3-最佳化等級（-O0、-O1、-O2、-O3、-Oz）：編譯時間、二進位大小與執行速度的權衡](06.3-最佳化等級.md)

## 第三部：落地到精簡指令集——RISC-V 後端與指令選擇

* 第7章-指令選擇（Instruction Selection）與 DAG 建構
    * [7.1-從 LLVM IR 到 SelectionDAG：把算術、記憶體存取與控制流拆成節點](07.1-從LLVM-IR到SelectionDAG.md)
    * [7.2-目標描述（TableGen）：RISC-V 如何向 LLVM 宣告自己的指令與暫存器？](07.2-目標描述TableGen.md)
    * [7.3-算術、邏輯、載入儲存與分支指令對應到 RV32I / RV64I](07.3-指令對應到RV32I-RV64I.md)

* 第8章-暫存器配置、序言與結語（Prologue & Epilogue）
    * [8.1-圖著色與線性掃描：有限的 RISC-V 暫存器怎麼分配給無限的虛擬暫存器？](08.1-圖著色與線性掃描.md)
    * [8.2-RISC-V 呼叫慣例實戰：ra、sp、a0-a7、t0-t6 與 s0-s11 的保存責任](08.2-RISCV呼叫慣例實戰.md)
    * [8.3-堆疊幀（Stack Frame）配置、Spilling（溢位到堆疊）與函式序言/結語生成](08.3-堆疊幀配置與Spilling.md)

* 第9章-組合語言輸出與指令編碼（MC Layer）
    * [9.1-讀懂生成的 RISC-V Assembly（.s）：偽指令、標籤與重定位符號](09.1-讀懂RISCV-Assembly.md)
    * [9.2-指令編碼位元拆解：R / I / S / B / U / J 格式如何變成 32 位元機器碼？](09.2-指令編碼位元拆解.md)
    * [9.3-壓縮指令集（RVC）與常見延伸（M / A / F / D）：更短的編碼與更強的硬體能力](09.3-壓縮指令集RVC與常見延伸.md)

## 第四部：組裝、連結與真正執行——從目的檔到 CPU 流水線

* 第10章-組譯器、連結器與執行檔格式
    * [10.1-目的檔（Object File）與 ELF 結構：.text、.rodata、.data、.bss 與符號表](10.1-目的檔與ELF結構.md)
    * [10.2-重定位（Relocation）：外部函式與全域位址在連結階段如何填回？](10.2-重定位Relocation.md)
    * [10.3-靜態連結、無標準函式庫（no_std）與裸機執行檔生成](10.3-靜態連結與no_std.md)

* 第11章-機器碼在 RISC-V 處理器裡跑起來
    * [11.1-經典五級流水線（IF / ID / EX / MEM / WB）與資料冒險 / 控制冒險](11.1-經典五級流水線.md)
    * [11.2-分支預測、快取局部性與亂序執行：編譯器最佳化如何配合微架構？](11.2-分支預測與亂序執行.md)
    * [11.3-實戰走讀：從一段 Rust 函式一路對照到 LLVM IR、RISC-V 組合語言與十六進位機器碼](11.3-實戰走讀-從Rust到機器碼.md)

## 附錄：動手看懂編譯器與機器碼的工具箱

* [附錄 A-常用 rustc、cargo 與 llvm 工具指令速查（--emit、objdump、llvm-objdump、readelf）](appA-常用工具指令速查.md)
* [附錄 B-RISC-V 暫存器與常用指令速查表](appB-RISCV暫存器與常用指令速查表.md)
* [附錄 C-從 no_std Rust 到 QEMU RISC-V 跑起第一段機器碼的最小實作指南](appC-從no_std到QEMURISCV跑起來.md)

## 範例程式

本書的範例程式放在 [code/](code/) 資料夾下。
