/-! Scheduling many items at once: `needs` must be done, `after` must be settled, and two items
that touch the same paths never run together. Any number of items. -/
namespace Parallel

inductive Status | open | running | done | skipped deriving DecidableEq, Repr
open Status

def settled (s : Status) : Bool := s = done || s = skipped

structure Plan where
  n : Nat
  needs : Nat → List Nat
  after : Nat → List Nat
  clash : Nat → Nat → Bool
  needs_lt : ∀ i, ∀ d ∈ needs i, d < i
  after_lt : ∀ i, ∀ d ∈ after i, d < i
  symm : ∀ i j, clash i j = clash j i

abbrev State := Nat → Status
def set (s : State) (i : Nat) (v : Status) : State := fun k => if k = i then v else s k

inductive Step (p : Plan) (s : State) : State → Prop
  | start (i) : i < p.n → s i = .open → (∀ d ∈ p.needs i, s d = done) →
      (∀ d ∈ p.after i, settled (s d) = true) →
      (∀ j, j < p.n → s j = running → p.clash i j = false) → Step p s (set s i running)
  | finish (i) : i < p.n → s i = running → Step p s (set s i done)
  | giveUp (i) : i < p.n → s i = running → Step p s (set s i skipped)
  | cascade (i) : i < p.n → s i = .open → (∃ d ∈ p.needs i, s d = skipped) → Step p s (set s i skipped)

inductive Reach (p : Plan) : State → Prop
  | init : Reach p (fun _ => .open)
  | step {s t} : Reach p s → Step p s t → Reach p t

/-- Two running items never touch the same paths. -/
theorem exclusive {p s} (r : Reach p s) : ∀ i j, i < p.n → j < p.n → i ≠ j →
    s i = running → s j = running → p.clash i j = false := by
  induction r with
  | init => intro i j _ _ _ h; simp at h
  | step _ st ih =>
    intro i j hi hj hij hri hrj
    cases st with
    | start k hk ho hn ha hc =>
      simp only [set] at hri hrj
      by_cases h1 : i = k
      · subst h1
        have : j ≠ i := fun h => hij h.symm
        simp [this] at hrj
        exact hc j hj hrj
      · simp [h1] at hri
        by_cases h2 : j = k
        · subst h2; rw [p.symm]; exact hc i hi hri
        · simp [h2] at hrj; exact ih i j hi hj hij hri hrj
    | finish k | giveUp k | cascade k =>
      simp only [set] at hri hrj
      split at hri <;> split at hrj <;> simp_all

/-- An item runs or is done only after everything it needs is done. -/
theorem ordered {p s} (r : Reach p s) : ∀ i, s i = running ∨ s i = done → ∀ d ∈ p.needs i, s d = done := by
  induction r with
  | init => intro i h; simp at h
  | @step s0 _ _ st ih =>
    intro i h d hd
    have hlt := p.needs_lt i d hd
    cases st with
    | start k hk ho hn ha hc =>
      simp only [set] at h ⊢
      by_cases h1 : i = k
      · subst h1; have : d ≠ i := by omega
        simp [this]; exact hn d hd
      · simp [h1] at h
        have := ih i h d hd
        by_cases h2 : d = k
        · subst h2; simp_all
        · simpa [h2] using this
    | finish k hk hr | giveUp k hk hr =>
      simp only [set] at h ⊢
      have hi : s0 i = running ∨ s0 i = done := by
        by_cases h1 : i = k
        · subst h1; exact .inl hr
        · simpa [h1] using h
      have := ih i hi d hd
      by_cases h2 : d = k
      · subst h2; simp_all
      · simpa [h2] using this
    | cascade k hk ho hs =>
      simp only [set] at h ⊢
      by_cases h1 : i = k
      · subst h1; simp at h
      · simp [h1] at h
        have := ih i h d hd
        by_cases h2 : d = k
        · subst h2; simp_all
        · simpa [h2] using this

/-- Some step exists until every item is done or skipped, so the schedule never deadlocks. -/
theorem progress (p : Plan) (s : State) (h : ∃ i, i < p.n ∧ settled (s i) = false) : ∃ t, Step p s t := by
  by_cases hr : ∃ j, j < p.n ∧ s j = running
  · obtain ⟨j, hj, hr⟩ := hr; exact ⟨_, .finish j hj hr⟩
  · have nr : ∀ j, j < p.n → s j ≠ running := fun j hj h => hr ⟨j, hj, h⟩
    have key : ∀ i, i < p.n → s i = .open → ∃ t, Step p s t := by
      intro i
      induction i using Nat.strongRecOn with
      | _ i ih =>
        intro hi ho
        by_cases hx : ∃ d, d < i ∧ s d = .open
        · obtain ⟨d, hd, hdo⟩ := hx; exact ih d hd (by omega) hdo
        · have low : ∀ d, d < i → s d = done ∨ s d = skipped := by
            intro d hd
            have h1 := nr d (by omega)
            have h2 : s d ≠ .open := fun h => hx ⟨d, hd, h⟩
            cases hs : s d <;> simp_all
          by_cases hs : ∃ d ∈ p.needs i, s d = skipped
          · exact ⟨_, .cascade i hi ho hs⟩
          · refine ⟨_, .start i hi ho ?_ ?_ ?_⟩
            · intro d hd
              rcases low d (p.needs_lt i d hd) with h | h
              · exact h
              · exact absurd ⟨d, hd, h⟩ hs
            · intro d hd
              rcases low d (p.after_lt i d hd) with h | h <;> simp [settled, h]
            · intro j hj hrj; exact absurd hrj (nr j hj)
    obtain ⟨i, hi, hn⟩ := h
    cases hs : s i with
    | «open» => exact key i hi hs
    | running => exact absurd hs (nr i hi)
    | done | skipped => simp [settled, hs] at hn

