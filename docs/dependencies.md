# Dependency inventory

Direct dependencies of the `ai-instructions` pack. There is one row per direct
dependency, ordered by class and then by name. The canonical version lives in
the native declaration named by `Declared in`; this file never repeats a
version. `Approved: pre-existing` records the initial audit. The rule is owned
by [core/dependencies.md](../core/dependencies.md).

| Name | Class | Scope | Declared in | Purpose | License | Network | Approved |
| --- | --- | --- | --- | --- | --- | --- | --- |
| bats | 2. Language, runtime and build tool | test, dev | tools.txt:bats | Runs the shell test suite. | MIT | install | pre-existing |
| make | 2. Language, runtime and build tool | build, test, ci, dev | tools.txt:make | Runs the test, lint, docs and dependency-check targets. | GPL-3.0-or-later | install | pre-existing |
| shellcheck | 2. Language, runtime and build tool | build, dev | tools.txt:shellcheck | Lints the shell scripts. | GPL-3.0-or-later | install | pre-existing |
| shfmt | 2. Language, runtime and build tool | build, dev | tools.txt:shfmt | Checks shell formatting. | BSD-3-Clause | install | pre-existing |
| act | 3. System command | dev | scripts/ci-local.sh:act | Runs the CI workflow locally from a checkout. | MIT | install | pre-existing |
| apt-get | 3. System command | build, ci | scripts/install-tools.sh:apt-get | Installs missing tools from the OS package manager. | n/a (OS-provided) | install | pre-existing |
| awk | 3. System command | runtime, dev | README.md:Runtime utilities | Parses and compares versions and command positions. | n/a (OS-provided) | none | pre-existing |
| basename | 3. System command | runtime | README.md:Runtime utilities | Derives a repository name for the promote branch. | n/a (OS-provided) | none | pre-existing |
| cat | 3. System command | runtime | README.md:Runtime utilities | Writes generated files and managed blocks. | n/a (OS-provided) | none | pre-existing |
| cmp | 3. System command | runtime | README.md:Runtime utilities | Compares module lists during update. | n/a (OS-provided) | none | pre-existing |
| cp | 3. System command | runtime | README.md:Runtime utilities | Copies local files into the pack during promote. | n/a (OS-provided) | none | pre-existing |
| curl | 3. System command | build, ci | scripts/install-tools.sh:curl | Downloads pinned tools from their release URL. | n/a (OS-provided) | install | pre-existing |
| date | 3. System command | runtime | README.md:Runtime utilities | Stamps lock timestamps and promote branch names. | n/a (OS-provided) | none | pre-existing |
| diff | 3. System command | runtime | README.md:Runtime utilities | Shows the local file against the installed base. | n/a (OS-provided) | none | pre-existing |
| dirname | 3. System command | runtime, build | README.md:Runtime utilities | Builds paths relative to the running script. | n/a (OS-provided) | none | pre-existing |
| find | 3. System command | runtime | README.md:Runtime utilities | Locates installed copies under the configured roots. | n/a (OS-provided) | none | pre-existing |
| git | 3. System command | runtime, dev | README.md:Runtime utilities | Reads pack tags, trees and the working tree. | n/a (OS-provided) | none | pre-existing |
| grep | 3. System command | runtime, dev | README.md:Runtime utilities | Filters configuration, trees and lock entries. | n/a (OS-provided) | none | pre-existing |
| head | 3. System command | runtime | README.md:Runtime utilities | Takes the first line of a sorted list. | n/a (OS-provided) | none | pre-existing |
| id | 3. System command | build, ci | scripts/install-tools.sh:id -u | Detects whether the script runs as root. | n/a (OS-provided) | none | pre-existing |
| install | 3. System command | build, ci | scripts/install-tools.sh:install | Installs a verified binary with a fixed mode. | n/a (OS-provided) | none | pre-existing |
| mkdir | 3. System command | runtime | README.md:Runtime utilities | Creates installation and staging directories. | n/a (OS-provided) | none | pre-existing |
| mktemp | 3. System command | runtime, test | README.md:Runtime utilities | Creates the CLI and checker temporary directories. | n/a (OS-provided) | none | pre-existing |
| mv | 3. System command | runtime | README.md:Runtime utilities | Moves staged files into their final paths. | n/a (OS-provided) | none | pre-existing |
| paste | 3. System command | runtime | README.md:Runtime utilities | Joins the installed module list with commas. | n/a (OS-provided) | none | pre-existing |
| readlink | 3. System command | runtime | README.md:Runtime utilities | Resolves the running binary path during init. | n/a (OS-provided) | none | pre-existing |
| rm | 3. System command | runtime | README.md:Runtime utilities | Removes staged files, backups and temporary data. | n/a (OS-provided) | none | pre-existing |
| rmdir | 3. System command | runtime | README.md:Runtime utilities | Prunes empty language directories left by the rename to modules. | n/a (OS-provided) | none | 2026-12-09 George |
| sed | 3. System command | runtime | README.md:Runtime utilities | Reads and rewrites line-oriented configuration. | n/a (OS-provided) | none | pre-existing |
| sh | 3. System command | runtime, build, test, ci, dev | README.md:Runtime utilities | Executes the CLI, the scripts and the test helpers. | n/a (OS-provided) | none | pre-existing |
| sha256sum | 3. System command | runtime, test | README.md:Runtime utilities | Hashes installed files and verifies downloads. | n/a (OS-provided) | none | pre-existing |
| sort | 3. System command | runtime | README.md:Runtime utilities | Orders tags, paths and modules. | n/a (OS-provided) | none | pre-existing |
| sudo | 3. System command | build, ci | scripts/install-tools.sh:sudo | Runs the package manager when not root. | n/a (OS-provided) | none | pre-existing |
| tail | 3. System command | runtime | README.md:Runtime utilities | Takes the highest version from a sorted list. | n/a (OS-provided) | none | pre-existing |
| tr | 3. System command | runtime | README.md:Runtime utilities | Strips characters from generated values. | n/a (OS-provided) | none | pre-existing |
| wc | 3. System command | runtime | README.md:Runtime utilities | Counts the promoted files. | n/a (OS-provided) | none | pre-existing |
| docker | 4. Service or infrastructure | dev | scripts/ci-local.sh:docker info | Provides the daemon for the local CI replay. | Apache-2.0 | install | pre-existing |
| catthehacker/ubuntu:act-latest | 5. Container and runner image | dev | scripts/ci-local.sh:catthehacker/ubuntu:act-latest | Runner image for the local CI replay; allow-floating because the tag is not pinned by design. | n/a (not redistributed) | install | pre-existing |
| ubuntu-latest | 5. Container and runner image | ci | .github/workflows/ci.yml:ubuntu-latest | GitHub-hosted runner label for every CI job. | n/a (not redistributed) | install | pre-existing |
| actions/checkout | 6. CI action | ci | .github/workflows/ci.yml:actions/checkout | Checks out the repository in every CI job. | MIT | install | pre-existing |
