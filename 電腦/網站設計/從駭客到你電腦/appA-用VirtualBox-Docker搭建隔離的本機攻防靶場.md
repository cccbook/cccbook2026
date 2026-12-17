# 附錄 A：用 VirtualBox / Docker 搭建隔離的本機攻防靶場

> **倫理重申（0.3 節）**：本附錄的所有演練僅在**你自己的、與外界隔離的虛擬環境**中進行。靶場的唯一目的是把本書的原理變成可操作的肌肉記憶，供防禦與合法測試之用。

## A.0 靶場的總體設計

一個好的本地靶場有三個原則：

1. **網路隔離**：虛擬機之間互通、但**不通向真實網路**（VirtualBox 的 Host-Only/Internal 網路）；
2. **快照紀律**：每個階段打快照——「被攻陷」與「恢復」都是一鍵的事（11.1 節應變的演練化）；
3. **對稱視角**：同時部署攻擊者機與受害機——**紅藍兩個視角都跑一遍**（0.2 節紫隊思想）。

```mermaid
flowchart LR
    subgraph 隔離網段（Internal Network）
    K["Kali Linux<br/>（攻擊者視角）"] --- T1["Metasploitable / DVWA<br/>（受害機：漏洞明確的靶）"]
    K --- T2["Windows Server 評估版<br/>（AD 靶場）"]
    K --- T3["乾淨 Linux<br/>（藍隊視角 + 日誌伺服器）"]
    end
    K -.絕不通向外網.-> X["（無橋接網卡）"]
```

## A.1 VirtualBox 基本搭建

### 步驟

1. **安裝**：https://www.virtualbox.org 下載並安裝（macOS 需允許核心擴充）；
2. **攻擊機**：下載 Kali Linux 的 VirtualBox 預裝映像（Offensive Security 官方提供）——免安裝、工具齊全；
3. **受害機一（Linux）**：下載 **Metasploitable 3** 或 **Metasploitable 2**（官方漏洞靶機——每個服務都是故意留的漏洞，附說明文件，最適合對照第 2 章的掃描結果）；
4. **受害機二（Web）**：用 Docker 跑 **DVWA**（Damn Vulnerable Web Application，第 4 章的 Web 靶場，下述）；
5. **受害機三（Windows/AD）**：Microsoft 官方的 **Windows 評估版 ISO**（90 天免費）+ 腳本把一台機器提升為域控制器、另一台加入域——第 8 章的 AD 靶場；
6. **網路設定**：所有 VM 的網卡設為「Internal Network」，攻擊機可加一塊「Host-Only」網卡便於管理；**刪除/禁用 NAT 網卡**確保隔離。

### 快照工作流

```text
基底快照（安裝完成、未打補丁）→ 快照 A
  ├─ 演練：第 2 章掃描 → 回到快照 A
  ├─ 演練：第 4 章 DVWA → 回到快照 A
  └─ 演練：第 6~8 章（Windows 靶）→ 回到快照 A
```

## A.2 用 Docker 跑 Web 靶場（第 4 章專用）

Docker 是最輕量的 Web 漏洞演練環境：

```bash
# DVWA：XSS / CSRF / SQL 注入 / 命令注入的官方靶場
docker run -d -p 80:80 --name dvwa vulnerables/web-dvwa
# 瀏覽器打開 http://localhost → 預設帳密 admin/password
# 安全等級從 low → high 逐級演練（low=無防禦，high=現代防禦）

# Juice Shop：現代化的 Web 安全練習場（OWASP 官方）
docker run -d -p 3000:3000 bkimminich/juice-shop
# 打開 http://localhost:3000，內建挑戰計分板
```

對照本書的用法：

| DVWA 模組 | 對應章節 |
|-----------|----------|
| XSS（Reflected/Stored/DOM）| 4.1 |
| CSRF | 4.2 |
| SQL Injection / Blind | 4.3 |
| Command Injection | 4.3 |
| File Inclusion / Upload | 4.3 的變體 |

**重要**：只綁 localhost 或隔離網段——不要把 DVWA 暴露到公網（它是「故意脆弱」的，暴露即犯罪邀請）。

