# 本書範例程式

依章節對應的範例程式將放置於此（C / RISC-V 組語 / GDB 腳本為主）：

* ch01：47 條指令速查卡 + 手寫組語小實驗（sum 函式——1.3 節）
* ch02：CSR 讀寫實驗（M-mode 下讀 mhartid/mstatus）
* ch03：trapframe 傾印工具（xv6 核心補丁）
* ch04：QEMU virt 記憶體地圖腳本 + UART 輪詢 vs 中斷對照
* ch05：Sv39 三級頁表手動翻譯腳本（GDB + Python）
* ch06：頁表傾印器（lab pgtbl 起點）——列印每個行程的 PTE 樹
* ch08：swtch 追蹤的 GDB 腳本（自動列印 context 前後）
* ch09：延遲配置（lazy allocation）與 COW 的 lab 起點
* ch10：競態示範（無鎖 vs 有鎖的 kalloc 對照）+ 死鎖重現
* ch12：檔案系統傾印器（磁碟佈局/inode/bit map 視覺化）+ WAL 故障注入實驗
* appB：GDB 自動化腳本集（斷點/顯示/多核）

> **提醒**：所有實驗在 QEMU 模擬環境中進行（附錄 A）；修改核心前先 commit 你的 xv6 副本。
