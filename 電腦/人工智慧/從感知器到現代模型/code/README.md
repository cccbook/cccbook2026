# 本書範例程式

依章節對應的範例程式將放置於此（Python / NumPy / PyTorch 為主，**從零實現**）：

* ch01：感知器學習律的實作與視覺化（NumPy——線性分界線的動畫）
* ch01：XOR 問題的單層失敗與雙層成功對照（1.3 節）
* ch02：手寫反向傳播（不使用框架——鏈式法則的完整實現）
* ch02：梯度下降的視覺化（損失曲面的等高線 + 學習率效應）
* ch03：激活函數的梯度比較（Sigmoid/Tanh/ReLU/GELU——梯度消失可視化）
* ch03：BatchNorm/LayerNorm 的效果對照（訓練曲線）
* ch04：卷積操作的 NumPy 實作（前向 + 反向——從零理解卷積）
* ch04：感受野的視覺化（每層的實際感受範圍）
* ch05：RNN/LSTM 的手寫實現（BPTT——梯度消失/爆炸的實測）
* ch06：注意力權重的視覺化（soft alignment 熱圖——6.2 節）
* ch07：從零實現 Transformer（self-attention + multi-head + causal mask——7 章全部）
* ch07：因果遮罩的視覺化（attention 權重的下三角）
* ch08：語言模型的訓練（小型 char-level LM——下一詞預測）
* ch09：KV Cache 的實現與效能對照（有無 cache 的推理速度）
* ch09：MoE 的路由視覺化（token → 專家的分配）
* ch10：VAE 的手寫實現（編碼器-解碼器-採樣）
* ch10：擴散模型的最小實現（DDPM——前向加噪 + 反向去噪）
* ch11：CLIP 式對比學習的簡化版（影像-文字對齊）
* appA：演進時間軸的互動式視覺化

> **提醒**：所有實驗在自己的環境中進行；「從零實現」是最好的學習——不用框架、用 NumPy 從頭寫，才能真正理解每一步。
