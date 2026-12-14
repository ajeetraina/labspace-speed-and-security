# Single-Writer — lab workspace

This folder is what the editor opens. The instructions on the left drive these
files for real — the commands actually run in this sandbox.

```
tests/
  race-test.sh            two writers, no coordination → the lost-update race
  lock-visibility-test.sh two writers that take an flock → serialized on one kernel
  race-control.sh         one writer owns the file → nothing lost
MEMORY.md                 the shared file the writers fight over (recreated each run)
```

The arc: reproduce real data loss (Section 1) → see a lock work on one kernel and
learn why it wouldn't across two microVMs (Section 2) → fix it with one writer
(Section 3).
