#!/usr/bin/env bash
set -uo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${SCRIPT_DIR}/todays_Christmas_greeting_is.sh"

passed=0
failed=0

pass() {
  printf "PASS: %s\n" "$1"
  passed=$((passed + 1))
}

fail() {
  printf "FAIL: %s (%s)\n" "$1" "$2"
  failed=$((failed + 1))
}

contains_any() {
  local haystack="$1"
  shift
  local item
  for item in "$@"; do
    if [[ "$haystack" == *"$item"* ]]; then
      return 0
    fi
  done
  return 1
}

# shellcheck source=christmas_greetings.sh
source "${SCRIPT_DIR}/christmas_greetings.sh"
# shellcheck source=insults.sh
source "${SCRIPT_DIR}/insults.sh"

# 1. Both data arrays contain at least 100 entries
if (( ${#GREETINGS[@]} >= 100 )); then
  pass "GREETINGS has ${#GREETINGS[@]} entries (>= 100)"
else
  fail "GREETINGS count" "expected >= 100, got ${#GREETINGS[@]}"
fi

if (( ${#INSULTS[@]} >= 100 )); then
  pass "INSULTS has ${#INSULTS[@]} entries (>= 100)"
else
  fail "INSULTS count" "expected >= 100, got ${#INSULTS[@]}"
fi

# 2. Entries in each array are unique
unique_greetings="$(printf "%s\n" "${GREETINGS[@]}" | sort -u | wc -l | tr -d ' ')"
if (( unique_greetings == ${#GREETINGS[@]} )); then
  pass "GREETINGS entries are all unique"
else
  fail "GREETINGS uniqueness" "found $unique_greetings unique of ${#GREETINGS[@]}"
fi

unique_insults="$(printf "%s\n" "${INSULTS[@]}" | sort -u | wc -l | tr -d ' ')"
if (( unique_insults == ${#INSULTS[@]} )); then
  pass "INSULTS entries are all unique"
else
  fail "INSULTS uniqueness" "found $unique_insults unique of ${#INSULTS[@]}"
fi

# 3. Normal run exits 0 and includes the name, one greeting, and one insult
output="$(printf "Siobhan\n" | bash "$TARGET" 2>&1)"
status=$?
if (( status == 0 )) \
  && [[ "$output" == *"Siobhan"* ]] \
  && contains_any "$output" "${GREETINGS[@]}" \
  && contains_any "$output" "${INSULTS[@]}"; then
  pass "normal run exits 0 and combines name, greeting, and insult"
else
  fail "normal run" "status=$status, output=$output"
fi

# 4. Empty input falls back to "stranger" and exits 0
blank_output="$(printf "\n" | bash "$TARGET" 2>&1)"
blank_status=$?
if (( blank_status == 0 )) && [[ "$blank_output" == *"stranger"* ]]; then
  pass "blank name falls back to 'stranger'"
else
  fail "blank name fallback" "status=$blank_status, output=$blank_output"
fi

# 5. Works when called from outside the script directory
outside_output="$(cd /tmp && printf "Callum\n" | bash "$TARGET" 2>&1)"
outside_status=$?
if (( outside_status == 0 )) && [[ "$outside_output" == *"Callum"* ]]; then
  pass "runs cleanly from /tmp"
else
  fail "outside working directory" "status=$outside_status, output=$outside_output"
fi

# 6. Repeated invocations produce varied output
unique_runs="$(
  for _ in $(seq 1 10); do
    printf "Alex\n" | bash "$TARGET"
  done | sort -u | wc -l | tr -d ' '
)"
if (( unique_runs > 1 )); then
  pass "10 runs produced $unique_runs distinct lines"
else
  fail "output variety" "expected > 1 distinct line across 10 runs"
fi

printf "\nSummary: %d passed, %d failed\n" "$passed" "$failed"
(( failed == 0 ))

