#!/bin/sh
set -eu
tmp=$(mktemp -d build/bootstrap.XXXXXX)
trap 'rm -rf "$tmp"' EXIT
previous=build/stage1
for stage in 2 3; do
    "$previous" < compiler/mailman.ltr > "$tmp/$stage.s"
    as --64 -o "$tmp/program.o" "$tmp/$stage.s"
    ld -o "$tmp/stage$stage" "$tmp/program.o"
    previous="$tmp/stage$stage"
done
cmp "$tmp/2.s" "$tmp/3.s"
cmp "$tmp/stage2" "$tmp/stage3"
mv "$tmp/stage2" "$tmp/stage3" build/
sha256sum build/stage2 build/stage3
