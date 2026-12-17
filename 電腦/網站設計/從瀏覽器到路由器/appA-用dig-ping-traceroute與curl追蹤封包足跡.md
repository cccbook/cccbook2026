# 附錄 A：用 dig、ping、traceroute 與 curl 追蹤封包足跡

理論讀完，該動手了。本附錄用四個命令行工具，把書中的關鍵章節逐一「看見」。所有命令在 macOS / Linux 終端直接可用（Windows 建議用 WSL）。

## A.1 dig：看見 DNS 的階層（對應第 2 章）

### 基本查詢

```bash
dig example.com
```

重點看回應的**旗標與區段**：

```text
;; ANSWER SECTION:
example.com.    3600  IN  A  93.184.216.34
                ↑
              TTL（2.1 節：這條紀錄能快取多久）
```

### 2.2 節的「迭代查詢」親手重演

用 `+trace` 選項，讓 dig 模擬遞迴解析器的完整階層走法：

```bash
dig +trace example.com
```

你會看到 2.2 節時序圖的實況：

```text
.                       NS  a.root-servers.net.      ← 2.3 節：根
com.                    NS  a.gtld-servers.net.      ← TLD
example.com.            NS  ns1.example.com.         ← 權威（glue record 附 IP）
example.com.            A   93.184.216.34            ← 最終答案
```

### 其他實用的 dig 技巧

```bash
dig +short example.com          # 只要答案
dig example.com MX              # 郵件交換器（2.1 節紀錄類型）
dig example.com AAAA            # IPv6（7.3 節）
dig @1.1.1.1 example.com        # 指定解析器（2.2 節的公共解析器）
dig example.com NS +nodnssec    # 對照有無 DNSSEC（2.4 節）
dig example.com CNAME           # 看有沒有別名鏈（2.1 節的 CNAME 延遲）
```

### 驗證快取（1.2 節）

連查兩次同一域名，第二次的 TTL 會**變小**（被本地解析器快取了一段時間）：

```bash
dig example.com +noall +answer   # TTL=3600
# 等 10 秒
dig example.com +noall +answer   # TTL=3590 ← 快取命中！
```

## A.2 ping：測量 RTT 與可達性（對應 6.1 節）

```bash
ping example.com
```

```text
64 bytes from 93.184.216.34: icmp_seq=1 ttl=56 time=12.3 ms
                                      ↑       ↑
                              對方的初始 TTL    這正是 RTT（往返時間）
```

兩個解讀要點：

* **time 就是 RTT**——把這個數字代入 6.1 節的延遲頻寬積公式，可以估算「跑滿這條路需要多大視窗」；
* **ttl 是對方的初始 TTL 減去路徑跳數**（8.1 節）：對方若初始 64，這裡顯示 56，說明隔了 8 台路由器。這也是粗略判斷作業系統（64 vs 128）的方法。

### ping 不通的診斷意義

* `ping IP` 通、`ping 域名` 不通 → DNS 層問題（2 章）；
* 兩者都不通 → 路由/鏈路層問題（8~10 章）；
* 都通但瀏覽器打不開 → 應用層/TLS 問題（1、3 章）。

注意有些伺服器**故意**不回應 ICMP（防火牆策略），ping 不通不代表服務掛了——這是「ICMP 只是協定的一部分，不是全部」（8.1 節 PMTUD 黑洞）的日常體現。

## A.3 traceroute：畫出封包的路徑（對應 8.1、9 章）

```bash
traceroute example.com        # macOS
# 或 traceroute -I example.com  （用 ICMP，遇到 UDP 被擋時改用）
```

原理正是 8.1 節的 TTL：發 TTL=1、2、3… 的封包，讓每台路由器回 ICMP 超時：

```text
 1  192.168.1.1            1.2 ms   ← 你家的路由器（8.3 節的預設閘道！）
 2  61.220.35.1            8.9 ms   ← ISP 的第一跳
 3  220-128-xxx.xxx        9.5 ms
 4  * * *                           ← 這跳不回 ICMP（路由器可選擇不理）
 5  ae-3.cr2.xxx           45 ms
 ...
```

