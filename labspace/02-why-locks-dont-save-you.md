# Why Locks Don't Save You

Your instinct is right: this is what locks are *for*. `flock`, POSIX `fcntl`
locks, a database's `postmaster.pid` — each one exists to make sure only one
writer touches the data at a time. So take the lock and run the same race:

```bash
bash tests/lock-visibility-test.sh
```

```bash
wc -l MEMORY.md
```

**400 of 400.** Here the lock worked — because both writers share **one kernel**.
`flock` is kernel state, and with one kernel both writers see the same lock, so
they take turns. Coordination works when the coordinator is real.

> [!IMPORTANT]
> **Locks are per-kernel.** Now picture the workshop's real setup: two *separate*
> microVMs sharing one `host-mount@1`. A microVM is a real kernel boundary —
> that's exactly the isolation that makes a sandbox trustworthy. But a lock lives
> in a kernel, and there are now **two** kernels, so neither sandbox can see the
> other's lock. Each one believes it holds the only lock — and writes as if
> alone. You'd be back to the silent loss from Section 1, now *with locks held*.

You can't reproduce that from inside this single sandbox — there's only one
kernel here, which is why the lock above succeeded. To see it fail across the
boundary, run two real sandboxes over one mount:

```bash no-run-button
# On a host with sbx (not inside this sandbox):
#   sbx run shell --name writer-a <shared-dir>
#   sbx run shell --name writer-b <shared-dir>
# then run the locked writer in each at once - the lock in A is invisible to B.
```

The measured cross-VM numbers (flock and fcntl granting B a lock A holds, a
second Postgres starting on top of the first) are recorded against real `sbx` in
[ffroliva/sbx-team-kit](https://github.com/ffroliva/sbx-team-kit)'s `FINDINGS.md`.

The boundary that protects you is the boundary that blinds you. So the fix can't
come from the agents being careful — it has to come from the design.
