# 附錄 B：用 EXPLAIN 讀懂慢查詢與索引失效案例

第 7~9 章的資料庫機理，最終都要落在一個問題上：**「這條查詢為什麼慢？」** 本附錄是 EXPLAIN 的實戰教程——六個真實形狀的慢查詢案例，每個都從「現象」走到「根因」再到「修復」。

## B.0 EXPLAIN 的正確用法

```sql
-- 看計畫（估算，不執行）
EXPLAIN SELECT * FROM orders WHERE user_id = 123;

-- 看計畫 + 真實執行（含實際行數與耗時——必用！）
EXPLAIN ANALYZE SELECT ...;   -- PostgreSQL / MySQL 8.0.18+
```

**「估算 vs 實際」的差異是診斷金礦**：`rows` 預估 100、實際 50000——**統計資訊過時**（7.2 節），最佳化器在按舊地圖走路（ANALYZE 修復）。

### 關鍵欄位速查

| 欄位 | 健康值 | 警報值 |
|------|--------|--------|
| type | const/eq_ref > ref > range | **ALL（全表掃）**、index（全索引掃）|
| key | 命中的索引 | NULL（沒用索引）|
| rows | 與結果集同量級 | 遠大於結果集（估算失真或索引失效）|
| Extra | Using index（覆蓋，8.2 節）| **Using filesort**（排序沒吃索引）、**Using temporary**（臨時表）|

## B.1 案例一：缺索引的全表掃描

```sql
-- 現象：商品列表頁 2.3s
SELECT * FROM orders WHERE user_id = 123 ORDER BY created_at DESC LIMIT 20;
```

```text
EXPLAIN：type=ALL, rows=800萬, Extra=Using filesort
```

* **根因**：user_id 無索引 → 全掃 800 萬行 → 還要 filesort 排序；
* **修復**：聯合索引 `(user_id, created_at)`（8.2 節：等值在前、排序在後——**排序也免了**）；
* **驗證**：type=ref、rows=200、filesort 消失；執行時間 2.3s → 3ms。

## B.2 案例二：索引失效之「函數包裹」

```sql
-- 現象：明明有索引，還是全掃
SELECT * FROM orders WHERE DATE(created_at) = '2024-12-16';
```

```text
EXPLAIN：key=NULL, type=ALL
```

* **根因**：對索引欄位套函數——索引存的是原值，函數運算後匹配不上（8.1 節七宗罪第一條）；
* **修復**：`WHERE created_at >= '2024-12-16' AND created_at < '2024-12-17'`——**欄位「裸」在比較左側**；
* **通用教訓**：所有「函數包裹欄位」的寫法都要改寫為範圍條件（月份、年份、截斷同理）。

## B.3 案例三：隱式型別轉換

```sql
-- phone 是 VARCHAR；查詢帶數字
SELECT * FROM users WHERE phone = 13800138000;
```

```text
EXPLAIN：key=NULL（索引明明建了！）
```

* **根因**：字串欄位 vs 數字比較 → 隱式轉換 → 索引失效（8.1 節第三宗罪）；
* **修復**：`WHERE phone = '13800138000'`——**引號別省**；
* **防復發**：ORM 的參數型別與 Schema 對齊（4.3 節驗證鐵律二）。

## B.4 案例四：低選擇性——索引反而更慢

```sql
-- status 只有 3 個值，99% 是 'done'
SELECT * FROM orders WHERE status = 'done';
```

```text
EXPLAIN：key=idx_status, rows=800萬  ← 最佳化器選了索引，反而慢！
```

* **根因**：7.2 節「候選 C」的實錘——匹配 99% 的行，索引查找 + 大量回表（8.2 節）**比順序全掃更慢**（回表是隨機 I/O）；
* **修復方向**：反查低選擇性（查 `status='pending'` 的少數行才該用這個索引）；或複合索引把其他條件拉進來提高選擇性；或用覆蓋索引（`SELECT id, status`——免回表，8.2 節）；
* **教訓**：**「建了索引」不等於「會更快」——選擇性決定一切**（EXPLAIN ANALYZE 的實際行數是唯一裁判）。

