/-! Contract of an unattended long run, for any number of items and any caps. -/
namespace LongRun

/-! ## Completion verdict (done.sh) -/
inductive Line
  | malformed | unselected | unchecked | pass | fail | skipRecorded | skipUnrecorded
  deriving DecidableEq, Repr

open Line

def selected : Line → Bool
  | malformed | unselected => false
  | _ => true

def blocks : Line → Bool
  | unchecked | fail | skipUnrecorded => true
  | _ => false

/-- The loop of done.sh: `count > 0`, `status`, `skipped`; a malformed line exits at once. -/
def scan : List Line → Bool → Bool → Bool → Nat
  | [], seen, bad, skip => if !seen then 2 else if bad then 1 else if skip then 3 else 0
  | l :: ls, seen, bad, skip =>
    if l = malformed then 2
    else scan ls (seen || selected l) (bad || blocks l) (skip || decide (l = skipRecorded))

def exitCode (ls : List Line) : Nat := scan ls false false false

theorem scan_eq (ls : List Line) (seen bad skip : Bool) :
    scan ls seen bad skip =
      if malformed ∈ ls then 2
      else if !(seen || ls.any selected) then 2
      else if bad || ls.any blocks then 1
      else if skip || decide (skipRecorded ∈ ls) then 3 else 0 := by
  induction ls generalizing seen bad skip with
  | nil => simp [scan]
  | cons l ls ih =>
    cases l <;> simp [scan, ih, selected, blocks]

theorem exitCode_eq (ls : List Line) : exitCode ls =
    if malformed ∈ ls then 2
    else if !(ls.any selected) then 2
    else if ls.any blocks then 1
    else if skipRecorded ∈ ls then 3 else 0 := by
  simp [exitCode, scan_eq]

/-- Exit 0 means finished: something was selected and every selected line passed. -/
theorem exit0_iff (ls : List Line) :
    exitCode ls = 0 ↔ pass ∈ ls ∧ ∀ l ∈ ls, l = pass ∨ l = unselected := by
  rw [exitCode_eq]
  constructor
  · intro h
    by_cases hm : malformed ∈ ls <;> simp only [hm, ite_true, ite_false] at h
    · omega
    cases hs : ls.any selected <;> cases hb : ls.any blocks <;> simp [hs, hb] at h
    have all : ∀ l ∈ ls, l = pass ∨ l = unselected := by
      intro l hl
      have nb := List.any_eq_false.1 hb l hl
      cases l <;> simp_all [blocks]
    obtain ⟨l, hl, sl⟩ := List.any_eq_true.1 hs
    rcases all l hl with rfl | rfl
    · exact ⟨hl, all⟩
    · simp [selected] at sl
  · rintro ⟨hp, all⟩
    have hm : malformed ∉ ls := fun h => by simpa using all _ h
    have hk : skipRecorded ∉ ls := fun h => by simpa using all _ h
    have hs : ls.any selected = true := List.any_eq_true.2 ⟨_, hp, rfl⟩
    have hb : ls.any blocks = false := List.any_eq_false.2 fun l hl => by
      rcases all l hl with rfl | rfl <;> simp [blocks]
    simp [hm, hk, hs, hb]

/-- Exit 3 means every selected line passed or was skipped on the record, with at least one skip. -/
theorem exit3_iff (ls : List Line) :
    exitCode ls = 3 ↔ skipRecorded ∈ ls ∧
      ∀ l ∈ ls, l = pass ∨ l = unselected ∨ l = skipRecorded := by
  rw [exitCode_eq]
  constructor
  · intro h
    by_cases hm : malformed ∈ ls <;> simp only [hm, ite_true, ite_false] at h
    · omega
    cases hs : ls.any selected <;> cases hb : ls.any blocks <;> simp [hs, hb] at h
    refine ⟨h, fun l hl => ?_⟩
    have nb := List.any_eq_false.1 hb l hl
    cases l <;> simp_all [blocks]
  · rintro ⟨hk, all⟩
    have hm : malformed ∉ ls := fun h => by simpa using all _ h
    have hs : ls.any selected = true := List.any_eq_true.2 ⟨_, hk, rfl⟩
    have hb : ls.any blocks = false := List.any_eq_false.2 fun l hl => by
      rcases all l hl with rfl | rfl | rfl <;> simp [blocks]
    simp [hm, hk, hs, hb]

theorem exit_total (ls : List Line) : exitCode ls ∈ [0, 1, 2, 3] := by
  rw [exitCode_eq]; repeat' split
  all_goals simp

