"""Deterministic compiler parity checks. Only generated valid letters run."""
from collections import Counter
from pathlib import Path
import random
import subprocess
import tempfile

rng = random.Random(101)
implementations = ('build/mailman', 'build/stage2')


def translate(compiler, source):
    return subprocess.run([compiler], input=source, capture_output=True, timeout=5)


def signed(value):
    return (value + (1 << 63)) % (1 << 64) - (1 << 63)


def expr(depth):
    if depth == 0:
        value = rng.choice((0, 1, -1, 2**63-1, rng.randrange(-999, 1000)))
        return str(value), value
    left, a = expr(depth-1)
    op = rng.choice(('&', '|', '^', '<<', '>>', '+', '-', '*', '/', '%', 'And', 'Or', '==', '!=', '<=', '>=', '<', '>'))
    right, b = expr(depth-1)
    if op in ('/', '%') and b == 0:
        right, b = '-1', -1
    # Truncate toward zero without converting to floating point.
    q = (abs(a) // abs(b)) * (-1 if (a < 0) != (b < 0) else 1) if b else 0
    result = {
        '&': a & b, '|': a | b, '^': a ^ b,
        '<<': a << (b & 63), '>>': (a % (1 << 64)) >> (b & 63),
        '+': a+b, '-': a-b, '*': a*b, '/': q, '%': a-q*b,
        'And': bool(a and b), 'Or': bool(a or b),
        '==': a == b, '!=': a != b, '<=': a <= b, '>=': a >= b, '<': a < b, '>': a > b,
    }[op]
    return f'({left} {op} {right})', signed(result)


def valid_cases():
    with tempfile.TemporaryDirectory() as temp:
        program = Path(temp) / 'program'
        obj = Path(temp) / 'program.o'
        for batch in range(16):
            expressions = [expr(3) for _ in range(128)]
            if batch == 0:
                expressions.extend([
                    ('~0', -1), ('0X7fffffffffffffff', 2**63-1), ('0B1010 & 0xf', 10),
                    ('1 << 2 + 1', 8), ('1 << 63 >> 63', 1), ('-1 >> 1', 2**63-1),
                    ('1 << 64', 1), ('1 | 2 ^ 3 & 1', 3), ('0x45 & 15 == 5 And 1', 1),
                    ('~0xFF & 0x1234', 0x1200), ('1 << -1', -2**63),
                ])
            source = ('Dear Main,\n' + ''.join(f'Say {code}.\n' for code, _ in expressions)
                      + 'Sincerely, Test.').encode()
            expected = [str(value) for _, value in expressions]
            for compiler in implementations:
                result = translate(compiler, source)
                assert result.returncode == 0, (batch, compiler, result.stderr, result.stdout[-100:])
                subprocess.run(['as', '--64', '-o', obj, '-'], input=result.stdout, check=True)
                subprocess.run(['ld', '-o', program, obj], check=True)
                actual = subprocess.check_output([program], timeout=5, text=True).splitlines()
                assert len(expected) == len(actual)
                for case, output, want in zip(expressions, actual, expected):
                    assert output == want, (batch, compiler, case, output, want)
    for compiler in implementations:
        for bad in ('0x', '0b2', '0xg', '0x8000000000000000', '0b1012', '1 <<', '1 > > 2', '~'):
            src = f'Dear Main, Say {bad}. Sincerely, Test.'.encode()
            assert translate(compiler, src).returncode == 1, (compiler, bad)
    print('2059 expressões de 64 bits conferidas nas duas implementações.')


def changed_sources():
    samples = [p.read_bytes() for p in sorted(Path('examples').glob('*.ltr'))]
    tally = Counter()
    for i in range(1800):
        src = rng.choice(samples)
        pos = rng.randrange(len(src))
        token = rng.choice([b'', b' ', b'(', b')', b'.', b',', b'=', b'#', b'9',
                            b'X', b'Let', b'Int', b'+', b'-', b'\n'])
        src = src[:pos] + token + src[pos+rng.randrange(3):]
        codes = [translate(compiler, src).returncode for compiler in implementations]
        assert codes[0] in (0, 1) and codes[0] == codes[1], (i, codes, src)
        tally[codes[0]] += 1
    print(f'1800 fontes modificadas: {tally[0]} aceitas e {tally[1]} rejeitadas por ambos.')


if __name__ == '__main__':
    valid_cases()
    changed_sources()
