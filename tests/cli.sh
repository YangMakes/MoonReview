#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
q=$(cat examples/course.json)
fixed=$(cat examples/fixed.json)
run_case() {
  local expected=$1 fragment=$2 status=0 output
  shift 2
  output=$(moon run cmd/main -- "$@") || status=$?
  if [[ "$expected" != "$status" || "$output" != *"$fragment"* ]]; then
    echo "unexpected exit $status for $1: $output" >&2
    exit 1
  fi
}
run_case 0 '"missing":{}' solve "$q"
run_case 0 '"missing":{}' balance "$q"
run_case 1 '"missing":{"y":1}' complete "$q" "$fixed"
run_case 0 '[]' audit "$q" '[{"reviewer":"b","paper":"x"},{"reviewer":"a","paper":"y"}]'
run_case 1 'demand mismatch' audit "$q" "$fixed"
run_case 2 'Invalid JSON' solve '{"reviewers":[],"reviewers":[],"papers":[]}'
run_case 2 'Invalid JSON' solve '{}'
run_case 2 'invalid fixed' complete "$q" '[{"reviewer":"b","paper":"y"}]'
run_case 0 'Exit 0' --help
run_case 0 'null' diagnose "$q"
run_case 1 '"papers":["x","y"],"demand":"2","supply":1,"shortfall":"1"' diagnose "$(cat examples/bottleneck.json)"
run_case 2 'invalid reviewer' diagnose '{"reviewers":[{"id":"a","capacity":-1}],"papers":[]}'
resume=$(cat examples/resume.json)
locked='[{"reviewer":"a","paper":"x"},{"reviewer":"a","paper":"y"}]'
run_case 0 '"reviewer":"b","paper":"z"' rebalance "$resume" "$locked"
plan=$(moon run cmd/main -- rebalance "$resume" "$locked")
run_case 0 '[]' audit "$resume" "$plan"
run_case 1 'demand mismatch' audit "$q" '{"assignments":[],"missing":{}}'
run_case 2 'Invalid JSON' rebalance "$resume" "$plan"
run_case 1 '"missing":{"y":1}' rebalance "$q" "$fixed"
run_case 1 '"papers":["y"],"demand":"1","supply":0' diagnose "$q" "$fixed"
run_case 2 'invalid fixed' diagnose "$q" '[{"reviewer":"b","paper":"y"}]'
run_case 0 'null' diagnose "$resume" "$locked"
echo "20 CLI checks passed"
