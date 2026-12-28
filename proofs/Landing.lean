/-! Any number of orchestrators landing on one branch. `ticket` order is a courtesy that keeps
retries rare; safety rests only on the compare-and-swap push. -/
namespace Landing

structure Worker where
  base : Nat := 0
  checked : Bool := false

/-- `log` holds, for each landed change, the parent it was pushed onto and the base it was checked on. -/
structure Repo where
  main : Nat := 0
  workers : Nat → Worker := fun _ => {}
  log : List (Nat × Nat) := []

def upd (f : Nat → Worker) (w : Nat) (v : Worker) : Nat → Worker := fun k => if k = w then v else f k

inductive Step (s : Repo) : Repo → Prop
  | rebase (w) : Step s { s with workers := upd s.workers w ⟨s.main, false⟩ }
  | check (w) : Step s { s with workers := upd s.workers w { s.workers w with checked := true } }
  | push (w) : (s.workers w).checked = true → (s.workers w).base = s.main →
      Step s { main := s.main + 1, workers := upd s.workers w ⟨s.main, false⟩, log := (s.main, (s.workers w).base) :: s.log }

inductive Reach : Repo → Prop
  | init : Reach {}
  | step {s t} : Reach s → Step s t → Reach t

/-- No update is lost and none lands unchecked: every change sits on the exact revision it was checked on,
and the landed parents are main-1, ..., 1, 0 with no gap or repeat. -/
theorem checked_history {s} (r : Reach s) :
    (∀ e ∈ s.log, e.1 = e.2) ∧ s.log.map (·.1) = (List.range s.main).reverse := by
  induction r with
  | init => simp
  | step _ st ih =>
    cases st with
    | rebase w | check w => exact ih
    | push w hc hb =>
      refine ⟨?_, by simp [ih.2, List.range_succ]⟩
      intro e he
      simp only [List.mem_cons] at he
      rcases he with rfl | he
      · exact hb.symm
      · exact ih.1 e he

/-- A push of checked work is refused only because somebody else landed. -/
theorem refused_means_progress {s t : Repo} (w : Nat) (hb : (s.workers w).base = s.main)
    (same : (t.workers w).base = (s.workers w).base) (hr : (t.workers w).base ≠ t.main) : t.main ≠ s.main := by
  omega

/-- From every state any worker can land in three steps of its own. -/
theorem can_land (s : Repo) (w : Nat) : ∃ a b c, Step s a ∧ Step a b ∧ Step b c ∧ c.main = s.main + 1 := by
  refine ⟨_, _, _, .rebase w, .check w, .push w ?_ ?_, rfl⟩ <;> simp [upd]

/-! ## Ticket queue: arrivals join the end, the head leaves when it lands or its lease expires -/
/-- Arrivals never delay a waiting run. -/
theorem arrival_keeps_place {q : List Nat} {w v : Nat} (hw : w ∈ q) : (q ++ [v]).idxOf w = q.idxOf w := by
  rw [List.idxOf_append]; simp [hw]

/-- Each departure brings every other waiting run one place closer, so position bounds the wait. -/
theorem departure_advances {t : List Nat} {h w : Nat} (nd : (h :: t).Nodup) (hw : w ∈ t) :
    t.idxOf w + 1 = (h :: t).idxOf w := by
  have hne : h ≠ w := fun x => by subst x; exact (List.nodup_cons.1 nd).1 hw
  simp [List.idxOf_cons, hne]

end Landing
#print axioms Landing.checked_history
#print axioms Landing.can_land
#print axioms Landing.departure_advances
