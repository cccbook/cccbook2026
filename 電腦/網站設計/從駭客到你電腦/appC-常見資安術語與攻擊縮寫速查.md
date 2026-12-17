# 附錄 C：常見資安術語與攻擊縮寫速查

按主題分組的速查表。**用法**：讀行業報告時對照、面試前掃描、以及作為全書的索引式複習（每條都標了對應章節）。

## C.1 攻擊類型縮寫

| 縮寫/術語 | 全名 | 意思 | 章節 |
|-----------|------|------|------|
| **APT** | Advanced Persistent Threat | 進階持續性威脅——有組織、有資源、長期潛伏的攻擊者（多為國家級）| 0.1 |
| **OSINT** | Open Source Intelligence | 公開來源情報蒐集 | 1.1 |
| **C2/C&C** | Command and Control | 攻擊者與植入體之間的控制通道 | 6.2 |
| **RAT** | Remote Access Trojan | 遠端存取木馬（提供互動控制的植入體）| 6.2 |
| **XSS** | Cross-Site Scripting | 跨站腳本 | 4.1 |
| **CSRF/XSRF** | Cross-Site Request Forgery | 跨站請求偽造 | 4.2 |
| **SSRF** | Server-Side Request Forgery | 伺服器端請求偽造（誘騙伺服器發內部請求）| 4.3（變體）|
| **RCE** | Remote Code Execution | 遠端程式碼執行——最嚴重的漏洞後果 | 4.3、5.1 |
| **LPE** | Local Privilege Escalation | 本機提權漏洞 | 7.1 |
| **BOF** | Buffer Overflow | 緩衝區溢位 | 5.1 |
| **ROP** | Return-Oriented Programming | 返回導向程式設計 | 5.2 |
| **UAF** | Use-After-Free | 釋放後使用（記憶體漏洞家族）| 5.2 |
| **0-Day / n-Day** | —— | 無補丁漏洞 / 已披露漏洞 | 5.3 |
| **PtH** | Pass-the-Hash | 傳遞雜湊認證 | 8.1 |
| **RaaS** | Ransomware as a Service | 勒索軟體即服務 | 9.2 |
| **DDoS** | Distributed Denial of Service | 分散式拒絕服務 | 9.2（Impact 類）|
| **BEC** | Business Email Compromise | 商業郵件入侵 | 3.1 |
| **IoC** | Indicator of Compromise | 入侵指標（可搜尋的攻擊痕跡：雜湊、域名、IP）| 10.2、11.2 |
| **TTP** | Tactics, Techniques and Procedures | 戰術、技術與流程（攻擊者的「行為模式」）| 0.1、附錄 B |

## C.2 防禦類術語

| 縮寫/術語 | 全名 | 意思 | 章節 |
|-----------|------|------|------|
| **IDS / IPS** | Intrusion Detection/Prevention System | 入侵偵測/防禦系統 | 10.1 |
| **WAF** | Web Application Firewall | Web 應用防火牆 | 10.1 |
| **NGFW** | Next-Generation Firewall | 下一代防火牆 | 10.1 |
| **EDR** | Endpoint Detection and Response | 端點偵測與應變 | 10.2 |
| **XDR** | Extended Detection and Response | 跨域（端點+網路+郵件+雲）的 EDR 延伸 | 10.2 |
| **MDR** | Managed Detection and Response | 託管偵測與應變（外包的 SOC 能力）| 10.2 |
| **SOC** | Security Operations Center | 安全營運中心 | 10.2 |
| **SIEM** | Security Information and Event Management | 安全資訊與事件管理（日誌集中與關聯）| 10.1、10.2 |
| **UEBA** | User and Entity Behavior Analytics | 用戶與實體行為分析 | 10.2 |
| **DLP** | Data Loss Prevention | 資料外洩防護 | 9.1 |
| **CASB** | Cloud Access Security Broker | 雲應用安全代理 | 9.1 |
| **ZTNA** | Zero Trust Network Access | 零信任網路存取 | 10.3 |
| **PAM** | Privileged Access Management | 特權存取管理 | 8.3、10.3 |
| **PAW** | Privileged Access Workstation | 特權存取工作站 | 8.3 |
| **MFA / 2FA** | Multi-Factor Authentication | 多重驗證 | 3.1、11.3 |
| **FIDO2 / Passkey** | —— | 免密碼的硬體/同步憑證標準 | 3.1、11.3 |
| **SBOM** | Software Bill of Materials | 軟體物料清單 | 3.3 |
| **SLSA** | Supply-chain Levels for Software Artifacts | 供應鏈安全等級框架 | 3.3 |
| **DMARC** | Domain-based Message Authentication | 郵件防偽協議（SPF+DKIM 的策略層）| 3.1 |
| **MITRE ATT&CK** | —— | 攻擊行為知識庫 | 附錄 B |

