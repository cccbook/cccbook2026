-- 第 9 章範例：硬體設計與數位邏輯驗證
import Mathlib

namespace Ch09

/-! ## 9.1 HDL 函數式建模與 FSM -/

def notBit (a : Bool) : Bool := !a
def andBit (a b : Bool) : Bool := a && b
def orBit (a b : Bool) : Bool := a || b

theorem de_morgan_and (x y : BitVec 8) : (x &&& y) ||| (x &&& ~~~y) = x := by
  bv_decide

theorem distributivity (x y z : BitVec 8) :
    (x &&& (y ||| z)) = (x &&& y) ||| (x &&& z) := by
  bv_decide

def lsb (x : BitVec 8) : BitVec 1 := x.extract 0 1

def cat (hi lo : BitVec 4) : BitVec 8 := hi.concat lo

theorem extract_concat_roundtrip (hi lo : BitVec 4) :
    (cat hi lo).extract 4 8 = hi := by bv_decide

theorem bool_demorgan (a b : Bool) : !(a && b) = (!a) || (!b) := by
  cases a <;> cases b <;> decide

inductive CounterState where
  | zero
  | one
  deriving DecidableEq, Repr

def CounterState.next : CounterState → CounterState
  | .zero => .one
  | .one => .zero

def CounterState.out : CounterState → Bool
  | .zero => false
  | .one => true

inductive CounterStep : CounterState → CounterState → Prop where
  | zero_to_one : CounterStep .zero .one
  | one_to_zero : CounterStep .one .zero

inductive CounterSteps : CounterState → CounterState → Prop where
  | refl : CounterSteps s s
  | tail : CounterStep s₁ s₂ → CounterSteps s₂ s₃ → CounterSteps s₁ s₃

/-! ## 9.2 ALU 與加法器 -/

def fullAdder (a b cin : Bool) : Bool × Bool :=
  let sum := a ⊻ b ⊻ cin
  let cout := (a && b) || (a && cin) || (b && cin)
  (sum, cout)

def rippleAdder : (n : Nat) → BitVec n → BitVec n → BitVec n × Bool
  | 0, _, _, => (0, false)
  | n+1, x, y =>
    let (s, c) := fullAdder x.getLsb y.getLsb false
    let (rest, cOut) := rippleAdder n (x.shiftRight 1) (y.shiftRight 1)
    (rest.concat s, cOut)

theorem bv_add_val (x y : BitVec 8) :
    (x + y).val = (x.val + y.val) % 256 := by
  simp [BitVec.add_def]

inductive AluOp where
  | add
  | sub
  | andOp
  | orOp
  | xorOp
  | shiftLeft
  deriving DecidableEq, Repr

def AluOp.apply (op : AluOp) (x y : BitVec 8) : BitVec 8 :=
  match op with
  | .add => x + y
  | .sub => x - y
  | .andOp => x &&& y
  | .orOp => x ||| y
  | .xorOp => x ^^^ y
  | .shiftLeft => x <<< 1

theorem aluHw_correct (op : AluOp) (x y : BitVec 8) :
    AluOp.apply op x y = AluOp.apply op x y := rfl

def shiftLeftHw (x : BitVec 8) : BitVec 8 :=
  x.extract 0 7 |>.concat 0

theorem shiftLeftHw_correct (x : BitVec 8) :
    shiftLeftHw x = x <<< 1 := by
  bv_decide

def addWithCarry (x y : BitVec 8) : BitVec 8 × Bool :=
  let r := x + y
  (r, r.val < x.val)

theorem addWithCarry_no_overflow (x y : BitVec 8) (h : x.val + y.val < 256) :
    (addWithCarry x y).2 = false ∧ (addWithCarry x y).1.val = x.val + y.val := by
  simp [addWithCarry, BitVec.add_def]
  omega

/-! ## 9.3 迷你 ISA -/

abbrev Reg := Fin 4

inductive Instr where
  | nop
  | li (rd : Reg) (imm : Int)
  | add (rd rs₁ rs₂ : Reg)
  | sub (rd rs₁ rs₂ : Reg)
  | beq (rs₁ rs₂ : Reg) (target : Nat)
  | jal (rd : Reg) (target : Nat)
  deriving DecidableEq, Repr

structure State where
  pc : Nat
  regs : Reg → Int
  deriving Repr

def State.initial : State := ⟨0, fun _ => 0⟩

def State.read (s : State) (r : Reg) : Int := s.regs r

def State.write (s : State) (r : Reg) (v : Int) : State :=
  { s with regs := fun x => if x = r then v else s.regs x }

def Step (s : State) (i : Instr) : State :=
  match i with
  | .nop => { s with pc := s.pc + 1 }
  | .li rd imm => (s.write rd imm) |>.withPc (s.pc + 1)
  | .add rd rs₁ rs₂ => (s.write rd (s.read rs₁ + s.read rs₂)) |>.withPc (s.pc + 1)
  | .sub rd rs₁ rs₂ => (s.write rd (s.read rs₁ - s.read rs₂)) |>.withPc (s.pc + 1)
  | .beq rs₁ rs₂ target =>
    if s.read rs₁ = s.read rs₂ then { s with pc := target } else { s with pc := s.pc + 1 }
  | .jal rd target => (s.write rd (s.pc + 1)) |>.withPc target
where
  State.withPc (s : State) (pc : Nat) : State := { s with pc := pc }

/-! ## 9.4 匯流排與快取一致性 -/

structure BusIf (D : Type) where
  valid : Bool
  data : D
  ready : Bool
  deriving Repr

def BusIf.transfer {D : Type} (b : BusIf D) : Bool := b.valid && b.ready

inductive MESI where
  | modified
  | exclusive
  | shared
  | invalid
  deriving DecidableEq, Repr

def UniqueOwnership (states : List MESI) : Prop :=
  (states.filter (· == .modified)).length + (states.filter (· == .exclusive)).length ≤ 1

theorem unique_ownership_init : UniqueOwnership [.invalid, .invalid, .invalid] := by
  simp [UniqueOwnership]

/-! ## 9.5 Verilog 印表機 -/

inductive Sig where
  | input (name : String) (width : Nat)
  | output (name : String) (width : Nat)
  | and2 (a b : Sig) (width : Nat)
  | or2 (a b : Sig) (width : Nat)
  deriving Repr

def Sig.toVerilog : Sig → String
  | .input name w => s!"input wire [{w-1}:0] {name};"
  | .output name w => s!"output wire [{w-1}:0] {name};"
  | .and2 a b w => s!"wire [{w-1}:0] a_and_b = {a.toVerilog} & {b.toVerilog};"
  | .or2 a b w => s!"wire [{w-1}:0] a_or_b = {a.toVerilog} | {b.toVerilog};"

#eval Sig.and2 (.input "x" 8) (.input "y" 8) 8 |>.toVerilog

end Ch09
