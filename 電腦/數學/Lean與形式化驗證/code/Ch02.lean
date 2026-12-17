/-
# 第 2 章範例：不可變資料、歸納型別、模式比對與終止性

對應教材第 2 章各節。執行方式：
  lake env lean code/Ch02.lean
-/

import Mathlib

namespace Ch02

/-! ## 2.1 不可變資料與純函數 -/

/-- 不可變性：x 綁定後不能重新賦值。 -/
def immutableDemo () : Nat :=
  let x := 5
  x + 1

#eval immutableDemo ()

/-- 不可變性讓「替換」是安全的推理規則。 -/
theorem subst_demo (x y : Nat) (h : x = y) : x + 1 = y + 1 := by
  rw [h]

example (n : Nat) : let m := n; m + 0 = n := by
  simp

/-- 純函式的典型風格：不修改輸入，而是回傳新資料。 -/
def addToAll (xs : List Nat) (n : Nat) : List Nat :=
  xs.map (fun x => x + n)

#eval addToAll [1, 2, 3] 10

/-- 把狀態變成顯式參數，讓副作用程式也變得可推理。 -/
structure Counter where
  count : Nat := 0
  deriving Repr

def bump (c : Counter) : Counter := { c with count := c.count + 1 }

#eval (bump (bump Counter.mk)).count

/-- def 可展開，因此 rfl 可用。 -/
def two : Nat := 2

example : two = 2 := rfl

/-- theorem 是命題。 -/
theorem two_eq : two = 2 := rfl

/-- opaque 不可展開，因此不能用 rfl 展開它。 -/
opaque hidden : Nat := 2

example : hidden = hidden := rfl

/-- 定義的不同風格。 -/
def fib : Nat → Nat
  | 0 => 0
  | 1 => 1
  | n + 2 => fib n + fib (n + 1)

def triple : Nat → Nat := fun n => 3 * n

def add3 (a b c : Nat) : Nat := a + b + c

def greet (name : String := "world") : String := "Hello, " ++ name

#eval greet
#eval greet "Lean"

example : fib 5 = 5 := by
  simp [fib]

/-- dependent if：在 else 分支中取得不等的證明。 -/
def sign (n : Nat) : String :=
  if h : n = 0 then "zero" else "nonzero"

#eval sign 0
#eval sign 7

theorem sign_nonzero (n : Nat) (h : n ≠ 0) : sign n = "nonzero" := by
  simp [sign, h]

/-- 插入排序：純函數風格。 -/
def insertSorted (x : Nat) (xs : List Nat) : List Nat :=
  match xs with
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insertSorted x ys

def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => insertSorted x (insertionSort xs)

#eval insertionSort [5, 3, 8, 1]

/-- 常見的推理工具。 -/
example : (2 : Nat) + 2 = 4 := rfl
example (n : Nat) : n + 0 = n := by simp
example (a b c : Nat) (h : a = b) : a + c = b + c := by rw [h]

theorem add_comm_demo (a b : Nat) : a + b = b + a := by
  rw [Nat.add_comm]

/-! ## 2.2 歸納型別與結構體 -/

/-- 最簡單的歸納型別（示意）。 -/
inductive MyNat where
  | zero : MyNat
  | succ : MyNat → MyNat
  deriving DecidableEq, Repr

#eval MyNat.succ (MyNat.succ MyNat.zero)

/-- 自定義消去器：把 MyNat 轉成 Int。 -/
def MyNat.toInt : MyNat → Int
  | .zero => 0
  | .succ n => n.toInt + 1

#eval MyNat.toInt (.succ (.succ .zero))

inductive MyBool where
  | true : MyBool
  | false : MyBool

/-- 攜帶型別參數的列表。 -/
inductive MyList (α : Type) where
  | nil : MyList α
  | cons : α → MyList α → MyList α
  deriving Repr

#eval MyList.cons 1 (MyList.cons 2 MyList.nil)

/-- 長度索引的向量：型別參數攜帶長度資訊。 -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons : α → {n : Nat} → Vec α n → Vec α (n + 1)
  deriving Repr

#eval Vec.cons 1 (n := 0) Vec.nil

/-- 結構體：一個建構子、多個欄位。 -/
structure Point where
  x : Float
  y : Float
  deriving Repr

/-- 帶多個建構子的結構體。 -/
structure Color where
  | red
  | green
  | blue
  deriving DecidableEq, Repr

#eval Point.mk 1.0 2.0
#eval Color.red

