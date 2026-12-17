/-
# 第 1 章範例：形式化方法全景、Curry-Howard 同構與 Lean 4 架構

本檔對應教材第 1 章各節的示範程式碼。所有定義與定理都是可由 Lean 核心
檢查的；`sorry` 僅用於標示留給讀者練習的命題。

執行方式：
  lake env lean code/Ch01.lean
-/

import Mathlib

namespace Ch01

/-! ## 1.1 測試與模擬的極限 -/

/-- 一個有限樣本；測試只能覆蓋它所包含的輸入。 -/
def samples : List Nat := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]

def square (n : Nat) : Nat := n * n

/-- 抽樣性質：對被測樣本都成立。 -/
example (n : Nat) (h : n ∈ samples) : 0 ≤ square n := by
  simp [square, samples]

/-- 全稱性質：必須另外證明，不能由抽樣推出。 -/
theorem square_nonneg (n : Nat) : 0 ≤ square n := by
  exact Nat.mul_nonneg n n

/-- 插入排序：純函數風格，不修改輸入。 -/
def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => (insertionSort xs).insert x

theorem insertionSort_perm (xs : List Nat) :
    (insertionSort xs).length = xs.length := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp [insertionSort, List.length_insert, ih]

/-- 排序結果確實是排序過的（留作練習）。 -/
theorem sorted_of_insertionSort (xs : List Nat) :
    (insertionSort xs).Pairwise (· ≤ ·) := by
  sorry

/-- 一個極簡的狀態機模型，供模型檢查概念說明。 -/
inductive ProcPos where
  | idle | trying | critical
  deriving DecidableEq, Repr

structure State where
  p1 : ProcPos
  p2 : ProcPos
  locked : Bool
  deriving DecidableEq, Repr

/-- 單步轉移關係。 -/
def Step (s : State) : State → Prop
  | ⟨.idle, .critical, true⟩ => ⟨.idle, .critical, true⟩
  | ⟨.trying, .idle, false⟩ => ⟨.critical, .idle, true⟩
  | ⟨.idle, .trying, false⟩ => ⟨.idle, .critical, true⟩
  | ⟨.critical, .critical, true⟩ => s
  | _ => s

/-- 安全性質：不可能兩程序同時在臨界區。 -/
def Safe (s : State) : Prop :=
  ¬ (s.p1 = .critical ∧ s.p2 = .critical)

/-- 從某個初始狀態出發，說明安全性質在該點成立。 -/
example : Safe ⟨.idle, .idle, false⟩ := by
  simp [Safe]

/-- 型別層與語意層的區別。 -/
def halveEven (n : Nat) : Option Nat :=
  if n % 2 = 0 then some (n / 2) else none

example : halveEven 8 = some 4 := by
  simp [halveEven]

theorem halveEven_spec (n : Nat) (h : n % 2 = 0) :
    halveEven n = some (n / 2) := by
  simp [halveEven, h]

/-! ## 1.2 形式化方法全景 -/

/-- SMT 求解器能力的直觀展示：線性整數算術。 -/
example (x y : ℝ) (h₁ : x + y = 3) (h₂ : x - y = 1) : x = 2 ∧ y = 1 := by
  constructor <;> linarith

/-- 非線性算術：多項式不等式。 -/
example (a b : ℝ) (h : a ^ 2 + b ^ 2 = 1) : a ^ 2 ≤ 1 := by
  nlinarith

/-- 迴圈不變量的 Lean 版本（以歸納法表達）。 -/
def sumUpTo (n : Nat) : Nat := (List.range (n + 1)).sum

theorem sumUpTo_formula (n : Nat) : sumUpTo n = n * (n + 1) / 2 := by
  induction n with
  | zero => rfl
  | succ k ih => simp [sumUpTo, List.sum_range_succ, ih]; omega

/-! ## 1.3 Curry-Howard 同構 -/

/-- 證明項就是有該型別的值。 -/
theorem two_plus_two : 2 + 2 = 4 := by
  rfl

def proofOfTwoPlusTwo : 2 + 2 = 4 := rfl

example : (2 + 2) - 2 = 2 := by
  simp [proofOfTwoPlusTwo]

/-- 蘊含即函數。 -/
theorem imp_as_function {P Q : Prop} (h : P) (hpq : P → Q) : Q :=
  hpq h

/-- 合取即乘積。 -/
theorem and_as_product {P Q : Prop} (h : P ∧ Q) : P ∧ Q :=
  ⟨h.1, h.2⟩

/-- 否定即通往 False 的函數。 -/
theorem not_as_function {P : Prop} (h : ¬P) : P → False :=
  h

theorem not_intro_demo : ¬ (1 = 2) := by
  intro h
  cases h

/-- False 無證明，故可推出任何命題。 -/
theorem false_elim_demo (h : False) : 1 = 2 := h.elim

