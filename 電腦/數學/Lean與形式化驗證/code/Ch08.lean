import Mathlib.Tactic

/-!
# 第 8 章：高安全性 DSL、差異測試與規格漏洞偵測

本檔案是第 8 章各節的可執行骨架：
- 08.1：Cedar 風格授權 DSL、政策評估器與決策健全性
- 08.2：連接 Lean 模型與外部生產程式碼的差異測試邊界
- 08.3：vacuity 偵測、突變規格與規格健康檢查
-/

namespace Ch08

/-! ## 8.1 高安全性 DSL 與政策驗證器 -/

inductive PrincipalType where
  | user : String → PrincipalType
  | group : String → String → PrincipalType
  deriving Repr, DecidableEq

inductive ActionType where
  | read : ActionType
  | write : ActionType
  | delete : ActionType
  deriving Repr, DecidableEq

inductive ResourceType where
  | doc : String → ResourceType
  | folder : String → ResourceType
  deriving Repr, DecidableEq

abbrev Attrs := List (String × ℕ)

/-- schema 檢查：資源型別是否支援某動作。 -/
def actionAllowed (r : ResourceType) (a : ActionType) : Bool :=
  match r, a with
  | .doc _, .read => true
  | .doc _, .write => true
  | .doc _, .delete => false
  | .folder _, .read => true
  | .folder _, .write => false
  | .folder _, .delete => false

inductive Effect where
  | permit : Effect
  | forbid : Effect
  deriving Repr, DecidableEq

inductive Cond where
  | tt : Cond
  | ff : Cond
  | eqAttr : String → String → Cond
  | inGroup : String → String → Cond
  | and : Cond → Cond → Cond
  deriving Repr, DecidableEq

inductive Principal where
  | user : String → Principal
  | groupOf : String → String → Principal
  deriving Repr, DecidableEq

inductive Resource where
  | doc : String → Attrs → Resource
  | folder : String → Attrs → Resource
  deriving Repr, DecidableEq

structure Request where
  principal : Principal
  action : ActionType
  resource : Resource
  deriving Repr, DecidableEq

inductive Ctx where
  | mk (p : Principal) (r : Resource) : Ctx

def Cond.eval (c : Cond) (ctx : Ctx) : Bool :=
  match c with
  | .tt => true
  | .ff => false
  | .eqAttr k v =>
      match ctx.r with
      | .doc _ attrs => attrs.any (fun p => p.1 = k && p.2 = v.1)
      | .folder _ attrs => attrs.any (fun p => p.1 = k && p.2 = v.1)
  | .inGroup g m =>
      match ctx.p with
      | .user _ => false
      | .groupOf grp mem => grp = g && mem = m
  | .and c₁ c₂ => c₁.eval ctx && c₂.eval ctx

structure Policy where
  effect : Effect
  principal : Principal
  action : ActionType
  resource : ResourceType
  condition : Cond
  deriving Repr, DecidableEq

def Policy.matches (pol : Policy) (req : Request) : Bool :=
  match pol.principal, req.principal with
  | .user u, .user u' => u = u'
  | .groupOf g _, .user _ => true
  | .groupOf g _, .groupOf g' _ => g = g'
  | .user _, .groupOf _ _ => false

inductive Decision where
  | allow : Decision
  | deny : Decision
  deriving Repr, DecidableEq

def evalPolicy (pol : Policy) (req : Request) : Option Decision :=
  if pol.matches req then
    if pol.condition.eval (.mk req.principal req.resource) then
      some (match pol.effect with | .permit => .allow | .forbid => .deny)
    else none
  else none

/-- explicit forbid > permit > default deny。 -/
def evalPolicies (pols : List Policy) (req : Request) : Decision :=
  let matched := pols.filterMap (fun p => evalPolicy p req)
  if matched.contains .deny then .deny
  else if matched.contains .allow then .allow
  else .deny

/-- 決策總是存在（fail-closed）。 -/
theorem eval_total (pols : List Policy) (req : Request) :
    evalPolicies pols req = .allow ∨ evalPolicies pols req = .deny := by
  simp [evalPolicies]
  split <;> split <;> simp

