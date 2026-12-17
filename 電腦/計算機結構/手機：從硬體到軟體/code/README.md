# 本書範例程式

依章節對應的範例程式將放置於此（Python / Kotlin / Shell 為主）：

* ch01：CPU 大小核觀察腳本（scaling_cur_freq 即時繪圖）
* ch02：ZRAM 與 meminfo 解析器；UFS 健康讀取（sysfs）
* ch03：電池狀態讀取（fuel gauge/health）；充電曲線記錄器
* ch04：訊號強度 vs 耗電對照記錄器（telephony + batterystats）
* ch05：感測器串流（Android 感測器 API 範例 + 卡爾曼濾波姿態融合）
* ch06：幀時間測量（Choreographer/GPU 長條資料匯出）
* ch07：開機階段時間線抓取（bootchart）
* ch08：排程器行為觀測（EAS 決策日誌、cgroup 配額示範）
* ch09：ANR 觸發與修復對照（主執行緒阻塞 vs 協程）範例 App
* ch11：溫控狀態監控 + 溫度/頻率關聯圖；量化模型推理範例（TFLite INT8）
* appA：batterystats / Perfetto 自動化收集腳本

所有範例以「能在自己的手機上跑起來觀察」為目標，不追求上架品質。
