-- 第 3 章範例：依賴型別
import Mathlib

namespace Ch03

/-! ## 3.1 Π 與 Σ 型別 -/

-- 依賴函數：回傳型別依賴輸入
def fstOfProd {α β : Type} (p : α × β) : α := p.1

-- Σ 型別：資料與其證明一起被打包
structure SigmaEx where
  val : Nat
  proof : val % 2 = 0

def SigmaEx.even : SigmaEx → Bool
  | ⟨_, h⟩ => h

-- 依賴對偶：兩者互為逆
def SigmaEx.toProd (s : SigmaEx) : Nat × (s.val % 2 = 0) := ⟨s.val, s.proof⟩

/-! ## 3.2 以型別編碼不變量 -/

-- 長度索引向量
example : Vector Nat 3 := #[1, 2, 3]

example (v : Vector Nat 3) : v.toList.length = 3 := by simp

-- 索引型別 Fin n
example {n : Nat} (i : Fin n) : i.val < n := i.isLt

-- 固定寬度位元向量
example (x : BitVec 8) : (x + x).val < 256 := by
  simp [BitVec.add_def]

example : (BitVec.ofNat 300 : BitVec 8).val = 300 % 256 := by
  simp [BitVec.ofNat_eq_mod]

/-! ## 3.3 型別類與精化型別 -/

class Doubler (α : Type) where
  double : α → α

instance : Doubler Nat where
  double n := 2 * n

instance : Doubler Bool where
  double b := b && b

def doubleAll {α : Type} [Doubler α] (xs : List α) : List α :=
  xs.map Doubler.double

#eval doubleAll [1, 2, 3]

-- 精化型別
def NonnegReal : Type := { x : Real // 0 ≤ x }

example (x : NonnegReal) : 0 ≤ x.val := x.property

def addNonneg (x y : NonnegReal) : NonnegReal :=
  ⟨x.val + y.val, by linarith⟩

def Small (n : Nat) : Type := { m : Nat // m < n }

/-! ## 3.4 宇宙與證明無關性 -/

universe u v

def idFn {α : Sort u} (a : α) : α := a

def pairFn {α : Sort u} {β : Sort v} (a : α) (b : β) : α × β := (a, b)

example (P : Prop) (h1 h2 : P) : h1 = h2 := Subsingleton.elim _ _

example : Subsingleton Prop := inferInstance

theorem exists_of_nonempty {α : Type} [Nonempty α] : ∃ x : α, True :=
  ⟨Classical.choice inferInstance, trivial⟩

noncomputable example (P : Prop) : Decidable P := Classical.propDecidable P

def ifDec {p : Prop} [Decidable p] : Nat := if p then 1 else 0

end Ch03
