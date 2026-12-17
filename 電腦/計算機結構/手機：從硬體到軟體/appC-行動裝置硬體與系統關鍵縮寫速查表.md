# 附錄 C：行動裝置硬體與系統關鍵縮寫速查表

## C.1 晶片與運算（第 1 章）

| 縮寫 | 全名 | 意思 | 節 |
|------|------|------|-----|
| **SoC** | System on Chip | 系統單晶片（CPU+GPU+NPU+ISP 全在一顆）| 1 |
| **big.LITTLE** | —— | ARM 大小核架構（2011）| 1.1 |
| **DVFS** | Dynamic Voltage & Frequency Scaling | 動態電壓頻率調整（P∝V²）| 1.1、3.3 |
| **EAS** | Energy Aware Scheduling | 能效感知排程（Linux）| 8.2 |
| **NPU** | Neural Processing Unit | AI 加速器（2017 A11 起標配）| 1.2、11.2 |
| **ISP** | Image Signal Processor | 影像訊號處理器 | 1.2、5.3 |
| **DSP** | Digital Signal Processor | 數位訊號處理器（音訊/感測）| 1.2 |
| **TDP** | Thermal Design Power | 熱設計功耗 | 1.3 |
| **VC** | Vapor Chamber | 均熱板（VC 散熱）| 1.3 |
| **MAC** | Multiply-Accumulate | 乘加運算（NPU 核心）| 1.2、11.2 |
| **TFLOPS** | Tera Floating-point Ops | 每秒兆次浮點運算 | 1.2 |

## C.2 記憶體與儲存（第 2 章）

| 縮寫 | 全名 | 意思 | 節 |
|------|------|------|-----|
| **LPDDR** | Low Power Double Data Rate | 低功耗 DRAM（LPDDR5/5X）| 2.1 |
| **PoP** | Package-on-Package | 記憶體疊封在 SoC 上 | 2.1 |
| **UFS** | Universal Flash Storage | 手機快閃儲存（UFS 2.1/3.1/4.0）| 2.2 |
| **eMMC** | embedded MultiMediaCard | 舊世代儲存（UFS 前身）| 2.2 |
| **FTL** | Flash Translation Layer | 快閃轉換層（映射/磨損均衡/GC）| 2.2 |
| **WA** | Write Amplification | 寫入放大 | 2.2 |
| **SLC Cache** | Single-Level Cell Cache | 模擬 SLC 的快取 | 2.2 |
| **F2FS / APFS** | —— | 為快閃設計的檔案系統（Google/Apple）| 2.2 |
| **ZRAM** | Compressed RAM | 記憶體內壓縮交換 | 2.3 |
| **LMK** | Low Memory Killer | 低記憶體殺手 | 2.3 |
| **PSS** | Proportional Set Size | 行程實際佔用的物理記憶體 | 附錄 A |

## C.3 電池與電源（第 3 章）

| 縮寫 | 全名 | 意思 | 節 |
|------|------|------|-----|
| **Li-Po** | Lithium Polymer | 鋰聚合物電池 | 3.1 |
| **SoC** | State of Charge | 電量百分比（注意與 SoC 晶片同縮寫！）| 3.2 |
| **SoH** | State of Health | 電池健康度 | 3.1 |
| **SEI** | Solid Electrolyte Interphase | 負極介面膜（老化的主角）| 3.1 |
| **PMIC** | Power Management IC | 電源管理晶片 | 3.3 |
| **PPS** | Programmable Power Supply | USB PD 的可編程供電 | 3.2 |
| **Bypass** | —— | 旁路供電（充電器直餵主機板）| 3.2 |
| **AOD** | Always-On Display | 息屏顯示 | 3.3 |

## C.4 射頻與通訊（第 4 章）

| 縮寫 | 全名 | 意思 | 節 |
|------|------|------|-----|
| **Baseband** | —— | 基頻晶片（通訊大腦）| 4.1 |
| **RF FE** | RF Front-End | 射頻前端（PA/LNA/濾波/開關）| 4.1 |
| **PA / LNA** | Power/Low-Noise Amplifier | 功率/低噪放大器 | 4.1 |
| **BAW / SAW** | Bulk/Surface Acoustic Wave | 體聲波/聲表面波濾波器 | 4.1 |
| **CA** | Carrier Aggregation | 載波聚合 | 4.2 |
| **MIMO** | Multiple Input Multiple Output | 多天線空間復用 | 4.2 |
| **mmWave / Sub-6** | —— | 毫米波 / 6GHz 以下 5G | 4.2 |
| **QAM** | Quadrature Amplitude Modulation | 正交幅度調變（256QAM…）| 4.1 |
| **BLE** | Bluetooth Low Energy | 低功耗藍牙 | 4.2 |
| **NAT-T** | —— | （參見《從雲端到地端》4.1 節）| —— |
| **DTX/DRX** | Discontinuous TX/RX | 間斷收發（省電）| 4.3 |

