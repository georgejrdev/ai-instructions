.PHONY: test lint docs deps-check ci-local check-version

test:
	bats tests/

lint:
	shellcheck bin/aii scripts/*.sh tests/helpers.bash tests/*.sh
	shfmt -d -i 2 -ci bin/aii scripts/*.sh tests/helpers.bash tests/*.sh

docs:
	sh tests/docs-check.sh

deps-check:
	sh scripts/deps-check.sh

ci-local:
	./scripts/ci-local.sh

check-version:
	sh tests/check-version.sh "$(TAG)"
