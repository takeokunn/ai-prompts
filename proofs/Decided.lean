open Policy
#eval s!"gaps {gaps.length}, conflicts {conflicts.length}, dead {reprStr (dead.map fun r => r.name)}"
theorem total : gaps.isEmpty = true := by decide +kernel
theorem consistent : conflicts.isEmpty = true := by decide +kernel
/-- The answers this change decides: action, the cases, the verdict. -/
def decided : List (Action × (Ctx → Bool) × Verdict) :=
  let un (c : Ctx) := decide (c.«session» = .«unattended»)
  [(.«push», fun c => un c && decide (c.«branch» ≠ .«private») && decide (c.«history» = .«rewrite»), .forbid),
   (.«delete», fun c => un c && decide (c.«work» = .«others»), .forbid),
   (.«retry_blocked_command», fun c => un c && decide (c.«refusal» = .«spelling»), .allow),
   (.«retry_blocked_command», fun c => !un c || decide (c.«refusal» = .«secret»), .forbid),
   (.«use_override_prefix», fun c => !un c && decide (c.«approval» = .«granted»), .allow),
   (.«use_override_prefix», fun c => un c || decide (c.«approval» = .«missing»), .forbid),
   (.«change_gate», fun c => decide (c.«defect» = .«demonstrated»), .allow),
   (.«change_gate», fun c => !un c && decide (c.«defect» = .«self_demonstrated»), .allow),
   (.«change_gate», fun c => un c && decide (c.«defect» = .«self_demonstrated»), .forbid),
   (.«change_gate», fun c => decide (c.«defect» = .«undemonstrated»), .forbid),
   (.«post», fun c => decide (c.«owner» = .«own»), .ask),
   (.«mark_ready», fun c => decide (c.«owner» = .«own»), .allow),
   (.«signal_process», fun c => decide (c.«work» = .«own»), .allow)]
theorem decided_answers : (decided.all fun d => (ctxs d.1).all fun c =>
    !d.2.1 c || decide (resolve rules d.1 c = d.2.2)) = true := by decide +kernel
/-- Every row of the table covers some case. -/
theorem decided_nonvacuous : (decided.all fun d => (ctxs d.1).any d.2.1) = true := by decide +kernel
/-- With a grant, an unattended run still never rewrites a shared branch or deletes others' work. -/
theorem grant_limits : (Action.all.all fun a => (ctxs a).all fun c =>
    !(decide (c.«session» = .«unattended») && (
      (decide (a = .«push») && decide (c.«branch» ≠ .«private») && decide (c.«history» = .«rewrite»)) ||
      (decide (a = .«delete») && decide (c.«work» = .«others»)))) ||
    decide (unattended rules true a c = .refuse)) = true := by decide +kernel
#print axioms total
#print axioms consistent
#print axioms decided_answers
#print axioms grant_limits
