# 附錄 B：用 Wireshark 親眼看見握手與封包結構

附錄 A 的工具給你「答案」，Wireshark 給你「過程」——每一個位元、每一層標頭、每一次重傳，全部攤開。本附錄給出六個實驗，直接對應全書章節。

## B.0 準備

* 安裝：https://www.wireshark.org （或 `brew install --cask wireshark`）；
* 抓包許可權：macOS 安裝時授權 BPF；Linux 用 sudo 或加入 `wireshark` 群組；
* 介面選擇：有線選 `en0/eth0`，Wi-Fi 選對應介面。

**基本操作**：

* 紅色方塊開始/停止抓包；
* 上方過濾欄輸入**顯示過濾器**（只顯示匹配的封包），右鍵 → Follow → TCP Stream 可重組整條對話；
* 點選任一封包，中間窗格展開**逐層標頭**（Frame → Ethernet → IP → TCP…）——這正是 0.2 節封裝圖的活體展示。

## B.1 實驗一：看見三次握手（5.1 節）

過濾器：`tcp.port == 443 and tcp.flags.syn == 1 or tcp.flags.fin == 1`

操作：啟動抓包 → 訪問一個網站 → 停止。找到第一組：

```text
1. [SYN]    Seq=0    Win=65535        ← 客戶端 ISN（5.1 節：隨機的！）
2. [SYN, ACK] Seq=xxx Ack=1            ← 伺服器 ISN + 確認
3. [ACK]    Seq=1    Ack=xxx+1         ← 第三次握手（可攜資料）
```

展開第二個封包，逐欄對照 5.1 節的握手圖。順便看 **Window** 欄位（6.1 節的 rwnd）與 **Options** 裡的 `MSS`（8.1 節的分片避免）與 `SACK permitted`（5.2 節）。

## B.2 實驗二：看見 TLS 1.3 握手（3.4 節）

過濾器：`tls.handshake.type == 1 or tls.handshake.type == 2`

* **ClientHello**：展開 → Extensions → `key_share`——**3.4 節的 key_share 就在這裡**，客戶端第一次就附上了 ECDHE 公鑰；`supported_versions` 裡找 `TLS 1.3`；
* **ServerHello** 之後：注意從 Certificate 開始一切都顯示為 `Application Data`——**握手內容已加密**（3.4 節：連憑證都看不見了）。對比：若你抓到的是 TLS 1.2 的連線，Certificate 是明文可見的——兩代協定的差異一目了然；
* Follow → TLS Stream 看不到任何明文——這就是 3.1 節「HTTPS 讓中間人失明」的證據。

## B.3 實驗三：看見 HTTP 快取與 304（1.2 節）

操作：抓包 → 第一次訪問某網站 → 強制重新整理（Cmd+Shift+R）→ 再普通重新整理 → 停止。

過濾器：`http.request or http.response`

對照兩次請求的標頭：

```text
第一次（快取過期）：
  請求： If-None-Match: "v3f2a"
  回應： 304 Not Modified          ← 1.2 節：無主體，零下載

第二次（快取命中）：
  根本沒有 HTTP 封包！             ← 快取攔截，請求沒出門
```

「沒有封包」本身就是證據——1.2 節說「最快的請求是不必發出的請求」，現在你看見了它。

## B.4 實驗四：看見 DNS 查詢與回應（2.2 節）

過濾器：`dns`

操作：清除瀏覽器 DNS 快取（或重啟）→ 訪問新網站 → 停止。

觀察點：

* 請求是 **UDP 53 埠**（2.1 節：為什麼不用 TCP——握手太奢侈）；
* 回應的 **Answers** 區段展開，可見 CNAME 鏈（2.1 節）與 TTL（2.1 節）；
* 重複訪問後再抓，**查詢消失了**——解析器快取命中（2.2 節）。

## B.5 實驗五：看見 TCP 重傳與亂序（5.2 節）

最有效的方法：**人為製造丟包**。

* Wi-Fi 場景：走到訊號差的房間（11.1 節）；
* macOS/Linux 可用 `dummynet`/`tc` 注入丟包：`sudo tc qdisc add dev eth0 root netem loss 2%`（實驗後記得 `del`）。

過濾器：`tcp.analysis.flags`（Wireshark 自動標出異常）

```text
[TCP Retransmission]        ← 超時或快速重傳（5.2 節）
[TCP Dup ACK]               ← 重複 ACK：洞的信號（5.2 節）
[TCP Out-Of-Order]          ← 亂序：接收緩衝區將重排（5.2 節）
[TCP Window Full]           ← 流量控制生效（6.1 節）
```

Wireshark 的 `tcp.analysis` 家族就是一個「TCP 病理學清單」——每一種異常都對應 5、6 章的一個機制。

## B.6 實驗六：看見 ARP 與本地流量（10.2、10.3 節）

過濾器：`arp`

操作：`sudo arp -d -a`（清空 ARP 快取，Linux 用 `ip neigh flush all`）→ ping 一個區網設備 → 停止。

```text
1. ARP Request:  Who has 192.168.1.1? Tell 192.168.1.100
   （目的 MAC = FF:FF:FF:FF:FF:FF —— 10.1 節的廣播地址！）
2. ARP Reply:    192.168.1.1 is at AA:BB:CC:DD:EE:01
   （單播回應 —— 10.2 節的流程實況）
```

再展開任一普通封包的 **Ethernet II** 層：`Type: 0x0800`（10.1 節的層間分診）、FCS 之下的 `Frame check sequence`——10.1 節訊框結構的全部欄位在你眼前。

## B.7 Wireshark 的顯示過濾器速查

| 過濾器 | 用途 | 對應章節 |
|--------|------|----------|
| `tcp.flags.syn == 1` | 所有 SYN | 5.1 |
| `tcp.analysis.retransmission` | 重傳 | 5.2 |
| `tcp.analysis.zero_window` | 接收端窗口耗盡 | 6.1 |
| `tcp.analysis.duplicate_ack` | 重複 ACK | 5.2 |
| `tls.handshake` | TLS 握手過程 | 3.4 |
| `dns.flags.response == 0` | DNS 查詢（非回應）| 2.2 |
| `http.request.method == "GET"` | GET 請求 | 1.3 |
| `icmp.type == 11` | TTL 超時（traceroute 的回音）| 8.1 |
| `eth.dst == ff:ff:ff:ff:ff:ff` | 所有廣播幀 | 10.1 |
| `arp.duplicate-address-detected` | IP 衝突 | 12.2 |

## B.8 除錯心法

* **先過濾再閱讀**：原始抓包幾秒就有上千封包，先用過濾器收窄，再逐層展開；
* **Follow Stream 是神器**：右鍵 → Follow → TCP/UDP Stream，把一條連線的全部封包重組成對話；
* **Statistics → Conversations**：一眼看出誰在產生最多流量（12.2 節 NAT 表擠爆的偵察手段）；
* **注意隱私**：抓包會記錄你的一切明文流量（DNS、無加密的 HTTP、甚至本機其他應用）——別把 pcap 檔隨意分享。

## 小結

Wireshark 把全書的抽象機制變成可觸摸的證據：握手是三個真實的封包、快取是「消失的請求」、重傳是紅黑標記的異常。**理論 + 顯微鏡，才是完整的學習閉環**。最後一個附錄，把全書的知識濃縮成一張迷思對照表。
