# AI INSTRUCTIONS

These are the rules AI agents must follow in this repository.

## DOCUMENTS
- [Commits and branches](./commits-and-branches.md) — commit format, branch naming, merge strategy, step-by-step workflow, and pull requests.
- [Written tests](./written-tests.md) — test selection, triple coverage, design conventions, mocking, coverage, execution, and definition of done.
- [CI/CD](./ci-cd.md) — GitHub Actions workflows, required CI gate, tag-based releases, permissions, security, and definition of done.
- [Documentation](./documentation.md) — bilingual layout under `docs/for_peoples`, root README rules, language switcher, and mandatory translation parity.

## PRECEDENCE
When instructions conflict, follow this order:
1. Explicit instructions from the user for the current task.
2. The documents in this directory.
3. Conventions already present in the repository.
4. General best practices.

If a repository convention conflicts with these instructions, follow these instructions and point out the conflict to the user.

## LANGUAGE MODULES
A language module adds rules for one stack. Only the modules recorded in `.ai-instructions.lock` apply, and they live under `languages/<language>/INSTRUCTIONS.md`.

## VERIFICATION
Run `aii check` to confirm the installed files match the recorded version.
