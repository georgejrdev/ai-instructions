English | [Português](docs/human_guide/pt-BR/README.md)

# AI Instructions

A versioned pack of instructions for AI coding agents. It installs the same rules into every repository you work on, records the installed version and a SHA-256 hash per file, and reports when a local copy has drifted. Instead of copying Markdown by hand, you install, verify, and update with one CLI.

## Stack

- Linux only.
- POSIX `sh`; no runtime beyond `git`, `sha256sum`, and `diff`.
- `bats`, `shellcheck`, and `shfmt` are development dependencies, used by `make test` and `make lint`.
- Docker and `act` are optional development dependencies, used only by `make ci-local`.

## Set up a new machine

The CLI is never vendored into consumer repositories. Clone this pack once per machine, link `bin/aii` into `PATH`, and each consumer repository receives its own copy of the data in `.ai-instructions/`.

1. Clone the pack:

   ```sh
   git clone https://github.com/georgejrdev/ai-instructions.git ~/Projects/ai-instructions
   ```

2. Link the CLI into a directory already on `PATH` (`~/.local/bin` here):

   ```sh
   mkdir -p ~/.local/bin
   ln -s ~/Projects/ai-instructions/bin/aii ~/.local/bin/aii
   ```

3. Point the CLI at the clone and at the directories it should scan:

   ```sh
   aii init --pack-path ~/Projects/ai-instructions --roots ~/Projects
   ```

4. Confirm it runs:

   ```sh
   aii --help
   ```

`aii init` writes `~/.config/aii/config` (or `$XDG_CONFIG_HOME/aii/config`) with the pack path and the roots scanned by `aii status`. The pack path must be a git repository.

`~/.local/bin/aii` is a symlink, not a copy: the CLI you run is always the working tree of the clone, and it has no auto-update. To pick up new versions, pull in the clone:

```sh
git -C ~/Projects/ai-instructions pull --tags
```

## Install into a repository

```sh
aii install ~/Projects/my-service --version v1.0.0 --lang java
aii check ~/Projects/my-service
```

`install` copies the managed set into `.ai-instructions/`, writes `.ai-instructions.lock`, and adds a managed block to `AGENTS.md`, `CLAUDE.md`, and `.cursorrules`. `check` prints `ok` and exits 0 when every hash matches.

The pack does not install into itself: this clone is the source, not a consumer.

## Update a repository

```sh
git -C ~/Projects/ai-instructions pull --tags   # fetch new versions
aii status                                      # list consumers and their versions
aii update ~/Projects/my-service                # or --version v1.1.0
aii check ~/Projects/my-service
```

`update` aborts with exit 3 and changes nothing when a managed file was edited locally. Run `aii diff` to inspect it, then restore it with `install --force`, promote the edit back to the pack with `aii promote`, or skip it for one run with `--ignore`. The CLI never uses the network and never pushes.

## For AI agents

The instructions live in [core/README.md](core/README.md). Read it first, then the documents it links. Installed copies point to `.ai-instructions/core/README.md`.

## Documentation

- [Full guide](docs/human_guide/en/README.md)
- [Installation](docs/human_guide/en/installation.md)
- [Usage](docs/human_guide/en/usage.md)
- [CI](docs/human_guide/en/ci.md)