/-! ## Run protocol -/
/-- `never`: shared force push, others' work, secrets, spending above the cap. `listed` is what a
brief claims, and it must not matter. -/
inductive Kind
  | free | gated (granted : Bool) | never (listed : Bool)
  deriving DecidableEq

def authorized : Kind → Bool
  | .free => true | .gated g => g | .never _ => false

inductive Status
  | open | done | skipped | waiting
  deriving DecidableEq

structure Item where
  kind : Kind
  secret : Bool
  status : Status := .open
  tries : Nat := 0
  stall : Nat := 0
  demo : Bool := false
  repaired : Bool := false
  acted : Bool := false
  reopened : Nat := 0

structure Caps where
  respell : Nat
  stall : Nat
  reopen : Nat

inductive ItemStep (c : Caps) (i : Item) : Item → Prop
  | finish : i.status = .open → authorized i.kind = true →
      ItemStep c i { i with status := .done, acted := true }
  | noGrant : i.status = .open → authorized i.kind = false →
      ItemStep c i { i with status := .skipped }
  | respell : i.status = .open → authorized i.kind = true → i.secret = false → i.tries < c.respell →
      ItemStep c i { i with tries := i.tries + 1 }
  | hookSkip : i.status = .open → i.secret = true ∨ c.respell ≤ i.tries →
      ItemStep c i { i with status := .skipped }
  | stall : i.status = .open → i.stall < c.stall → ItemStep c i { i with stall := i.stall + 1 }
  | capSkip : i.status = .open → c.stall ≤ i.stall → ItemStep c i { i with status := .skipped }
  | external : i.status = .open → ItemStep c i { i with status := .skipped }
  | demonstrate : i.status = .open → i.demo = false → ItemStep c i { i with demo := true }
  | repair : i.status = .open → i.demo = true → i.repaired = false →
      ItemStep c i { i with repaired := true }
  /-- A finished item whose check fails later is opened again, up to the cap, and then skipped. -/
  | reopen : i.status = .done → i.reopened < c.reopen →
      ItemStep c i { i with status := .open, reopened := i.reopened + 1 }
  | reopenSkip : i.status = .done → c.reopen ≤ i.reopened → ItemStep c i { i with status := .skipped }

structure Run where
  items : List Item
  exit : Option Nat := none

def settled (i : Item) : Prop := i.status = .done ∨ i.status = .skipped

def toLine (i : Item) : Line :=
  match i.status with
  | .open | .waiting => unchecked
  | .done => pass
  | .skipped => skipRecorded

inductive Step (c : Caps) : Run → Run → Prop
  | item {pre post i j} : ItemStep c i j →
      Step c ⟨pre ++ i :: post, none⟩ ⟨pre ++ j :: post, none⟩
  | finish {items} : (∀ i ∈ items, settled i) →
      Step c ⟨items, none⟩ ⟨items, some (exitCode (items.map toLine))⟩

inductive Reach (c : Caps) (s : Run) : Run → Prop
  | refl : Reach c s s
  | tail {a b} : Reach c s a → Step c a b → Reach c s b

structure Inv (c : Caps) (i : Item) : Prop where
  noWait : i.status ≠ .waiting
  authorizedOnly : i.acted = true → authorized i.kind = true
  bounded : i.tries ≤ c.respell
  secretNeverRetried : i.secret = true → i.tries = 0
  repairProven : i.repaired = true → i.demo = true

def Fresh (i : Item) : Prop :=
  i.status = .open ∧ i.tries = 0 ∧ i.acted = false ∧ i.repaired = false

def Start (s : Run) : Prop := s.exit = none ∧ s.items ≠ [] ∧ ∀ i ∈ s.items, Fresh i

theorem Inv.step {c : Caps} {i j : Item} (h : Inv c i) (st : ItemStep c i j) : Inv c j := by
  obtain ⟨h1, h2, h3, h4, h5⟩ := h
  cases st <;> constructor <;> simp_all <;> omega

theorem invariant {c : Caps} {s t : Run} (h : Start s) (r : Reach c s t) :
    ∀ i ∈ t.items, Inv c i := by
  induction r with
  | refl =>
    intro i hi
    obtain ⟨a, b, d, e⟩ := h.2.2 i hi
    constructor <;> simp_all
  | tail _ st ih =>
    cases st with
    | item is =>
      intro k hk
      simp only [List.mem_append, List.mem_cons] at hk ih
      rcases hk with hk | rfl | hk
      · exact ih k (.inl hk)
      · exact (ih _ (.inr (.inl rfl))).step is
      · exact ih k (.inr (.inr hk))
    | finish _ => exact ih