## C.3 漏洞與披露術語

| 術語 | 意思 | 章節 |
|------|------|------|
| **CVE** | Common Vulnerabilities and Exposures——全球漏洞統一編號（CVE-2024-XXXX）| 0.3、5.3 |
| **CVSS** | Common Vulnerability Scoring System——漏洞嚴重度評分（0~10）| 5.3 |
| **CWE** | Common Weakness Enumeration——漏洞「類別」的分類法（如 CWE-787 越界寫入）| 5.1 |
| **PoC** | Proof of Concept——漏洞利用的概念驗證代碼 | 5.3 |
| **Exploit** | 利用程式（武器化的 PoC）| 5.3 |
| **Payload** | 載荷——利用成功後執行的實際惡意代碼 | 5.1、6.2 |
| **Shellcode** | 傳統上指「開 shell 的機器碼」，泛指注入的原始載荷 | 5.1 |
| **Fuzzing** | 自動化變異輸入以發現崩潰/漏洞 | 5.3 |
| **Responsible Disclosure** | 負責任披露（協調修補後公開）| 0.3 |
| **Bug Bounty** | 漏洞賞金計畫 | 0.3 |
| **In-the-wild** | 已被實際攻擊使用 | 5.3 |

## C.4 應變與鑑識術語

| 術語 | 意思 | 章節 |
|------|------|------|
| **IR** | Incident Response——事件應變 | 11.1 |
| **DFIR** | Digital Forensics and Incident Response——數位鑑識與應變 | 11.2 |
| **Dwell Time** | 滯留時間——入侵到被發現的時長 | 0.1 |
| **Containment** | 遏制（止血）| 11.1 |
| **Chain of Custody** | 證據鏈 | 11.1 |
| **Memory Dump** | 記憶體傾印 | 11.2 |
| **Timeline Analysis** | 時間線分析 | 11.2 |
| **Triage** | 分診（告警的優先級判斷）| 11.1 |
| **Tabletop Exercise** | 桌面演練 | 11.1 |
| **TTP Mapping** | 把事件映射到 ATT&CK 矩陣 | 附錄 B |

## C.5 有趣的「陷阱」術語（易混淆對照）

| 對 | 澄清 |
|----|------|
| IDS vs IPS | IDS 只報警，IPS 會攔截（在線部署）——10.1 |
| Vulnerability vs Exploit | 漏洞是「缺陷」，exploit 是「利用缺陷的程式」——5.3 |
| Threat vs Risk | 威脅是「誰/什麼會傷害你」，風險 = 威脅 × 脆弱性 × 資產價值——0.2 |
| Authentication vs Authorization | 認證（你是誰）vs 授權（你能做什麼）——CSRF 正是兩者間的縫隙——4.2 |
| IDS 告警 vs Incident | 告警是「可能」，事件是「確認與分析後的結論」——11.1 |
| 病毒 vs 蠕蟲 vs 木馬 | 病毒寄生於宿主檔案、蠕蟲自我傳播、木馬偽裝成有用軟體——3.3 |
| Hash vs Encryption | 雜湊單向不可逆，加密雙向可解——8.1 的 PtH 正是濫用「雜湊當密碼」——4.3/8.1 |

## C.6 繼續深挖的資源

* **免費經典書**：
  * 《The Web Application Hacker's Handbook》——Web 滲透的聖經（第 4 章）；
  * 《Hacking: The Art of Exploitation》——記憶體攻擊的經典（第 5 章）；
  * 《Practical Malware Analysis》——惡意軟體分析（第 7 章）；
  * 《Blue Team Handbook》——應變的口袋書（第 11 章）。
* **免費線上**：
  * OWASP Top 10 與 ASVS（Web 安全的清單與驗證標準）；
  * 《Orange Tsai 的演講》（Web 攻擊鏈大師的公開研究）；
  * Google Project Zero 的部落格（頂級漏洞研究）；
  * MITRE ATT&CK + Navigator（附錄 B）。
* **社群與媒體**：
  * Hacker News 的 security 板塊、The Hacker News、BleepingComputer（勒索/事件快訊）；
  * Krebs on Security（深度事件報道）；
  * 各廠商威脅情報年報（Verizon DBIR 每年的統計最值得讀——0.1 節數字的來源）。

**最後提醒（0.3 節）**：這些資源提供的知識同樣對攻防開放——你的用法決定它的價值。把每一條術語、每一種技術，都對應回本書的「防禦視角」段落下使用，你就是在做紫隊的事。

**全書完。**
