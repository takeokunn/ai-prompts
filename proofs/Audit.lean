import Lean
/-! Run on the compiled files: every declaration rests on the three standard axioms only, and no theorem is missing. -/
open Lean Elab Command

def required : List (Name × List Name) := [
  (`LongRun, [`LongRun.exit0_iff, `LongRun.exit3_iff, `LongRun.exit_total, `LongRun.never_waits,
    `LongRun.never_grantable, `LongRun.gated_needs_grant, `LongRun.terminates, `LongRun.progress, `LongRun.honest_end]),
  (`Parallel, [`Parallel.exclusive, `Parallel.ordered, `Parallel.progress, `Parallel.terminates,
    `Parallel.two_steps_each, `Parallel.ready_exclusive]),
  (`Landing, [`Landing.checked_history, `Landing.can_land, `Landing.departure_advances]),
  (`Rules, [`Policy.unattended_never_asks, `total, `consistent, `decided_answers, `decided_nonvacuous, `grant_limits])]

run_cmd liftCoreM do
  for (module, names) in required do
    let env ← importModules #[{ module }] {}
    let some index := env.getModuleIdx? module | throwError "{module} is not loaded"
    let own := env.constants.map₁.toList.filter fun (name, _) => env.getModuleIdxFor? name == some index
    for (name, _) in own do
      for ax in ← withEnv env (collectAxioms name) do
        unless [`propext, `Classical.choice, `Quot.sound].contains ax do
          throwError "{module}: {name} depends on {ax}"
    for name in names do
      unless own.any (fun (n, info) => n == name && info matches .thmInfo _) do
        throwError "{module}: the theorem {name} is missing"
    logInfo m!"{module}: {own.length} declarations and {names.length} required theorems audited"
