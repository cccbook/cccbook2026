-- 第 7、8 章額外範例
import Mathlib

namespace Ch07Extra

/-! ## 7.1 AST 與操作語意 -/

inductive AExp where
  | num (n : Nat)
  | var (x : String)
  | add (a₁ a₂ : AExp)
  | mul (a₁ a₂ : AExp)
  | le (a₁ a₂ : AExp)
  deriving Repr

inductive CExp where
  | skip
  | assign (x : String) (a : AExp)
  | seq (c₁ c₂ : CExp)
  | ite (a : AExp) (c₁ c₂ : CExp)
  | while (a : AExp) (c : CExp)
  deriving Repr

abbrev Store := String → Nat

def Store.update (σ : Store) (x : String) (v : Nat) : Store :=
  fun y => if y = x then v else σ y

def AExp.eval : AExp → Store → Nat
  | .num n, _ => n
  | .var x, σ => σ x
  | .add a₁ a₂, σ => a.eval σ + a₂.eval σ
  | .mul a₁ a₂, σ => a.eval σ * a₂.eval σ
  | .le a₁ a₂, σ => if a₁.eval σ ≤ a₂.eval σ then 1 else 0

inductive BigStep : CExp → Store → Store → Prop where
  | skip : BigStep .skip σ σ
  | assign : BigStep (.assign x a) σ (σ.update x (a.eval σ))
  | seq : BigStep c₁ σ σ₁ → BigStep c₂ σ₁ σ₂ → BigStep (.seq c₁ c₂) σ σ₂
  | iteTrue : BigStep c₁ σ σ' → BigStep (.ite a c₁ c₂) σ σ'
  | iteFalse : BigStep c₂ σ σ' → BigStep (.ite a c₁ c₂) σ σ'
  | whileFalse : BigStep (.while a c) σ σ
  | whileTrue : BigStep c σ σ₁ → BigStep (.while a c) σ₁ σ₂ → BigStep (.while a c) σ σ₂

inductive Steps : CExp → Store → CExp → Store → Prop where
  | refl : Steps c σ c σ
  | tail : Steps c₁ σ c₂ σ' → Steps c₂ σ' c₃ σ'' → Steps c₁ σ c₃ σ''

/-! ## 7.3 通道等價性 -/

inductive IR where
  | const (n : Nat)
  | add (a b : IR)
  | mul (a b : IR)
  | sub (a b : IR)
  deriving Repr, DecidableEq

def IR.denote : IR → Nat
  | .const n => n
  | .add a b => a.denote + b.denote
  | .mul a b => a.denote * b.denote
  | .sub a b => a.denote - b.denote

def fold : IR → IR
  | .const n => .const n
  | .add a b =>
    match fold a, fold b with
    | .const x, .const y => .const (x + y)
    | a', b' => .add a' b'
  | .mul a b =>
    match fold a, fold b with
    | .const x, .const y => .const (x * y)
    | a', b' => .mul a' b'
  | .sub a b =>
    match fold a, fold b with
    | .const x, .const y => .const (x - y)
    | a', b' => .sub a' b'

theorem fold_correct (e : IR) : (fold e).denote = e.denote := by
  induction e with
  | const n => rfl
  | add a b iha ihb =>
    simp only [fold]
    cases h₁ : fold a <;> cases h₂ : fold b <;> simp_all
  | mul a b iha ihb =>
    simp only [fold]
    cases h₁ : fold a <;> cases h₂ : fold b <;> simp_all
  | sub a b iha ihb =>
    simp only [fold]
    cases h₁ : fold a <;> cases h₂ : fold b <;> simp_all

end Ch07Extra

namespace Ch08Extra

/-! ## 8.1 政策 DSL -/

inductive Principal where
  | user (name : String)
  | group (name : String)
  | role (name : String)
  deriving DecidableEq, Repr

inductive Action where
  | read
  | write
  | delete
  deriving DecidableEq, Repr

inductive Resource where
  | doc (owner : String) (public : Bool)
  | folder (owner : String)
  deriving DecidableEq, Repr

structure Request where
  principal : Principal
  action : Action
  resource : Resource
  deriving DecidableEq, Repr

inductive Effect where
  | allow
  | deny
  deriving DecidableEq, Repr

inductive Cond where
  | tt
  | ff
  | principalIs (p : Principal)
  | actionIs (a : Action)
  | resourceOwnedBy (owner : String)
  | resourceIsPublic
  | and (c₁ c₂ : Cond)
  | or (c₁ c₂ : Cond)
  | not (c : Cond)
  deriving DecidableEq, Repr

def Cond.eval (req : Request) : Cond → Bool
  | .tt => true
  | .ff => false
  | .principalIs p => req.principal = p
  | .actionIs a => req.action = a
  | .resourceOwnedBy o => match req.resource with
    | .doc owner _ => owner = o
    | .folder owner => owner = o
  | .resourceIsPublic => match req.resource with
    | .doc _ pub => pub
    | .folder _ => false
  | .and c₁ c₂ => c₁.eval req && c₂.eval req
  | .or c₁ c₂ => c₁.eval req || c₂.eval req
  | .not c => !c.eval req

structure Policy where
  effect : Effect
  scope : Cond
  conditions : Cond
  deriving DecidableEq, Repr

abbrev PolicySet := List Policy

inductive Decision where
  | allow
  | deny
  deriving DecidableEq, Repr

def decide (ps : PolicySet) (req : Request) : Decision :=
  if ps.any (fun p => p.effect == .deny && p.scope.eval req && p.conditions.eval req) then
    .deny
  else if ps.any (fun p => p.effect == .allow && p.scope.eval req && p.conditions.eval req) then
    .allow
  else
    .deny

/-! ## 8.2 差異測試 -/

def modelSort : List Nat → List Nat
  | [] => []
  | x :: xs => insertSorted (modelSort xs) x
where
  insertSorted : List Nat → Nat → List Nat
    | [], y => [y]
    | z :: zs, y => if y ≤ z then y :: z :: zs else z :: insertSorted zs y

def genLists : Nat → List (List Nat)
  | 0 => [[]]
  | n + 1 =>
    let prev := genLists n
    prev ++ prev.map (fun l => 42 :: l) ++ prev.map (fun l => l ++ [42])

def agreementOn (inputs : List (List Nat)) (real : List Nat → List Nat) : Prop :=
  ∀ l ∈ inputs, modelSort l = real l

def checkAgreement (inputs : List (List Nat)) (real : List Nat → List Nat) : Bool :=
  inputs.all (fun l => modelSort l == real l)

/-! ## 8.3 規格漏洞 -/

def weakSortSpec (sort : List Nat → List Nat) : Prop :=
  ∀ l, (sort l).Sorted

def bogusSort : List Nat → List Nat := fun _ => []

theorem bogusSort_meetsWeakSpec : weakSortSpec bogusSort := by
  intro l
  simp [bogusSort, List.sorted_nil]

end Ch08Extra
