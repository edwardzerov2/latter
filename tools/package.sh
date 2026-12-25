#!/bin/sh
# Reproducible native archive. Only ship the files listed here.
set -eu
export LC_ALL=C
name=latter-linux-x86_64
tmp=$(mktemp -d build/package.XXXXXX)
trap 'rm -rf "$tmp"' EXIT
root="$tmp/$name"
mkdir -p "$root/build" "$root/examples" "$root/bootstrap/x86_64" "$root/std" "$root/docs"
cp mailman "$root/"
cp README.md README.pt-BR.md README.es.md "$root/"
cp docs/*.md "$root/docs/"
cp -R wiki "$root/"
cp build/mailman build/stage1 build/stage2 "$root/build/"
ln "$root/build/stage2" "$root/build/stage3"
cp bootstrap/x86_64/print.s bootstrap/x86_64/io.s bootstrap/x86_64/runtime.s bootstrap/x86_64/terminal.s "$root/bootstrap/x86_64/"
cp std/math.s "$root/std/"
cp examples/*.ltr examples/play-snake "$root/examples/"
tar --sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner \
    --mode='u+rwX,go+rX,go-w' -cf "$tmp/$name.tar" -C "$tmp" "$name"
gzip -n -9 "$tmp/$name.tar"
mv "$tmp/$name.tar.gz" build/
(cd build && sha256sum "$name.tar.gz" > "$name.tar.gz.sha256")
