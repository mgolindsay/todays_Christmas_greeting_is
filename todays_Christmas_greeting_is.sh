#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

# shellcheck source=christmas_greetings.sh
source "${SCRIPT_DIR}/christmas_greetings.sh"
# shellcheck source=insults.sh
source "${SCRIPT_DIR}/insults.sh"

read -r -p "What is your name? " name
name="${name:-stranger}"

greeting="${GREETINGS[RANDOM % ${#GREETINGS[@]}]}"
insult="${INSULTS[RANDOM % ${#INSULTS[@]}]}"

case $((RANDOM % 4)) in
  0)
    printf "%s, %s—even if you are %s.\n" "$greeting" "$name" "$insult"
    ;;
  1)
    printf "Honestly, %s, being %s is a bold look, yet still: %s!\n" "$name" "$insult" "$greeting"
    ;;
  2)
    printf "Santa checked the list twice for %s, sighed at %s, and muttered, '%s.'\n" "$name" "$insult" "$greeting"
    ;;
  3)
    printf "%s! Somebody tell %s to stop acting like %s long enough to pull a cracker.\n" "$greeting" "$name" "$insult"
    ;;
esac

exit 0
