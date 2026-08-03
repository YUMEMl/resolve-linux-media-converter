.PHONY: install uninstall test lint release

install:
	./install.sh

uninstall:
	./uninstall.sh

test:
	./tests/smoke-test.sh

lint:
	bash -n src/resolve-media-converter install.sh uninstall.sh tests/smoke-test.sh scripts/build-release.sh
	shellcheck src/resolve-media-converter install.sh uninstall.sh tests/smoke-test.sh scripts/build-release.sh

release:
	./scripts/build-release.sh
