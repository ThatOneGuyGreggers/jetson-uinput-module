.PHONY: build install verify uninstall clean

build:
	./scripts/build.sh

install:
	./scripts/install.sh

verify:
	./scripts/verify.sh

uninstall:
	./scripts/uninstall.sh

clean:
	rm -rf build dist
