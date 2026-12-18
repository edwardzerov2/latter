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
check examples/add.ltr 'Starting.
1
2'
check examples/factorial.ltr 3628800
ok 'Define Fib(n: Int): Int,
        If n < 2, Return n. End.
        Let a: Int = Fib(n-1).
        Let b: Int = Fib(n-2).
        Return a+b.
    End.
    Let a: Int = 77. Say Fib(12). Say a.' '144
77'
ok 'Define Zero(): Int, End.
    Define Digits(a: Int,b: Int,c: Int): Int,
        Return 100*a + 10*b + c.
    End.
    Say Digits(1, Digits(Zero(),0,2),3).' 123
ok 'Define Change(n: Int): Int,
        n = n+1. Return n.
    End.
    Define Twice(x: Int): Int, Return Change(Change(x)). End.
    Let n: Int=8. Say Twice(n). Say n.' '10
8'
ok 'Define Trace(x: Int): Int, Say x. Return x. End.
    Define Sub(x: Int,y: Int): Int, Return x-y. End.
    Say Sub(Trace(9),Trace(4)).' '9
4
5'
ok 'Define Sum(n: Int): Int,
        If n == 0, Return 0. End.
        Let saved: Int=n.
        Return Sum(n-1)+saved.
    End. Say Sum(1000).' 500500
ok 'Define Loop(n: Int): Int,
        Let a: Int=0.
        While n, Let b: Int=n*2. a=a+b. n=n-1. End.
        Return a.
    End. Say Loop(10).' 110
for src in 'Say Missing(1).' 'Define A(x: Int): Int, End. Say A().' \
 'Define A(): Int, End. Say A(1).' 'Define A(): Int, End. Define A(): Int, End.' \
 'Define F(a: Int,a: Int): Int, End.' 'Define F(a: Int): Int, Let a: Int=0. End.' \
 'Define F(a: Int): Int, End. Say a.' 'Define F(): Int, Return Later(). End. Define Later(): Int, End.' \
 'Define F(): Int, Define G(): Int, End. End.' 'Define If(): Int, End.' \
 'Define F(): Int, End. Say F(1,).' 'Let Define: Int=2.'; do
    letter "$src"
    bad '2:'
done
ok 'Let a: Int[4]. Let x: Int=9. a[0]=3. a[a[0]]=x. Say a[3]+a[1]. Say x.' '9
9'
ok 'Define F(n: Int): Int,
        Let a: Int[3]. a[1]=n.
        If n>0, Return F(n-1)+a[1]. End.
        Return a[0].
    End. Say F(10).' 55
ok 'Let n: Int=2. While n, Let a: Int[3]. Say a[2]. a[2]=5. n=n-1. End.' '0
0'
ok 'Let a: Int[65536]. a[65535]=4. Say a[65535].' 4
for src in 'Let a: Int[0].' 'Let a: Int[-2].' 'Let a: Int[65537].' \
 'Let a: Int[65536]. Let b: Int=1.' 'Let a: Int[1]. Say a.' 'Let a: Int=1. Say a[0].' \
 'Let a: Int[2]. a=1.' 'Let a: Int[2]. Say a[].' 'Say Ask(1,2).'; do
    letter "$src"
    bad '2:'
done
for src in 'Say a[-1].' 'a[4]=5.'; do
    letter "Let a: Int[4]. $src"
    status=0
    ./mailman run "$t/main.ltr" 2> "$t/error" || status=$?
    test "$status" = 3
    grep -q 'indice fora do array' "$t/error"
    n=$((n+1))
done
letter 'Put Ask(). Put Ask(0). Say Ask(). Say Ask().'
printf 'OK\377' | ./mailman run "$t/main.ltr" > "$t/out"
printf 'OK255\n-1\n' > "$t/want"
diff -u "$t/want" "$t/out"
n=$((n+1))
letter 'Say Ask(1).'
./mailman build "$t/main.ltr" "$t/timer"
mkfifo "$t/pipe"
# Linux opens this FIFO for both ends so no EOF arrives before timeout.
"$t/timer" <>"$t/pipe" > "$t/out"
test "$(cat "$t/out")" = -2
n=$((n+1))
ok "Say 'A'. Say '#'. # teste
    Say 25 % 6 * 3. Say -25 % 6. Say 5 % -1. Say 2 % (7 % 4)." '65
35
3
-1
0
2'
for src in "Say 'ab'." "Say ''." "Say 'é'."; do
    letter "$src"
    bad '2:'
