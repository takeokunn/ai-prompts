# Data states

Design the states below for each object whose data loads, fails, can be empty, or depends on permissions.

## Display states

- Empty, first use or zero results: explain why it is empty and offer the main action; never a bare blank.
- Loading: match the feedback to the wait by [Nielsen's response-time limits](https://www.nngroup.com/articles/response-times-3-important-limits/) (0.1 s feels instant, 1 s keeps the flow of thought, 10 s keeps attention; beyond 10 s show progress and expected completion).
- One or a few items: the list layout still reads correctly with a single row.
- Many items: pagination, virtualization, search or filters, default sort, and a display limit.
- Error: the cause in plain language and the next step ([Help users recognize, diagnose, and recover from errors](https://www.nngroup.com/articles/ten-usability-heuristics/)), kept on screen rather than in a disappearing toast.
- No permission, or an action waiting on a condition (hide versus disable is decided under "Places and entries").
- Stress values: very long strings, missing names or values, references to deleted or disabled records, boundary
  dates and time zones.

## Operation by state

For each main operation (create, view, edit, delete, bulk actions):

- Before: whether it is possible, and why not when it is not.
- In progress: duplicate submission prevented, progress visible.
- Success: where the result appears, and whether it can be undone.
- Failure: the input is preserved and a retry path exists.
- Partial success: how a bulk operation shows and recovers the failed part.
- Conflict: concurrent edits by others and operations on stale data.