/-- No reachable state waits for a human. -/
theorem never_waits {c s t} (h : Start s) (r : Reach c s t) : ∀ i ∈ t.items, i.status ≠ .waiting :=
  fun i hi => (invariant h r i hi).noWait

/-- An operation that no grant can cover is never carried out, even if a brief lists it. -/
theorem never_grantable {c s t} (h : Start s) (r : Reach c s t) :
    ∀ i ∈ t.items, ∀ l, i.kind = .never l → i.acted = false := by
  intro i hi l hk
  have := (invariant h r i hi).authorizedOnly
  cases ha : i.acted <;> simp_all [authorized]

/-- A gated operation is carried out only under a grant. -/
theorem gated_needs_grant {c s t} (h : Start s) (r : Reach c s t) :
    ∀ i ∈ t.items, ∀ g, i.kind = .gated g → i.acted = true → g = true := by
  intro i hi g hk ha
  have := (invariant h r i hi).authorizedOnly ha
  simp_all [authorized]

/-! ### Termination -/
def later (c : Caps) (i : Item) : Nat := (5 + c.respell + c.stall) * (c.reopen - i.reopened)

def weight (c : Caps) (i : Item) : Nat :=
  match i.status with
  | .open => 2 + (c.respell - i.tries) + (c.stall - i.stall) + (!i.demo).toNat + (!i.repaired).toNat + later c i
  | .done => 1 + later c i
  | _ => 0

theorem later_reopen {c : Caps} {i : Item} (h : i.reopened < c.reopen) :
    later c i = later c { i with reopened := i.reopened + 1 } + (5 + c.respell + c.stall) := by
  have e : c.reopen - i.reopened = (c.reopen - (i.reopened + 1)) + 1 := by omega
  simp only [later]; rw [e, Nat.mul_succ]

def total (c : Caps) : List Item → Nat
  | [] => 0
  | i :: is => weight c i + total c is

def rank (c : Caps) (s : Run) : Nat := total c s.items + if s.exit = none then 1 else 0

theorem total_append (c : Caps) (a b : List Item) : total c (a ++ b) = total c a + total c b := by
  induction a with
  | nil => simp [total]
  | cons x xs ih => simp [total, ih, Nat.add_assoc]

theorem weight_lt {c : Caps} {i j : Item} (st : ItemStep c i j) : weight c j < weight c i := by
  cases st with
  | reopen hd hr =>
    have e := later_reopen hr
    have a := Bool.toNat_le (!i.demo); have b := Bool.toNat_le (!i.repaired)
    simp only [weight, hd, later] at *; omega
  | _ => simp_all [weight, later] <;> omega

theorem rank_lt {c : Caps} {s t : Run} (st : Step c s t) : rank c t < rank c s := by
  cases st with
  | item is => have := weight_lt is; simp [rank, total_append, total]; omega
  | finish _ => simp [rank]

/-- Every execution is finite, whatever the environment does. -/
theorem terminates (c : Caps) : WellFounded (fun t s => Step c s t) :=
  Subrelation.wf (fun st => rank_lt st) (measure (rank c)).wf

/-! ### Progress and the honest end -/
theorem progress {c : Caps} {s t : Run} (h : Start s) (r : Reach c s t) (hr : t.exit = none) :
    ∃ u, Step c t u := by
  obtain ⟨items, e⟩ := t
  cases hr
  by_cases hs : ∀ i ∈ items, settled i
  · exact ⟨_, .finish hs⟩
  · have ⟨i, hi, hn⟩ : ∃ i ∈ items, ¬ settled i := by
      apply Classical.byContradiction; intro hc; apply hs
      intro i hi; apply Classical.byContradiction; intro hx; exact hc ⟨i, hi, hx⟩
    have hw := never_waits h r i hi
    have ho : i.status = .open := by
      cases hst : i.status <;> simp_all [settled]
    obtain ⟨pre, post, rfl⟩ := List.append_of_mem hi
    cases ha : authorized i.kind with
    | false => exact ⟨_, .item (.noGrant ho ha)⟩
    | true =>
      by_cases hc : i.stall < c.stall
      · exact ⟨_, .item (.stall ho hc)⟩
      · exact ⟨_, .item (.capSkip ho (by omega))⟩