done
./mailman build examples/snake.ltr "$t/snake"
printf 'dddq' | "$t/snake" > "$t/game"
grep -Fq '|     ooo@           |' "$t/game"
test "$(tail -1 "$t/game")" = '* 1'
n=$((n+1))
printf 'aq' | "$t/snake" > "$t/game"
grep -Fq '|    oo@ *           |' "$t/game"
n=$((n+1))
printf 'wwwwww' | "$t/snake" > "$t/game"
grep -Fq 'Fim de jogo.' "$t/game"
n=$((n+1))
printf 'ddddddddddddddd' | "$t/snake" > "$t/game"
grep -Fq 'Fim de jogo.' "$t/game"
n=$((n+1))
printf 'dddddwwasd' | "$t/snake" > "$t/game"
grep -Fq 'Fim de jogo.' "$t/game"
test "$(tail -2 "$t/game" | head -1)" = 2
n=$((n+1))
check examples/message.ltr 'Dear Developer,
Hello, world.'
ok 'Let x: String="". Say Len(x). Say x. Say 9.' '0

9'
ok 'Let x: String="a#b". Let a: Int[5]. a[0]=88. x[1]=a[0]. Say x. Say Len(a).' 'aXb
5'
ok 'Keep x: String="Olá". Say Len(x). Say x[2]. Say x.' '4
195
Olá'
ok 'Let a: String="12345678". Let b: String="1234567". Let c: Int=9.
    a[7]=b[0]. Say a. Say b. Say c.' '12345671
1234567
9'
ok 'Define F(n: Int): Int,
        Let x: String="?". x[0]=n+48.
        If n, Let y: Int=F(n-1). End.
        Say x. Return n.
    End. Say F(2).' '0
1
2
2'
ok 'Define F(): Int, Keep x: String="abc". Return Len(x). End.
    Define G(x: Int): Int, x=x+1. Return x. End. Say G(F()).' 4
ok 'If 1, Keep x: Int=7. End. Let x: Int=8. x=x+1. Say x.' 9
for src in 'Keep a: Int=1. a=2.' 'Keep a: String="x". a[0]=1.' \
    'Let x: String="abc". x=1.' 'Let x: Int=2. Say Len(x).' \
    'Let x: String=1.' 'Let x: String="abc". Say x+1.' 'Let Len: Int=1.'; do
    letter "$src"
    bad '2:'
done
letter 'Let s: String="". Say s[0].'
status=0
./mailman run "$t/main.ltr" 2> "$t/error" || status=$?
test "$status" = 3
n=$((n+1))
check examples/sort.ltr '-2
1
4
4
9'
ok 'Define Fill(n: Int,a: Int[],v: Int): Int,
        If n, a[n-1]=v. Return Fill(n-1,a,v+1). End.
        Return Len(a).
    End.
    Let a: Int[4]. Say Fill(4,a,10). Say a[0]. Say a[3].' '4
13
10'
ok 'Define Pair(a: Int[],x: Int,b: Int[],y: Int): Int,
        a[0]=x. b[0]=y. Return Len(a)*100+Len(b)*10+a[0]+b[0].
    End.
    Let a: Int[2]. Let b: Int[3]. Say Pair(a,1,b,2). Say Pair(a,1,a,2).' '233
224'
ok 'Define Get(a: Int[]): Int, Return a[0]. End.
    Define Call(a: Int[]): Int, Let b: Int[2]. b[0]=Get(a)+1. Return Get(b). End.
    Let a: Int[1]. a[0]=41. Say Call(a).' 42
for src in 'Let x: Int=1. Say F(x).' 'Let x: String="y". Say F(x).' \
    'Keep x: Int[3]. Say F(x).' 'Let x: Int[3]. Say F(x[0]).'; do
    letter "Define F(a: Int[]): Int, Return Len(a). End. $src"
    bad '2:'
done
letter 'Define F(a: Int[]): Int, Return a[Len(a)]. End. Let x: Int[3]. Say F(x).'
status=0
./mailman run "$t/main.ltr" 2> "$t/error" || status=$?
test "$status" = 3
n=$((n+1))
ok 'Say 0 And 1/0. Say 42 Or 1/0. Say 0 Or -5. Say -7 And 4.' '0
1
1
1'
ok 'Say 1 Or 0 And 0. Say (1 Or 0) And 0. Say Not 4+2. Say Not (4+2).
    Say 1 < 2 And 3 < 4. Say Not Not -1.' '1