## C.5 感測、相機與顯示（第 5~6 章）

| 縮寫 | 全名 | 意思 | 節 |
|------|------|------|-----|
| **MEMS** | Micro-Electro-Mechanical Systems | 微機電系統（感測器的工藝）| 5.1 |
| **IMU** | Inertial Measurement Unit | 慣性測量單元（陀螺+加速度）| 5.1 |
| **SE / TEE** | Secure Enclave / Trusted Execution Env. | 安全隔離區/可信執行環境 | 5.2 |
| **TrustZone** | —— | ARM 的安全雙世界 | 5.2 |
| **CMOS** | Complementary Metal-Oxide-Semiconductor | 感光元件技術 | 5.3 |
| **OIS / EIS** | Optical / Electronic Image Stabilization | 光學/電子防手震 | 5.3 |
| **HDR** | High Dynamic Range | 高動態範圍 | 5.3 |
| **ZSL** | Zero Shutter Lag | 零快門延遲（連拍緩衝）| 5.3 |
| **OLED / LCD** | —— | 自發光 / 液晶面板 | 6.1 |
| **PWM** | Pulse Width Modulation | 脈寬調光 | 6.1 |
| **LTPO** | Low-Temperature Polycrystalline Oxide | 可變更新率面板技術（1~120Hz）| 6.1 |
| **VSYNC** | Vertical Synchronization | 垂直同步（幀節拍器）| 6.3 |
| **HWC** | Hardware Composer | 硬體合成器 | 6.3 |

## C.6 系統與安全（第 7~11 章）

| 縮寫 | 全名 | 意思 | 節 |
|------|------|------|-----|
| **BootROM / Bootloader** | —— | 引導 ROM / 引導載入器 | 7.1 |
| **AVB** | Android Verified Boot | 驗證開機（信任鏈）| 7.1 |
| **DT** | Device Tree | 裝置樹（硬體描述）| 7.2 |
| **HAL** | Hardware Abstraction Layer | 硬體抽象層 | 7.2 |
| **A/B Slots** | —— | 無縫更新的雙分區 | 7.3 |
| **OTA** | Over-The-Air | 空中更新 | 7.3 |
| **ART** | Android Runtime | Android 執行時（JIT/AOT）| 9.1 |
| **ANR** | Application Not Responding | 應用無回應 | 9.2 |
| **IPC / Binder / XPC** | —— | 跨行程通訊（Android/iOS）| 8.1 |
| **UID / SEAndroid** | —— | 沙盒的 Linux 身分 / 強制存取控制 | 10.1 |
| **FCM / APNs** | Firebase/Apple Push Notification service | 推播服務 | 10.3 |
| **JIT / AOT** | Just-in-Time / Ahead-of-Time | 即時/預先編譯 | 9.1 |
| **NDK / SDK** | Native/Software Development Kit | 原生/軟體開發包 | 9.1 |
| **GCD** | Grand Central Dispatch | iOS 的併發模型 | 9.2 |

## C.7 同縮寫陷阱（面試與閱讀防混淆）

| 縮寫 | 可能指 | 判斷 |
|------|--------|------|
| **SoC** | System on Chip（晶片）/ State of Charge（電量）| 上下文：硬體 vs 電池 |
| **AOT** | Ahead-of-Time（編譯）| 通常唯一 |
| **ISP** | Image Signal Processor / Internet Service Provider | 硬體 vs 網路 |
| **TEE** | Trusted Execution Env. / Thermal Expansion | 安全 vs 物理 |
| **HAL** | Hardware Abstraction Layer | 作業系統語境 |
| **NPU vs GPU vs DSP** | 三種加速器 | 1.2 節的分工 |

**速查表完，全書終。** 從 AGC 的 4600 個電晶體，到掌心百億的矽晶森林——願你每次按下電源鍵，都聽得見這六十年工程史在你掌心輕聲啟動。