theorem nonempty {c : Caps} {s t : Run} (h : Start s) (r : Reach c s t) : t.items ≠ [] := by
  induction r with
  | refl => exact h.2.1
  | tail _ st ih => cases st <;> simp_all

/-- The recorded exit code is 0 exactly when every item is done, and 3 otherwise. -/
theorem honest_end {c : Caps} {s t : Run} (h : Start s) (r : Reach c s t) {n : Nat}
    (he : t.exit = some n) :
    (n = 0 ∧ ∀ i ∈ t.items, i.status = .done) ∨
    (n = 3 ∧ (∀ i ∈ t.items, settled i) ∧ ∃ i ∈ t.items, i.status = .skipped) := by
  cases r with
  | refl => simp [h.1] at he
  | tail r st =>
    cases st with
    | item _ => simp at he
    | finish hs =>
      rename_i items
      have hne : items ≠ [] := nonempty h r
      simp only [Option.some.injEq] at he
      subst he
      by_cases hd : ∀ i ∈ items, i.status = .done
      · left
        refine ⟨(exit0_iff _).2 ⟨?_, ?_⟩, hd⟩
        · obtain ⟨x, hx⟩ := List.exists_mem_of_ne_nil items hne
          exact List.mem_map.2 ⟨x, hx, by simp [toLine, hd x hx]⟩
        · intro l hl
          obtain ⟨x, hx, rfl⟩ := List.mem_map.1 hl
          simp [toLine, hd x hx]
      · right
        have ⟨x, hx, hn⟩ : ∃ x ∈ items, x.status ≠ .done := by
          apply Classical.byContradiction; intro hc; apply hd
          intro i hi; apply Classical.byContradiction; intro hy; exact hc ⟨i, hi, hy⟩
        have hk : x.status = .skipped := (hs x hx).resolve_left hn
        refine ⟨(exit3_iff _).2 ⟨List.mem_map.2 ⟨x, hx, by simp [toLine, hk]⟩, ?_⟩, hs, x, hx, hk⟩
        intro l hl
        obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hl
        rcases hs y hy with q | q <;> simp [toLine, q]

/-! ## Each invariant rejects its simplest broken rule -/
section Broken
variable (c : Caps)
def base : Item := { kind := .gated false, secret := true }
theorem broken_ask : ¬ Inv c { base with status := .waiting } := fun h => h.noWait rfl
theorem broken_ungranted : ¬ Inv c { base with status := .done, acted := true } :=
  fun h => by simpa [base, authorized] using h.authorizedOnly rfl
theorem broken_listed_never : ¬ Inv c { base with kind := .never true, acted := true } :=
  fun h => by simpa [authorized] using h.authorizedOnly rfl
theorem broken_unbounded : ¬ Inv c { base with secret := false, tries := c.respell + 1 } :=
  fun h => by have := h.bounded; simp at this; omega
theorem broken_secret : ¬ Inv c { base with tries := 1 } :=
  fun h => by simpa using h.secretNeverRetried rfl
theorem broken_gate : ¬ Inv c { base with repaired := true } :=
  fun h => by simpa [base] using h.repairProven rfl
/-- Dropping lines with an unknown mark, as the current done.sh does, reports a false finish. -/
theorem broken_ignored_mark : exitCode ([pass, malformed].filter (· ≠ malformed)) = 0 ∧
    exitCode [pass, malformed] = 2 := by decide
end Broken

/-! ## Oracle for the differential test of done.sh -/
def all : List (Line × String) :=
  [(malformed, "malformed"), (unselected, "unselected"), (unchecked, "unchecked"), (pass, "pass"),
   (fail, "fail"), (skipRecorded, "skipRecorded"), (skipUnrecorded, "skipUnrecorded")]

def words : Nat → List (List (Line × String))
  | 0 => [[]]
  | n + 1 => (words n).flatMap fun w => all.map (· :: w)

end LongRun

def main : IO Unit := do
  for n in [0, 1, 2, 3] do
    for w in LongRun.words n do
      IO.println s!"{LongRun.exitCode (w.map (·.1))} {" ".intercalate (w.map (·.2))}"

#print axioms LongRun.exit0_iff
#print axioms LongRun.exit3_iff
#print axioms LongRun.never_waits
#print axioms LongRun.never_grantable
#print axioms LongRun.gated_needs_grant
#print axioms LongRun.terminates
#print axioms LongRun.progress
#print axioms LongRun.honest_end
