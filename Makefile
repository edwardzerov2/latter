.PHONY: all test clean
all: build/mailman

build/mailman: bootstrap/x86_64/mailman.s bootstrap/x86_64/runtime.s bootstrap/x86_64/io.s bootstrap/x86_64/functions.s
	mkdir -p build
	as --64 -o build/mailman.o $<
	ld -o $@ build/mailman.o

test: all
	sh tests/test.sh

clean:
	rm -rf build
