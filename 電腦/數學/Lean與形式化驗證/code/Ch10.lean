-- 第 10 章範例：系統程式與密碼學驗證
import Mathlib

namespace Ch10

/-! ## 10.1 Rust 的 panic 語意模型 -/

def rustIndex (v : List Nat) (i : Nat) : Except String Nat :=
  match v.get? i with
  | some x => .ok x
  | none => .error "index out of bounds"

def rustUnwrap (o : Option Nat) : Except String Nat :=
  match o with
  | some x => .ok x
  | none => .error "called unwrap on a None value"

theorem rustIndex_ok (v : List Nat) (i : Nat) (h : v.get? i = some x) :
    rustIndex v i = .ok x := by
  simp [rustIndex, h]

theorem rustUnwrap_some (x : Nat) : rustUnwrap (some x) = .ok x := by
  simp [rustUnwrap]

def divModSafe (a b : Nat) : Except String (Nat × Nat) :=
  if b = 0 then .error "attempt to divide by zero" else .ok (a / b, a % b)

theorem divModSafe_nonzero (a b : Nat) (h : b ≠ 0) :
    divModSafe a b = .ok (a / b, a % b) := by
  simp [divModSafe, h]

def rustWrappingAdd (a b : Nat) : Nat := (a + b) % (2 ^ 32)

/-! ## 10.2 R1CS 與 ZK -/

structure Constraint where
  a : Vector Nat 3
  b : Vector Nat 3
  c : Vector Nat 3
  deriving Repr

def Constraint.eval (w : Vector Nat 3) (q : Constraint) : Nat :=
  (q.a.zip w).map (fun ⟨x, y⟩ => x * y) |>.sum

def Constraint.satisfied (q : Constraint) (w : Vector Nat 3) : Bool :=
  q.eval w * q.eval w == q.eval w

def mulConstraint (x y : Nat) : Constraint :=
  { a := #[1, 0, 0], b := #[0, 1, 0], c := #[0, 0, 1] }

theorem mulConstraint_satisfied (x y : Nat) (w : Vector Nat 3)
    (hw : w[1] = x) (hw2 : w[2] = x * y) :
    (mulConstraint x y).satisfied w = true := by
  simp [mulConstraint, Constraint.satisfied, Constraint.eval, hw, hw2]
  omega

def Prover (stmt : Prop) (witness : Nat) : List Nat := [witness]

def Verifier (stmt : Nat) (proof : List Nat) : Bool :=
  match proof with
  | [w] => w % 2 = stmt % 2
  | _ => false

theorem completeness (stmt witness : Nat) (h : witness % 2 = stmt % 2) :
    Verifier stmt (Prover (stmt % 2 = witness % 2) witness) = true := by
  simp [Prover, Verifier, h]

theorem soundness (stmt proof : List Nat) (h : Verifier stmt proof = true) :
    ∃ w : Nat, w % 2 = stmt % 2 := by
  simp [Verifier] at h
  cases proof with
  | nil => simp at h
  | cons w ws =>
    cases ws with
    | nil => exact ⟨w, by simpa using h⟩
    | cons w' ws' => simp at h

/-! ## 10.3 共識模型 -/

abbrev NodeId := Nat

inductive Msg where
  | propose (leader : NodeId) (value : Nat) (ballot : Nat)
  | prepare (leader : NodeId) (ballot : Nat)
  | promise (responder : NodeId) (ballot : Nat)
  | accept (leader : NodeId) (ballot : Nat) (value : Nat)
  | accepted (responder : NodeId) (ballot : Nat) (value : Nat)
  deriving DecidableEq, Repr

structure NodeState where
  accepted : Option (Nat × Nat)
  promised : Nat
  isLeader : Bool
  deriving Repr

structure SystemState where
  nodes : List NodeState
  inbox : List Msg
  committed : Option Nat
  deriving Repr

def SystemState.get (s : SystemState) (i : NodeId) : Option NodeState :=
  s.nodes.get? i

def SystemState.acceptedPairs (s : SystemState) : List (Nat × Nat) :=
  s.nodes.filterMap (fun n => n.accepted)

def BallotUnique (s : SystemState) : Prop :=
  ∀ (b v₁ v₂ : Nat), (b, v₁) ∈ s.acceptedPairs → (b, v₂) ∈ s.acceptedPairs → v₁ = v₂

def FairDelivery (s : SystemState) : Prop :=
  ∀ m ∈ s.inbox, ∃ s' : SystemState, Step s s'

inductive Step : SystemState → SystemState → Prop where
  | propose (s : SystemState) (leader : NodeId) (value : Nat) (ballot : Nat) :
      Step s { s with inbox := s.inbox ++ [Msg.propose leader value ballot] }
  | accept (s : SystemState) (i : NodeId) (ballot : Nat) (value : Nat)
      (h : s.get i = some ⟨none, ballot, false⟩) :
      Step s { s with nodes := s.nodes.set i ⟨some (ballot, value), ballot, false⟩ }

theorem step_propose_preserves_unique (s s' : SystemState)
    (huniq : BallotUnique s) (hstep : Step s s') : BallotUnique s' := by
  cases hstep with
  | propose => exact huniq
  | accept _ _ _ _ h =>
    intro b v₁ v₂ hb₁ hb₂
    sorry

end Ch10
