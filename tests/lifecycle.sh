#!/usr/bin/env bash
set -euo pipefail
program=$(realpath -- "${1:-src/octodinator}")
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
export OCTODINATOR_TEST_LOG="$work/hooks"
args=(--quiet "--lock-dir=$work/markers" '--init=echo init >> "$OCTODINATOR_TEST_LOG"'
      '--cleanup=echo cleanup >> "$OCTODINATOR_TEST_LOG"')
bash "$program" "${args[@]}" start first &
first=$!
bash "$program" "${args[@]}" start second &
second=$!
wait "$first"
wait "$second"
bash "$program" "${args[@]}" start first
bash "$program" "${args[@]}" stop missing
test "$(cat "$OCTODINATOR_TEST_LOG")" = init
bash "$program" "${args[@]}" stop first
test "$(cat "$OCTODINATOR_TEST_LOG")" = init
if bash "$program" "${args[@]}" --cleanup=false stop second; then exit 1; fi
test -f "$work/markers/second.lock"
bash "$program" "${args[@]}" stop second
bash "$program" "${args[@]}" stop second
printf 'init\ncleanup\n' | cmp - "$OCTODINATOR_TEST_LOG"
