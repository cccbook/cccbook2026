# 附錄 A：經典架構演進時間軸與核心突破對照表

## A.1 神經網路演進時間軸（1943~2024）

```text
1943  McCulloch-Pitts 神經元模型（數學模型）
1958  Rosenblatt 感知器（Perceptron）——學習律
1969  Minsky & Papert《Perceptrons》——XOR 難題 → 第一個寒冬
1974  Werbos 反向傳播（博士論文——未受關注）
1980  Fukushima Neocognitron（CNN 的前身）
1986  Rumelhart/Hinton/Williams 反向傳播（Nature）——復興
1989  LeCun CNN（手寫數字）；Cybenko 萬能近似定理
1997  Hochreiter & Schmidhuber LSTM（長短期記憶）
1998  LeCun LeNet-5（CNN 完整架構）
2006  Hinton 深度信念網路（DBN）——「深度學習」一詞的普及
2009  ImageNet 資料集（Fei-Fei Li）
2012  Krizhevsky AlexNet——ImageNet 突破（GPU + ReLU + Dropout）
2013  Word2Vec（詞嵌入）；VAE（Kingma）；GAN（Goodfellow）
2014  Seq2Seq + Attention（Bahdanau）；Adam 優化器
2015  ResNet（He Kaiming——殘差連線）；BatchNorm
2016  AlphaGo（RL+CNN+MCTS——戰勝李世乭）；GELU
2017  Transformer（"Attention Is All You Need"）；Tensor Core
2018  BERT（雙向）；GPT-1；ELMO
2019  GPT-2（15B）；RoPE；MLIR 開源；T5
2020  GPT-3（175B）；擴展律（Kaplan）；DDPM（擴散模型復興）
2021  CLIP（多模態對齊）；DALL-E；Codex；LoRA；Foundation Model 論文
2022  ChatGPT（RLHF）；Stable Diffusion；Chain-of-Thought；Flash Attention
2023  GPT-4（多模態）；LLaMA（開源）；Mixtral（MoE）；ControlNet
2024  GPT-4o（原生多模態）；o1（Test-Time Compute）；Sora（視頻生成）；Claude 3.5；DeepSeek-V3
```

## A.2 核心突破對照表

| 年份 | 突破 | 解決的問題 | 影響的章節 |
|------|------|-----------|-----------|
| 1958 | 感知器 | 學習的機制 | 1.1 |
| 1986 | 反向傳播 | 多層訓練 | 2.3 |
| 1989 | 萬能近似定理 | 表徵能力的保證 | 3.1 |
| 1997 | LSTM | 長期依賴 | 5.3 |
| 2010 | ReLU | 梯度消失 | 3.2 |
| 2012 | AlexNet | 深度學習的革命 | 4.3 |
| 2014 | Attention | 序列瓶頸 | 6.2 |
| 2015 | ResNet + BatchNorm | 深度與穩定性 | 3.3 |
| 2017 | Transformer | 全面並行 | 7 章 |
| 2018 | BERT + GPT-1 | 預訓練範式 | 8.1~8.2 |
| 2020 | GPT-3 + 擴展律 | 規模化 | 8.3 |
| 2021 | CLIP + LoRA | 多模態 + 效率 | 11.1 |
| 2022 | ChatGPT + 擴散 | 對齊 + 生成 | 9.3、10.2 |
| 2024 | o1 + Sora | 推理 + 世界模型 | 9.3、11.3 |

## A.3 三主線的時間軸標註（0.2 節）

```text
三主線何時突破：

表徵能力（主線一）：
  1958 線性 → 1986 非線性 → 1998 層次 → 2017 全局 → 2021 多模態
  瓶頸期：1969-1986（XOR）、2017 前（RNN 的序列限制）

訓練可行性（主線二）：
  1958 學習律 → 1986 BP → 2010 ReLU → 2015 BN/ResNet → 2022 RLHF
  瓶頸期：1969-1986（無 BP）、1995-2012（訓練困難 vs SVM）

計算可擴展性（主線三）：
  2007 CUDA → 2012 AlexNet GPU → 2015 分布式 → 2017 TC → 2020 擴展律
  瓶頸期：2000 前（CPU only）、2017 前（RNN 不可並行）

→ 「三主線的瓶頸期重合於「寒冬」——
   「三主線的突破期重合於「革命」——
   「任一瓶頓足以停滯、任一突破可能引爆」
```