/-- allow 決策蕴含沒有匹配的 forbid 政策。 -/
theorem allow_no_forbid {pols : List Policy} {req : Request}
    (h : evalPolicies pols req = .allow) :
    ∀ pol ∈ pols, pol.effect = .forbid → evalPolicy pol req ≠ some .deny := by
  intro pol hpole hforbid
  have hdeny : evalPolicy pol req = some .deny := by
    unfold evalPolicy
    split
    · split
      · simp [hforbid]
      · simp
    · simp
  have hbad : evalPolicies pols req = .deny := by
    simp [evalPolicies, hdeny]
  rw [h] at hbad
  exact Option.noConfusion hbad

/-! ## 8.2 差異測試：Lean 模型與外部生產程式碼的邊界 -/

abbrev RawResult := Option String

/-- 生產端 oracle：實作在可信基層之外。 -/
opaque runProduction (input : String) : RawResult

inductive Diff where
  | agree (a b : RawResult) : Diff
  | disagree (a b : RawResult) (input : String) : Diff
  deriving Repr

def encodeInput (xs : List ℕ) : String :=
  String.intercalate "," (xs.map toString)

def decodeOutput (s : String) : Option (List ℕ) :=
  if s.isEmpty then none
  else
    let parts := s.splitOn "," |>.map (fun t => t.trim)
    if parts.all (fun t => (t.toNat?.isSome)) then
      some (parts.map (fun t => t.toNat!.get!))
    else none

/-- 對單一案例做差異比對；兩側皆無法處理時視為一致。 -/
def checkCase (modelEval : List ℕ → Option (List ℕ)) (input : List ℕ) : Diff :=
  let raw := runProduction (encodeInput input)
  match raw, modelEval input with
  | none, none => .agree none none
  | some s, some xs =>
      match decodeOutput s with
      | some ys => if ys = xs then .agree (some s) (some xs) else .disagree (some s) (some xs) (encodeInput input)
      | none => .disagree (some s) none (encodeInput input)
  | none, some xs => .disagree none (some xs) (encodeInput input)
  | some s, none => .disagree (some s) none (encodeInput input)

structure LCG where
  state : ℕ

def LCG.next (g : LCG) : LCG := ⟨(g.state * 1103515245 + 12345) % 2147483648⟩

def LCG.randNat (g : LCG) (bound : ℕ) : ℕ × LCG :=
  let g' := LCG.next g
  (g'.state % bound + 1, g')

def genCase (g : LCG) : List ℕ × LCG :=
  let (n, g₁) := LCG.randNat g 8
  let (v, g₂) := LCG.randNat g₁ 100
  ([v] ++ List.replicate n 0, g₂)

structure RunRecord where
  seed : ℕ
  input : List ℕ
  modelOut : Option (List ℕ)
  prodOut : Option (List ℕ)
  deriving Repr

/-- 記錄式重現。 -/
def reproduce (r : RunRecord) : Diff :=
  checkCase (fun _ => r.modelOut) r.input

/-! ## 8.3 規格漏洞偵測 -/

def IsPermutation (xs ys : List ℕ) : Prop :=
  xs.length = ys.length ∧ (∀ x ∈ xs, x ∈ ys)

def IsSortedPermutation (xs ys : List ℕ) : Prop :=
  IsPermutation xs ys ∧ (∀ i j, i < j → ys[i]! < ys[j]!)

/-- 突變後的規格：把嚴格不等式換成寬鬆不等式。 -/
def IsSortedPermutationMut (xs ys : List ℕ) : Prop :=
  IsPermutation xs ys ∧ (∀ i j, i < j → ys[i]! ≤ ys[j]!)

/-- vacuity：前置條件永遠不可滿足。 -/
def vacuous {n : ℕ} (P : Fin n → Prop) : Prop :=
  ∀ s : Fin n, ¬ P s

def impossible (x : ℕ) : Prop := x = 0 ∧ x ≠ 0

theorem vacuous_impossible (n : ℕ) (x : Fin n) : ¬ impossible x.val := by
  simp [impossible]

/-- 在有限樣本上搜尋斷言的反例。 -/
def findCounterexample (P : ℕ → Prop) (samples : List ℕ) : Option ℕ :=
  samples.find? P

structure SpecAudit where
  vacuityFound : Bool
  counterexamples : List String
  mutationSurvived : List String
  metamorphicFailed : List String
  deriving Repr, DecidableEq

def SpecAudit.healthy (a : SpecAudit) : Bool :=
  !a.vacuityFound && a.counterexamples.isEmpty &&
    a.mutationSurvived.isEmpty && a.metamorphicFailed.isEmpty

end Ch08
