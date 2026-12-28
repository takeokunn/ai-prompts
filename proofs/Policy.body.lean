namespace Policy
open Verdict
def applicable (rs : List Rule) (a : Action) (c : Ctx) : List Rule :=
  rs.filter fun r => decide (r.action = a) && r.applies c
/-- Applicable rules that no other applicable rule overrides. -/
def effective (rs : List Rule) (a : Action) (c : Ctx) : List Rule :=
  let ap := applicable rs a c
  ap.filter fun r => ap.all fun s => !(s.overrides.contains r.id)
def verdicts (rs : List Rule) (a : Action) (c : Ctx) : List Verdict :=
  (effective rs a c).map (·.verdict) |>.eraseDups
/-- Fail-safe default: a case no rule covers is asked about. -/
def resolve (rs : List Rule) (a : Action) (c : Ctx) : Verdict :=
  let v := verdicts rs a c
  if v.contains forbid then forbid else if v.contains ask then ask
  else if v.contains allow then allow else ask
inductive Outcome | act | refuse | skip | askHuman deriving DecidableEq, Repr
def unattended (rs : List Rule) (granted : Bool) (a : Action) (c : Ctx) : Outcome :=
  match resolve rs a c with
  | allow => .act
  | forbid => .refuse
  | ask => if granted then .act else .skip

/-! For every rule set, not only this one -/
/-- By construction of `Outcome` in an unattended run; the decided answers below tie it to the rules. -/
theorem unattended_never_asks (rs g a c) : unattended rs g a c ≠ .askHuman := by
  unfold unattended; split <;> try split
  all_goals simp
theorem grant_never_lifts_forbid (rs g a c) (h : resolve rs a c = forbid) :
    unattended rs g a c = .refuse := by simp [unattended, h]
theorem grant_monotone (rs a c) (h : unattended rs false a c = .act) :
    unattended rs true a c = .act := by
  revert h; unfold unattended; cases resolve rs a c <;> simp

/-! For the rules of this repository -/
def gaps := Action.all.flatMap fun a => (ctxs a).filterMap fun c =>
  if (applicable rules a c).isEmpty then some (a, c) else none
def conflicts := Action.all.flatMap fun a => (ctxs a).filterMap fun c =>
  if (verdicts rules a c).length > 1 then some (a, c) else none
def dead := rules.filter fun r => (ctxs r.action).all fun c =>
  resolve (rules.filter (·.id ≠ r.id)) r.action c == resolve rules r.action c &&
  !(applicable (rules.filter (·.id ≠ r.id)) r.action c).isEmpty
end Policy