## A.3 線上合法靶場（超越本機）

本機靶場之外，這些平台提供**合法的遠端演練環境**（平台方明確授權你攻擊其中的機器）：

| 平台 | 特點 | 適合 |
|------|------|------|
| **TryHackMe** | 引導式房間（Guided），教學性最強 | 零基礎入門 |
| **Hack The Box** | 真實感強的滲透挑戰，含企業 AD 場景（Pro Labs）| 進階 |
| **VulnHub** | 下載型漏洞靶機，放進 VirtualBox 自己打 | 本機練習 |
| **OverTheWire (Bandit/Natas)** | 命令行與 Web 的基礎挑戰 | 基礎技能 |
| **Attack-Defense / CyberDefenders** | 藍隊向（鑑識、日誌分析）| 第 11 章練習 |

注意平台的規則：**範圍只限靶場內的機器**——對平台其他用戶或基礎設施的攻擊同樣違規違法（0.3 節）。

## A.4 藍隊側的搭建（對稱視角）

靶場的另一半：**在受害機上裝防禦視角的工具，攻擊前後對比日誌**——這是紫隊的精髓：

* **日誌集中**：受害機安裝 syslog 轉發到「乾淨 Linux」（A.1 的 T3）——演練第 9.3 節「日誌抹除 vs 遠端副本」；
* **Sysmon（Windows）**：安裝 Sysmon + 基礎配置——演練第 7 章持久化時，觀察哪些操作留下 Sysmon 事件（進程創建、登錄檔修改）——**10.2 節 EDR 遙測的 DIY 版**；
* **Suricata/Zeek（網路）**：在攻擊機與受害機之間做流量鏡像，觀察 IDS 對第 2 章（掃描）、第 6 章（C2 信標）流量的告警；
* **Wazuh（開源 XDR/SIEM）**：一條 docker compose 就能起——把整個靶場的告警集中起來，體驗 10.2 節的「行為關聯」。

## A.5 演練劇本：把本書跑一遍

一個建議的完整演練（每個階段做完記筆記——攻擊做了什麼、防禦在哪能看到）：

```text
第 1 天：OSINT 模擬（1 章）
  → 用自己註冊的假域名演練子域枚舉與 CT 日誌查詢
第 2 天：掃描（2 章）
  → Nmap 掃 Metasploitable：全連接 vs SYN 的日誌差異
  → 在受害機上觀察 auth 日誌，理解「掃描留什麼痕跡」
第 3 天：Web（4 章）
  → DVWA low 級：手工跑通 SQL 注入 → 參數化後（high 級）再試
  → 在 Web 伺服器日誌裡找自己的注入請求
第 4 天：通道（6 章）
  → 演練反向連線的概念（靶場內），並在 Suricata 上看它觸發什麼
第 5 天：持久化與鑑識（7、11 章）
  → 攻擊視角：加一個 cron 持久化
  → 藍隊視角：在 Sysmon/日誌裡找到它，寫一條偵測規則
第 6 天：應變（11.1）
  → 快照回滾後「假裝發現入侵」，走一遍遏制流程，寫 IR 報告
```

**每個階段的核心練習都是「攻防對照」**：同一個動作，攻擊者的筆記 vs 防禦者的日誌——這份對照表就是紫隊產出（0.2 節）。

## A.6 安全與法律檢查表

- [ ] 所有 VM 的網卡確認為 Internal/Host-Only（無橋接、無 NAT）
- [ ] 靶場 Docker 埠只綁 localhost
- [ ] 快照與備份齊全（靶場失控可隨時重置）
- [ ] 靶場內的任何工具不下載到真實工作環境
- [ ] 不對任何非靶場系統使用本書技術（0.3 節）
- [ ] 企業環境演練需書面 RoE（0.3 節）

## 小結

靶場把「讀懂」變成「做過」——而做過的記憶在真正的應變時刻價值千金（11.1 節：演練過的團隊與沒演練過的團隊，黃金一小時的表現天差地別）。附錄 B 把這些練習映射到行業標準框架，讓你的學習對齊職業座標。
