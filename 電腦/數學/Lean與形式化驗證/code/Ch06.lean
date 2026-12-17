-- 第 6 章範例：演算法與資料結構驗證
import Mathlib

namespace Ch06

/-! ## 6.1 前置條件、後置條件與迴圈不變量 -/

structure Contract (α β : Type) where
  pre : α → Prop
  post : α → β → Prop
  body : α → β
  sound : ∀ a, pre a → post a (body a)

def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => sumTo n + (n + 1)

theorem sumTo_step (k : Nat) :
    sumTo (k + 1) = sumTo k + (k + 1) := by
  simp [sumTo]

theorem sumTo_preserves (k : Nat) (h : sumTo k = k * (k + 1) / 2) :
    sumTo (k + 1) = (k + 1) * (k + 2) / 2 := by
  rw [sumTo_step, h]
  omega

/-! ## 6.2 排序演算法驗證 -/

def insertSorted : List Nat → Nat → List Nat
  | [], y => [y]
  | z :: zs, y => if y ≤ z then y :: z :: zs else z :: insertSorted zs y

def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => insertSorted (insertionSort xs) x

theorem insertionSort_perm : ∀ l : List Nat, l.Perm (insertionSort l) := by
  intro l
  induction l with
  | nil => simp [insertionSort]
  | cons x xs ih =>
    simp [insertionSort, List.Perm.cons, ih]

theorem insertionSort_length : ∀ l : List Nat, (insertionSort l).length = l.length := by
  intro l
  induction l with
  | nil => rfl
  | cons x xs ih => simp [insertionSort, insertSorted, ih]

def merge : List Nat → List Nat → List Nat
  | [], l => l
  | l, [] => l
  | a :: as, b :: bs => if a ≤ b then a :: merge as (b :: bs) else b :: merge (a :: as) bs

theorem merge_perm : ∀ a b : List Nat, (a ++ b).Perm (merge a b) := by
  intro a
  induction a with
  | nil => intro b; simp [merge]
  | cons a as ih =>
    intro b
    cases b with
    | nil => simp [merge]
    | cons b bs =>
      by_cases h : a ≤ b
      · simp [merge, h, ih, List.Perm.cons, List.Perm.swap]
      · simp [merge, h, ih, List.Perm.cons, List.Perm.swap]

/-! ## 6.3 平衡搜尋樹不變量 -/

inductive Color where
  | red
  | black
  deriving DecidableEq, Repr

inductive RBTree (α : Type) where
  | nil
  | node (color : Color) (val : α) (left : RBTree α) (right : RBTree α)
  deriving Repr

def RBTree.size : RBTree α → Nat
  | .nil => 0
  | .node _ _ l r => 1 + l.size + r.size

def RBTree.blackHeight : RBTree α → Nat
  | .nil => 1
  | .node c _ l r => (if c == .red then 0 else 1) + l.blackHeight

/-! ## 6.4 單子與狀態效應 -/

def doubleState : StateM Nat Nat := do
  let a ← get
  set (2 * a)
  pure a

theorem doubleState_spec : ∀ s : Nat, doubleState s = (s, 2 * s) := by
  intro s
  rfl

def safeDiv (a b : Int) : ExceptM String Int := do
  if b = 0 then
    throw "division by zero"
  else
    return a / b

theorem safeDiv_spec (a b : Int) (h : b ≠ 0) : safeDiv a b = .ok (a / b) := by
  simp [safeDiv, h]

end Ch06
