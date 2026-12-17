-- 第 4 章範例：邏輯推論與結構化證明
import Mathlib

namespace Ch04

/-! ## 4.1 命題邏輯與謂詞邏輯 -/

example (P Q : Prop) (h : P) (hpq : P → Q) : Q := hpq h

example : ∀ n : Nat, n ≥ 0 := fun _ => Nat.zero_le _

example : ∃ n : Nat, n = 3 := ⟨3, rfl⟩

noncomputable example (P : Prop) : P ∨ ¬P := Classical.em P

example (n : Nat) : n = 0 ∨ n ≠ 0 := by
  by_cases h : n = 0
  · exact Or.inl h
  · exact Or.inr h

example (P : Prop) (h : P → False) : ¬P := by
  intro hp
  exact h hp

example (P : Prop) (hf : False) : P := False.elim hf

def Even (n : Nat) : Prop := ∃ k : Nat, n = 2 * k

theorem even_add_even (a b : Nat) (ha : Even a) (hb : Even b) : Even (a + b) := by
  rcases ha with ⟨ka, rfl⟩
  rcases hb with ⟨kb, rfl⟩
  exact ⟨ka + kb, by omega⟩

/-! ## 4.2 策略模式核心指令 -/

example (P Q : Prop) (hp : P) (hq : Q) : P ∧ Q := by
  intro
  constructor
  · exact hp
  · exact hq

example (n : Nat) : n + 0 = n := by
  apply Nat.add_zero

example (n : Nat) : n + 0 = n := by
  exact Nat.add_zero n

example (P Q : Prop) (hp : P) (hq : Q) : P ∧ Q := by
  refine ⟨?_, ?_⟩
  · exact hp
  · exact hq

example (P Q : Prop) (h : P ∧ Q) : Q ∧ P := by
  cases h with
  | intro hp hq => exact ⟨hq, hp⟩

example (n : Nat) : n = 0 ∨ ∃ m, n = m + 1 := by
  cases n with
  | zero => exact Or.inl rfl
  | succ m => exact Or.inr ⟨m, rfl⟩

example (n : Nat) : n + 0 = n := by
  induction n with
  | zero => rfl
  | succ k ih => simp [ih]

/-! ## 4.3 等式推論與重寫 -/

example (x y : Nat) (h : x = y) : y + 1 = x + 1 := by
  rw [h]

example (x y z : Nat) (h : x = y) : x + z = y + z := by
  rw [h]

example (x y : Nat) (h : x = y) : x + 1 = y + 1 := by
  simp [h]

example (a b c : Nat) (h1 : a = b) (h2 : b = c) : a = c := by
  calc
    a = b := h1
    _ = c := h2

/-! ## 4.4 結構化證明風格 -/

/-! 好的風格：分支清楚、命名有意義、引理粒度適中 -/

theorem even_add_even' {a b : Nat} (ha : Even a) (hb : Even b) : Even (a + b) := by
  rcases ha with ⟨ka, hka⟩
  rcases hb with ⟨kb, hkb⟩
  refine ⟨ka + kb, ?_⟩
  simp only [hka, hkb]
  omega

/-- 兩數相加若各自為偶數，則和為偶數。 -/
theorem even_add_even'' {a b : Nat} (ha : Even a) (hb : Even b) : Even (a + b) := by
  rcases ha with ⟨ka, hka⟩
  rcases hb with ⟨kb, hkb⟩
  refine ⟨ka + kb, ?_⟩
  simp only [hka, hkb]
  omega

end Ch04