## B.5 案例五：深分頁的回表風暴

```sql
-- 現象：翻到第 1000 頁卡死
SELECT * FROM orders WHERE user_id = 123
ORDER BY created_at DESC LIMIT 100000, 20;
```

```text
EXPLAIN：索引生效，但 rows=100020 ← 掃 10 萬行、回表 10 萬次、扔掉 10 萬
```

* **根因**：LIMIT 偏移 = 掃過並**丟棄**前 10 萬行（每行還要回表——8.2 節）；
* **修復**：**子查詢覆蓋索引定位 ID，再回表 20 次**：

```sql
SELECT * FROM orders o
JOIN (
  SELECT id FROM orders WHERE user_id = 123
  ORDER BY created_at DESC LIMIT 100000, 20
) t USING (id);
-- 子查詢走覆蓋索引（無回表）→ 外層只回表 20 次
```

* **教訓**：**「覆蓋索引先定位、回表放到最後」**是深分頁的標準刀法；產品層配合「游標分頁」（`WHERE created_at < 上一頁最後一條`）更優——連 OFFSET 都不用掃。

## B.6 案例六：統計過時——「沒改東西卻變慢」

```sql
-- 某天起，這條跑了半年的 SQL 突然 5s
SELECT * FROM orders WHERE merchant_id = 888 AND status = 'pending';
```

```text
EXPLAIN ANALYZE：
  預估 rows=50     ← 統計說 merchant 888 很小
  實際 rows=300000 ← 實際上這個商家爆量了！
```

* **根因**：統計資訊過時（7.2 節最佳化器的知識過期）——資料分佈漂移（某商家爆量）後，最佳化器仍按舊估算選了「以為會很小」的路徑（甚至選錯 JOIN 順序）；
* **修復**：`ANALYZE orders`（更新統計）→ 計畫立即恢復；
* **防復發**：自動統計開啟、大表提高取樣精度、**監控「預估 vs 實際行數的偏差」作為計畫退化的預警**（12.1 節指標的資料庫特化）。

## B.7 排查慢查詢的工作流（把六案例串成方法）

```mermaid
flowchart TD
    A["慢查詢日誌 / P99 告警（12.3 節）"] --> B["EXPLAIN ANALYZE"]
    B --> C{"key 命中索引？"}
    C -->|"否"| D["八宗罪排查（8.1 節）：<br/>函數/型別/前導模糊/OR/最左前綴"]
    C -->|"是"| E{"預估 ≈ 實際？"}
    E -->|"差很多"| F["統計過時 → ANALYZE（B.6）"]
    E -->|"接近"| G{"選擇性如何？"}
    G -->|"低（匹配太多）"| H["回表風暴 → 覆蓋索引/改寫（B.4、B.5）"]
    G -->|"高"| I["看 Extra：filesort/temporary？<br/>→ 聯合索引列序調整（8.2 節）"]
    D & F & H & I --> J["修復 → EXPLAIN 驗證 → 監控防復發"]
```

## B.8 修復的驗證與防復發

1. **EXPLAIN ANALYZE 前後對照**：type、rows、實際耗時三項都要改善（只看一項會自欺）；
2. **生產驗證**：測試庫的樣本資料會騙人（7.2 節）——真實資料量下的 EXPLAIN 才作數；
3. **索引稅的複查**：新索引對寫入的影響（8.1 節）——寫入延遲 P99 前後對比；
4. **進監控**：慢查詢日誌閾值（如 >200ms）+ 該語句的指標——**修復不進監控 = 半年後復發**（12.3 節閉環）。

## 小結

EXPLAIN 是「資料庫內部（7~9 章）」的透視鏡：八宗罪對應「為什麼不用索引」、選擇性對應「為什麼用了反而慢」、統計偏差對應「為什麼突然變慢」。**六個案例記住三句話：欄位要裸、覆蓋要早、統計要新**——慢查詢的一半世界就盡在掌握了。

附錄 C 用一張速查表收攏全書：瓶頸與解法的映射。
