# 附錄 B：RISC-V 暫存器與常用指令速查表

## B.1 暫存器速查

| ABI 名 | 編號 | 用途 | caller/callee-saved |
|--------|------|------|:---:|
| zero | x0 | 永遠為 0 | —— |
| ra | x1 | 返回位址 | caller |
| sp | x2 | 堆疊指標 | callee |
| gp | x3 | 全域指標 | —— |
| tp | x4 | 執行緒指標 | —— |
| t0-t2 | x5-x7 | 臨時 | **caller** |
| s0/fp | x8 | 保存/幀指標 | **callee** |
| s1 | x9 | 保存 | **callee** |
| a0-a1 | x10-x11 | 參數/回傳值 | caller |
| a2-a7 | x12-x17 | 參數 | caller |
| s2-s11 | x18-x27 | 保存 | **callee** |
| t3-t6 | x28-x31 | 臨時 | caller |

* **「與《從 RISC-V 到 xv6》1.1 節完全一致」**——**同一契約**。

## B.2 RV32I 基礎指令（47 條中的核心）

### 算術

| 指令 | 格式 | 效果 |
|------|------|------|
| `add rd, rs1, rs2` | R | rd = rs1 + rs2 |
| `addi rd, rs1, imm` | I | rd = rs1 + imm |
| `sub rd, rs1, rs2` | R | rd = rs1 - rs2 |
| `lui rd, imm` | U | rd = imm << 12 |
| `auipc rd, imm` | U | rd = pc + (imm << 12) |

### 邏輯與位移

| 指令 | 格式 | 效果 |
|------|------|------|
| `and/or/xor rd, rs1, rs2` | R | 位元運算 |
| `andi/ori/xori rd, rs1, imm` | I | 立即數位元運算 |
| `sll/srl/sra rd, rs1, rs2` | R | 位移 |
| `slli/srli/srai rd, rs1, shamt` | I | 立即數位移 |

### 載入與儲存

| 指令 | 格式 | 效果 |
|------|------|------|
| `lb/lh/lw rd, offset(rs1)` | I | 載入（有號）|
| `lbu/lhu rd, offset(rs1)` | I | 載入（無號）|
| `sb/sh/sw rs2, offset(rs1)` | S | 儲存 |

### 分支與跳轉

| 指令 | 格式 | 效果 |
|------|------|------|
| `beq/bne/blt/bge rs1, rs2, label` | B | 條件分支 |
| `bltu/bgeu rs1, rs2, label` | B | 無號比較分支 |
| `jal rd, label` | J | 跳轉 + 保存 ra |
| `jalr rd, offset(rs1)` | I | 跳到暫存器位址 |

### CSR（第 2 章的特權指令）

| 指令 | 效果 |
|------|------|
| `csrr rd, csr` | 讀 CSR |
| `csrw csr, rs` | 寫 CSR |
| `csrs/csrc csr, rs` | 設定/清除位元 |
| `ecall` | 系統呼叫/環境呼叫 |
| `sret/mret` | 從 trap 返回 |
| `sfence.vma` | 刷 TLB |

## B.3 常見偽指令

| 偽指令 | 展開為 | 效果 |
|--------|--------|------|
| `li rd, imm` | addi 或 lui+addi | 載入立即數 |
| `mv rd, rs` | addi rd, rs, 0 | 複製 |
| `ret` | jalr x0, 0(ra) | 返回 |
| `nop` | addi x0, x0, 0 | 空操作 |
| `j label` | jal x0, label | 無條件跳轉 |
| `beqz rs, label` | beq rs, x0, label | 等於零分支 |
| `bnez rs, label` | bne rs, x0, label | 不等於零分支 |
| `not rd, rs` | xori rd, rs, -1 | 位元反轉 |

## B.4 M 擴充（乘除法）

| 指令 | 效果 |
|------|------|
| `mul rd, rs1, rs2` | 乘法（低位）|
| `mulh/mulhu/mulhsu rd, rs1, rs2` | 乘法（高位）|
| `div/divu rd, rs1, rs2` | 除法 |
| `rem/remu rd, rs1, rs2` | 餘數 |
