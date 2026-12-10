# Usage

## Command overview

| Command | Purpose |
| --- | --- |
| `init` | Write the CLI configuration |
| `install` | Install the pack into a repository |
| `update` | Move an installation to another version |
| `check` | Compare installed files with the lock |
| `diff` | Show the difference against the installed version |
| `promote` | Copy local changes back into the pack |
| `status` | List installed repositories and their state |

Run `aii --help` for the short form.

## init

```sh
aii init [--pack-path P] [--roots R]...
```

Writes `${XDG_CONFIG_HOME:-$HOME/.config}/aii/config` with `pack_path` and one `roots` line per root. The command is idempotent: repeated roots are removed and the file is rewritten.

## install

```sh
aii install <repo> [--version vX] [--module L]... [--adopt] [--force]
```

Installs the managed set, writes the lock, and ensures the blocks.

- Without a lock: performs a fresh install.
- Same version as the lock, with no `--module` and no `--force`: changes nothing and re-ensures the blocks.
- Same version with `--module`: adds the requested modules, like `update`.
- Same version with `--force`: restores every managed file from the tag, writes `<file>.bak` for each file it overwrites, and recreates missing files. This is the restore path.
- Different version: behaves like `update`.
- `.ai-instructions/` exists without a lock: exits 3 and changes nothing. `--adopt` writes the lock from the tag manifest, copies only missing files, never overwrites, and prints the files that differ as `modified: <path>`.

## update

```sh
aii update <repo> [--version vX] [--module L]... [--force]
```

Moves the installation to `--version` (default: latest local tag). If a managed file differs from the lock, it prints `conflict: <path>` for each one, changes nothing, and exits 3. With `--force`, it writes `<file>.bak` before overwriting. Files present in the old lock but absent from the target are removed only if unmodified. Modules are additive.

## check

```sh
aii check [repo] [--ignore PATH]...
```

Prints `ok`, `modified: <path>`, or `missing: <path>`. Exits 0 when intact and 1 on divergence. `--ignore` suppresses a path in that run only; the next `check` reports it again. Prints `outdated: vA -> vB` when a newer local tag exists, without changing the exit code. Exits 4 when the configuration or the lock is missing.

## diff

```sh
aii diff [PATH] [repo]
```

Prints a unified diff between the tag content and the local file. Without `PATH`, it diffs every modified managed file. Exits 0 when the content is identical, 1 when it differs, and 4 on an invalid environment.

## promote

```sh
aii promote [PATH]... [repo] [--branch B] [--include-new]
```

Copies modified managed files into the local pack clone, creates a branch, and commits only those paths.

- Branch: `docs/promote-<repo-basename>-<UTC YYYYmmdd-HHMMSS>`, or `--branch B`.
- Commit: `docs: promote changes from <repo-basename>`.
- Requires a clean pack; a dirty working tree exits 3.
- Never touches `main` and never pushes.
- On success the pack clone stays on the new branch; review and merge it there.
- New files require `--include-new` and must live under `core/` or `modules/`.
- With nothing modified, prints `Nothing to promote.` and exits 0.

## status

```sh
aii status [--root R]... [--ignore PATH]...
```

Scans the configured roots (or the `--root` values) for `.ai-instructions.lock` files up to four levels deep, skipping `.git`. Prints one line per repository:

```text
/home/you/Projects/my-service  v1.0.0  ok
```

State is `ok`, `modified`, `missing`, or `outdated`. Exits 0 when every repository is `ok`, otherwise 1.

## Exit codes

| Code | Meaning |
| --- | --- |
| 0 | Success |
| 1 | Divergence |
| 2 | Usage error |
| 3 | Conflict or aborted operation |
| 4 | Invalid environment |
| 5 | Integrity or network failure |

## Resolving divergence

`check` reports a managed file that no longer matches the lock. There are three explicit decisions:

1. Restore from the pack:

   ```sh
   aii install <repo> --force
   ```

   On the same version this restores every managed file and writes `.bak` for the ones it overwrites. To restore while also changing version, use `aii update <repo> --version vX --force`.

2. Promote the local change to the pack:

   ```sh
   aii diff <path> <repo>
   aii promote <path> <repo>
   ```

   Review the branch in the pack and merge it through the normal branch and release process.

3. Ignore the divergence for one run:

   ```sh
   aii check <repo> --ignore <path>
   ```

   The next `check` reports the file again. Ignoring does not change the lock.

## Modules

A module adds rules for one stack. Only modules recorded in `.ai-instructions.lock` apply.

```sh
aii install <repo> --version v1.0.0 --module java
```

This installs `modules/java/INSTRUCTIONS.md` and lists `java` in the managed block. Without `--module`, no module is installed. Adding a module later is an additive `update`.

`--lang` was removed in 3.0.0; use `--module` instead. A repository installed by an earlier version migrates on the first `aii update`, without reinstalling; a locally modified legacy file blocks the update and asks for `--force` or a restore.

## Typical workflow

```sh
aii status
aii check ~/Projects/my-service
aii diff ~/Projects/my-service
```

Then pick one:

```sh
aii install ~/Projects/my-service --force
```

```sh
aii promote ~/Projects/my-service
```

To move to a new release:

```sh
aii update ~/Projects/my-service --version v1.1.0
aii check ~/Projects/my-service
```
