# Watch the Writes Vanish

The setup is deliberately the most ordinary thing two agents could do: each one
appends notes to a shared `MEMORY.md`. Read the file, add a line, write it back —
the read-modify-write every coding agent does to its own memory.

Two writers, one file, both writing at once. Each appends **200** lines, so a
correct result is **400** lines. Run it:

```bash
bash tests/race-test.sh
```

Now count what actually survived:

```bash
wc -l MEMORY.md
```

Far fewer than 400. Run it a few more times and watch the number stay low **and
jump around** — often near 200 (one writer clobbered the other wholesale),
sometimes single digits (both shredded):

```bash
for run in 1 2 3; do bash tests/race-test.sh >/dev/null; echo "run $run: $(wc -l < MEMORY.md) of 400"; done
```

Look at what's left — it isn't even a clean half, it's shredded:

```bash
cat MEMORY.md
```

> [!IMPORTANT]
> This is the part that should bother you: **every write returned success.** No
> error, no warning. The data simply isn't there. Silent loss is worse than a
> crash — a crash you'd notice.

Each writer did a read, then (after a moment of "thinking") a write. Because both
read the same version before either wrote, the second write erased the first.
That is the lost-update race, and it needs no exotic conditions — just two
uncoordinated writers.

So why doesn't the operating system stop this? Files have locks precisely to
prevent it. Next section: probe the locks.
