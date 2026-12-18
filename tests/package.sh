#!/bin/sh
set -eu
archive=latter-linux-x86_64
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
(cd build && sha256sum -c "$archive.tar.gz.sha256")
tar -xzf "build/$archive.tar.gz" -C "$temp"
cd "$temp"
mv "$archive" 'my compiler'
ln -s 'my compiler/mailman' mailman
./mailman --help | grep -q 'build'
./mailman --version | grep -q 'x86-64'
cp 'my compiler/examples/math.ltr' 'my letter.ltr'
mkdir 'temp files'
export TMPDIR='temp files'
for stage in 0 1 2 3; do
    LATTER_STAGE=$stage ./mailman check 'my letter.ltr'
    LATTER_STAGE=$stage ./mailman build 'my letter.ltr' "test $stage"
    test "$("./test $stage")" = '5
7
3037000499'
done
if ./mailman build 'my letter.ltr' 'my letter.ltr' 2>/dev/null; then
    echo "O build aceitou substituir sua fonte" >&2
    exit 1
fi
cmp 'my letter.ltr' 'my compiler/examples/math.ltr'
LATTER_STAGE=2 ./mailman run 'my compiler/examples/factorial.ltr' | grep -qx 3628800
echo 'Pacote validado fora do projeto.'