def weight : Status → Nat | .open => 2 | running => 1 | _ => 0
def total (s : State) : Nat → Nat | 0 => 0 | n + 1 => total s n + weight (s n)

theorem total_same (s : State) (i v) : ∀ n, n ≤ i → total (set s i v) n = total s n
  | 0, _ => rfl
  | n + 1, h => by
    have : n ≠ i := by omega
    simp [total, total_same s i v n (by omega), set, this]

theorem total_lt (s : State) (i v) (h : weight v < weight (s i)) :
    ∀ n, i < n → total (set s i v) n < total s n
  | n + 1, hi => by
    by_cases e : i = n
    · subst e; simp [total, total_same, set]; exact h
    · have := total_lt s i v h n (by omega)
      have e' : n ≠ i := fun x => e x.symm
      simp [total, set, e'] at this ⊢; exact this

/-- At most two steps per item: the schedule always ends. -/
theorem terminates (p : Plan) : WellFounded (fun t s => Step p s t) :=
  Subrelation.wf (r := fun t s => total t p.n < total s p.n)
    (fun st => by
      cases st with
      | start i hi ho => exact total_lt _ i _ (by simp [ho, weight]) _ hi
      | finish i hi hr | giveUp i hi hr => exact total_lt _ i _ (by simp [hr, weight]) _ hi
      | cascade i hi ho => exact total_lt _ i _ (by simp [ho, weight]) _ hi)
    (measure fun s => total s p.n).wf

/-- `Run p k s`: k steps lead from the start to s. -/
inductive Run (p : Plan) : Nat → State → Prop
  | init : Run p 0 (fun _ => .open)
  | step {k s t} : Run p k s → Step p s t → Run p (k + 1) t

theorem total_open : ∀ n, total (fun _ => .open) n = 2 * n
  | 0 => rfl
  | n + 1 => by simp [total, total_open n, weight]; omega

theorem step_lt {p s t} (st : Step p s t) : total t p.n < total s p.n := by
  cases st with
  | start i hi ho => exact total_lt _ i _ (by simp [ho, weight]) _ hi
  | finish i hi hr | giveUp i hi hr => exact total_lt _ i _ (by simp [hr, weight]) _ hi
  | cascade i hi ho => exact total_lt _ i _ (by simp [ho, weight]) _ hi

/-- A schedule of n items takes at most 2n steps. -/
theorem two_steps_each {p k s} (r : Run p k s) : k ≤ 2 * p.n := by
  have : k + total s p.n ≤ 2 * p.n := by
    induction r with
    | init => simp [total_open]
    | step _ st ih => have := step_lt st; omega
  omega

/-! ## The set started at once -/
def canStart (needs after : Nat → List Nat) (clash : Nat → Nat → Bool) (s : State) (n i : Nat)
    (chosen : List Nat) : Bool :=
  s i = .open && (needs i).all (fun d => s d = done) && (after i).all (fun d => settled (s d)) &&
  (List.range n).all (fun j => !(decide (s j = running) && clash i j)) && chosen.all (fun j => !clash i j)

def ready (needs after : Nat → List Nat) (clash : Nat → Nat → Bool) (s : State) (n : Nat) : List Nat :=
  (List.range n).foldl (fun c i => if canStart needs after clash s n i c then c ++ [i] else c) []

/-- Members of a ready set never clash with each other. -/
theorem ready_exclusive (needs after clash) (symm : ∀ i j, clash i j = clash j i) (s : State) (n : Nat) :
    (ready needs after clash s n).Pairwise (fun a b => clash a b = false) := by
  have aux : ∀ (l c : List Nat), c.Pairwise (fun a b => clash a b = false) →
      (l.foldl (fun c i => if canStart needs after clash s n i c then c ++ [i] else c) c).Pairwise
        (fun a b => clash a b = false) := by
    intro l
    induction l with
    | nil => intro c h; exact h
    | cons i l ih =>
      intro c h
      simp only [List.foldl_cons]
      split
      · rename_i hc
        apply ih
        rw [List.pairwise_append]
        refine ⟨h, by simp, ?_⟩
        intro a ha b hb
        simp at hb; subst hb
        simp only [canStart, Bool.and_eq_true, List.all_eq_true] at hc
        have := hc.2 a ha
        rw [symm]; simpa using this
      · exact ih c h
  exact aux _ [] .nil

end Parallel

open Parallel in
def main : IO Unit := do
  let sts : List (Status × String) := [(.open, "o"), (.running, "r"), (.done, "d"), (.skipped, "s")]
  for m in List.range 512 do
    let bit (k : Nat) := (m >>> k) % 2 = 1
    let pair (i j : Nat) := if i + j = 1 then 0 else if i + j = 2 then 1 else 2
    let pre (off i : Nat) := (List.range i).filter fun d => bit (off + pair i d)
    let clash i j := i ≠ j && bit (6 + pair i j)
    for (a, x) in sts do for (b, y) in sts do for (c, z) in sts do
      let s : State := fun i => if i = 0 then a else if i = 1 then b else c
      IO.println s!"{m} {x}{y}{z} {",".intercalate ((ready (pre 0) (pre 3) clash s 3).map toString)}"

#print axioms Parallel.exclusive
#print axioms Parallel.ordered
#print axioms Parallel.progress
#print axioms Parallel.terminates
#print axioms Parallel.ready_exclusive
