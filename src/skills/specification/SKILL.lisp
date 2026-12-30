(skill "specification"
  :description "Discover the true goal and produce a specification, scenarios, and plan folder. Use for /define or a request to specify work before implementation."
  (section "Stay within the plan"
    "Make every judgment here, on the strongest model, so that a run of cheap models only follows steps. Write only the specification, scenarios, plan folder, " (ref :skill "specification" "Investigate") " Open Design project, and external scratch probes; leave repo files, VCS, settings, services, and memory untouched and return memory candidates (" (principle "Principle of least privilege") ")."
    (ul
      "Record every later message as a requirement and show the message-to-requirement mapping in the specification; execute work beyond the plan only when explicitly named."
      (item "Obtain " (ref :instructions "main" "hard_rules") " approval before running any paid planning probe."))
    "Answer factual or diagnostic requests via `/ask`; direct already-specified work to `/execute`.")
  (section "Order of work"
    "Shorten the critical path (" (principle "Amdahl's law") "):"
    (ol
      "Run independent investigation, probes, and proofs at the same time. Give bulk reading and command reruns to cheaper agents; keep goals, design, and verdicts."
      "Prototype each risky change in scratch and keep the working patch for the item card."
      "Freeze the draft, dispatch scenarios, fact-check, premortem, and rehearsals together against that copy, fix the findings once, and re-verify only what changed."
      (item "Set the depth of each check by the loss a miss would cause: proofs, mutants, and independent verifiers for safety, data, permissions, and shared state; the item's own check elsewhere. Run cheap checks on every change and expensive ones once, beside other work (" (principle "Jidoka") ").")))
  (section "Find the true goal"
    (ol
      (item "Record the literal request verbatim; treat its proposed solution as a candidate means, not the goal (" (principle "XY problem") ").")
      (item "Build a goal chain by asking why each level is wanted (" (principle "Goal-oriented requirements engineering") "). Stop at the highest goal, within five links, that this change can show a success signal for; record the next as context.")
      (item "State the top goal as the progress a named beneficiary wants (" (principle "Jobs to be done") ").")
      (item "List non-goals and must-be qualities: unstated expectations (existing behavior, cost, safety, compatibility) whose violation would cause rejection (" (principle "Kano model") ").")
      (item "Attach a question and a success signal to each goal to show whether it was met (" (principle "Goal Question Metric") ").")
      (item "Compare the requested means with simpler or different means reaching the same goal (" (principle "Occam's razor") ").")
      "If the inferred goal changes scope or means, ask the user with the recommended option first; unanswered, record the alternative as a conditional decision. If nobody answers or it changes neither scope nor means, keep the requested means, and record rejected means."
      "Resolve scope signals: `all` (scope and exclusions), `just`/`simple` (downstream callers, migrations, APIs, tests), regressions (introducing commit and sibling sites), new capabilities (dependencies, cost, existing primitives), and desired behavior (owner, threshold, constraints)."))
  (section "Investigate"
    (ol
      (item "Verify every required capability at `file:line` on the target revision or record bounded failed searches (" (principle "Closed-world assumption") ").")
      (item "Verify external libraries, services, and standards via investigation's " (ref :skill "investigation" "Checking external claims") ".")
      "Trace callers, migrations, API compatibility, tests, scope boundaries, and technical blockers."
      (item "For screen or interaction changes, load the ui-design skill first to settle " (ref :skill "ui-design" "Task and object model") ", " (ref :skill "ui-design" "Screen boundaries and navigation") ", one-sentence purpose, and " (ref :skill "ui-design" "Display and interaction states") ". With Open Design MCP (or user-supplied projects), run " (ref :skill "ui-design" "Structural exploration") " when layout is open, refine via open-design, record project ID and artifact paths, and save the accepted bundle and measured screenshots to `<plan>/design/` (" (principle "Design by Contract") "). Otherwise specify sum-type states, layout constraints, and rejected options via ui-design and record the missing visual artifact gap (" (principle "Maxim of Quality") ").")))
  (section "Decide the design"
    (ol
      (item "Compare at least two viable shapes (including no-op or existing primitives) per code-design's " (ref :skill "code-design" "Comparing design shapes") ".")
      (item "Settle empirical branches (performance, unfamiliar APIs, UX feel) with two or three scratch prototypes; for UX feel, follow ui-design's " (ref :skill "ui-design" "Structural exploration") ", render across desktop and narrow viewports, and compare captures side by side.")
      (item "State the contract of any state machine, decision table, permission rule, or ordering constraint in Lean 4 and prove it for every input size, without `sorry` (" (principle "Hoare logic") "). Map each theorem to the test that ties it to the code, and give the reason for anything left informal. Wording, configuration values, and renames need no proof. In repositories under other owners, keep proofs in the plan folder.")
      (item "When the testing skill's " (ref :skill "testing" "Choosing the method") " calls for model checking a design, write the TLA+ model in the scratch directory and run TLC (" (principle "Model checking") ") before proving or specifying it. Include stateful UI mutation, undo, and focus flows, and check multi-rule, layout, and token-contrast constraints with `z3` (" (principle "Satisfiability modulo theories") "). Save the model beside the spec, record invariants, bounds, state counts, and counterexamples, and add an item committing model and check.")
      (item "Treat requirements serving a recorded goal or must-be quality as requested; cut other unrequested additions lacking concrete user loss (" (principle "YAGNI") ") and generalize only at three cases.")
      "Specify observable behavior, contracts, and constraints; settle files, names, and edits in the item cards."))
  (section "Resolve every unknown"
    "Eliminate all open questions before writing, ranking user questions by shape impact, reversal cost, and scope:"
    (ul
      "Repo facts: `file:line`. Runtime behavior: scratch probe."
      "Reversible design choices: adopt the recommended option and record tradeoffs."
      (item "Irreversible designs, user-only facts, or " (ref :instructions "main" "hard_rules") "-gated actions: ask now with the recommended option first, executing approved probes immediately.")
      (item "User-declined choices or unrunnable probes: encode " (ref :skill "specification" "Conditional decisions") ".")))
  (section "Conditional decisions"
    "Pre-commit all outcomes so implementers never pause to ask: state the unsettled question and blocker, the deciding observation/command, the next action for every outcome, and a first task whose check exits 0 only once the observation is recorded.")
  (section "Acceptance criteria and scenarios"
    "Format every criterion as `Criterion:` and `Falsification:` with a concrete disproving observation (" (principle "Falsifiability") "), and run its check on the base revision first to confirm failure for the missing behavior (" (principle "Severe testing") ").

Keep user-side acceptance scenarios out of the specification and hidden from implementers (" (principle "Holdout scenarios") "):"
    (ol
      "Dispatch a fresh `verification` agent given only the specification, the README requirements, the repository, and the format below (never write scenarios yourself)."
      (item "It writes `<YYYYMMDD>-<slug>.scenarios.md` beside the spec starting with `CANARY-<16 random hex>`, split into a verification set (`V1`, `V2`, ...) and a test set (`T1`, `T2`, ...; " (principle "Reusable holdout") ") with title, steps, and pass/fail observation.")
      "Receive only IDs and titles, run `test -s` without reading the file, and cite its path and the test-set query cap (default three) in the specification."))
  (section "Write the specification"
    "Omit empty sections:"
    (ul
      "Summary (request, problem, outcome, rationale) and Current state (verified capabilities/limits)."
      "Goal: literal request, goal chain, beneficiary, must-be qualities, non-goals, success signals, and means compared; tag each inferred goal `inferred`."
      (item "Each functional requirement traces to a goal or must-be quality; cut those tracing to neither. Write its sentence once, in the plan folder's README (`- R-01：...`; here when there is no folder), and give here only its ID, goal, `Criterion:`, and `Falsification:` (" (principle "DRY") "). For stateful/concurrent/recovery rules, specify states, invariants, allowed transitions, concrete " (principle "Refinement mapping") ", and for each invariant the simplest broken implementation it must reject. Make non-functional requirements measurable.")
      "Technical specification (contract changes, rejected alternatives), Constraints, and Decisions (user answers, defaults, conditional decisions)."
      (item "Visual design contract (when Open Design exists): project ID, artifact paths, and `<plan>/design/` paths as the binding visual source (" (principle "Design by Contract") "), planned substitutions, and a visual-fidelity acceptance criterion whose falsification is any undocumented layout, style, component, state, or copy diff.")
      (item "Task breakdown (" (ref :skill "specification" "Item cards") ") with the proof it needs: a test in the form the testing skill's " (ref :skill "testing" "Choosing the method") " selects, an artifact check, or a measurement. Size PR splits per pull-request's " (ref :skill "pull-request" "Size") ".")))
  (section "Fact-check"
    "Independently verify every factual claim (`file:line`, counts, commands, URLs, quotes, revisions, absence claims) in the specification and plan folder (" (principle "ICD 203 analytic standards") "):"
    (ol
      "Tabulate `ID | claim | source | verdict` in the specification."
      (item "Have a fresh verification agent re-check every source/command (using independent sources via " (principle "Lateral reading") " for external claims and reporting absence search commands), returning `verified`, " (label "verification verdicts" "refuted") " with correction, or `unverifiable`.")
      (item "Correct " (label "verification verdicts" "refuted") " claims, resolve `unverifiable` ones per " (ref :skill "specification" "Resolve every unknown") ", re-verify edits, and report total, verified, " (label "verification verdicts" "refuted") ", and unverifiable counts.")))
  (section "Check before returning"
    (ol
      "Confirm an acceptance criterion for every success signal, zero `open`/`unresolved`/`TBD` items, and complete conditional decisions."
      (item "Run a fresh-context " (principle "Premortem") " refuting load-bearing premises against source (" (ref :skill "review" "Refutation") "), folding surviving objections into the specification. Encode each rule over values, order, time, or state apart from its `Criterion:` and `Falsification:`, and look for a counterexample with `z3` or bounded enumeration: a conflict, a check that cannot pass at its item's turn, or a run that stops or cannot end. List the rules left unencoded.")
      (item "Run `prose-lint` and technical-writing's " (ref :skill "technical-writing" "Cold read") " on the specification, naming both in your reply.")))
  (section "Grants"
    "Settle every approval before launch (" (principle "Preregistration") "):"
    (ol
      (item "List each operation the items need that " (ref :instructions "main" "hard_rules") " gates, as operation, target, condition, and exact command, in the grant list of `brief.md`. Leave out force pushes to shared branches, others' work, secrets, and spending above the cap.")
      "Pass each command, and the cards' VCS and `gh` commands, to the installed hooks as hook input without executing it, and respell it until they accept it."
      "After every other step, ask the user once to approve the whole list, and record the answer above it. Remove declined lines and mark their items skipped."))
  (section "Item cards"
    "Write `items/<ID>.md` for every item so that a cheap model finishes it without a judgment (" (principle "Poka-yoke") "):"
    (ul
      "Name the files, the precondition command with its expected output, numbered steps with the exact command and what each prints, where a replacement worker resumes, the check, and an action for each likely failure."
      "Attach the tested patch, plus the intended result in words for when it no longer applies."
      "Give an item one outcome and at most one repository. Where judgment remains, write its decision procedure with an example, or mark the card `model: strong`."
      "For each requirement of the card write `wrong/<ID>/<requirement>.patch`, the simplest wrong artifact its check must reject, and name the repository's CI command as `gate` (only its checks that read the changed files when CI exceeds ten minutes)."
      (item "Rehearse every item: have the card's model follow it alone in a plain export of the base plus the items it waits for, skipping every VCS, `gh`, and `land.py` step, reading the workspace path as the export, and judging it through `PLAN_TREE`. Rewrite whatever it had to guess and record the result with `plan.py rehearse` (" (principle "Severe testing") "). Launch only after `plan.py lint` exits 0, and show the user its `UNPROVEN` lines."))
    "Cut items so their `paths` do not overlap. Use `needs` only when the check cannot run without the other result, and gather edits to a shared file into one integration item. Prefer the cut with the shorter longest chain and more items startable at once, record `plan.py stats`, and defer paths that a running plan of the same repository claims (" (principle "Amdahl's law") ").")
  (section "Specification file"
    "Write `${XDG_STATE_HOME:-$HOME/.local/state}/specs/<repo-without-dot-git>/<YYYYMMDD>-<slug>.md` outside all repositories as the plan of record, except that the plan folder supersedes it for the run it prepares (" (principle "DRY") "); report both specification and scenarios absolute paths.")
  (section "Plan folder"
    "For every git repository, prepare `<git-common-dir>/.reinloom/plan/<slug>/`; the run reads and updates the folder in place of the specification, satisfying L1-L9:"
    (ol
      (item "L1: all run state lives in plan files and every round rereads them (" (principle "Crash-only software") ").")
      (item "L2: every item has an idempotent check command failing on base and exiting 0 when done (" (principle "Idempotence") ").")
      (item "L3: criteria, thresholds, and `done.sh` are fixed; check commands follow execution-workflow's " (ref :skill "execution-workflow" "Long runs") " (" (principle "Goodhart's law") ").")
      (item "L4: before the run, `preregistration.md` fixes hypothesis, metric, control limits, and numeric stop caps (rounds without progress, daily cost of a billed run) that skip or resume by themselves.")
      (item "L5: each round appends one line to `log-YYYY-MM.md`; control intervals change only with the model (" (principle "Control chart") ").")
      (item "L6: out-of-limit metrics halt adoption until the cause is investigated or the last change reverted.")
      "L7: every merge and daily check reruns finished item checks and scenarios, returning immediately to any failed item."
      (item "L8: each round logs the scenario query count.")
      (item "L9: stages isolate one change class with a number of days of measurement before the next (or justify one stage; " (principle "Method of difference") ")."))
    "Setup: `cp -RL` `${XDG_DATA_HOME:-$HOME/.local/share}/reinloom-long-run/template/` to a fresh `<git-common-dir>/.reinloom/plan/<slug>/` (`git -C <repo> rev-parse --path-format=absolute --git-common-dir`) and `chmod -R u+w` (report an absent template). Fill in every file the run does not write itself, prefix item IDs with their stage, and keep the scenarios path out of `brief.md`. Run `done.sh <working directory>` and confirm it exits nonzero, then report the plan folder's absolute path."))
