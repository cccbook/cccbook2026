# 從模型經 MLIR 到 GPU：深度學習編譯器與張量執行底層的故事

> 從一份訓練好的神經網路計算圖出發，穿過多層中間表示（IR）的降階與圖形最佳化，走進張量分塊、記憶體階層排程與核心融合——最後化為 GPU 上成千上萬個執行緒並行狂奔的算力。

## 前言：當模型不再只是「呼叫現成算子」

* [0.1-為什麼現成算子庫（如 cuDNN）在現代模型面前開始遇到天花板？](00.1-為什麼現成算子庫在現代模型面前開始遇到天花板.md)
* [0.2-編譯器的魔力：把「算什麼」與「怎麼排程、怎麼放記憶體」拆開](00.2-編譯器的魔力-把算什麼與怎麼排程-怎麼放記憶體拆開.md)
* [0.3-本書閱讀地圖：從「高階計算圖」走向「SM 串流多處理器與 Tensor Core」](00.3-本書閱讀地圖-從高階計算圖走向SM與TensorCore.md)

## 第一部：起點與抽象——計算圖與 MLIR 世界觀

* 第1章-模型在編譯器眼裡是什麼？
    * [1.1-從 PyTorch / ONNX 計算圖到靜態與動態形狀](01.1-從PyTorch-ONNX計算圖到靜態與動態形狀.md)
    * [1.2-算子（Operator）的本質：計算密度（Arithmetic Intensity）與記憶體頻寬瓶頸（Roofline 模型）](01.2-算子的本質-計算密度與Roofline模型.md)
    * [1.3-為什麼需要「多層」中間表示（Multi-Level IR）？](01.3-為什麼需要多層中間表示.md)

* 第2章-MLIR 的核心骨架與方言（Dialect）哲學
    * [2.1-Operation、Block、Region 與 Value：MLIR 的四塊基石](02.1-Operation-Block-Region與Value-MLIR的四塊基石.md)
    * [2.2-方言（Dialect）與屬性（Attribute）、型別（Type）：如何讓不同領域的語意和平共處？](02.2-方言與屬性-型別-如何讓不同領域的語意和平共處.md)
    * [2.3-Pass 管線（Pass Pipeline）、模式改寫（Pattern Rewriting）與驗證器（Verifier）](02.3-Pass管線-模式改寫與驗證器.md)

* 第3章-高階圖形最佳化——在降階前先瘦身
    * [3.1-死碼消除、常數折疊與代數化簡（Canonicalization）](03.1-死碼消除-常數折疊與代數化簡.md)
    * [3.2-算子融合（Operator Fusion）：把 Elementwise、Reduce 與 MatMul 串在一起減少讀寫](03.2-算子融合-把Elementwise-Reduce與MatMul串在一起減少讀寫.md)
    * [3.3-版面配置轉換（Layout Transformation）：NCHW、NHWC 與打包版面配置的取捨](03.3-版面配置轉換-NCHW-NHWC與打包版面配置的取捨.md)

## 第二部：張量降階——從抽象張量走向迴圈與緩衝區

* 第4章-Linalg、Tensor 與 Tosa 方言的語言
    * [4.1-結構化運算（Structured Ops）：用索引對應（Indexing Maps）描述張量計算](04.1-結構化運算-用索引對應描述張量計算.md)
    * [4.2-tensor 方言與 memref 方言：不可變值語意與可變記憶體參考的切換](04.2-tensor方言與memref方言-不可變值語意與可變記憶體參考的切換.md)
    * [4.3-Bufferization（緩衝區化）：張量什麼時候必須變成真正的記憶體位址？](04.3-Bufferization-張量什麼時候必須變成真正的記憶體位址.md)

* 第5章-分塊、向量化與平行化——迴圈變換的藝術
    * [5.1-為什麼大矩陣乘法不能一口氣算完？Tiling（分塊）與快取局部性](05.1-為什麼大矩陣乘法不能一口氣算完-Tiling與快取局部性.md)
    * [5.2-scf、affine 與 vector 方言：結構化控制流、仿射分析與 SIMD/SIMT 向量化](05.2-scf-affine與vector方言-結構化控制流-仿射分析與向量化.md)
    * [5.3-迴圈交換、展開（Unrolling）與軟體管線（Software Pipelining）](05.3-迴圈交換-展開與軟體管線.md)

* 第6章-核心融合（Kernel Fusion）的深水區
    * [6.1-水平融合與垂直融合：什麼時候合起來更快，什麼時候合了反而爆暫存器？](06.1-水平融合與垂直融合-什麼時候合起來更快什麼時候合了反而爆暫存器.md)
    * [6.2-Producer-Consumer 融合與 Tile-and-Fuse 策略](06.2-Producer-Consumer融合與Tile-and-Fuse策略.md)
    * [6.3-動態形狀（Dynamic Shapes）與條件分支對最佳化的挑戰](06.3-動態形狀與條件分支對最佳化的挑戰.md)

## 第三部：走進 GPU 目標方言——從抽象執行緒到硬體階層

