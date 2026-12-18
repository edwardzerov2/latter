.PHONY: all test clean
all: build/mailman

build/mailman: bootstrap/x86_64/mailman.s $(wildcard bootstrap/x86_64/*.s) std/math.s
	mkdir -p build
	as --64 -o build/mailman.o $<
	ld -o $@ build/mailman.o

test: all
	sh tests/test.sh

clean:
	rm -rf build

.PHONY: snake test-snake
snake: all
	./examples/play-snake

test-snake: all
	python3 tests/snake.py

.PHONY: stage1 test-stage1
stage1: build/stage1

build/stage1: compiler/mailman.ltr build/mailman mailman
	@set -eu; tmp=$$(mktemp -d build/stage1.XXXXXX); \
	trap 'rm -rf "$$tmp"' EXIT; \
	LATTER_STAGE=0 ./mailman build $< "$$tmp/mailman"; \
	mv "$$tmp/mailman" $@

test-stage1: stage1
	python3 tests/stage1.py

.PHONY: bootstrap verify
bootstrap: stage1
	sh tests/bootstrap.sh

verify: bootstrap test-stage1
	LATTER_STAGE=0 sh tests/test.sh
	LATTER_STAGE=2 sh tests/test.sh
	LATTER_STAGE=2 python3 tests/snake.py
	LATTER_STAGE=0 python3 tests/guide.py
	LATTER_STAGE=2 python3 tests/guide.py

.PHONY: package test-package
package: bootstrap
	sh tools/package.sh

test-package: package
	sh tests/package.sh

.PHONY: test-parity test-terminal test-all
test-parity: bootstrap
	python3 tests/parity.py

test-terminal: all
	python3 tests/terminal.py

test-all: verify test-parity test-package test-terminal
