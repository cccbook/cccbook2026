# 本書範例程式

依章節對應的範例程式將放置於此（Rust / Shell / LLVM IR 為主）：

* ch01：Tokenizer 的簡化實現（Rust 實現——1.1 節的原理）
* ch02：型別推斷的最小實現（Hindley-Milner 的玩具版——2.2 節）
* ch03：借用檢查器的違規示例集（每種違規一個——3.2 節）
* ch03：MIR 的印出與解讀（`rustc --emit=mir` 的輸出注釋）
* ch04：記憶體佈局的實驗（`std::mem::size_of/align_of` 的各種型別）
* ch04：Fat Pointer 的觀察（slice/dyn Trait 的大小對照）
* ch05：LLVM IR 的手寫與編譯（.ll → .bc → 機器碼——5.1~5.2 節）
* ch05：Phi 節點的觀察（if-else 在 LLVM IR 中的表達）
* ch06：最佳化等級的對照（-O0/-O2/-O3 的 asm diff——6.3 節）
* ch06：向量化前後的效能對照（perf stat——6.2 節）
* ch07：SelectionDAG 的視覺化（`llc -view-dag-combine1-dags`）
* ch09：RISC-V 組語到機器碼的手動編碼（9.2 節的位元拆解）
* ch10：ELF 的解析腳本（readelf 的輸出解讀——10.1 節）
* ch10：重定位的觀察（連結前後的對照——10.2 節）
* ch11：Perf 的效能剖析腳本（分支預測命中率——11.2 節）
* appC：完整的 no_std Rust + QEMU RISC-V 專案（附錄 C 的可運行版本）

> **提醒**：所有實驗在自己的環境中進行；交叉編譯需要安裝對應的 target（`rustup target add riscv64gc-unknown-none-elf`）。
