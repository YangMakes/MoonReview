# MoonReview

[中文操作与验收示例](GUIDE.zh.md) · [Changes](CHANGELOG.md)

A MoonBit library and offline CLI for allocating reviews under capacity and
conflict constraints. Use pseudonymous IDs. This tool does not anonymize data,
manage accounts, send assignments, or grade work.

## Offline demo

Download [MoonReview.html](https://github.com/YangMakes/MoonReview/releases/download/v0.8.0/MoonReview.html)
and open it locally in a modern browser. No server or network access is required.
The Chinese interface includes five editable examples, lock-aware balancing,
load charts, explanations for incomplete allocations and JSON export.
To rebuild and check the offline bundle from a checkout, run
`python3 demo/build.py && node tests/demo.mjs`.

### Track reviews

The opening view groups reviews by work. Click a reviewer beside a title to toggle completion. The sample uses fictional project titles and aliases. In the matrix, blue dots indicate pending assignments, green checks indicate completed reviews and hatching marks exclusions.

Use the list to search by ID, filter by status or select a reviewer in the sidebar.
The matrix shows papers as rows and reviewers as columns. Toggle an assigned
cell to lock or unlock it without changing the assignment set. Saving the
rules CSV preserves completed reviews across sessions. Reimporting rules
replans the unlocked work. Result exports always contain the full batch.
Restore discards pending edits and returns to the last computed arrangement.
No progress is stored automatically.

### Editable tables and CSV

Edit reviewers, papers and completed rows without writing JSON. Use the
[UTF-8 template](examples/rules.csv) or download the current rules. The seven
columns have a fixed order. Separate author and exclusion IDs with a vertical
bar. Import identifier columns as text in spreadsheet apps and use pseudonyms.
CSV import replaces the current input only after validation. Result CSVs
separate locked, new and missing rows. They cannot be imported as locks.
See the [Chinese guide](GUIDE.zh.md) for the column mapping. CSV and table
editing are browser features. The CLI continues to use JSON.

## Run from a checkout

Install the [MoonBit toolchain](https://www.moonbitlang.com/download/).
Tested with moon 0.1.20261218, default Wasm target. No third-party modules.

```sh
git clone https://github.com/YangMakes/MoonReview.git
cd MoonReview
moon check --deny-warn
moon build
moon test
bash tests/cli.sh
q=$(cat examples/course.json)
moon run cmd/main -- solve "$q"
```

Expected output:

```json
{"assignments":[{"reviewer":"b","paper":"x"},{"reviewer":"a","paper":"y"}],"missing":{}}
```

In [the example](examples/course.json), both reviewers have one slot.
Reviewer b wrote y. Giving x to a first would leave nobody eligible for y.
The solver can undo a tentative pairing and give x to b instead.

## Input contract

- Each reviewer needs a unique string `id` and nonnegative integer `capacity`.
- Each paper needs a unique string `id`, nonempty list of `authors`, list
  of `blocked` reviewer IDs and nonnegative integer `need`.
- Authors may be outside the roster. Every blocked reviewer must be in it.
  A reviewer can review a paper at most once. IDs are case sensitive.
  Leading or trailing whitespace is rejected. Normalize aliases upstream.
- CLI arguments are raw JSON strings, not filenames. Use only synthetic
  or pseudonymous values because arguments can appear in process listings.
  Use the library for larger inputs and avoid shell command-length limits.

## Workflows

After setting q as above:

```sh
moon run cmd/main -- balance "$q"
moon run cmd/main -- audit "$q" '[{"reviewer":"b","paper":"x"},{"reviewer":"a","paper":"y"}]'
moon run cmd/main -- complete "$q" "$(cat examples/fixed.json)"
```

The audit prints an empty array for a valid allocation. The last command
intentionally exits 1. Locking a to x leaves one review missing on y.
The solver will never discard a completed review to improve coverage.

| Command | Library entry | Result |
| --- | --- | --- |
| solve | solve | Maximum number of filled slots |
| balance | balanced | Same coverage with minimum peak reviewer load |
| complete | complete | Maximize additional reviews under fixed assignments |
| rebalance | balanced_complete | Minimize peak total load with completed rows locked |
| diagnose | diagnose | Explain a shortage using a minimum cut |
| audit | audit | Independently flag invalid rows and unmet quotas |

Exit 0 indicates full coverage or a clean audit. Exit 1 indicates a partial
plan or audit findings. Exit 2 indicates invalid arguments, malformed input
or invalid fixed assignments. Treat a nonempty missing map as a request for
human intervention. A deficit identifies a gap in this plan, not proof
that the same paper must be underfilled in every optimum.

## Inspect a shortage or resume an existing batch

```sh
q=$(cat examples/resume.json)
locked='[{"reviewer":"a","paper":"x"},{"reviewer":"a","paper":"y"}]'
plan=$(moon run cmd/main -- rebalance "$q" "$locked")
moon run cmd/main -- audit "$q" "$plan"
moon run cmd/main -- diagnose "$(cat examples/bottleneck.json)"
```

Audit accepts either a row array or a plan object. It recomputes quota
violations from the rows and ignores the reported missing map. Both resume
commands require an explicit array of completed rows. Rebalance caps total
work, including completed reviews, while maximizing coverage first.

Diagnose accepts an optional array of fixed reviews. Run
`moon run cmd/main -- diagnose "$(cat examples/course.json)" "$(cat examples/fixed.json)"`
to reproduce a shortage caused by locking a review. The library equivalent
is `diagnose_remaining`. Without locks, use `diagnose`. It prints null
(exit 0) or a shortage witness (exit 1). Starting at the sink, walk residual
edges backwards to identify papers on the sink side of a minimum cut.
For each reviewer, count the eligible papers in this group and cap that
count at their capacity. The sum of these limits is the available supply.
The demand minus supply equals the global unavoidable shortage. A witness
need not be unique. Demand and shortfall use decimal strings in JSON to
match MoonBit Int64 serialization.

## Design and verification

The residual graph has source-to-reviewer capacities, unit edges for eligible
pairs and paper-to-sink demands. Dinic builds a level graph by breadth-first search and sends blocking flows using current-arc pointers.
Each path fills one slot. When no path remains, the residual source cut
certifies maximum flow. Input order breaks ties deterministically.
Balance maximizes coverage first, then minimizes peak load and the
sum of squared loads, including completed work. At a fixed total, minimizing
the latter also minimizes variance. This treats each review as one unit,
regardless of the reviewer's capacity or the paper's difficulty.

The solver exposes the next unit of reviewer capacity in increasing order
of total load. The marginal cost of unit k is 2k−1. Each tier exhausts all
augmenting paths before the next opens. No path revisits the source, so
earlier units stay used. Since flow at every prefix reaches its upper bound,
the final plan uses as many cheap units as possible. A batch of tiers can be
opened together when every offered slot fills. Otherwise the solver restores
the graph and replays the individual tiers. This can take more flow phases on
heavily constrained inputs. Equally optimal assignments can change between versions.

Run `python3 demo/build.py && node tests/fairness.mjs` to compare all three
objectives against exhaustive subset enumeration for 2,000 seeded cases.

For V nodes and F allocated slots, solve uses a dense O(V²) matrix and
O(V³ + FV) worst-case search time after building the eligibility graph. The solver limits
the total number of reviewers and papers to 512. This is intended for small
batches. The test suite compares all 1,296 two-by-two combinations of
exclusion masks, capacities and demands in 0..2 against subset enumeration.

## Development

AI assistance was used for implementation, documentation and tests.
All examples are synthetic. The implementation uses standard maximum-flow
techniques and the MoonBit core library. See [LICENSE](LICENSE) (MIT).
