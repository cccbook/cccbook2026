import Mathlib.Tactic

/-!
# 第 7 章：小型命令式語言、操作語意、Hoare 邏輯與最佳化等價

本檔案是第 7 章各節的可執行骨架：
- 07.1：AST、大步 / 小步操作語意、決定性
- 07.2：Hoare 三元組的語意嵌入、推理規則與健全性定理
- 07.3：最佳化通道的語意等價
-/

namespace Ch07

/-! ## 7.1 抽象語法樹 -/

inductive AExp where
  | num : ℕ → AExp
  | plus : AExp → AExp → AExp
  | mult : AExp → AExp → AExp
  | leq : AExp → AExp → AExp
  deriving Repr, DecidableEq

inductive BExp where
  | btrue : BExp
  | bfalse : BExp
  | not : BExp → BExp
  | and : BExp → BExp → BExp
  | le : AExp → AExp → BExp
  deriving Repr, DecidableEq

inductive CExp where
  | skip : CExp
  | assign : String → AExp → CExp
  | seq : CExp → CExp → CExp
  | while : BExp → CExp → CExp
  deriving Repr, DecidableEq

abbrev State := String → ℕ

def State.update (s : State) (x : String) (v : ℕ) : State :=
  fun y => if y = x then v else s y

/-! ### 大步操作語意 -/

inductive ABigStep : AExp → State → ℕ → Prop where
  | num : ABigStep (.num n) s n
  | plus : ABigStep a₁ s n₁ → ABigStep a₂ s n₂ → ABigStep (.plus a₁ a₂) s (n₁ + n₂)
  | mult : ABigStep a₁ s n₁ → ABigStep a₂ s n₂ → ABigStep (.mult a₁ a₂) s (n₁ * n₂)
  | leq : ABigStep a₁ s n₁ → ABigStep a₂ s n₂ → ABigStep (.leq a₁ a₂) s (if n₁ ≤ n₂ then 1 else 0)

inductive BBigStep : BExp → State → Bool → Prop where
  | btrue : BBigStep .btrue s true
  | bfalse : BBigStep .bfalse s false
  | not : BBigStep b s v → BBigStep (.not b) s (!v)
  | and : BBigStep b₁ s v₁ → BBigStep b₂ s v₂ → BBigStep (.and b₁ b₂) s (v₁ && v₂)
  | le : ABigStep a₁ s n₁ → ABigStep a₂ s n₂ → BBigStep (.le a₁ a₂) s (n₁ ≤ n₂)

inductive CBigStep : CExp → State → State → Prop where
  | skip : CBigStep .skip s s
  | assign : ABigStep a s n → CBigStep (.assign x a) s (s.update x n)
  | seq : CBigStep c₁ s s₁ → CBigStep c₂ s₁ s₂ → CBigStep (.seq c₁ c₂) s s₂
  | whileFalse : BBigStep b s false → CBigStep (.while b body) s s
  | whileTrue : BBigStep b s true → CBigStep body s s₁ → CBigStep (.while b body) s₁ s₂ →
    CBigStep (.while b body) s s₂

/-- 運算式求值的決定性。 -/
theorem ABigStep.deterministic {a : AExp} {s : State} {n₁ n₂ : ℕ}
    (h₁ : ABigStep a s n₁) (h₂ : ABigStep a s n₂) : n₁ = n₂ := by
  induction h₁ generalizing n₂ with
  | num => cases h₂; rfl
  | plus h₁₁ h₁₂ ih₁ ih₂ =>
      cases h₂ with
      | plus h₂₁ h₂₂ =>
          have e₁ := ih₁ h₂₁
          have e₂ := ih₂ h₂₂
          simp [e₁, e₂]
  | mult h₁₁ h₁₂ ih₁ ih₂ =>
      cases h₂ with
      | mult h₂₁ h₂₂ =>
          have e₁ := ih₁ h₂₁
          have e₂ := ih₂ h₂₂
          simp [e₁, e₂]
  | leq h₁₁ h₁₂ ih₁ ih₂ =>
      cases h₂ with
      | leq h₂₁ h₂₂ =>
          have e₁ := ih₁ h₂₁
          have e₂ := ih₂ h₂₂
          simp [e₁, e₂]

