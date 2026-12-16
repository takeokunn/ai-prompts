(skill "specification"
  :description "Procedure behind /define: write a specification, its scenarios file, and a plan folder. Use when /define runs or the user asks for a specification before implementation."
  (section "Stay within the plan"
    "Turn the user's request into a specification an implementer can start from without asking anything. This session produces a plan and nothing else (" (principle "Principle of least privilege") "). Write only the specification file, its scenarios file, the plan folder, the Open Design project of " (ref :skill "specification" "Investigate") ", and probes and prototypes in a scratch directory outside every repository. Everything else stays as it is: other files, version control, settings, external services, and memory. Return memory candidates."
    (ul "Treat every later message in this session as planning, whatever it says. A request to fix, change, or ship something is a requirement to write down."
        "Do work beyond the plan only when the user names that work, and stay inside what they named."
        (item "When you cannot tell whether a message is a requirement or a request to do the work, ask before starting anything, with the runtime's question tool when it has one. Put \"write it into the specification as a requirement\" first as the recommended option.")
        (item "A paid probe is planning work, but " (ref :instructions "main" "hard_rules") " requires approval for a paid operation. Get the approval, then run it."))
    "When the request is a factual question or a diagnosis, answer it as /ask does. When its implementation is already understood, tell the user to run /execute instead of writing a specification.")
  (section "Separate the problem"
    (ol
      "Separate the user's problem from the solution they proposed. Record the proposal as desired behavior, not as a
fact about the current system, and look for a simpler way to solve the same problem."
      "Settle these request signals: \"all\" (enumerate the search scope and its exclusions), \"just\" or \"simple\"
(callers, migrations, APIs, and tests downstream), and a regression (when it changed and which other sites it
reaches). Also settle an implied new capability (dependencies, cost, existing primitives), and a desired behavior (its
owner, threshold, and constraints)."))
  (section "Investigate"
    (ol
      "For each capability the plan depends on, cite where it exists at the target revision, or name where you
searched without finding it. Feasibility is that list, not a score."
      (item "For an external library, service, or standard, follow the investigation skill's " (ref :skill "investigation" "Checking external claims") ".")
      "Trace the impact on callers, migrations, API compatibility, and tests."
      "Close the investigation only when you can name the files and patterns the requirement builds on, the scope
boundary, and any technical blocker or the checks that found none."
      "When the specification adds or changes a screen, settle its place, how users reach it, and the data states it
shows (empty, loading, error, full) first. When it needs a visual design and the Open Design MCP tools are
available, produce and refine the design following the open-design skill. Record the project ID and artifact file
paths, and copy the accepted bundle and measured screenshot into `design/` inside the plan folder when a plan folder
is prepared. When the user supplies an existing Open Design project, record its ID and paths and save its bundle and
screenshot the same way. Without those tools, describe the layout and name the missing design as a gap."))
  (section "Decide the design"
    (ol
      (item "Where real alternatives exist, compare at least two design shapes as the code-design skill's " (ref :skill "code-design" "Comparing design shapes") " describes, giving each piece of state one owner. The alternatives include changing nothing and
using an existing primitive.")
      "When only running code can settle a branch (performance, an unfamiliar API, a UX feel), build two or three
prototypes in the scratch directory and decide from what they show. For a UX feel, render each prototype and compare the
screenshots side by side."
      (item "When the testing skill's " (ref :skill "testing" "Choosing the method") " calls for model checking a design, write the TLA+ model in the
scratch directory and run TLC before writing the specification. Copy the model next to the specification file,
record that path and the TLC result (invariants checked, bounds, distinct states, counterexamples) in the
specification, and add a task that moves the model into the repository with its check.")
      (item "Apply " (principle "YAGNI") " to every feature the specification adds beyond the user's request: keep it only when you can say
what the user experiences without it. Generalize a one-off need only after three evidenced
cases.")
      "Specify observable behavior, options, constraints, and load-bearing decisions; leave function names and
algorithms to the implementer."))
  (section "Resolve every unknown"
    "Return no unresolved question. Resolve each unknown by its kind before writing, including unknowns a resolution surfaces:"
    (ul
      "A fact the repository holds: read until it is verified at file:line."
      (item "An external claim: the investigation skill's " (ref :skill "investigation" "Checking external claims") ".")
      "Runtime behavior: a probe in the scratch directory."
      "A reversible design branch: adopt the recommended option and record it with its tradeoff."
      (item "A design branch that is hard to undo, a fact only the user holds, or an action gated by " (ref :instructions "main" "hard_rules") " (a paid probe, a credential, an externally visible operation): ask now, with the runtime's question tool when it has one and the recommended option first. Record the answer, and run an approved probe now and decide from its result.")
      (item "A branch the user declines to decide, or a probe this session cannot run: write a conditional decision, as " (ref :skill "specification" "Conditional decisions") " describes."))
    "Rank questions by how much the answer changes the solution's shape, then how expensive a wrong answer is to undo,
then how much it moves the size of the work. Check each answer against the investigation's findings, and read the
implementations the chosen option depends on. Apply the same rules to a premise that the premortem or the fact-check
could not settle.")
  (section "Conditional decisions"
    "A conditional decision is a decision, not a question: whichever way the observation comes out, the next step is already fixed, so the implementer proceeds without asking anyone (" (principle "Preregistration") "). Write each one in the \"Decisions\" section of the specification with these parts:"
    (ul "The question, and why the user or this session could not settle it."
        "The observation that decides, and the command or probe that takes it."
        "For each outcome, what the plan does next."
        "The first task of the plan, which takes the observation and has a judgment command that exits 0 only when the observation is recorded."))
  (section "Acceptance criteria and scenarios"
    "Write each acceptance criterion with its falsification: the concrete observation that would show the criterion unmet (" (principle "Falsifiability") "). A criterion with no such observation, or whose falsification reads \"none\" or \"not applicable\", is not a criterion; rewrite it or drop it. Format each as \"Criterion:\" followed by \"Falsification:\".

For each criterion, name the check that observes it and run that check on the base revision. Record the failure it shows and that the reason is the missing behavior; a check that passes on the base cannot show the change worked (" (principle "Severe testing") ").

Scenarios are acceptance stories from the user's side: the steps a user takes and the observation that decides pass or fail. Keep them out of the specification and hide them from the implementer (" (principle "Holdout scenarios") "):"
    (ol "Start a new subagent that has not seen this conversation. Give it the specification, the repository, and the format below, and none of your reasoning. Do not write scenarios yourself, because a parent that knows them has told the implementer through its plan."
        "The subagent writes `<YYYYMMDD>-<slug>.scenarios.md` in the specification's directory. Its first line is `CANARY-` followed by 16 random hex digits, new for this file. Below it come two sets: a verification set and a test set (" (principle "Reusable holdout") "). Each scenario has an ID (V1, V2 for the verification set; T1, T2 for the test set), a title, the steps, and the observation that decides."
        "The subagent returns only the IDs and titles. Check that the file exists and is not empty with `test -s`, and do not read it."
        "Name the file's path in the specification as the place of the acceptance scenarios, and state the cap on test-set queries: three per task by default. When the cap is spent, a new subagent writes a new test set."))
  (section "Write the specification"
    "Omit empty sections."
    (ul
      "Summary: the request in one sentence, the problem, the intended outcome, and why it matters."
      "Current state: verified capabilities and limitations."
      "Functional requirements: an identifier (FR-001), mandatory or optional with the reason, and acceptance criteria
with their falsifications. For a requirement involving state, ordering, concurrency, or recovery from a failure,
state its invariants, its allowed transitions, and for each invariant the simplest broken implementation it must
reject, so the user can judge correctness from the specification without reading the code."
      "Non-functional requirements, when they apply: a measurable target, such as a latency percentile and threshold."
      "Technical specification: each decision with its rationale, impact scope, and rejected alternatives, plus data,
schema, or API contract changes."
      (item "Visual design contract, when an Open Design artifact exists: give the project ID, artifact file paths, and
saved `design/` paths as the binding visual source (" (principle "Design by Contract") "). Keep layout, hierarchy,
tokens, components, states, and copy aligned with that artifact, and list every planned substitution for live data,
routes, or framework bindings. Add a visual-fidelity acceptance criterion whose falsification is any undocumented
layout, style, component, state, or copy difference against the saved screenshot and source.")
      "Constraints."
      "Decisions: each answer the user gave, each recommended option adopted with its tradeoff, and each conditional decision."
      (item "Test requirements: map every requirement to an observable acceptance check, failure behavior included, in the
form the testing skill's " (ref :skill "testing" "Choosing the method") " selects.")
      (item "Fact-check: the table that " (ref :skill "specification" "Fact-check") " describes.")
      (item "Task breakdown for an orchestrator that dispatches tasks in parallel: phases, and per task the files it owns (no
file in two concurrent tasks), its dependencies, its verification command, its references, and its constraints.
Order the units so each ends with its checks passing, and give each the proof it needs: a test in the form the
testing skill's " (ref :skill "testing" "Choosing the method") " selects, a check on the real artifact, or a measurement for a performance
claim. Each UI task governed by an Open Design contract cites the `design/` bundle and screenshot under its references
and requires rendered comparison against them. For work delivered through pull requests, size each as the pull-request skill's " (ref :skill "pull-request" "Size") " says,
recommend a division, apply it, and report that division.")))
  (section "Fact-check"
    "Check every factual claim in the specification and the plan folder, whatever supports the plan, and do not skip the check for a small request. Claims include file and line citations, counts and sizes, command results, external sources, URLs and quotations, versions and revisions, and absence claims (\"nothing does X\"). The writer's own checking does not replace this step (" (principle "ICD 203 analytic standards") ")."
    (ol
      "List the claims in a table with five columns: ID, claim, source (file:line, command, or URL), evidence tag, and verdict."
      (item "Give a verification agent with no context the table, the specification, and the target revision, and none of your reasoning. For each claim it rereads the source or reruns the command and returns verified, " (label "verification verdicts" "refuted") " with the correct value, or unverifiable with the reason. It checks an external claim against other sources, not the cited page alone (" (principle "Lateral reading") "), and for an absence claim it reports the search and its command.")
      (item "Correct the specification for each " (label "verification verdicts" "refuted") " claim. Tag each unverifiable claim assumed and resolve it by the rules of " (ref :skill "specification" "Resolve every unknown") ". Run the check again on the claims you changed.")
      (item "Report in the reply the number of claims and the numbers verified, " (label "verification verdicts" "refuted") " (and corrected), and unverifiable.")))
  (section "Check before returning"
    "Return only after all four steps:"
    (ol
      "Check that every factual premise is verified or its dependent tasks are listed as blocked, a simpler alternative was considered, acceptance is observable, and each task is ready or names its blocker. Check that the specification has no section or item titled open, unresolved, or TBD, and that each conditional decision has both outcomes and a probe task with a judgment command."
      (item "Give a fresh-context agent the specification and the repository, without your reasoning, and ask it to assume
the plan was implemented and failed (" (principle "Premortem") "), list the most plausible causes, and check each
load-bearing premise against source as the review skill's " (ref :skill "review" "Refutation") " describes. Fold each objection that survives the check into the specification. For each one the check did not settle, apply " (ref :skill "specification" "Resolve every unknown") ".")
      (item "Run the " (ref :skill "specification" "Fact-check") " above.")
      (item "The specification counts as prose for other readers: run `prose-lint` on it, run the technical-writing skill's " (ref :skill "technical-writing" "Cold read") " on it, and name both in the reply.")))
  (section "Specification file"
    "Write the specification, and every later revision, to
`${XDG_STATE_HOME:-$HOME/.local/state}/specs/<repository name>/<YYYYMMDD>-<slug>.md`, outside every repository, and
name its absolute path in the reply. `<repository name>` is the repository's name without a `.git` suffix, and
`<slug>` is a short kebab-case name for the task. Orchestrators and later sessions read that file as the plan of
record, except that the plan folder supersedes it for the run it prepares. Name the scenarios file's path in the reply too.")
  (section "Plan folder"
    "When the target is a git repository, prepare a plan folder for every plan, however small. A run that takes longer than estimated then continues without a new plan, and a short plan costs only a few files. The run reads and updates the folder in place of the specification. The specification and the folder together meet L1 to L9:"
    (ol
      (item "L1: all state lives in files of the plan folder. Every round starts by reading it, and none relies on conversation memory. A resume uses the same rereading whether the run stopped by a crash, a compaction, or a decision (" (principle "Crash-only software") "). `progress.md` records the current position.")
      (item "L2: every item has a judgment command that exits 0 only when the item is done and fails before the work. Items are idempotent, so running one twice gives the same result (" (principle "Crash-only software") ").")
      (item "L3: only the operator changes the judgment commands and `done.sh`. The brief and the README say so, since an agent that edits its own gate has stopped measuring (" (principle "Goodhart's law") ").")
      (item "L4: before the run, `preregistration.md` states the hypothesis, the metric, the stop conditions with numbers (a daily cost cap and a cap on rounds without progress), and how the control limits are derived (" (principle "Preregistration") ").")
      (item "L5: each round appends one line to the month's log with the model ID, the prompt revision, the base revision, and the metrics. A control-chart interval starts only when the model changes; a prompt or base revision change is recorded without cutting the interval (" (principle "Control chart") ").")
      (item "L6: when a metric leaves its control limits, the run adopts no new change and queues an item in `pending.md` to investigate the special cause (" (principle "Control chart") ", " (principle "Jidoka") ").")
      (item "L7: at every merge, and at least once a day, the run reruns the judgment commands of finished items and the scenarios. A failure sends the work back to the failed item and starts no new one (" (principle "Jidoka") ").")
      (item "L8: the scenarios file has a verification set and a test set, and the test-set queries are capped. Each round's log line records the count (" (principle "Reusable holdout") ").")
      (item "L9: the work is split into stages, each stage changes one kind of thing, and each has a number of days of measurement before the next (" (principle "Method of difference") ", " (principle "PDSA cycle") "). When one stage is enough, the specification says so."))
    "Prepare the folder:"
    (ol
      "Copy `${XDG_DATA_HOME:-$HOME/.local/share}/reinloom-long-run/template/` with `cp -RL` to
`<git-common-dir>/.reinloom/plan/<slug>/`, then `chmod -R u+w` the copy; template links point into the read-only
Nix store. Find `<git-common-dir>` with `git -C <repo> rev-parse --path-format=absolute --git-common-dir`.
Never overwrite an existing folder; choose another slug. When the template is absent, say so in the reply and still state L1 to L9 in the specification."
      "Fill `README.md` with the purpose, working directory, completion definition, decisions and tradeoffs,
constraints, and specification path. When the specification includes a visual design contract, also record the Open
Design project ID, `design/` paths, and planned substitutions in `README.md`. The run cannot ask, so every decision
is made before launch."
      "Fill `items.md` from the task breakdown using the template's format. Each item needs a check command that exits
0 only when it is done; split or reword tasks until they have one. Put user-only steps such as approvals,
credentials, and signing in `preflight.md`. Prefix item IDs by stage for a run per stage."
      "Fill `preregistration.md` from L4 and L9. Leave `control-limits.md` to the run, which writes it once from the first 10 rounds."
      "Run the plan folder's `done.sh <working directory>` and confirm it exits nonzero, so the run does not start
already complete. An exit 0 means every item is already marked done with a passing check; unmark the item or
fix its check."
      "Fill the paths in `brief.md` (including `design/` when present), keep the scenarios file's path out of any kickoff for an implementer, and include the plan folder's absolute path in the reply.")))