解讀技巧：

* **`* * *`** 不一定是故障——那台路由器只是不回應 traceroute 的探測包（限速或策略），路徑照樣通過它；
* **對照第 9 章**：用 `whois` 查每跳 IP 的 ASN，可以看出封包穿越了哪些「王國」：

```bash
whois 220.128.xxx.xxx | grep -i origin   # 看這跳屬於哪個 AS
```

* **延遲躍升點**：某跳的 time 突然從 9ms 跳到 45ms，通常就是海底電纜的登陸/跨界點（13.2 節的物理極限在這裡可見）。

## A.4 curl：看見 HTTP 與 TLS 的對話（對應 1、3 章）

### 看見完整握手時間軸

```bash
curl -v https://example.com -o /dev/null
# 或看計時分解：
curl -w "DNS:%{time_namelookup}  TCP:%{time_connect}  TLS:%{time_appconnect}  首位元組:%{time_starttransfer}  總計:%{time_total}\n" -o /dev/null https://example.com
```

```text
DNS:0.012  TCP:0.045  TLS:0.098  首位元組:0.210  總計:0.235
     ↑         ↑          ↑            ↑
   第2章    5.1節握手   3.4節握手     伺服器處理
```

**把每個數字對應到章節**，時間帳單就從抽象變成實感：`time_connect - time_namelookup` = TCP 握手（1 RTT）；`time_appconnect - time_connect` = TLS 握手（1 RTT，TLS 1.3）。

### 觀察 HTTP 標頭與狀態碼（1.3 節）

```bash
curl -I https://example.com           # 只看回應標頭
curl -v https://example.com           # 詳細：請求+回應+TLS 資訊
curl --http2 -v https://example.com   # 觀察協定升級（1.3 節）
```

注意 `-I`（HEAD 請求）回應裡的：

* `Cache-Control`、`ETag` —— 1.2 節的快取契約實物；
* `Strict-Transport-Security` —— 3.1 節的 HSTS；
* `Server` —— 伺服器自報家門（也是資訊洩漏面）。

### 驗證 TLS 細節（3.3 節）

```bash
curl -v https://example.com 2>&1 | grep -A5 "SSL connection"
openssl s_client -connect example.com:443 -servername example.com </dev/null
```

`openssl` 的輸出裡可以看到：TLS 版本（1.3?）、密碼套件（AEAD?）、**完整憑證鏈**（3.3 節的根→中繼→葉）、有效期。

## A.5 綜合實驗：診斷一個「打不開的網站」

把四個工具按分層框架（0.2 節）串成排除法流程：

```text
1. ping 93.184.216.34          → 網路層通嗎？（8 章）
2. dig example.com             → DNS 給的 IP 對嗎？（2 章）
3. curl -v https://example.com → TLS/HTTP 卡在哪？（1、3 章）
4. traceroute example.com      → 路徑上哪一跳延遲暴增？（8、9 章）
```

每次只改變一層的假設，觀察一層的證據——**這就是全書分層思想的實戰形態**。

## A.6 本地最後一跳：ARP 與路由表

```bash
arp -a          # 10.2 節：區網內誰在哪個 MAC
netstat -rn     # 或 ip route（Linux）：8.2 節的路由表實物
                # 第一行通常就是 0.0.0.0/0 → 預設閘道（8.3 節）
```

看到自家路由表裡那條 `default via 192.168.1.1`，你就看到了 8.3 節所說的「走出區域網路的第一步」的實物。

## 小結

| 工具 | 對應章節 | 看見什麼 |
|------|----------|----------|
| dig | 2 | DNS 階層、TTL、紀錄類型 |
| ping | 6.1、8.1 | RTT、TTL、可達性 |
| traceroute | 8、9、13 | 逐跳路徑、跨界延遲 |
| curl | 1、3 | 標頭、狀態碼、握手時間分解 |
| arp/netstat | 8、10 | 本地 MAC 表與路由表 |

命令是顯微鏡，分層框架是顯微鏡下的地圖。下一個附錄，把顯微鏡升級到電子顯微鏡——Wireshark。