/-! ### 小步操作語意 -/

inductive AContext where
  | hole : AContext
  | plusL : AContext → AExp → AContext
  | plusR : AExp → AContext → AContext
  | multL : AContext → AExp → AContext
  | multR : AExp → AContext → AContext
  deriving Repr

def ACtx.fill : AContext → AExp → AExp
  | .hole, a => a
  | .plusL k, a₂ => .plus (k.fill a) a₂
  | .plusR a₁, k => .plus a₁ (k.fill a)
  | .multL k, a₂ => .mult (k.fill a) a₂
  | .multR a₁, k => .mult a₁ (k.fill a)

inductive AStep : AExp → AExp → Prop where
  | plusL : AStep a₁ a₁' → AStep (.plus a₁ a₂) (.plus a₁' a₂)
  | plusR : AStep a₂ a₂' → AStep (.plus a₁ a₂) (.plus a₁ a₂')
  | plus : ABigStep a₁ s n₁ → ABigStep a₂ s n₂ → AStep (.plus a₁ a₂) (.num (n₁ + n₂))
  | multL : AStep a₁ a₁' → AStep (.mult a₁ a₂) (.mult a₁' a₂)
  | multR : AStep a₂ a₂' → AStep (.mult a₁ a₂) (.mult a₁ a₂')
  | mult : ABigStep a₁ s n₁ → ABigStep a₂ s n₂ → AStep (.mult a₁ a₂) (.num (n₁ * n₂))

