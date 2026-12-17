# 本書範例程式

依章節對應的範例程式將放置於此（Python / MLIR / CUDA 為主）：

* ch01：Roofline 計算器（算術強度 vs 峰值——1.2 節）；ONNX 匯入與形狀分析
* ch02：手寫一個 MLIR 方言的最小示例（自訂 Op + Verifier）
* ch03：融合前後的 IR 對照（mlir-opt 腳本——3.2 節）；版面配置轉換實驗
* ch04：linalg.generic 的索引映射練習（自訂運算的結構化描述）
* ch05：Tiling 對照實驗（naive vs tiled matmul 的帶寬量測——5.1 節）
* ch05：bank conflict 重現（stride 變化的效能階梯——9.2 節連動）
* ch06：COW/lazy allocation 的缺頁統計（連動 xv6 書 9.3 節思想）
* ch07：occupancy 計算器（暫存器/SMEM → 佔用率估算——7.3 節）
* ch08：gpu 方言 → nvvm 的降階示範（mlir-opt 腳本）
* ch09：分塊 matmul 的 CUDA 實作（雙緩衝 + MMA——9.1、9.3 節）
* ch10：PTX/SASS 傾印腳本（cuobjdump/nvdisasm——10.2 節）
* ch11：Caching Allocator 的最小實現（Python/C++——11.2 節）
* ch12：Perfetto/Nsight 資料解析腳本；mlir-print-ir-after-all 的 diff 工具

> **提醒**：所有實驗在自己的環境與設備上進行；mlir-opt 的 Pass 名稱隨版本演進（附錄 A）。
