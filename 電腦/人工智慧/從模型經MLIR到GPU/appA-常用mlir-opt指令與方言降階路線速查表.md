# 附錄 A：常用 mlir-opt 指令與方言降階路線速查表

## A.0 mlir-opt 的基本用法

```bash
# 基本編譯
mlir-opt input.mlir --pass-pipeline='builtin.module(pass1, pass2)' -o output.mlir

# 查看 IR（2.1 節文字形式）
mlir-opt input.mlir                     # 原樣輸出（含解析）
mlir-opt input.mlir --mlir-print-ir-after-all   # 每個 Pass 後傾印（12.1 節）

# 只印特定 Pass 之後
--mlir-print-ir-after-filter='linalg-fusion'
```

## A.1 AI 編譯器的降階路線速查

| 從 | 到 | 關鍵 Pass | 對應章節 |
|----|-----|-----------|----------|
| ONNX/模型 | tosa | 匯入器 | 1.1 |
| tosa | linalg | `tosa-to-linalg` | 4.1 |
| linalg | scf（迴圈）| `convert-linalg-to-loops` + tile | 5.1 |
| linalg | vector | `linalg-to-vector` + vectorize | 5.2 |
| tensor | memref | `bufferization` 系列 | 4.3 |
| scf/memref | gpu | `gpu-map-parallel-loops` + launch | 8.1 |
| gpu | nvvm/llvm | `gpu-to-nvvm` + lowering | 8.2、10.1 |
| nvvm | llvm | `convert-nvvm-to-llvm` | 10.1 |
| llvm | PTX | `--mlir-to-llvmir` + llc（NVPTX 後端）| 10.2 |

## A.2 常用的除錯與分析選項

```bash
--mlir-print-op-generic        # 通用形式（看底層結構——2.1 節）
--mlir-print-ir-after-filter=X # 過濾特定 Pass 的傾印
--mlir-verify-diagnostics      # 驗證錯誤的詳細報告（2.3 節）
--allow-unregistered-dialect   # 容忍未知方言（除錯用）
```

## A.3 組合管線的範例（從模型到 GPU）

```bash
mlir-opt model.mlir \
  --pass-pipeline='builtin.module(
      func.func(tosa-to-linalg),
      func.func(linalg-generalize-named-ops),
      func.func(convert-linalg-to-loops),
      func.func(lower-affine),
      convert-scf-to-cf,
      convert-tensor-to-linalg,
      ...
  )' -o lowered.mlir
```

**注意**：**確切的 Pass 名稱隨 MLIR 版本演進**——**用 `mlir-opt --help` 查當前版本**——**「文件跟著版本走」**。
