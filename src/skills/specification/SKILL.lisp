(skill "specification"
  :description "Procedure behind /define: write a specification, its scenarios file, and a plan folder. Use when /define runs or the user asks for a specification before implementation."
  (section "Stay within the plan"
    "Produce an implementation-ready specification and nothing else (" (principle "Principle of least privilege") ", " (principle "Command-Query Separation") "): write only the specification file, scenarios file, plan folder, " (ref :skill "specification" "Investigate") " Open Design project, and external scratch probes, leaving repo files, VCS, settings, services, and memory untouched (returning memory candidates)."
    (ul
      "Treat every request or later message to fix, change, or ship something as a requirement to record; execute work beyond the plan only when explicitly named. When intent is ambiguous, ask before starting with \"write it into the specification as a requirement\" recommended first."
      (item "Obtain " (ref :instructions "main" "hard_rules") " approval before running any paid planning probe."))
    "Answer factual or diagnostic requests via `/ask`; direct already-specified work to `/execute`.")
  (section "Separate the problem"
    (ol
      (item "Separate the underlying problem from the proposed solution, recording proposals as desired behavior and seeking simpler mechanisms (" (principle "Occam's razor") ").")
      "Resolve scope signals: `all` (explicit scope and exclusions), `just`/`simple` (downstream callers, migrations, APIs, tests), regressions (introducing commit and sibling sites), new capabilities (dependencies, cost, existing primitives), and desired behavior (owner, threshold, constraints)."))
  (section "Investigate"
    (ol
      (item "Verify every required capability at `file:line` on the target revision or record bounded failed searches (" (principle "Closed-world assumption") ").")
      (item "Verify external libraries, services, and standards via investigation's " (ref :skill "investigation" "Checking external claims") ".")
      "Trace callers, migrations, API compatibility, tests, scope boundaries, and technical blockers."
      (item "When the specification adds or changes a screen or user interaction, load the ui-design skill first to settle the task and object model (" (ref :skill "ui-design" "Task and object model") "), screen boundaries (" (ref :skill "ui-design" "Screen boundaries and navigation") "), one-sentence purpose, and sum-type display plus mutation states (" (ref :skill "ui-design" "Display and interaction states") "). When it needs a visual design and the Open Design MCP tools are available, explore structural candidates when layout is open (" (ref :skill "ui-design" "Structural exploration") ") and produce and refine the design following the open-design skill. Record the project ID and artifact file paths, and copy the accepted bundle and measured screenshots into `design/` inside the plan folder when a plan folder is prepared. When the user supplies an existing Open Design project, record its ID and paths and save its bundle and screenshots the same way. Without those tools, apply ui-design to specify sum-type states, layout constraints, and rejected structural options, and name the missing visual artifact as a gap.")))
  (section "Decide the design"
    (ol
      (item "Compare at least two viable shapes (including no-op or existing primitives) per code-design's " (ref :skill "code-design" "Comparing design shapes") ".")
      (item "Settle empirical branches (performance, unfamiliar APIs, UX feel) with two or three scratch prototypes; for UX feel, follow ui-design's " (ref :skill "ui-design" "Structural exploration") ", render across desktop and narrow viewports, and compare captures side by side.")
      (item "When the testing skill's " (ref :skill "testing" "Choosing the method") " calls for model checking a design, write the TLA+ model in the scratch directory and run TLC (" (principle "Temporal logic of actions") ", " (principle "Model checking") ") before writing the specification. Include stateful UI mutation, undo, and focus flows in TLC, and check multi-rule or UI layout and token-contrast constraints with `z3` for counterexamples (" (principle "Satisfiability modulo theories") "). Save the model beside the spec, record TLC invariants, bounds, state counts, and counterexamples, and add a task committing model and check.")
      (item "Cut unrequested additions lacking concrete user loss (" (principle "YAGNI") ") and generalize only at three cases.")
      "Specify observable behavior, contracts, and constraints; leave internal names and algorithms to implementers."))
  (section "Resolve every unknown"
    "Eliminate all open questions before writing (" (principle "Preregistration") "), ranking user questions by shape impact, reversal cost, and scope:"
    (ul
      "Repo facts: verify at `file:line`."
      (item "External claims: " (ref :skill "investigation" "Checking external claims") ".")
      "Runtime behavior: scratch probe."
      "Reversible design choices: adopt recommended option and record tradeoffs."
      (item "Irreversible designs, user-only facts, or " (ref :instructions "main" "hard_rules") "-gated actions: ask now with the recommended option first, executing approved probes immediately.")
      (item "User-declined choices or unrunnable probes: encode " (ref :skill "specification" "Conditional decisions") ".")))
  (section "Conditional decisions"
    "Pre-commit all outcomes so implementers never pause to ask (" (principle "Preregistration") "): state the unsettled question and blocker, the deciding observation/command, the next action for every outcome, and a first task whose check exits 0 only once the observation is recorded.")
  (section "Acceptance criteria and scenarios"
    "Format every criterion as `Criterion:` and `Falsification:` with a concrete disproving observation (never `none` or `not applicable`; " (principle "Falsifiability") "), and run its check on the base revision first to confirm failure for the missing behavior (" (principle "Severe testing") ").

Keep user-side acceptance scenarios out of the specification and hidden from implementers (" (principle "Holdout scenarios") "):"
    (ol
      "Dispatch a fresh-context subagent given only the specification, repository, and format below (never write scenarios yourself)."
      (item "It writes `<YYYYMMDD>-<slug>.scenarios.md` beside the spec starting with `CANARY-<16 random hex>`, split into a verification set (`V1`, `V2`, ...) and a test set (`T1`, `T2`, ...; " (principle "Reusable holdout") ") with title, steps, and pass/fail observation.")
      "Receive only IDs and titles, verify non-empty existence via `test -s` without reading the file, and cite the path and per-task test-set query cap (default three) in the specification."))
  (section "Write the specification"
    "Omit empty sections:"
    (ul
      "Summary (one-sentence request, problem, outcome, rationale) and Current state (verified capabilities/limits)."
      (item "Functional requirements (`FR-001`, mandatory/optional with reason, `Criterion:`/`Falsification:`; for stateful/concurrent/recovery rules, specify states, invariants, allowed transitions, concrete " (principle "Refinement mapping") ", and for each invariant the simplest broken implementation it must reject) and measurable Non-functional requirements.")
      "Technical specification (decisions, rationale, scope, rejected alternatives, contract changes), Constraints, and Decisions (user answers, reversible defaults, conditional decisions)."
      (item "Visual design contract (when Open Design exists): project ID, artifact paths, and `<plan>/design/` paths as the binding visual source (" (principle "Design by Contract") "), planned substitutions, and a visual-fidelity acceptance criterion whose falsification is any undocumented layout, style, component, state, or copy diff.")
      (item "Test requirements (observable checks per requirement in the form " (ref :skill "testing" "Choosing the method") " selects) and " (ref :skill "specification" "Fact-check") " table.")
      (item "Parallel task breakdown: phases, non-overlapping owned files, dependencies, check commands, references (`design/` for Open Design UIs), constraints, and the proof it needs: a test in the form the testing skill's " (ref :skill "testing" "Choosing the method") " selects, an artifact check, or a measurement. Size PR splits per pull-request's " (ref :skill "pull-request" "Size") ".")))
  (section "Fact-check"
    "Independently verify every factual claim (`file:line`, counts, commands, URLs, quotes, revisions, absence claims) in the specification and plan folder (" (principle "ICD 203 analytic standards") "):"
    (ol
      "Tabulate `ID | claim | source | evidence tag | verdict`."
      (item "Have a fresh verification agent re-check every source/command (using independent sources via " (principle "Lateral reading") " for external claims and reporting absence search commands), returning `verified`, " (label "verification verdicts" "refuted") " with correction, or `unverifiable`.")
      (item "Correct " (label "verification verdicts" "refuted") " claims, resolve `unverifiable` ones per " (ref :skill "specification" "Resolve every unknown") ", re-verify edits, and report total, verified, " (label "verification verdicts" "refuted") ", and unverifiable counts.")))
  (section "Check before returning"
    (ol
      "Confirm verified premises (or explicit task blockers), considered simpler alternatives, observable criteria, zero `open`/`unresolved`/`TBD` items, and complete conditional decisions."
      (item "Run a fresh-context " (principle "Premortem") " refuting load-bearing premises against source (" (ref :skill "review" "Refutation") "), folding surviving objections into the specification.")
      (item "Complete " (ref :skill "specification" "Fact-check") ", then run `prose-lint` and technical-writing's " (ref :skill "technical-writing" "Cold read") " on the specification, naming both in your reply.")))
  (section "Specification file"
    "Write `${XDG_STATE_HOME:-$HOME/.local/state}/specs/<repo-without-dot-git>/<YYYYMMDD>-<slug>.md` outside all repositories as the plan of record, except that the plan folder supersedes it for the run it prepares (" (principle "DRY") "); report both specification and scenarios absolute paths.")
  (section "Plan folder"
    "For every git repository, prepare `<git-common-dir>/.reinloom/plan/<slug>/`; the run reads and updates the folder in place of the specification, satisfying L1-L9:"
    (ol
      (item "L1: all run state lives in plan files (`progress.md` tracks position) and every round rereads them (" (principle "DRY") ", " (principle "Crash-only software") ").")
      (item "L2: every item has an idempotent check command failing on base and exiting 0 when done (" (principle "Idempotence") ").")
      (item "L3: only the operator edits check commands and `done.sh`, stated in README and brief (" (principle "Goodhart's law") ").")
      (item "L4: before the run, `preregistration.md` fixes hypothesis, metric, numeric stop caps (daily cost cap and rounds-without-progress cap), and control-limit derivation (" (principle "Preregistration") ").")
      (item "L5: each round appends one line with model, prompt rev, base rev, and metrics to `log-YYYY-MM.md`; new control intervals start only on model changes (" (principle "Control chart") ").")
      (item "L6: out-of-limit metrics halt adoption and queue special-cause investigation in `pending.md` (" (principle "Jidoka") ").")
      "L7: every merge and daily check reruns finished item checks and scenarios, returning immediately to any failed item."
      (item "L8: scenarios split verification and capped test sets, logging query counts each round (" (principle "Reusable holdout") ").")
      (item "L9: stages isolate one change class with a number of days of measurement before the next (or justify one stage; " (principle "Method of difference") ", " (principle "PDSA cycle") ")."))
    "Setup: `cp -RL` `${XDG_DATA_HOME:-$HOME/.local/share}/reinloom-long-run/template/` to a fresh `<git-common-dir>/.reinloom/plan/<slug>/` (`git -C <repo> rev-parse --path-format=absolute --git-common-dir`) and `chmod -R u+w` (reporting if template is absent while still stating L1-L9). Populate `README.md` (purpose, workdir, completion, settled decisions, constraints, spec path, Open Design paths/substitutions), stage-prefixed `items.md`, operator-only `preflight.md`, `preregistration.md` (leaving `control-limits.md` for round 10), and `brief.md` (omitting scenarios path from implementer kickoffs). Run `done.sh <working directory>` and confirm it exits nonzero, then report the plan folder's absolute path."))