/-- 擴充結構：自動繼承 id 欄位。 -/
structure Entity where
  id : Nat
  deriving Repr

structure Player extends Entity where
  name : String
  hp : Nat := 100
  deriving Repr

#eval Player.mk (id := 1) (name := "Ada")

/-- 結構體更新語法：實際上是建構新值（不可變）。 -/
def ada : Player := { id := 1, name := "Ada", hp := 100 }

#eval { ada with hp := 50 }

/-- 型別類別：描述「可以怎麼做」。 -/
class ToText (α : Type) where
  toText : α → String

instance : ToText Nat where
  toText n := Nat.toString n

instance : ToText Bool where
  toText b := if b then "true" else "false"

/-- 泛型函式。 -/
def render (α : Type) [ToText α] (x : α) : String := ToText.toText x

#eval render 42
#eval render true

/-- Option：可能存在或不存在。 -/
def findEven (xs : List Nat) : Option Nat :=
  xs.find? (fun x => x % 2 = 0)

#eval findEven [1, 3, 4, 5]
#eval findEven [1, 3, 5]

def countEvens (xs : List Nat) : Nat :=
  (xs.filterMap (fun x => if x % 2 = 0 then some x else none)).length

#eval countEvens [1, 2, 3, 4, 6]

/-- Sigma：存在一個 x，且能取出那個 x。 -/
def firstEven : Sigma (fun x : Nat => x % 2 = 0) :=
  ⟨0, by decide⟩

theorem exists_two : ∃ n : Nat, n = 2 := ⟨2, rfl⟩

theorem exists_elim_demo {P Q : Nat → Prop} (h : ∃ n, P n)
    (hq : ∀ n, P n → Q n) : Q 0 := by
  obtain ⟨n, hn⟩ := h
  exact hq n hn

