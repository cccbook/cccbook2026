# 附錄 B：從零看懂一段 MLIR IR 與對應的 GPU 核心程式

全書知識的「逐行實戰」：**一段簡單的 MLIR（elementwise add + multiply）**——**從高階到 GPU 核心的每一行**。

## B.1 高階 IR（linalg）

```mlir
#map = affine_map<(d0) -> (d0)>
func.func @fused(%a: tensor<1024xf32>, %b: tensor<1024xf32>) -> tensor<1024xf32> {
  %sum = linalg.generic {
    indexing_maps = [#map, #map, #map],
    iterator_types = ["parallel"]
  } ins(%a, %b) outs(%a) {
  ^bb0(%x: f32, %y: f32):
    %s = arith.addf %x, %y : f32
    linalg.yield %s : f32
  } -> tensor<1024xf32>
  %out = linalg.generic {
    indexing_maps = [#map, #map],
    iterator_types = ["parallel"]
  } ins(%sum) outs(%sum) {
  ^bb0(%s: f32):
    %m = arith.mulf %s, %s : f32     // 平方
    linalg.yield %m : f32
  } -> tensor<1024xf32>
  return %out
}
```

**閱讀要點（2.1、4.1 節）**：**兩個 generic、indexing_maps、parallel 迭代、迴圈體 Region**。

## B.2 融合後（3.2 節）

```mlir
// 兩個 generic 合成一個（融合！）：
%out = linalg.generic {
  indexing_maps = [#map, #map, #map, #map],
  iterator_types = ["parallel"]
} ins(%a, %b) outs(%a) {
  ^bb0(%x: f32, %y: f32, %unused: f32):
    %s = arith.addf %x, %y : f32
    %m = arith.mulf %s, %s : f32     // 中間值不出 IR 的外層——
    linalg.yield %m : f32            // 「不落 HBM」的 IR 表現！
} -> tensor<1024xf32>
```

**變化的本質（3.2 節）**：**中間的 tensor 消失了——兩個 Op 變一個**——**「中間值不出外層」= 不落 HBM 的 IR 證據**。

## B.3 平行化與 GPU 化（8.1 節）

```mlir
gpu.launch blocks(%bx) in (%grid = 8) threads(%tx) in (%block = 128) {
  %i = arith.muli %bx, %block : index
  %gi = arith.addi %i, %tx : index           // 全域座標（7.1 節）
  // 每執行緒處理一個元素：
  %x = memref.load %a_buf[%gi] : memref<1024xf32>
  %y = memref.load %b_buf[%gi] : memref<1024xf32>
  %s = arith.addf %x, %y : f32
  %m = arith.mulf %s, %s : f32
  memref.store %m, %out_buf[%gi] : memref<1024xf32>
  gpu.terminator
}
```

**對照 7.1 節**：**8 個 Block × 128 執行緒 = 1024 執行緒**——**每執行緒一個元素**——**Bufferization 之後（4.3 節）的 memref 世界**。

## B.4 最終的 PTX 片段（10.2 節）

```asm
ld.global.f32 %f1, [%rd1];       // 載入 a
ld.global.f32 %f2, [%rd2];       // 載入 b
add.f32  %f3, %f1, %f2;          // 加
mul.f32  %f4, %f3, %f3;          // 平方
st.global.f32 [%rd3], %f4;       // 存出
```

**「四條指令的旅程」**——**從計算圖到四條 PTX**——**全書的微縮版**。

## B.5 閱讀的方法論

```text
讀 IR 的四步：
  1. 先看方言：每個 Op 的「姓氏」= 所在的層（2.2 節）
  2. 再看資料流：SSA 的依賴邊（2.1 節）——「誰算出誰」
  3. 找 Region：Op 內部的嵌套（迴圈體/核心體）
  4. 對照硬體：threadIdx 的使用、SMEM 的出現——「硬體決策的痕跡」
→ 「四步讀懂任何 MLIR IR」——附錄 A 的工具 + 本附錄的方法
```
