[README](../../../README.md) | English | [Português](../pt-BR/README.md)

# AI Instructions

A versioned pack of instructions for AI coding agents. It installs the same rules into every repository you work on, records the installed version and a SHA-256 hash per file, and reports when a local copy has drifted. Instead of copying Markdown by hand, you install, verify, and update with one CLI.

## What the pack contains

- [Commits and branches](../../../core/commits-and-branches.md) — commit format, branch naming, merge strategy, workflow, and pull requests.
- [Written tests](../../../core/written-tests.md) — test selection, coverage, design conventions, mocking, and definition of done.
- [CI/CD](../../../core/ci-cd.md) — GitHub Actions workflows, tag-based releases, permissions, and security.
- [Documentation](../../../core/documentation.md) — bilingual layout, language switcher, and translation parity.
- [Java module](../../../languages/java/INSTRUCTIONS.md) — groupId, build tool, and Java version.

## Requirements

- Linux and a POSIX `sh`.
- `git`, `sha256sum`, and `diff` on `PATH`.
- `bats`, `shellcheck`, and `shfmt` only to run the pack's own tests and lint.

## Install

```sh
git clone <repository-url> ~/Projects/ai-instructions
ln -s ~/Projects/ai-instructions/bin/aii ~/.local/bin/aii
aii init --pack-path ~/Projects/ai-instructions --roots ~/Projects
```

`aii init` writes `~/.config/aii/config` (or `$XDG_CONFIG_HOME/aii/config`) with the pack path and the roots scanned by `aii status`.

## Quickstart

```sh
aii install ~/Projects/my-service --version v1.0.0 --lang java
aii check ~/Projects/my-service
```

`install` copies the managed set into `.ai-instructions/`, writes `.ai-instructions.lock`, and adds a managed block to `AGENTS.md`, `CLAUDE.md`, and `.cursorrules`.

## For AI agents

The instructions live in [core/README.md](../../../core/README.md). Read it first, then the documents it links. Installed copies point to `.ai-instructions/core/README.md`.

## Documentation

- [Installation](installation.md)
- [Usage](usage.md)
- [CI](ci.md)
- [Root README](../../../README.md)
