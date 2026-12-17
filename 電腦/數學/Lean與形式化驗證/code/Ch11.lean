-- 第 11 章範例：AI 輔助證明與團隊協作
import Mathlib

namespace Ch11

/-! ## 11.1 LLM 與 Lean 伺服器輔助證明 -/

-- 簡單的目標描述工具：把命題轉為可搜尋的字串
def goalDescription (P : Prop) : String := toString P

-- 證明磚塊結構：用於分割大命題
structure Lemma where
  name : String
  statement : String
  proof : String
  derives : List String

/-! ## 11.3 常見錯誤除錯 -/

-- 型別不匹配的示範
-- example : Nat + Nat = Int := by rfl

-- instance 問題
example (f : Nat → Nat) : Decidable (f 0 = f 0) := by
  classical
  infer_instance

-- 位元寬度
example (a : BitVec 8) (b : BitVec 16) : BitVec 16 :=
  a.zeroExtend 16 + b

example : (0x80 : BitVec 8).toNat = 128 := by decide
example : (0x80 : BitVec 8).toInt = -128 := by decide

-- 終止性
def gcd' (a b : Nat) : Nat :=
  if b = 0 then a else gcd' b (a % b)
termination_by a + b
decreasing_by
  simp_wf
  omega

def f (n : Nat) : Nat :=
  if n = 0 then 0 else f (n - 1) + 1
termination_by n
decreasing_by
  omega

end Ch11
