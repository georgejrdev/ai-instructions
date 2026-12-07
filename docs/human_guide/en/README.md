[README](../../../README.md) | English | [Português](../pt-BR/README.md)

# AI Instructions

> A versioned pack of instructions for AI coding agents. It installs the same rules into every repository you work on and reports when a local copy has drifted.
>
> The CLI installs, verifies, and updates the rules; this guide explains how to use it and what the pack contains.

## Installation

Prerequisites: Linux, a POSIX `sh`, and `git`, `sha256sum`, and `diff` on `PATH`. `bats`, `shellcheck`, and `shfmt` are needed only to develop the pack itself; Docker and `act` are optional, only for `make ci-local`.

```sh
git clone <repository-url> ~/Projects/ai-instructions
mkdir -p ~/.local/bin
ln -s ~/Projects/ai-instructions/bin/aii ~/.local/bin/aii
aii init --pack-path ~/Projects/ai-instructions --roots ~/Projects
aii install ~/Projects/my-service --version v2.0.0 --lang java
aii check ~/Projects/my-service
```

`aii init` writes `~/.config/aii/config` (or `$XDG_CONFIG_HOME/aii/config`) with the pack path and the roots scanned by `aii status`. `install` copies the managed set into `.ai-instructions/`, writes `.ai-instructions.lock`, and adds a managed block to `AGENTS.md`, `CLAUDE.md`, and `.cursorrules`. The pack does not install into itself: this clone is the source, not a consumer. Full steps: [Installation](installation.md).

## Stack

- Linux only.
- POSIX `sh`.
- Runtime dependencies: `git`, `sha256sum`, and `diff`.
- Development dependencies: `bats`, `shellcheck`, and `shfmt`.
- Optional: Docker and `act`, only for `make ci-local`.

## Contributing

### Prerequisites

- Linux, `git`, and a POSIX `sh`.
- `bats`, `shellcheck`, and `shfmt` to run the tests and the lint.
- Docker and `act` are optional, only for `make ci-local`.
- Read [core/README.md](../../../core/README.md) first.

### Project rules

- Tests: run `make test`; an existing test is edited only with explicit approval.
- Bilingual documentation: English is the source and `pt-BR` mirrors it with the same heading order; `make docs` checks parity and relative links.
- CI/CD: `ci.yml` validates and `release.yml` publishes on a tag; replay the workflow locally with `make ci-local`.
- Full rules: [core/README.md](../../../core/README.md).

## Documentation

- [Installation](installation.md)
- [Usage](usage.md)
- [CI](ci.md)
- [Root README](../../../README.md)

## What the pack contains

- [Commits and branches](../../../core/commits-and-branches.md) — commit format, branch naming, merge strategy, workflow, and pull requests.
- [Written tests](../../../core/written-tests.md) — test selection, coverage, design conventions, mocking, and definition of done.
- [CI/CD](../../../core/ci-cd.md) — GitHub Actions workflows, tag-based releases, permissions, and security.
- [Documentation](../../../core/documentation.md) — bilingual layout, language switcher, root README model, and translation parity.
- [Java module](../../../languages/java/INSTRUCTIONS.md) — groupId, build tool, and Java version.
