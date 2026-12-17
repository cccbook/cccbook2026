# 本書範例程式

依章節對應的範例程式將放置於此（Go / Python / docker-compose 為主）：

* ch03：迷你反向代理（Go：路由、TLS 終止、WebSocket Upgrade）
* ch04：事件迴圈 vs 執行緒池對照示範；中介軟體管線（洋蔥模型）
* ch05：冪等鍵中間件 + 重試退避（含抖動）示範
* ch06：LRU 快取、Cache-Aside、單飛（singleflight）抗擊穿
* ch07：連線池的最小實現（借還/逾時/健康輪換）
* ch09：三種扣庫存（原子語句/悲觀鎖/樂觀鎖）對照 + 死鎖演示
* ch10：docker-compose（Kafka + RabbitMQ）、冪等消費者、DLQ 路由
* ch11：熔斷器狀態機、Redis 鎖（含 fencing token）、Outbox 中繼
* ch12：OpenTelemetry 自動插樁 demo + Trace ID 跨佇列傳播
* ch13：SSR/SSG/CSR 同一頁面的三種實現對照

所有範例以「能跑起來觀察」為目標，不追求工程完備。
