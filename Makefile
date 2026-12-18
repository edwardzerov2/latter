.PHONY: all test clean
all: build/mailman

build/mailman: bootstrap/x86_64/mailman.s $(wildcard bootstrap/x86_64/*.s)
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
