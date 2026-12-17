# 附錄 B：用 GDB 單步追蹤 swtch()、分頁翻譯與系統呼叫

## B.0 設定：QEMU 等待 GDB

```bash
make qemu-gdb
# 另一個終端：
riscv64-unknown-elf-gdb kernel/kernel
(gdb) target remote localhost:26000
(gdb) b main            # 斷點
(gdb) c
```

## B.1 追蹤 swtch()：親眼看暫存器交換（8.1 節）

```gdb
(gdb) b swtch
(gdb) c
(gdb) info registers ra sp s0 s1
(gdb) x/14gx $a0        # 看 A 行程的 context 內容
(gdb) stepi             # 逐條 sd/ld——看暫存器一個個變！
(gdb) info registers ra sp
# ret 之後：
(gdb) x/i $pc           # PC 已在 B 行程的返回點！
```

**「時間斷裂的透明化」在此可見**：B 的 ra 指向它上次 swtch 的下一行（8.1 節）。

## B.2 追蹤分頁翻譯（5.1 節）

```gdb
(gdb) info registers satp        # 當前頁表
(gdb) p/x $satp
(gdb) info mem                   # QEMU 的頁表映射總覽
# 或手動走三級：
(gdb) p/x *(long*)((satp & 0xFFF) << 12 + VPN2*8)
# （手動三級查找——Sv39 的走法 5.1 節）
```

## B.3 追蹤系統呼叫（9 章全程）

```gdb
(gdb) b usertrap
(gdb) c                          # 使用者觸發 trap
(gdb) p *p->trapframe            # trapframe 全貌（3.2 節）！
(gdb) p/x p->trapframe->a7       # 系統呼叫號（9.1 節）
(gdb) b syscall
(gdb) finish                     # 看返回值寫回 a0（9.2 節）
```

## B.4 追蹤鎖與睡眠（10 章）

```gdb
(gdb) b acquire
(gdb) p lk->locked               # 鎖的狀態
(gdb) b sleep
(gdb) p p->chan                  # 睡在哪個頻道（10.3 節）
```

## B.5 心法

1. **斷點打在「層的邊界」**（uservec/usertrap/swtch/sret——**穿越點最有資訊量**）；
2. **兩個視窗**：一個 QEMU（跑）、一個 GDB（看）；
3. **對照源碼**：GDB 的行號 → 對應本書章節 → **「看見理論」**；
4. **多核**：`info threads`——**每核一個 GDB 執行緒**（4.3 節多核現實）。
