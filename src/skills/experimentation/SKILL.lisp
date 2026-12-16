(skill "experimentation"
  :description "Use when comparing conditions by measurement: eval, benchmark, speedup or regression claims, staged rollout, and a long run's metrics against control limits."
  (section "Registering the experiment"
    "Before the first measurement, write the registration where the caller says to keep it (" (principle "Preregistration") "). Leave it unedited once measuring starts; a changed registration starts a new experiment. It states:"
    (ul "The hypothesis, the result it predicts, and the observation that would refute it (" (principle "Falsifiability") ")."
        "The metric, how it is measured, and which direction is an improvement: higher is better for throughput and pass rate, lower is better for latency, cost, and counts of defects."
        (item "The decision rule and its threshold, set above the noise floor that " (ref :skill "experimentation" "Measuring the noise floor") " produces, how an interval that crosses the threshold counts, and what makes a result invalid.")
        "The one change under test, with everything else held fixed."
        "The run count or duration."
        "The stop conditions that end the experiment early, such as a regression or a spent budget.")
    "Record the outcome against the registration: the observed metric, whether the rule was met, and how the result differs from the prediction. Judge a change by the outcome the metric stands for; a change that moves the metric without moving that outcome is a defect in the metric, so report it and keep the threshold (" (principle "Goodhart's law") ").")
  (section "Measuring the noise floor"
    "Run an " (principle "A/A test") " first: identical revisions in both groups, with the harness, machine, and workload the comparison will use. A difference below that floor is unmeasured, not proof of no effect. When the interval of the A/A difference excludes 0, the harness or the evaluator is biased; stop the comparison and find the cause.")
  (section "Running the groups"
    "Confirm the harness loads rebuilt workspace sources, the fixture reaches the intended branch, and every sample produces the expected output signature. Use representative inputs. Record versions, machine, sample count, warmup, process topology, ordering, and uncertainty.

Run the groups in the order base, head, base so drift reaches both, and reproduce the direction of the result across runs. Generate scenarios from fixed seeds and run each group on the same ones (" (principle "Common random numbers") "), then report median paired differences, win counts, and the sample count. Use one worker when counters are process-global, and a timeout with a kill grace for processes that can ignore termination. Increase the sample when a rare event or a heavy tail can change the conclusion.")
  (section "Choosing the metric"
    "Choose the metric that answers the decision: wall-clock time for user latency, throughput for volume, and allocation, subprocess, or operation counts for deterministic contracts. When timing is too noisy, report a stable count as the outcome and timing as an indicator. Record tradeoffs rather than converting a lower allocation count into a latency claim. Validate a caller-supplied wait budget as finite and positive.

Before proposing an optimization, profile the representative workload and name the limiting resource and hot path. Bound the claimed gain by the fraction of total time the hot path takes (" (principle "Amdahl's law") "). For a steady system, check that reported concurrency equals throughput times latency before trusting any of the three (" (principle "Little's law") "). A profile shows where time or allocation goes under that workload and nowhere else.")
  (section "Deciding"
    "Take the difference in the registered improving direction: head minus base when higher is better, base minus head when lower is better. Then take its 95% bootstrap interval against the pooled base groups. A lower bound above 0 is adopt, an upper bound below 0 is revert, and anything else is inconclusive.

To claim that nothing regressed, use a " (principle "Non-inferiority trial") ": the lower bound must exceed the registered −δ. A lower bound at or below −δ with no revert means the sample is too small; add runs and measure again. Count inconclusive as unknown, because a small sample returns it whatever happened. Test a hypothesis on the cases that share it, since one case's few pass/fail points give a wide interval.

An interval that crosses the threshold is inconclusive, and a missing required interval is invalid. For an aggregate, validate a manifest of expected nonempty rows before computing it. A required gate needs an explicit owner decision for a tradeoff; use advisory status otherwise, and record an advisory regression's non-blocking status.")
  (section "Checking a surprising result"
    "A result far better or worse than the prediction calls for the measurement first: the harness, the fixture, the metric's definition, and the data (" (principle "Twyman's law") "). Rerun the identical probe before reading meaning into it, and report the check beside the result.")
  (section "Reusing a holdout"
    "A holdout queried repeatedly and adaptively stops being held out (" (principle "Reusable holdout") "). Split held-out cases into a validation set, which returns each case's result with the observation, and a test set, which returns only the number passed and the total. Cap the test set's queries at the registered count, three by default; when the count is spent, have a new subagent write a new set. Record each query and rerun both sets after the last change.")
  (section "Staging a change"
    "Change one kind of thing per stage and measure for the registered days before the next stage, so a shift in the metric has one candidate cause (" (principle "Method of difference") "). A stage that bundles several kinds of change reports that its effects cannot be separated.")
  (section "Monitoring a run"
    "Record the metrics once per round and chart each against limits fixed beforehand (" (principle "Control chart") "). Derive the limits from the first 10 rounds of an interval and start a new interval only when the model changes; record a prompt or base revision change without cutting the interval. Compute limits and flagged points with the plan folder's `control-chart.py`, not by hand. A point outside the limits is a special cause: stop adopting new changes, add an investigation item to `pending.md`, and record the cause found.")
  (section "Wording the claim"
    "Report the workload, versions, output representation, environment, samples, noise floor, uncertainty, and known limitations beside the result. State what a speedup is measured against and give the base case's absolute time (" (principle "Hoefler and Belli rule 1") "). Scope comparisons to the implementations and equivalent work measured. Record a negative result with the change, the measurement, and the evidence needed to retry; identify the mechanism or say it is unknown.

For parallel results, report requested and effective worker counts and verify the parallel path ran. Describe a reported slowdown with its expected behavior, reproducible workload, environment, measurements, and profile evidence; separate observations from hypotheses."))
