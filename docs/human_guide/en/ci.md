[README](README.md) | English | [Português](../pt-BR/ci.md)

# CI

`.github/workflows/ci.yml` is the validation gate. It has three independent jobs:

| Job | What it runs |
| --- | --- |
| `Lint` | Installs ShellCheck and shfmt 3.14.1, then `make lint` |
| `Test` | Installs bats, then `make test` |
| `Docs` | Runs `make docs` |

The workflow has no artifacts, no cache, no `services:` and no secrets.

GitHub Actions is the authoritative gate. `act` is the local mirror used before a push: it replays the same workflow file, not a copy of it.

## Quick start

With Docker and `act` installed:

```sh
make ci-local
```

The script checks the prerequisites, pulls the runner image once, runs all three jobs and removes the containers and volumes that act leaves behind.

## Dependencies

Measured on 2026-12-07 (Arch Linux, act 0.2.99):

| Component | Size | Needed by | Installed by |
| --- | --- | --- | --- |
| `act` 0.2.99 | 22 MB | `make ci-local` | Developer |
| Docker Engine 29.10.1 | not measured | `make ci-local` | Developer |
| `catthehacker/ubuntu:act-latest` | 2.32 GB on disk | the job container | Pulled on first run |
| `act-toolcache` | grows with the actions used | the replay | act |

The runner image has the tools the workflow needs; the host needs only Docker and `act`.

`act` is not a substitute for GitHub Actions: it replays the workflow in a container and approximates the hosted runner.

## Installing the prerequisites

Docker Engine from the distribution or from Docker's own repository, so the daemon is recent. The user must be able to talk to the daemon (member of the `docker` group, after a re-login).

`act` is a single binary. Install it through the package manager when available, or through the official script:

```sh
curl --proto '=https' --tlsv1.2 -sSf https://raw.githubusercontent.com/nektos/act/master/install.sh | sudo bash
```

Alternatives: `brew install act`, the `gh-act` GitHub CLI extension, the COPR repository on Fedora, the AUR on Arch, or the release tarball from GitHub.

Verify:

```sh
act --version
docker info
make lint
make test
make docs
make ci-local
```

## What the script does

`scripts/ci-local.sh`:

1. Fails with exit 1 when `act` is not on `PATH`, when `docker info` fails, or when the workflow file is missing.
2. Pulls the runner image once when it is absent; never pulls when it is already present.
3. Runs `act push -W .github/workflows/ci.yml -P ubuntu-latest=<image> --pull=false --container-architecture linux/amd64`.
4. Propagates the exit code of `act` unchanged.
5. On exit, removes the containers and volumes whose name starts with `act-CI-`, keeping `act-toolcache`.
6. Takes no arguments; `ACT_IMAGE` is the only variable that changes the behavior.

Why each flag matters:

- `-W .github/workflows/ci.yml` — replays only the CI workflow; `release.yml` never runs.
- `-P ubuntu-latest=...` — the image has `sudo`, `curl` and `git`, which the workflow's install steps need.
- `--pull=false` — the image was already checked or pulled by the script.
- `--container-architecture linux/amd64` — keeps the run identical on an arm64 host.

## Storage and cleanup

The image takes 2.32 GB on disk; `act-toolcache` grows with the actions the workflow uses. Cleaning everything:

```sh
docker rm -f $(docker ps -aq --filter name=act-CI-)
docker volume rm $(docker volume ls -q --filter name=act-CI-)
docker volume rm act-toolcache
docker image rm catthehacker/ubuntu:act-latest
```

## Release workflow

`.github/workflows/release.yml` runs only on a `v*` tag and stays out of the replay (D71): it publishes with `GITHUB_TOKEN`, which a local run does not have.

The job runs in this order: it validates that the tag matches `VERSION`, requires a green CI run that covers the tagged commit — a run on the tagged commit itself, or a run on `main` whose commit descends from it — and only then publishes the notes with `gh release create`. A run still in progress is not proof: the job names the state and stays safe to re-run once that run completes.

Re-running is safe: if the release already exists with everything it should contain, the job finishes green without touching it; if it exists as a draft or without one of the files, the job fails naming what is missing. A published release is immutable — fixing it means a new version and a new tag.

Cutting the release is manual and has three acts: the `chore(release): vX.Y.Z` commit updating `VERSION`, a green CI on `main`, and an annotated tag published with `git push origin vX.Y.Z` (never `--follow-tags`). No tag is created without an explicit request.

## Differences from the hosted runner

- The image approximates `ubuntu-latest`; preinstalled tool versions can drift from GitHub's.
- act's Docker jobs run as `linux/amd64`; on an arm64 host that means emulation.
- The GitHub cache and `services:` are not reproduced.
- The tag `act-latest` floats; set `ACT_IMAGE` to a digest to reproduce a specific run.
- The first run also downloads the image; later runs reuse `act-toolcache`, but the workflow's own install steps still fetch their tools on every run.

## Evidence

Measured on 2026-12-07 in this repository (Arch Linux, x86_64, act 0.2.99, Docker 29.10.1, image `catthehacker/ubuntu:act-latest`, 2.32 GB on disk):

| Run | Command | Exit | Wall time | Jobs |
| --- | --- | --- | --- | --- |
| First (image pulled) | `make ci-local` | 0 | 27 s | `Lint`, `Test`, `Docs` all succeeded |
| Second (image and toolcache present) | `make ci-local` | 0 | 28 s | `Lint`, `Test`, `Docs` all succeeded |

Per job on the first run: `Docs` ~0.2 s, `Lint` ~12.5 s (mostly `apt-get` for ShellCheck and shfmt), `Test` ~26 s (mostly `apt-get` for bats, then `make test` with 59 tests).

After both runs, `docker ps -a --filter name=act-CI-` and `docker volume ls -q --filter name=act-CI-` were empty; `act-toolcache` remained.

The second run confirmed that the toolcache is reused but does not shorten the run measurably: the workflow installs its own tools every time, so the elapsed time is bounded by the install steps, not by the actions.

The run logs contain `sudo: unable to resolve host <hostname>: Name or service not known` in the `Lint` and `Test` jobs. The warning comes from the container's hostname resolution and does not affect the exit code: both jobs succeeded.
