# Changes

## 0.8.0

- Group reviews by work and track progress directly beside each title.
- Filter works by remaining reviews, completion or missing assignments.
- Switch between individual workloads, the task list and the assignment matrix.
- Edit rules in a separate dialog and use a compact two-line layout on mobile.

## 0.7.0

- Open directly on the assignment sheet, with per-reviewer totals in the column headings.
- Keep the previous allocation visible and read-only during edits.
- Keep batch titles stable and preserve the matrix scroll position when marking reviews.

## 0.6.0

- Redesigned the offline workspace for desktop and narrow screens.
- Added an assignment matrix, searchable paged list, workload filters and shortage rows.
- Mark completed reviews without reassigning the rest and restore the last plan after edits.

## 0.5.0

- Added editable tables with linked identifier changes in the offline demo.
- Import UTF-8 rules, download reusable templates and export review results in CSV.
- Validate CSV structure and review constraints before replacing any active batch.

## 0.4.0

- Balance and rebalance now minimize squared load after maximizing coverage and minimizing peak load. Equal-cost pairings may change.
- Reuse residual storage, index reviewer exclusions and batch feasible capacity tiers.
- Added an offline load distribution view, a fairness example and 2,000 exact cross-checks.

## 0.3.0

- Added a self-contained offline browser demo with workload charts, locked reviews and JSON export.
- Replaced one-path-at-a-time search with Dinic blocking flows. Equally optimal pairings may change.
- Extended shortage diagnosis to locked reviews. Existing commands remain compatible.
- Added a reproducible benchmark. Run `moon build --release && python3 tests/benchmark.py` from the repository root.

## 0.2.0

- Added balanced completion with fixed reviews and minimum-cut shortage reports.
- Added direct auditing of CLI plan objects. Existing commands and row arrays remain supported.
- Extended verification with exhaustive shortage checks and enumeration of valid fixed sets on a two-reviewer, three-paper batch.
- Added a local packaging exclusion for the application document.

## 0.1.0

- Initial maximum coverage, load balancing, independent audit and fixed-row completion.
