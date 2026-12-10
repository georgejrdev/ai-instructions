# Installation

## Requirements

- Linux.
- The runtime utilities provided by the operating system (POSIX, coreutils, util-linux) on `PATH`: `sh`, `git`, `sha256sum`, `diff`, `awk`, `sed`, `head`, `paste`, `tr`, `mktemp`, `cat`, `rm`, `rmdir`, `mkdir`, `cp`, and `mv`.
- A local clone of the pack. `diff` and `promote` read the installed version from that clone.
- `make`, `bats`, `shellcheck`, and `shfmt` only to develop the pack itself.
- The full list, with licenses and scopes, is in the [dependency inventory](../../dependencies.md).

## Bootstrap

Clone the pack and link the CLI into a directory already on `PATH`:

```sh
git clone <repository-url> ~/Projects/ai-instructions
ln -s ~/Projects/ai-instructions/bin/aii ~/.local/bin/aii
```

The CLI is not vendored into consumer repositories. There is one tool and many installed copies of its data.

## Configure the CLI

```sh
aii init --pack-path ~/Projects/ai-instructions --roots ~/Projects
```

`init` writes `${XDG_CONFIG_HOME:-$HOME/.config}/aii/config`:

```text
pack_path=/home/you/Projects/ai-instructions
roots=/home/you/Projects
```

- `--pack-path` defaults to the pack that contains the running `bin/aii`.
- `--roots` defaults to `$HOME/Projects` when it exists, otherwise `$HOME`.
- The pack path must be a git repository.
- Running `init` again rewrites the file with sorted, unique roots; it does not duplicate entries.

## Install into a repository

```sh
aii install ~/Projects/my-service --version v1.0.0 --module java
```

The target must be a git repository. `--version` defaults to the latest local tag. `--module` is additive and may be repeated.

`install` writes:

- `.ai-instructions/core/*.md` — the core documents, including `core/README.md`.
- `.ai-instructions/modules/<name>/INSTRUCTIONS.md` — one file per declared module.
- `.ai-instructions.lock` — version, source, modules, and one SHA-256 hash per managed file.
- A managed block in `AGENTS.md`, `CLAUDE.md`, and `.cursorrules`.

A file that does not exist is created. An existing file keeps everything outside the markers.

## Verify the installation

```sh
aii check ~/Projects/my-service
```

`check` prints `ok` and exits 0 when every hash matches. It prints `modified: <path>` or `missing: <path>` and exits 1 when a file diverged. When a newer local tag exists, it also prints `outdated: vA -> vB` without changing the exit code.

`check` never uses the network.

## Update the pack clone

The CLI has no auto-update and never uses the network. New versions arrive through git:

```sh
git -C ~/Projects/ai-instructions pull --tags
```

After that, `aii update <repo>` can move a consumer to the new tag.

## Update a repository

```sh
aii update ~/Projects/my-service --version v1.1.0
```

`update` aborts with exit 3 and changes nothing when a managed file differs from the lock. With `--force`, it copies each overwritten file to `<file>.bak` first. New content is staged and verified before any managed file is replaced, so a missing or unreadable pack file leaves the installation untouched; if the filesystem fails mid-swap, `aii check` reports the partial state.

## Migrating from 2.x

`--lang` was removed in 3.0.0; use `--module` instead. A repository installed by an earlier version migrates on the first `aii update`, without reinstalling: the legacy `languages/<module>/INSTRUCTIONS.md` is replaced by `modules/<module>/INSTRUCTIONS.md` and the lock is rewritten. A locally modified legacy file blocks the update with `conflict:`; run `aii update --force` to keep a `.bak`, or restore the file first.

## The lock file

`.ai-instructions.lock` is a line-oriented file, readable with `sh` and no `jq`:

```text
# ai-instructions lock v1
version=1.0.0
source=https://github.com/you/ai-instructions.git
installed_at=2026-11-28T12:00:00Z
module=java
9e0c4e571db69ac28f334cf2d3423304e3459437ab8ee4371db145adf32c3ba9  core/written-tests.md
```

Paths are relative to `.ai-instructions/` and sorted. `source` is the pack's `origin` URL when set, otherwise its local path.

## Managed blocks

The block is inserted between `<!-- ai-instructions:begin -->` and `<!-- ai-instructions:end -->`. Content outside the markers is never touched.

```markdown
<!-- ai-instructions:begin -->
## AI instructions

Follow the instructions in `.ai-instructions/core/README.md` and the documents it links to.

Precedence: explicit user instruction > `.ai-instructions/` > repository conventions > general practice.

Installed modules: java.

Verify with `aii check`.
<!-- ai-instructions:end -->
```

Without modules, the line reads `Installed modules: none.`

## Troubleshooting

- `configuration not found`: run `aii init`.
- `pack path not found` or `pack is not a git repository`: fix `pack_path` in the config.
- `no .ai-instructions.lock found`: the path is not a consumer repository, or the installation did not finish.
- `tag not found in pack`: run `git -C <pack> fetch --tags`.
- `directory .ai-instructions/ exists without a lock`: rerun with `--adopt` after reviewing the existing files.
- `conflict: <path>` during `update`: run `aii diff`, then choose restore, promote, or ignore. Use `--force` only after the `.bak` strategy is acceptable.
- The release workflow fails on the tag: the tag must be exactly `v` plus the content of `VERSION`.
