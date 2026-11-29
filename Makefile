.PHONY: test lint docs check-version

test:
	bats tests/

lint:
	shellcheck bin/aii tests/helpers.bash tests/*.sh
	shfmt -d -i 2 -ci bin/aii tests/helpers.bash tests/*.sh

docs:
	sh tests/docs-check.sh

check-version:
	sh tests/check-version.sh "$(TAG)"