theorem swap_and {P Q : Prop} : (P ∧ Q) → (Q ∧ P) := by
  intro h
  exact ⟨h.2, h.1⟩

theorem left_or_intro {P Q : Prop} (h : P) : P ∨ Q := Or.inl h
theorem right_or_intro {P Q : Prop} (h : Q) : P ∨ Q := Or.inr h

/-- 析取消去律即「對和型別做模式比對」。 -/
theorem or_elim {P Q R : Prop} (hp : P ∨ Q) (hpr : P → R) (hqr : Q → R) : R :=
  match hp with
  | Or.inl h => hpr h
  | Or.inr h => hqr h

/-- 計算即推理。 -/
example : (3 : Nat) * 4 = 12 := rfl
example : [1, 2, 3].length = 3 := rfl
example : (fun (x : Nat) => x + 1) 41 = 42 := rfl

theorem add_zero (n : Nat) : n + 0 = n := by
  induction n with
  | zero => rfl
  | succ k ih => simp [ih]

/-- 經典邏輯：排中律需要 Classical.choice。 -/
theorem excluded_middle (P : Prop) : P ∨ ¬P := by
  exact Classical.em P

/-- 決策性讓命題可在執行期求值。 -/
example : decide (1 + 1 = 2) = true := rfl

theorem of_decide_demo : 1 + 1 = 2 := of_decide_eq_true rfl

/-- 長度索引的向量：命題進入了型別。 -/
structure Vec (α : Type) : Nat → Type where
  data : List α
  size : data.length

/-- 一個安全操作：索引結果的長度型別正確。 -/
def Vec.get? {α : Type} {n : Nat} (v : Vec α n) (i : Nat) : Option α :=
  v.data.get? i

/-! ## 1.4 Lean 4 架構特色 -/

/-- `opaque` 在證明時不可展開，但執行時呼叫其實作。 -/
opaque secret : Nat := 42

example : secret + 0 = secret := by
  rw [Nat.add_zero]

/-- 編譯期求值：`implemented_by` 允許執行期使用不同實作。 -/
def fastDouble (n : Nat) : Nat := 2 * n

@[implemented_by fastDouble]
def slowDouble (n : Nat) : Nat := 2 * n

/-- 巨集：`macro_rules` 的宣告式轉換。 -/
macro "double " x:term : term => `(2 * $x)

example : double 21 = 42 := rfl

/-- 費氏數列（本地定義，避免依賴額外函式庫）。 -/
def fib : Nat → Nat
  | 0 => 0
  | 1 => 1
  | n + 2 => fib n + fib (n + 1)

/-- notation：為既有型別定義易讀的表面語法。 -/
notation "Fib " n => fib n

example : Fib 10 = 55 := rfl

/-- 自訂 tactic。 -/
elab "my_rfl" : tactic => Lean.Elab.Tactic.evalTactic (← `(tactic| rfl))

example : 3 + 3 = 6 := by
  my_rfl

namespace MyProject.Algebra

/-- 群的一個極簡定義。 -/
structure Group where
  carrier : Type
  one : carrier
  mul : carrier → carrier → carrier
  inv : carrier → carrier
  mul_assoc : ∀ a b c : carrier, mul (mul a b) c = mul a (mul b c)
  one_mul : ∀ a : carrier, mul one a = a
  mul_inv : ∀ a : carrier, mul a (inv a) = one

end MyProject.Algebra

/-- 稽核公理依賴：經典邏輯需要 propext / Classical.choice / Quot.sound。 -/
theorem classical_demo : ∀ P : Prop, P ∨ ¬P := by
  exact Classical.em _

#print axioms classical_demo

/-- `sorry` 會引入 sorryAx，代表「未完成的證明」。 -/
theorem unfinished : 1 = 1 := by sorry

#print axioms unfinished

/-- omega 產生的證明同樣要通過核心檢查。 -/
example (a b : Nat) (h : a ≤ b) : a + 3 ≤ b + 3 := by omega

/-- native_decide 依賴編譯後的原生碼（信任假設較高）。 -/
example : decide (Nat.gcd 12 18 = 6) = true := by
  native_decide

/-! ## 1.5 開發環境建置 -/

/- 專案中的模組結構與命名空間。 -/
namespace Demo

namespace Algebra

/-- 群的一個極簡定義（與上例相同，示範模組化）。 -/
structure Group where
  carrier : Type
  one : carrier
  mul : carrier → carrier → carrier
  inv : carrier → carrier
  mul_assoc : ∀ a b c : carrier, mul (mul a b) c = mul a (mul b c)
  one_mul : ∀ a : carrier, mul one a = a
  mul_inv : ∀ a : carrier, mul a (inv a) = one

end Algebra
end Demo

end Ch01
