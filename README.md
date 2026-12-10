English | [Português](docs/human_guide/pt-BR/README.md)

# AI Instructions

> A versioned pack of instructions for AI coding agents. It installs the same rules into every repository you work on, records the installed version and a SHA-256 hash per file, and reports when a local copy has drifted.
>
> Instead of copying Markdown by hand, you install, verify, and update with one CLI.

## Installation

Prerequisites: Linux and the runtime utilities provided by the operating system on `PATH`: `sh`, `git`, `sha256sum`, `diff`, `awk`, `sed`, `head`, `paste`, `tr`, `mktemp`, `cat`, `rm`, `rmdir`, `mkdir`, `cp`, and `mv`. `bats`, `shellcheck`, and `shfmt` are needed only to run this pack's own tests and lint; Docker and `act` are optional, only for `make ci-local`. The full list, with licenses and scopes, is in [docs/dependencies.md](docs/dependencies.md).

Latest release: [github.com/georgejrdev/ai-instructions/releases/latest](https://github.com/georgejrdev/ai-instructions/releases/latest).

```sh
git clone https://github.com/georgejrdev/ai-instructions.git ~/Projects/ai-instructions
mkdir -p ~/.local/bin
ln -s ~/Projects/ai-instructions/bin/aii ~/.local/bin/aii
aii init --pack-path ~/Projects/ai-instructions --roots ~/Projects
```

`aii init` writes `~/.config/aii/config` (or `$XDG_CONFIG_HOME/aii/config`) with the pack path and the roots scanned by `aii status`. The pack path must be a git repository.

Install the pack into a repository:

```sh
aii install ~/Projects/my-service --version v2.0.0 --module java
aii check ~/Projects/my-service
```

`install` copies the managed set into `.ai-instructions/`, writes `.ai-instructions.lock`, and adds a managed block to `AGENTS.md`, `CLAUDE.md`, and `.cursorrules`. `check` prints `ok` and exits 0 when every hash matches. The pack does not install into itself: this clone is the source, not a consumer.

Longer instructions, including updating a repository: [Installation](docs/human_guide/en/installation.md) and [Usage](docs/human_guide/en/usage.md).

## Stack

- Linux only.
- Runtime utilities, provided by the operating system (POSIX, coreutils, util-linux): `sh`, `git`, `sha256sum`, `diff`, `awk`, `sed`, `head`, `paste`, `tr`, `mktemp`, `cat`, `rm`, `rmdir`, `mkdir`, `cp`, and `mv`. The CLI also uses `basename`, `cmp`, `date`, `dirname`, `find`, `grep`, `readlink`, `sort`, `tail`, and `wc` from the same packages.
- Build and test tools: `make`, `bats`, `shellcheck`, and `shfmt`, used by `make test`, `make lint`, and `make deps-check`.
- Optional: Docker and `act`, used only by `make ci-local`.

## Contributing

### Prerequisites

- Linux, `git`, and a POSIX `sh`.
- `make`, `bats`, `shellcheck`, and `shfmt` to run the tests, the lint, and the dependency check.
- Docker and `act` are optional, only for `make ci-local`.
- Read [core/README.md](core/README.md) first.

### Project rules

- Tests: run `make test` before proposing a change; an existing test is edited only with explicit approval.
- Bilingual documentation: English is the source and `pt-BR` mirrors it with the same heading order; `make docs` checks parity and relative links.
- CI/CD: `.github/workflows/ci.yml` validates and `release.yml` publishes on a tag; replay the workflow locally with `make ci-local`.
- Full rules: [core/README.md](core/README.md).

## Documentation

- [Full guide](docs/human_guide/en/README.md)
- [Installation](docs/human_guide/en/installation.md)
- [Usage](docs/human_guide/en/usage.md)
- [CI](docs/human_guide/en/ci.md)
- [Dependency inventory](docs/dependencies.md)
- [AI instructions](core/README.md)