* 第7章-GPU 的硬體宇宙——在動筆寫 CodeGen 前先看懂晶片
    * [7.1-Grid、Block、Warp（或 Wavefront）與 Thread 的層級映射](07.1-Grid-Block-Warp與Thread的層級映射.md)
    * [7.2-記憶體階層：HBM / GDDR 全域記憶體、Shared Memory、L1/L2 快取與 Register File](07.2-記憶體階層-HBM-SharedMemory-L1L2快取與RegisterFile.md)
    * [7.3-Tensor Core / Matrix Core 與佔用率（Occupancy）、暫存器壓力（Register Pressure）](07.3-TensorCore-佔用率與暫存器壓力.md)

* 第8章-GPU 方言家族——gpu、nvvm / rocdl 與 spirv
    * [8.1-gpu 方言：抽象的核心啟動（gpu.launch）、執行緒索引與屏障同步（Barrier）](08.1-gpu方言-抽象的核心啟動-執行緒索引與屏障同步.md)
    * [8.2-降階到廠商底層：nvvm（PTX / LLVM NVPTX）、rocdl 與 spirv](08.2-降階到廠商底層-nvvm-rocdl與spirv.md)
    * [8.3-跨硬體可攜性與硬體特化：同一份模型如何兼顧不同世代 GPU？](08.3-跨硬體可攜性與硬體特化-同一份模型如何兼顧不同世代GPU.md)

* 第9章-矩陣乘法與 Tensor Core 的極致壓榨
    * [9.1-經典分塊 MatMul：從 Global Memory 搬進 Shared Memory 再算](09.1-經典分塊MatMul-從GlobalMemory搬進SharedMemory再算.md)
    * [9.2-Shared Memory Bank Conflict（儲存體衝突）：為什麼對齊與 Swizzle 這麼關鍵？](09.2-SharedMemoryBankConflict-為什麼對齊與Swizzle這麼關鍵.md)
    * [9.3-對應硬體矩陣指令（WMMA / MMA）：讓 Tensor Core 吃飽算力](09.3-對應硬體矩陣指令-WMMA-MMA-讓TensorCore吃飽算力.md)

## 第四部：最終落地——程式碼生成、執行階段與效能調校

* 第10章-從 MLIR 到 LLVM IR，再到機器碼
    * [10.1-降階到 LLVM 方言：型別轉換、呼叫慣例與 Intrinsics 映射](10.1-降階到LLVM方言-型別轉換-呼叫慣例與Intrinsics映射.md)
    * [10.2-LLVM 後端最佳化與 PTX / SASS 組合語言：我們真正交給 GPU 執行的是什麼？](10.2-LLVM後端最佳化與PTX-SASS組合語言.md)
    * [10.3-編譯時間與執行效能的拉鋸：JIT 即時編譯 vs. AOT 預先編譯](10.3-編譯時間與執行效能的拉鋸-JITvsAOT.md)

* 第11章-執行階段、記憶體管理與排程器
    * [11.1-模組載入、核心啟動開銷（Kernel Launch Overhead）與 Stream 非同步排程](11.1-模組載入-核心啟動開銷與Stream非同步排程.md)
    * [11.2-裝置記憶體配置器（Caching Allocator）：避免頻繁 malloc/free 拖垮推論與訓練](11.2-裝置記憶體配置器CachingAllocator.md)
    * [11.3-自動調校（Auto-tuning）與搜尋空間：Tile 大小、Block 維度怎麼挑出來？](11.3-自動調校與搜尋空間-Tile大小-Block維度怎麼挑出來.md)

* 第12章-除錯與效能剖析——看見編譯器做了什麼
    * [12.1-用 --mlir-print-ir-after-all 追蹤每一道 Pass 的變身軌跡](12.1-用mlir-print-ir-after-all追蹤每一道Pass的變身軌跡.md)
    * [12.2-結合 Nsight Compute / 效能分析工具：看懂記憶體吞吐、Compute 瓶頸與 Warp 停頓](12.2-結合NsightCompute-看懂記憶體吞吐-Compute瓶頸與Warp停頓.md)
    * [12.3-常見效能陷阱：隱式型別轉換、多餘拷貝與 Register Spilling](12.3-常見效能陷阱-隱式型別轉換-多餘拷貝與RegisterSpilling.md)

## 附錄：MLIR 與 GPU 編譯器實戰手冊

* [附錄 A-常用 mlir-opt 指令與方言降階路線速查表](appA-常用mlir-opt指令與方言降階路線速查表.md)
* [附錄 B-從零看懂一段 MLIR IR 與對應的 GPU 核心程式](appB-從零看懂一段MLIR-IR與對應的GPU核心程式.md)
* [附錄 C-主流 AI 編譯器生態系對照（MLIR、Triton、TVM、XLA / IREE）](appC-主流AI編譯器生態系對照-MLIR-Triton-TVM-XLA-IREE.md)

## 範例程式

本書的範例程式放在 [code/](code/) 資料夾下。
