# 附錄 A：用 curl、DevTools 與日誌追蹤一條完整請求的生命週期

理論讀完，該沿一條真實請求走完全程。本附錄給出「一條請求的完整觀測手冊」——把第 1~13 章的每一棒都用工具「看見」。

## A.0 觀測的總路線圖

```text
請求生命週期的觀測點（對應章節）：
① 瀏覽器 DevTools Network（第 1、13 章）
② CDN/邊界標頭（第 2 章）
③ 代理日誌與標頭（第 3 章）
④ 應用日誌 + Trace ID（第 4、12 章）
⑤ 快取命令行（第 6 章）
⑥ 資料庫慢查詢 + EXPLAIN（第 7~9 章 → 附錄 B）
⑦ 佇列積壓與消費日誌（第 10 章）
⑧ 指標面板與告警（第 12 章）
```

## A.1 DevTools：第 1 章與第 13 章的顯微鏡

打開 Chrome DevTools → Network 面板 → 重新載入頁面：

* **Timing 分頁**（一條請求的時間分解）——直接對應全書的延遲帳單：

```text
Queueing        2ms    ← 瀏覽器並行限制排隊（1.3 節 HTTP/1.1 六連線的遺產）
Stalled         1ms
DNS Lookup     12ms    ← 《從瀏覽器到路由器》第 2 章
Initial conn   45ms    ← TCP 握手（5.1 節）
SSL            38ms    ← TLS 握手（3.4 節）
Request sent    1ms
Waiting(TTFB)  80ms    ← 伺服器處理全程（本書 4~12 章！）
Content Dnld    5ms    ← 壓縮後的傳輸（13.2 節）
```

**TTFB（Time to First Byte）就是後端的世界**——本書全部章節的效果都壓縮在這個數字裡。

* **Headers 分頁**：看請求/回應標頭——Cookie（1.1）、CORS 標頭（1.2）、協定版本（h2/h3，1.3）、Cache-Control/ETag/age（13.2）、X-Forwarded-*（3.2）；
* **Initiator 欄位**：誰發起的請求（哪行 JS）——串聯 13.3 的執行鏈；
* **Performance 面板**：錄製一次載入——13.3 節的解析/佈局/繪製/合成全部可視化（長任務、強制同步佈局會被紅色標記）。

## A.2 curl：邊界與回應的檢查清單

```bash
# 1. 看完整標頭與快取生命（2.1、13.2 節）
curl -sD - -o /dev/null https://shop.example.com/
#    → 關注：cache-control、etag、age、x-cache（HIT/MISS）、server、via

# 2. 條件驗證（1.2《從瀏覽器到路由器》的 304 閉環）
curl -sD - -o /dev/null -H 'If-None-Match: "v3"' https://shop.example.com/logo.png
#    → 304 + 無 body = 快取契約生效

# 3. CORS 預檢（1.2 節的 OPTIONS 是程序不是錯誤）
curl -sD - -o /dev/null -X OPTIONS https://api.example.com/orders \
     -H 'Origin: https://app.example.com' \
     -H 'Access-Control-Request-Method: POST'
#    → 看 allow-origin/methods/headers 是否如配置

# 4. 壓縮協商（13.2 節）
curl -sD - -o /dev/null -H 'Accept-Encoding: br, gzip' https://shop.example.com/app.js
#    → content-encoding 是什麼？體積差多少？

# 5. 計時分解（12.3 節的命令行版）
curl -w "dns:%{time_namelookup} conn:%{time_connect} tls:%{time_appconnect} ttfb:%{time_starttransfer} total:%{time_total}\n" -o /dev/null https://api.example.com/healthz

# 6. 追蹤 ID（12.2 節）：帶著它進日誌系統
curl -sD - -o /dev/null -H 'traceparent: 00-abcdef0123456789-0123456789abcdef-01' https://api.example.com/orders
#    → 然後在日誌系統搜這個 trace_id
```

## A.3 伺服器側：日誌與指標的接合

### 應用日誌（4.2、12.1 節）

```bash
# 結構化日誌的檢索（假設 JSON 日誌進了 Loki/Elasticsearch）
grep '"order_id":42' app.log | jq '.ts, .duration_ms, .error'
```

### 反向代理的存取日誌（3.1 節）

```nginx
# Nginx 日誌格式：把上游耗時記下來（12 章的素材）
log_format upstream_time '$remote_addr [$time_local] '
                         '"$request" $status body_bytes=$body_bytes_sent '
                         'rt=$request_time urt=$upstream_response_time '
                         'uaddr=$upstream_addr trace=$http_traceparent';
```

* `request_time` vs `upstream_response_time` 的差 = **代理自己的緩衝/排隊**（3.1 節背壓的可見化）；
* `$upstream_addr` 出現多個 = 發生了重試（5.3 節的重試在這裡現形）。

### 指標面板（12.1 節四黃金信號）

每個指標的「健康基線」與「異常指紋」：

| 指標 | 基線 | 異常指紋 → 章節 |
|------|------|------------------|
| P99 延遲 | 穩定 | 突刺 → 12.3 節配方三 |
| 錯誤率 | <0.1% | 5xx 突增 → 下游熔斷？11.1 |
| 連線池使用率 | <50% | >80% → 慢事務/洩漏，7.1 |
| 快取命中率 | >90% | 斷崖 → 6.3 節穿透/雪崩 |
| 佇列積壓 | ≈0 | 持續上漲 → 消費者故障，10.3 |
| 複製延遲 | <1s | 飆升 → 大批量寫入，7.3 |

## A.4 快取與佇列的命令行

```bash
# Redis（6 章）：看鍵的 TTL 與形狀
redis-cli TTL "book:42"              # -2 不存在 / -1 永不過期（警惕 6.2 節！）
redis-cli GET "book:42" | head -c 200
redis-cli --latency                  # 快取層自己的延遲

# 資料庫連線（7.1 節）
mysql -e "SHOW PROCESSLIST;"         # 誰在跑、跑多久（長事務現形）
mysql -e "SHOW ENGINE INNODB STATUS\G" | grep -A5 "LATEST DETECTED DEADLOCK"

# Kafka（10 章）：積壓的量
kafka-consumer-groups.sh --bootstrap-server localhost:9092 \
  --describe --group order-consumers | awk '{print $2, $6}'
# LAG 欄位 = 積壓（10.3 節的告警來源）
```

## A.5 綜合演練：一條「慢請求」的完整追查

```text
場景：使用者回報「下單轉圈 5 秒」，附截圖。

① DevTools：TTFB = 4900ms（後端慢，13.3 前端無罪）
② curl -w：重現 ttfb=4900ms → 穩定慢
③ 代理日誌：urt=4890ms → 應用慢（代理無罪）
④ 日誌系統：按 trace_id 查 → trace 樹顯示：
   order-service 4800ms
   └─ inventory-service 4750ms
      └─ db span 4700ms ← 慢查詢！
⑤ 慢查詢日誌 + EXPLAIN（附錄 B）：
   type=ALL、rows=800 萬 → 缺索引 + 統計過時
⑥ 修復：加聯合索引 → ANALYZE → EXPLAIN 驗證 type=ref
⑦ 監控驗證：P99 回落到 420ms；加「慢查詢告警」防復發（12.3 節閉環）
```

**這條鏈路用到的每個工具，都對應本書某章的概念**——附錄 A 就是「全書的操作手冊」。附錄 B 深入其中最重要的一環：EXPLAIN。
