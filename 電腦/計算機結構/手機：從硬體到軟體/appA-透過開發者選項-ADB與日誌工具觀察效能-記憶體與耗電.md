# 附錄 A：透過開發者選項、ADB / 日誌工具觀察效能、記憶體與耗電

本書理論的觀測手冊——**你的手機就是實驗室**。所有操作在你的設備上進行（附錄 B 對應「異常解讀」）。

## A.0 開啟開發者選項與 ADB

```text
1. 設定 → 關於手機 → 連點「版本號」7 次 → 解鎖開發者選項
2. 設定 → 系統 → 開發人員選項 → 開啟 USB 偵錯
3. 電腦安裝 ADB（Android platform-tools）
4. 手機連電腦 → 手機上確認授權
adb devices   # 確認連線
```

## A.1 看見排程與效能（第 1、8 章）

```bash
# CPU 各核心的即時頻率（大小核的實況——1.1 節）
adb shell cat /sys/devices/system/cpu/cpu*/cpufreq/scaling_cur_freq

# 跑一個 App 後再看——大核頻率上去了？小核在忙什麼？
adb shell top -H -n 1 | head -30     # 執行緒級 CPU 佔用
adb shell dumpsys cpuinfo            # 行程級彙總

# 幀率與掉幀（6.3 節——開發者選項開啟「設定檔 GPU 渲染」）
# 設定 → 開發人員選項 → 硬體加速渲染 → 設定檔 GPU 渲染 → 螢幕上顯示長條圖
# 每根柱子 = 一幀的耗時（超過 16.7/8.3ms 線 = 掉幀風險）

# 系統級追蹤（Perfetto——12 章式《從瀏覽器到伺服器》的全鏈追蹤）
# https://ui.perfetto.dev —— 抓 CPU 排程、幀渲染、耗電的完整時間線
```

## A.2 看見記憶體（第 2 章）

```bash
# 行程記憶體的分解（2.1、2.3 節）
adb shell dumpsys meminfo <包名>
# 重點欄位：
#   PSS Total：實際佔用的物理記憶體
#   Private Dirty：這個 App 獨占的（殺了就釋放——LMK 的標的）
#   ZRAM swap 使用量：被壓縮了多少（2.3 節）

# 全局記憶體狀態
adb shell cat /proc/meminfo | head -15

# 觀察 LMK 犧牲者（誰被殺了）
adb shell dumpsys activity | grep -A5 "killed"
adb logcat -d | grep -i "lowmemorykiller\|am_kill"
```

## A.3 看見耗電（第 3、4、11 章）

```bash
# 電池歷史（誰在耗電——3.3 節偷電排行）
adb shell dumpsys batterystats --charged <包名>

# 喚醒追蹤（誰讓系統不睡——3.3 節 wake lock 濫用）
adb shell dumpsys power | grep -A10 "Wake Locks"
adb shell dumpsys deviceidle | head -20     # Doze 狀態

# 網路流量（4.3 節——哪個 App 在背景傳資料）
adb shell dumpsys netstats | head -40

# 溫度（11.1 節溫控）
adb shell dumpsys thermalservice
```

## A.4 感測器與顯示（第 5、6 章）

```bash
# 感測器清單與能力（5.1 節——你的手機有哪些感測器？）
adb shell dumpsys sensorservice | head -40

# 顯示的更新率與模式（6.1 節 LTPO——滑動 vs 靜止時觀察變化）
adb shell dumpsys display | grep -i "refresh\|fps"
```

## A.5 日誌的藝術（12 章思想《從瀏覽器到伺服器》）

```bash
# logcat 的分級與過濾（12.1 節《從瀏覽器到伺服器》日誌等級）
adb logcat -s ActivityManager:I     # 只看生命週期事件（9.3 節）
adb logcat -s CameraService:V       # 相機服務全級別（5.3 節）

# ANR 與崩潰的現場（9.2 節）
adb logcat -d | grep -B2 -A20 "ANR in"
adb bugreport bug.zip               # 完整系統報告（排障大殺器）
```

## A.6 排查心法

1. **先建立基線**：正常狀態的頻率/記憶體/耗電先記下來——**異常是相對於基線的**（12.3 節《從瀏覽器到伺服器》）；
2. **一次只變一個變數**：換 App/換場景/換網路——**對照實驗**；
3. **時間對齊**：耗電異常 vs 螢幕/網路/溫度的時間線——**疊起來看**（12.1 節《從瀏覽器到伺服器》事件線）；
4. **iOS 用戶**：設定 → 隱私與安全性 → 分析與改進 → 分析資料（log-agggregated 檔）——**蘋果版的 battystats**；Xcode Instruments 是開發者的 Perfetto。

## 小結

| 工具 | 對應章節 | 看見什麼 |
|------|----------|----------|
| scaling_cur_freq | 1.1、8.2 | 大小核的實時分工 |
| dumpsys meminfo | 2.1、2.3 | PSS/Private/ZRAM |
| batterystats | 3.3、4.3、11.1 | 偷電兇手排行 |
| GPU 渲染長條 | 6.3、9.2 | 幀預算與掉幀 |
| Perfetto | 12 章《從瀏覽器到伺服器》 | 全鏈時間線 |
| logcat/bugreport | 8~11 章 | 生命週期/ANR/崩潰現場 |

附錄 B 用這些工具解讀四大疑難雜症。
