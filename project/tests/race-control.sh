#!/usr/bin/env bash
# race-control.sh - the single-writer fix: one writer owns the file.
#
# Same total amount of work as race-test.sh (2 x LINES lines), but a SINGLE
# writer does all of it. A single writer never races itself, so nothing is
# lost - every time. Same mount, same file, same work; the only thing that
# changed is that there is one writer instead of two.
set -u

FILE="${1:-MEMORY.md}"
LINES="${2:-200}"
TOTAL=$((LINES * 2))
: > "$FILE"

echo "One writer, appending $TOTAL lines to $FILE."
echo

for ((i = 1; i <= TOTAL; i++)); do
  printf 'writer line %d\n' "$i" >> "$FILE"   # atomic append, one writer
done

survived="$(grep -c '^' "$FILE")"
echo "Done. Survived: $survived of $TOTAL lines."
if [ "$survived" -eq "$TOTAL" ]; then
  echo "Integrity OK - zero lost."
fi
echo "Count it yourself with:  wc -l $FILE"
