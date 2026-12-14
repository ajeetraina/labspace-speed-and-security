#!/usr/bin/env bash
# lock-visibility-test.sh - what a lock can and cannot do.
#
# HONEST NOTE: this lab runs inside ONE microVM (one kernel). On a single
# kernel, flock works - so here, two writers that TAKE THE LOCK do not lose
# data. That is the point of the fix: coordination works when the coordinator
# is real.
#
# The failure the workshop describes - a lock held in sandbox A that sandbox B
# cannot see - needs TWO separate microVMs sharing one host mount. You cannot
# reproduce that from inside a single sandbox, because there is only one kernel
# here. To see locks fail across the boundary, run the two-sandbox version on
# real sbx (see the note at the end of this section).
set -u

FILE="${1:-MEMORY.md}"
LINES="${2:-200}"
LOCK="${FILE}.lock"
: > "$FILE"

echo "Two writers, each appending $LINES lines - but this time each one takes"
echo "an flock before its read-modify-write. A correct result is $((LINES * 2)) lines."
echo

writer() {
  local tag="$1" i content
  for ((i = 1; i <= LINES; i++)); do
    (
      flock 9                                     # serialize: one writer at a time
      content="$(cat "$FILE")"
      if [ -z "$content" ]; then
        printf '%s line %d\n' "$tag" "$i" > "$FILE"
      else
        printf '%s\n%s line %d\n' "$content" "$tag" "$i" > "$FILE"
      fi
    ) 9>"$LOCK"
  done
}

writer A &
writer B &
wait

survived="$(grep -c '^' "$FILE")"
echo "Done. Survived: $survived of $((LINES * 2)) lines."
echo
echo "Here the lock WORKED, because both writers share one kernel."
echo "Across two microVMs the lock in A is invisible to B, and both would write"
echo "as if alone - the silent loss you saw in race-test.sh, now with locks held."
