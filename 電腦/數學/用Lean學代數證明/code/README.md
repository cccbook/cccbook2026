import Mathlib

/-!
# 用 Lean 學代數證明：程式碼專案

本資料夾是本書所有 Lean 範例的 Lean 4 專案。

## 使用方式

```bash
cd code
lake exe cache get   # 下載 Mathlib 預編譯檔（第一次必做，數百 MB）
lake build            # 編譯全部章節範例
lake env lean 01.1.lean   # 單獨檢查某一節
```

## 檔案對應

書中每一節的 Lean 程式碼對應到同名的 `.lean` 檔：

| 章節 | 檔案 |
|---|---|
| 1.1 為什麼代數特別適合形式化 | `01.1.lean` |
| 1.2 等式推理三工具 | `01.2.lean` |
| … | … |
| 10.4 期末專案 | `10.4.lean` |

## 注意

- 每個檔案以 `import Mathlib` 開頭，直接複製書中的程式碼即可測試。
- 書中標示 `sorry` 的地方是留給讀者的練習。
- Mathlib 的 API 會隨版本變動；若某個引理名稱失效，請用 `#check` 尋找最新名稱。
