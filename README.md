# MoonReview

A MoonBit library and offline CLI for allocating reviews under capacity and
conflict constraints. Use pseudonymous IDs. This tool does not anonymize data,
manage accounts, send assignments, or grade work.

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
| audit | audit | Independently flag invalid rows and unmet quotas |

Exit 0 indicates full coverage or a clean audit. Exit 1 indicates a partial
plan or audit findings. Exit 2 indicates invalid arguments, malformed input
or invalid fixed assignments. Treat a nonempty missing map as a request for
human intervention. A deficit identifies a gap in this plan, not proof
that the same paper must be underfilled in every optimum.

## Design and verification

The residual graph has source-to-reviewer capacities, unit edges for eligible
pairs and paper-to-sink demands. Breadth-first search finds augmenting paths.
Each path fills one slot. When no path remains, the residual source cut
certifies maximum flow. Input order breaks ties deterministically.
Balance uses binary search on a common capacity ceiling. Raising that ceiling
cannot reduce maximum coverage. It does not minimize load variance.

For V nodes and F allocated slots, solve uses a dense O(V²) matrix and
O((F+1)V²) search time after building the eligibility graph. The solver limits
the total number of reviewers and papers to 512. This is intended for small
batches. The test suite compares all 1,296 two-by-two combinations of
exclusion masks, capacities and demands in 0..2 against subset enumeration.

## Development

AI assistance was used for implementation, documentation and tests.
All examples are synthetic. The implementation uses standard maximum-flow
techniques and the MoonBit core library. See [LICENSE](LICENSE) (MIT).
