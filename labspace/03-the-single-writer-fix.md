# The Single-Writer Fix

If no agent can rely on seeing another's locks, stop asking them to share a
writer. Let **one** writer own the data, and let everyone else read. Run the same
400 lines of work that way:

```bash
bash tests/race-control.sh
```

```bash
wc -l MEMORY.md
```

**400 of 400. Integrity OK — zero lost, every run.** Same file, same work; the
only thing that changed is that there is one writer instead of two. A single
writer never races itself.

```bash
cat MEMORY.md
```

Clean, in order, complete. And it scales up exactly as you'd hope:

- **A shared cache?** Fill it once with one writer, then mount it read-only for
  the rest.
- **Shared agent memory?** Serve it through **one broker** that hands out
  *fencing tokens*, so a stale writer can't clobber a fresh one — the same shape
  as how `sbx` injects credentials from outside the box. That design, with
  conformance tests, is in
  [ffroliva/sbx-team-kit](https://github.com/ffroliva/sbx-team-kit)'s
  `docs/single-writer-design.md`.

> [!IMPORTANT]
> The boundary comes from the **platform**, never from an agent promising to
> behave. Shared state is no different: the coordination has to be enforced, not
> requested. One writer, everyone else read-only, a broker for the rest.

## What you proved

| You ran | You saw | Because |
|---|---|---|
| `race-test.sh` | most of 400 lines lost, silently | two writers, non-atomic read-modify-write |
| `lock-visibility-test.sh` | 400/400 — the lock held | one kernel: both writers see the same lock |
| `race-control.sh` | 400/400, nothing lost | one writer never races itself |

You proved the **lost-update race and the fix for real**, here, on one kernel.
The one claim this single sandbox can't demonstrate — a lock failing *across*
two microVMs — is the one to run on real `sbx` with two sandboxes. A lab can show
you the shape honestly; it shouldn't pretend to be a measurement it isn't.
