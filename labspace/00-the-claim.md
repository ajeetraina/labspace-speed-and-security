# The Claim

A team of agents is several sandboxes over **one shared workspace**. That shared
mount is the whole point — it's how a developer agent's work reaches a reviewer
agent. This lab is about the moment it turns on you: two writers touching the
**same file at the same time**.

> Share the box. Don't share the writes. The same isolation that makes each
> sandbox safe — its own kernel — is exactly what makes shared state unsafe.

You are going to reproduce the failure **for real**, see why a lock can't save
you across a kernel boundary, then fix it with the single-writer rule. Three
scripts are already in your project, open in the editor on the right. List them:

```bash
ls tests
```

> [!IMPORTANT]
> **What is real here, and what isn't.** Unlike a simulator, the commands in
> this lab actually run — in this sandbox, on a real kernel, against a real
> file. The **lost-update race you're about to cause is genuine**: those writes
> really vanish.
>
> One thing can't be real inside a single sandbox: the workshop's headline
> result that a *lock* fails across microVMs. That needs **two** separate
> microVMs sharing one mount, and you're in one. So in Section 2 you'll see a
> lock *work* here (one kernel), and we'll be straight about why it wouldn't
> across two. To measure the cross-VM case, run the two-sandbox version on real
> `sbx` — see the note there.

First, confirm your shell is a real one:

```bash
uname -sr && echo "writers will race on: $(pwd)/MEMORY.md"
```
