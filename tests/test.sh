#!/bin/sh
set -eu
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
n=0
check() {
    ./mailman run "$1" > "$t/got"
    printf '%s\n' "$2" > "$t/want"
    diff -u "$t/want" "$t/got"
    n=$((n+1))
}
letter() {
    printf 'Dear Main,\n%s\nSincerely, Developer.\n' "$1" > "$t/main.ltr"
}
ok() {
    letter "$1"
    check "$t/main.ltr" "$2"
}
bad() {
    if ./mailman emit "$t/main.ltr" > "$t/out" 2> "$t/error"; then
        echo "aceitou entrada inválida" >&2
        exit 1
    fi
    test ! -s "$t/out"
    grep -q "^mailman:$1" "$t/error"
    n=$((n+1))
}
check examples/hello.ltr 'Hello, world.'
check examples/count.ltr 'Starting.
1
4
9
16'
ok 'Say 2+3*4. Say (2+3)*4. Say 10-3-2. Say -9/2.' '14
20
5
-4'
ok 'Say 1<=1. Say 2>3. Say 3>=3. Say 1!=2. Say 4==4. Say -1<0.' '1
0
1
1
1
1'
ok 'Say "Olá, mundo!". Say "". Say ".text".' 'Olá, mundo!

.text'
ok 'Let SayHi: Int = 003. Say SayHi. Say -9223372036854775807-1.' '3
-9223372036854775808'
ok 'Let a: Int=2. While a, Let b: Int=2. While b, Say a*b. b=b-1. End. a=a-1. End.' '4
2
2
1'
ok 'If 0, Say 0. Otherwise, If 1, Say 7. End. End.' 7
letter 'Return 42. Say 9.'
./mailman build "$t/main.ltr" "$t/exit"
status=0
"$t/exit" > "$t/got" || status=$?
test "$status" = 42 && test ! -s "$t/got" || exit 1
n=$((n+1))
for src in 'Say x.' 'Say 1' 'Say "abc' 'Let a: Int=1. Let a: Int=2.' 'If 1, Say 2.' 'Say 9223372036854775808.' 'Let x: Int="oops".' 'If 1, Let x: Int=3. End. Say x.' 'Say (1+2.'; do
    letter "$src"
    bad '[0-9]'
done
letter 'Say x.'
bad '2:5: variavel'
printf 'Dear Main, Sincerely, Me. extra' > "$t/main.ltr"
bad '1:'
head -c 65537 /dev/zero > "$t/main.ltr"
bad '1:1: arquivo'
letter "Say $(printf '%0300d' 0 | tr 0 '-')1."
bad '2:'
letter 'Let End: Int=0.'
bad '2:'
letter 'Say 3/0.'
status=0
./mailman run "$t/main.ltr" 2> "$t/error" || status=$?
test "$status" = 2
grep -q 'divisao por zero' "$t/error"
n=$((n+1))
ok 'Say (-9223372036854775807-1)/-1. Say 6/2.' '-9223372036854775808
3'
echo "$n testes passaram"
