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

# The freestanding backend lives in the self-hosted compiler.
.PHONY: usb test-usb qemu-usb
usb: build/usb/Latter-USB.zip

build/usb/BOOTX64.EFI: build/stage1 kernel/kernel.ltr $(wildcard kernel/*.s) kernel/font.inc
	mkdir -p build/usb
	@set -eu; tmp=$$(mktemp -d build/usb/efi.XXXXXX); \
	trap 'rm -rf "$$tmp"' EXIT; \
	LATTER_STAGE=1 ./mailman build kernel/kernel.ltr "$$tmp/BOOTX64.EFI"; \
	mv "$$tmp/BOOTX64.EFI" $@

build/usb/latter-uefi.img: build/usb/BOOTX64.EFI tools/usb_image.py
	python3 tools/usb_image.py $<
	cd build/usb && sha256sum BOOTX64.EFI latter-uefi.img > SHA256SUMS

build/usb/Latter-USB.zip: build/usb/latter-uefi.img docs/usb.md tools/usb_zip.py
	python3 tools/usb_zip.py

test-usb: usb
	python3 tests/uefi/disk.py
	$(CC) -std=c11 -O2 -Wall -Wextra -Werror -o build/usb/check tests/uefi/host.c
	build/usb/check

qemu-usb: usb
	@test -r "$(OVMF)" || { echo 'Indique o arquivo de firmware em OVMF=/caminho/OVMF_CODE.fd'; exit 1; }
	qemu-system-x86_64 -machine q35 -m 256 -bios "$(OVMF)" -nic none \
		-drive if=none,id=stick,format=raw,readonly=on,file=build/usb/latter-uefi.img \
		-device qemu-xhci -device usb-storage,drive=stick,bootindex=1 -serial stdio
