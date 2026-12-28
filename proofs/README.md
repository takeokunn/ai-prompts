# Proofs

The flake check `proofs` compiles these files with the nixpkgs `lean4` and rejects `sorry`, `native_decide` and own axioms: `Audit.lean` lists the axioms every compiled declaration rests on and the theorems that must exist, and `leanchecker` replays the files in the kernel.

- `LongRun.lean`: the contract of an unattended run and the exit codes of the plan folder's `done.sh`.
- `Parallel.lean`: which items may run at once, and that a plan always finishes.
- `Landing.lean`: many runs landing on one main branch lose no change.
- `extract.py` turns the `(rule ...)` forms of `src/` into Lean data; `Policy.body.lean` and `Decided.lean` prove that the rules cover every case, never conflict, and give the decided answers.

To change a decided answer, change the rule and its row in `Decided.lean` together.