inductive CStep : CExp → State → CExp → State → Prop where
  | assign : AStep a a' → CStep (.assign x a) s (.assign x a') s
  | assignEval : ABigStep a s n → CStep (.assign x a) s (.skip) (s.update x n)
  | seqCong : CStep c₁ s c₁' s' → CStep (.seq c₁ c₂) s (.seq c₁' c₂) s'
  | seqSkip : CStep (.seq .skip c₂) s c₂ s
  | whileCong : CStep body s body' s' → CStep (.while b body) s (.while b body') s'
  | whileFalse : BBigStep b s false → CStep (.while b body) s .skip s
  | whileTrue : BBigStep b s true → CStep (.while b body) s (.seq body (.while b body)) s

/-! ## 7.2 Hoare 邏輯 -/

abbrev Assertion := State → Prop

/-- 部分正確性三元組。 -/
def Hoare (P : Assertion) (c : CExp) (Q : Assertion) : Prop :=
  ∀ s s', P s → CBigStep c s s' → Q s'

theorem hoare.post_weaken {P Q Q' : Assertion} {c : CExp}
    (h : Hoare P c Q) (hq : ∀ s, Q s → Q' s) : Hoare P c Q' :=
  fun s s' hp hc => hq s' (h s s' hp hc)

theorem hoare.pre_strengthen {P P' : Assertion} {c : CExp} {Q : Assertion}
    (h : Hoare P c Q) (hp : ∀ s, P' s → P s) : Hoare P' c Q :=
  fun s s' hp' hc => h s s' (hp s hp') hc

theorem hoare.seq {P Q R : Assertion} {c₁ c₂ : CExp}
    (h₁ : Hoare P c₁ Q) (h₂ : Hoare Q c₂ R) : Hoare P (.seq c₁ c₂) R :=
  fun s s' hp hstep => by
    cases hstep with
    | seq hs₁ hs₂ => exact h₂ s s' (h₁ s _ hp hs₁) hs₂

/-- 不變式在迴圈體之後仍成立。 -/
def loopBodyPreserves (I : Assertion) (body : CExp) : Prop :=
  ∀ s s', I s → CBigStep body s s' → I s'

/-- Hoare 邏輯的推導系統（此處省略 while 規則）。 -/
inductive HDeriv : Assertion → CExp → Assertion → Prop
  | skip : HDeriv P .skip P
  | assign : (∀ s, P s → ABigStep a s n) → HDeriv P (.assign x a) (fun s => s.update x n)
  | seq : HDeriv P c₁ Q → HDeriv Q c₂ R → HDeriv P (.seq c₁ c₂) R
  | pre_weaken : HDeriv P c Q → (∀ s, P' s → P s) → HDeriv P' c Q
  | post_weaken : HDeriv P c Q → (∀ s, Q s → Q' s) → HDeriv P c Q'

/-- 健全性定理。 -/
theorem hoare_sound (P : Assertion) (c : CExp) (Q : Assertion)
    (h : HDeriv P c Q) : Hoare P c Q := by
  induction h with
  | skip => intro s s' hp hc; cases hc; exact hp
  | assign ha => intro s s' hp hc; cases hc; exact ha s hp
  | seq h₁ h₂ ih₁ ih₂ => exact hoare.seq ih₁ ih₂
  | pre_weaken h hp ih => exact hoare.pre_strengthen ih hp
  | post_weaken h hq ih => exact hoare.post_weaken ih hq

/-! ## 7.3 最佳化通道的語意等價 -/

inductive Expr where
  | const : ℕ → Expr
  | var : String → Expr
  | add : Expr → Expr → Expr
  | mul : Expr → Expr → Expr
  deriving Repr, DecidableEq

abbrev Env := String → ℕ

def eval : Expr → Env → ℕ
  | .const n, _ => n
  | .var x, σ => σ x
  | .add a b, σ => eval a σ + eval b σ
  | .mul a b, σ => eval a σ * eval b σ

def Equiv (a b : Expr) : Prop := ∀ σ, eval a σ = eval b σ

theorem Equiv.trans {a b c : Expr} (hab : Equiv a b) (hbc : Equiv b c) : Equiv a c :=
  fun σ => hbc σ ▸ hab σ

def foldConst : Expr → Expr
  | .add (.const a) (.const b) => .const (a + b)
  | .mul (.const a) (.const b) => .const (a * b)
  | e => e

theorem foldConst_correct (e : Expr) (σ : Env) :
    eval (foldConst e) σ = eval e σ := by
  induction e with
  | const n => rfl
  | var x => rfl
  | add a b iha ihb =>
      simp [foldConst, eval]
      split <;> split <;> simp_all
  | mul a b iha ihb =>
      simp [foldConst, eval]
      split <;> split <;> simp_all

def simplify : Expr → Expr
  | .add a (.const 0) => simplify a
  | .add (.const 0) b => simplify b
  | .mul a (.const 0) => .const 0
  | .mul a (.const 1) => simplify a
  | .add a b => .add (simplify a) (simplify b)
  | .mul a b => .mul (simplify a) (simplify b)
  | e => e

theorem simplify_correct (e : Expr) (σ : Env) :
    eval (simplify e) σ = eval e σ := by
  induction e with
  | const n => rfl
  | var x => rfl
  | add a b iha ihb =>
      simp [simplify, eval]
      split <;> split <;> simp_all [Nat.add_comm]
  | mul a b iha ihb =>
      simp [simplify, eval]
      split <;> split <;> simp_all

def optimize (e : Expr) : Expr := simplify (foldConst e)

theorem optimize_correct (e : Expr) (σ : Env) :
    eval (optimize e) σ = eval e σ := by
  simp [optimize, simplify_correct e σ, foldConst_correct e σ]

theorem compose_correct (f g : Expr → Expr)
    (hf : ∀ e σ, eval (f e) σ = eval e σ)
    (hg : ∀ e σ, eval (g e) σ = eval e σ) :
    ∀ e σ, eval (g (f e)) σ = eval e σ := by
  intro e σ
  calc eval (g (f e)) σ = eval (f e) σ := hg (f e) σ
    _ = eval e σ := hf e σ

end Ch07