/-- Subtype：把證明放進值裡。 -/
def evenNat : Type := {n : Nat // n % 2 = 0}

#eval (⟨2, by decide⟩ : evenNat).1

def doubleEven (n : evenNat) : evenNat :=
  ⟨n.1 * 2, by omega⟩

/-- 模式比對消費資料。 -/
def MyNat.toString : MyNat → String
  | .zero => "0"
  | .succ n => "S(" ++ n.toString ++ ")"

#eval MyNat.toString (.succ .zero)

/-- cases：對命題做同樣的事。 -/
theorem and_cases_demo : (1 = 1 ∧ 2 = 2) → 1 = 2 := by
  intro h
  cases h with
  | intro h1 h2 =>
    omega

theorem or_cases_demo (p q : Prop) (h : p ∨ q)
    (hp : p → 1 = 1) (hq : q → 1 = 1) : 1 = 1 := by
  cases h with
  | inl hp' => exact hp hp'
  | inr hq' => exact hq hq'

/-- 歸納原理的形狀。 -/
theorem myNat_ind (motive : MyNat → Prop)
    (base : motive .zero)
    (step : ∀ n : MyNat, motive n → motive (.succ n)) :
    ∀ n : MyNat, motive n := by
  intro n
  induction n with
  | zero => exact base
  | succ n ih => exact step n ih

/-! ## 2.3 模式比對與結構遞迴 -/

/-- 陣列模式。 -/
def describe : List Nat → String
  | [] => "empty"
  | [x] => "singleton " ++ toString x
  | x :: _ :: _ => "many, head " ++ toString x

#eval describe []
#eval describe [7]
#eval describe [1, 2, 3]

/-- as-pattern。 -/
def describeList : List Nat → String
  | [] => "empty"
  | all@(x :: xs) => "head " ++ toString x ++ " of length " ++ toString (all.length)

#eval describeList [4, 5, 6]

/-- 字元與字面值模式。 -/
def classify (c : Char) : String :=
  match c with
  | 'a' | 'e' | 'i' | 'o' | 'u' => "vowel"
  | ' ' => "space"
  | _ => "consonant"

#eval classify 'a'
#eval classify 'z'

/-- 結構遞迴。 -/
def length' : List α → Nat
  | [] => 0
  | _ :: xs => 1 + length' xs

inductive BTree where
  | leaf : BTree
  | node : BTree → BTree → BTree
  deriving Repr

def BTree.size : BTree → Nat
  | .leaf => 1
  | .node l r => 1 + l.size + r.size

#eval BTree.size (.node .leaf (.node .leaf .leaf))

theorem length'_eq_length (xs : List α) : length' xs = xs.length := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [length', ih]

/-- 多重結構遞迴。 -/
def append' : List α → List α → List α
  | [], ys => ys
  | x :: xs, ys => x :: append' xs ys

#eval append' [1, 2] [3, 4]

/-- 依賴模式比對：依 b 的值決定 a 的型別只能是 Nat 或 String。 -/
def showPair : (a : Type) → a → Bool → String
  | Nat, n, true => "nat " ++ toString n
  | Nat, n, false => "N" ++ toString n
  | String, s, true => "str " ++ s
  | String, s, false => "S" ++ s

#eval showPair Nat 5 true
#eval showPair String "hi" true

/-- 不對 a 做比對，因此適用於任何型別。 -/
def showAny : (a : Type) → a → Bool → String
  | _, _, true => "yes"
  | _, _, false => "no"

#eval showAny Bool true true

/-- 索引型別 Fin n 與索引遞迴。 -/
inductive Fin (n : Nat) where
  | mk : (i : Nat) → (h : i < n) → Fin n

/-- 取值：索引型別的消費者。 -/
def Fin.toList : (n : Nat) → Fin n → List Nat
  | _, ⟨i, h⟩ => [i]

#eval Fin.toList 3 ⟨2, by decide⟩

/-- 方程風格。 -/
def gcdEq : Nat → Nat → Nat
  | 0, b => b
  | a, 0 => a
  | a, b => if a ≤ b then gcdEq b (a % b) else gcdEq a (b % a)

/-- match 風格。 -/
def gcdM : Nat → Nat → Nat := fun a b =>
  match a, b with
  | 0, b => b
  | a, 0 => a
  | a, b => if a ≤ b then gcdM b (a % b) else gcdM a (b % a)

/-- 把問題重新表述成歸納型別的形狀，使其成為結構遞迴。 -/
def natHalf' (n : Nat) : Nat :=
  match n with
  | 0 => 0
  | 1 => 0
  | n + 2 => natHalf' n + 1

/-! ## 2.4 終止性檢查與良基遞迴 -/

/-- 自動推導終止性：下降參數是 n。 -/
def countdown : Nat → Nat
  | 0 => 0
  | n + 1 => countdown n

#eval countdown 5

/-- 顯式度量 + omega。 -/
def gcd' : Nat → Nat → Nat
  | 0, b => b
  | a, 0 => a
  | a, b => if a ≤ b then gcd' b (a % b) else gcd' a (b % a)
termination_by a b => a + b
decreasing_by
  all_goals omega

/-- 以 b 為下降度量。 -/
def loop2 (a b : Nat) : Nat :=
  if b = 0 then a else loop2 a (b - 1)
termination_by b => b
decreasing_by omega

/-- 良基關係：Nat 上的 < 是良基的。 -/
example : WellFounded (· < · : Nat → Nat → Prop) := Nat.lt_wfRel.wf

example : WellFounded (· < · : Ordinal → Ordinal → Prop) := Ordinal.lt_wfRel.wf

/-- 以良基遞迴實作 gcd。 -/
def gcdWf : Nat → Nat → Nat :=
  WellFounded.fix (measure (fun p : Nat × Nat => p.1 + p.2))
    (fun p rec => by
      rcases p with ⟨a, b⟩
      if a = 0 then b
      else if b = 0 then a
      else if a ≤ b then rec (b, a % b) (by simp [measure]; omega)
      else rec (a, b % a) (by simp [measure]; omega))

/-- 依賴索引的遞迴。 -/
def countDownFrom (n : Nat) : List Nat :=
  if n = 0 then []
  else n :: countDownFrom (n - 1)

#eval countDownFrom 4

/-- 帶證明的遞迴。 -/
def loopNat (n : Nat) (h : n > 0) : Nat :=
  loopNat (n - 1) (by omega)

/-- 會終止但錯誤的函式：正確性必須另外證明。 -/
def wrongSum : List Nat → Nat
  | [] => 0
  | _ :: xs => wrongSum xs

#eval wrongSum [1, 2, 3]

theorem wrongSum_always_zero (xs : List Nat) : wrongSum xs = 0 := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [wrongSum, ih]

/-- 以列表長度為度量。 -/
def removeFirst (xs : List Nat) (n : Nat) : List Nat :=
  match xs with
  | [] => []
  | _ :: xs' => removeFirst xs' n
termination_by xs => xs.length
decreasing_by simp_wf; omega

end Ch02
