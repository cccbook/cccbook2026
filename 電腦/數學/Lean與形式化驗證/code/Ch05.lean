-- 第 5 章範例：進階證明工程與自動化
import Mathlib
import Mathlib.Tactic

namespace Ch05

/-! ## 5.1 Mathlib 搜尋與 aesop -/

example (x : Nat) : x + 0 = x := by
  simp

example (P Q : Prop) (hp : P) (hq : Q) : P ∧ Q := by
  aesop

open scoped BigOperators in
example (s : Finset Nat) : ∑ i ∈ s, i = s.sum id := by
  rfl

/-! ## 5.2 算術與位元向量自動化 -/

example (n : Nat) (h : 2 ≤ n) : 1 ≤ n := by omega

example (n : Nat) : n % 2 < 2 := by omega

example (a b : ℝ) (h1 : a + b = 3) (h2 : a - b = 1) : a = 2 ∧ b = 1 := by
  constructor <;> linarith

example (x : ℝ) (h : x ^ 2 = 4) : x = 2 ∨ x = -2 := by
  nlinarith

example : (2 : Nat) + 2 = 4 := by decide

example (x : BitVec 8) : (x + x).val < 256 := by bv_decide

example (x y : BitVec 8) : (x &&& y) ||| (x &&& ~~~y) = x := by bv_decide

/-! ## 5.3 可維護的證明架構 -/

def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => (insertionSort xs).insertSorted x
where
  insertSorted : List Nat → Nat → List Nat
  | [], y => [y]
  | z :: zs, y => if y ≤ z then y :: z :: zs else z :: insertSorted zs y

theorem insertionSort_perm : ∀ l : List Nat, l.Perm (insertionSort l) := by
  intro l
  induction l with
  | nil => simp [insertionSort]
  | cons x xs ih => simp [insertionSort, List.Perm_cons, ih]

theorem insertionSort_length : ∀ l : List Nat, (insertionSort l).length = l.length := by
  intro l
  induction l with
  | nil => rfl
  | cons x xs ih => simp [insertionSort, List.length_insertionSort, ih]

/-! ## 5.4 Metaprogramming -/

macro "ext_and_sub" n:ident : tactic =>
  `(tactic| first
    | subst_vars
    | assumption)

example (a b : Nat) (h : a = b) : a + 0 = b := by
  ext_and_sub a

syntax "bdvd" " [" term "]" : tactic

macro_rules
  | `(tactic| bdvd [$t]) => `(tactic| simp only [$t])

example (x : Nat) : x + 0 = x := by
  bdvd [Nat.add_zero]

open Lean Elab Tactic in
elab_rules : tactic
  | `(tactic| my_assert $p:term) => do
    let goal ← getMainGoal
    goal.assert (← elabTerm p none) (← goal.getType)

example (n : Nat) : n = n := by
  my_assert (0 + n = n)

end Ch05
