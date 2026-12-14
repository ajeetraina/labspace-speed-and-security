# Labspace: Speed and Security — Single-Writer

A real, runnable [Labspace](https://github.com/mathieu-benoit/labsbxes) lab, built
as a Docker [Sandbox Kit](https://github.com/docker/sandbox-kit-spec) (v3 mixin).
Instructions on the left, VS Code on the right, a real shell in between — the
commands actually execute in the sandbox.

This is the `single-writer` lab from the
[SimSpace workshop](https://github.com/ajeetraina/simspace-speed-and-security),
turned from a **simulated** terminal into one that **really runs**: the
lost-update race genuinely loses data, and the single-writer fix genuinely
prevents it.

## What's real, and what isn't

A Labspace sandbox is **one** microVM with its own Docker engine. So:

- ✅ **The lost-update race is real** — two uncoordinated writers, real file, real
  loss (`race-test.sh`).
- ✅ **The fix is real** — one writer, nothing lost (`race-control.sh`).
- ⚠️ **Locks failing *across* microVMs can't be shown here** — that needs two
  separate sandboxes sharing a mount. On one kernel the lock works
  (`lock-visibility-test.sh`), and the lab says so plainly, pointing at
  [ffroliva/sbx-team-kit](https://github.com/ffroliva/sbx-team-kit) for the
  measured two-sandbox result.

## Run it

You need the [`sbx` CLI](https://docs.docker.com/ai/sandboxes/) (`sbx login`) and
the `ghcr.io/mathieu-benoit/` namespace allowed once:

```bash
sbx settings set kit.allowedSources '["docker.io/","dhi.io/","ghcr.io/mathieu-benoit/"]'
```

Then, from the repo root, one command builds, composes and boots the lab — the
agent, kits and ports are declared in [`sbxenv.yaml`](sbxenv.yaml):

```bash
sbx env run
```

It prints a plan of what it will provision (the two kits, the two ports) and
asks once for approval; approve it, or add `-f` to skip the prompt. Then open the
interface at **http://localhost:3030**. Tear it down with `sbx env rm -f`.

`sbxenv.yaml` references this repo's content kit by `${{ env.fileDir }}`, so the
kit is named after the repo directory — a plain `--kit ./` is rejected by sbx
(`invalid name "."`).

<details>
<summary>Equivalent without the env file (the long form)</summary>

Run from a dedicated, empty folder and pass this repo to `--kit` by an
**absolute path** (same naming rule as above):

```bash
mkdir -p ~/sw-run && cd ~/sw-run
sbx run shell \
  --kit ghcr.io/mathieu-benoit/labsbxes/labspace:0.1.16 \
  --kit /absolute/path/to/labspace-speed-and-security \
  -p 8085:8085 -p 3030:3030 --name single-writer
```
</details>

> Building the content kit is a tiny `FROM scratch` image, but it
> still runs through `docker buildx`, so it needs a running host Docker engine
> (Docker Desktop or Rancher Desktop). The Labspace runtime itself is pulled
> prebuilt from GHCR. Once the content kit is published to GHCR (below) and
> referenced by its registry ref in `sbxenv.yaml`, nothing builds locally and no
> host Docker is required to run it.

## Layout

```
sbxenv.yaml               declarative environment: agent + kits + ports (sbx env run)
single-writer.yaml        content-kit descriptor (mixin: requires labspace, provides labspace-content)
single-writer.dockerfile  FROM scratch; copies the two folders into the kit
labspace/                 the instructions
  labspace.yaml           title + ordered sections
  00-the-claim.md … 03-the-single-writer-fix.md
project/                  what the editor opens
  README.md
  MEMORY.md               the contested file
  tests/*.sh              the three scripts the lab runs
```

## Publish (optional)

Build and push the content kit to GHCR with a `docker-container` buildx builder,
as in the [spec README](https://github.com/docker/sandbox-kit-spec#building-a-kit):

```bash
docker buildx create --name kit-builder --driver docker-container --bootstrap
docker buildx build --builder kit-builder . \
  -f single-writer.dockerfile \
  -t ghcr.io/ajeetraina/labspace-speed-and-security/single-writer:0.0.1 --push
```
