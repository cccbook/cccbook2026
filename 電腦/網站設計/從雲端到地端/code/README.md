# 本書範例程式

依章節對應的範例程式將放置於此（Terraform / Bash / Go 為主）：

* ch02：Terraform 模組（VPC + 子網 + SG + 執行個體；含 plan 審批與漂移檢測腳本）
* ch03：VXLAN 點對點隧道實驗（Linux ip-link）；安全組與 NACL 的行為對照腳本
* ch04：兩台 VM 間 IPSec 站對站隧道（strongSwan 配置）；混合 DNS 條件轉發檔；BGP（FRR）對鄰示範
* ch05：Debezium + Kafka 的 CDC 同步 docker-compose；對帳腳本（行數/校驗和比對）
* ch06：kubeadm 地端集群 + MetalLB（L2 與 BGP 模式）+ Rook/Ceph 部署檔
* ch06：DR 切換演練腳本（DNS 切換 + 回切檢查清單自動化）
* ch07：PXE 環境（dnsmasq + iPXE + cloud-init）與 MAAS 快速上手檔
* ch07：Redfish/IPMI 帶外管理腳本（開關機、SEL 讀取、感測器巡檢）
* ch08：Ceph 單節點/三節點部署檔；RAID 級別效能對照（fio 腳本）
* ch09：NIC Bonding 與 LACP 配置檔；SPOF 檢查清單腳本（拔線演練自動化）
* ch10：UPS（NUT）監控腳本 + 發電機測試排程；PUE 計算器
* ch11：資產/CMDB 標籤核對腳本；退役硬碟抹除與銷毀記錄產生器（NVMe Sanitize / 銷毀證明）

> **提醒**：機房與生產環境的任何操作請先取得授權並遵循 SOP（第 11 章）；雲端演練請先設定預算告警（附錄 A）。
