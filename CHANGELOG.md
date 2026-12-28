# Changes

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
