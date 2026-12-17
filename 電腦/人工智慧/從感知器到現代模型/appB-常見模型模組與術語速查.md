# 附錄 B：常見模型模組與術語速查（Attention、Norm、Activation、MoE、Diffusion）

## B.1 Attention 家族

| 術語 | 意思 | 節 |
|------|------|-----|
| **Self-Attention** | 序列自己看自己 | 7.1 |
| **Cross-Attention** | 跨序列的注意力（解碼器看編碼器）| 7.3 |
| **Multi-Head** | 多頭並行（多種檢索）| 7.2 |
| **Q/K/V** | Query/Key/Value | 7.1 |
| **Causal Mask** | 因果遮罩（防偷看未來）| 7.3 |
| **GQA** | Grouped-Query Attention（共享 K/V）| 9.2 |
| **MQA** | Multi-Query Attention（極簡共享）| 9.2 |
| **MLA** | Multi-head Latent Attention（DeepSeek——壓縮 KV）| 9.2 |
| **Flash Attention** | 記憶體高效注意力（不存全矩陣）| 6.3 |
| **RoPE** | Rotary Position Embedding | 9.1 |
| **KV Cache** | 鍵值快取（推論加速）| 9.2 |

## B.2 歸一化（Normalization）

| 術語 | 意思 | 節 |
|------|------|-----|
| **BatchNorm** | 按 batch 統計歸一化（CNN）| 3.3 |
| **LayerNorm** | 按樣本歸一化（Transformer）| 3.3 |
| **RMSNorm** | Root Mean Square Norm（LayerNorm 的簡化——無均值）| Transformer |
| **Pre-LN / Post-LN** | 歸一化的位置（殘差前/後）| 3.3 |

## B.3 激活函數

| 術語 | 意思 | 節 |
|------|------|-----|
| **Sigmoid** | σ(x) = 1/(1+e^-x)——梯度消失 | 3.2 |
| **Tanh** | tanh——(-1,1) | 3.2 |
| **ReLU** | max(0,x)——簡單高效 | 3.2 |
| **GELU** | 高斯誤差線性單元——Transformer 標配 | 3.2 |
| **SwiGLU** | Swish + GLU——LLM FFN 標配 | 3.2 |
| **Softmax** | 歸一化為機率分佈 | 7.1 |
| **SiLU/Swish** | x·σ(x)——平滑 | 3.2 |

## B.4 效率與架構

| 術語 | 意思 | 節 |
|------|------|-----|
| **MoE** | Mixture of Experts（混合專家——稀疏激活）| 9.2 |
| **Router** | MoE 的路由器 | 9.2 |
| **KV Cache** | 推論時快取 K/V | 9.2 |
| **Quantization** | 量化（FP16→INT8/INT4）| 《手機》11.2 節 |
| **LoRA** | Low-Rank Adaptation（低秩微調）| 9.3 |
| **Gradient Checkpointing** | 梯度檢查點（時間換記憶體）| 《從瀏覽器到伺服器》11.2 節 |
| **Mixed Precision** | 混合精度（FP16+FP32）| 《從瀏覽器到伺服器》|
| **Speculative Decoding** | 投機解碼（小模型草稿+大模型驗證）| 9.3 |
| **TMA** | Tensor Memory Accelerator（Hopper 硬體）| 5.3 |

## B.5 生成模型

| 術語 | 意思 | 節 |
|------|------|-----|
| **VAE** | Variational Autoencoder | 10.1 |
| **GAN** | Generative Adversarial Network | 10.1 |
| **Diffusion / DDPM** | 擴散模型 | 10.2 |
| **Latent Diffusion** | 潛在空間擴散（Stable Diffusion）| 10.2 |
| **Flow Matching** | 流匹配（ODE 生成）| 10.3 |
| **CFG** | Classifier-Free Guidance | 10.3 |
| **ControlNet** | 條件控制（空間引導）| 10.3 |
| **ELBO** | Evidence Lower Bound（VAE 損失）| 10.1 |
| **Mode Collapse** | 模式崩潰（GAN 問題）| 10.1 |

## B.6 訓練與對齊

| 術語 | 意思 | 節 |
|------|------|-----|
| **SFT** | Supervised Fine-Tuning | 9.3 |
| **RLHF** | RL from Human Feedback | 9.3 |
| **DPO** | Direct Preference Optimization | 9.3 |
| **Reward Model** | 獎勵模型 | 9.3 |
| **CoT** | Chain-of-Thought（推理鏈）| 9.3 |
| **ICL** | In-Context Learning | 8.2 |
| **PEFT** | Parameter-Efficient Fine-Tuning | 8.2 |
| **Scaling Laws** | 擴展律 | 8.3 |
| **Emergent Abilities** | 湧現能力 | 8.3 |
| **Test-Time Compute** | 測試時計算 | 9.3 |
| **Reward Hacking** | 獎勵欺騙 | 9.3 |
