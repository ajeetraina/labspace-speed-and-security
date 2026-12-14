#!/usr/bin/env bash
# race-test.sh - two writers, no coordination: the classic lost-update race.
#
# Each writer appends LINES lines to the SAME file using a non-atomic
# read-modify-write (read the whole file, add a line, write it back) - exactly
# what a coding agent does to its MEMORY.md. Two writers doing this at once
# read the same content and both write their version back, so one clobbers the
# other. This races on ONE kernel already - you do not need two microVMs to
# lose data this way; you only need two uncoordinated writers.
set -u

FILE="${1:-MEMORY.md}"
LINES="${2:-200}"
: > "$FILE"

writer() {
  local tag="$1" i content
  for ((i = 1; i <= LINES; i++)); do
    content="$(cat "$FILE")"                       # read
    sleep 0.004                                     # the agent "thinks" - this is
                                                    # processing time every real
                                                    # read-modify-write has, and it
                                                    # is what makes the race bite
    if [ -z "$content" ]; then
      printf '%s line %d\n' "$tag" "$i" > "$FILE"   # modify + write (non-atomic)
    else
      printf '%s\n%s line %d\n' "$content" "$tag" "$i" > "$FILE"
    fi
  done
}

echo "Two writers (A and B), each appending $LINES lines to $FILE, at the same time."
echo "A correct result is $((LINES * 2)) lines."
echo

writer A &
writer B &
wait

survived="$(grep -c '^' "$FILE")"
echo "Done. Survived: $survived of $((LINES * 2)) lines."
echo "Count it yourself with:  wc -l $FILE"