0
2
0
1
1'
ok 'Define Trace(x: Int): Int, Say x. Return x. End.
    Say Trace(7) Or Trace(9). Say Trace(0) And Trace(8). Say 2 And Trace(3).' '7
1
0
0
3
1'
ok 'Let a: Int[2]. Let i: Int=0. While i < Len(a) And a[i] == 0, i=i+1. End. Say i.' 2
ok 'Let Oracle: Int=4. Let Nothing: Int=5. Say Oracle+Nothing.' 9
for src in 'Let And: Int=3.' 'Say 1 Or .' 'Say Not .' 'Say 0 And missing.'; do
    letter "$src"
    bad '2:'
done
letter 'Let x: Int = "texto".'
bad '2:14: esperado Int, recebido String'
grep -Fq -- "--> $t/main.ltr:2:14" "$t/error"
grep -Fxq '   | Let x: Int = "texto".' "$t/error"
grep -Fxq '   |              ^' "$t/error"
letter 'Say Missing(0).'
bad '2:5: funcao desconhecida'
letter 'Let a: Int=1. Let a: Int=2.'
bad '2:19: variavel duplicada'
letter 'Keep x: Int=1. x=2.'
bad '2:16: atribuicao a constante'
letter 'Return (1 + 2.'
bad "2:14: esperado ')'"
letter 'Say 42'
bad "3:1: esperado '.'"
check examples/math.ltr '5
7
3037000499'
ok 'From Math, import Sqrt. Say Sqrt(0). Say Sqrt(1). Say Sqrt(15). Say Sqrt(16). Say Sqrt(17).' '0
1
3
4
4'
ok 'From Math, import Min. From Math, import Max.
    Say Min(-9223372036854775807-1,0). Say Max(-2,-10).' '-9223372036854775808
-2'
for src in 'From Math, import Foo.' 'From Missing, import Sqrt.' \
    'From Math, import Sqrt. From Math, import Sqrt.' \
    'From Math, import Sqrt. Define Sqrt(n: Int): Int, Return n. End.' \
    'From Math, import Sqrt. Say Max(1,2).' 'From Math, import Min. Say Min(1).' \
    'Say 0. From Math, import Sqrt.'; do
    letter "$src"
    bad '2:'
done
letter 'From Math, import Sqrt. Say Sqrt(-1).'
status=0
./mailman run "$t/main.ltr" 2> "$t/error" || status=$?
test "$status" = 4
grep -q 'Sqrt espera' "$t/error"
n=$((n+1))
letter 'Let c: Int=Ask(). While c>=0, Put c. c=Ask(0). End. Say c.'
./mailman build "$t/main.ltr" "$t/stream"
# Force two complete refills plus a short read, including NUL and 0xff.
head -c 8191 /dev/zero > "$t/stream.in"
printf '\377hello' >> "$t/stream.in"
"$t/stream" < "$t/stream.in" > "$t/stream.out"
printf '%s\n' -1 >> "$t/stream.in"
cmp "$t/stream.in" "$t/stream.out"
n=$((n+1))
letter 'Say Ask(). Say Ask(0). Say Ask(0).'
./mailman build "$t/main.ltr" "$t/ready"
# Keep the writer open so the last call sees a timeout, not EOF.
(
    exec 3<>"$t/pipe"
    printf 'AB' >&3
    "$t/ready" <&3 > "$t/ready.out"
)
printf '65\n66\n-2\n' > "$t/want"
cmp "$t/want" "$t/ready.out"
n=$((n+1))
ok 'Let i: Int = 0.
    While i < 4,
        i=i+1.
        If i == 2, Continue. End.
        Let j: Int=0.
        While 1,
            j=j+1.
            If j == 1, Continue. Otherwise, Break. End.
        End.
        If i == 4, Break. End.
        Say i*10+j.
    End.' '12
32'
ok 'Define F(n: Int): Int,
        While 1, If n==0, Break. End. n=n-1. Continue. End.
        Return n.
    End. Say F(5).' 0
for src in 'Break.' 'Continue.' 'While 0, End. Break.' 'If 1, Continue. End.'; do
    letter "$src"
    bad '2:'
done
printf 'abc\r\nrest' | ./mailman run examples/reverse.ltr > "$t/result"
test "$(cat "$t/result")" = cba
n=$((n+1))
echo "$n testes passaram"
