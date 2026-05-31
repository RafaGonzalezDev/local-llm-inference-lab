.PHONY: check shellcheck scan-safety

check: shellcheck scan-safety

shellcheck:
	bash -n scripts/*.sh

scan-safety:
	./scripts/scan-safety.sh
