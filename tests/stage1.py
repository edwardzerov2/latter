"""Compare the observable behaviour of both compilers on the shared subset."""
import math
import operator
import random
import subprocess
import tempfile
from pathlib import Path

RNG = random.Random(19)


def expression(depth):
    if not depth:
        value = RNG.randint(-99, 99)
        return str(value), value
    a, x = expression(depth - 1)
    b, y = expression(depth - 1)
    op = RNG.choice("+-*")
    value = {"+": operator.add, "-": operator.sub, "*": operator.mul}[op](x, y)
    return f"({a} {op} {b})", value


def run(command, data=b""):
    return subprocess.run(command, input=data, capture_output=True, timeout=10)


def compare(source, directory, expected, status=0):
    results = []
    for stage in ("mailman", "stage1"):
        result = run([f"build/{stage}"], source)
        assert result.returncode == 0, (stage, source[:96], result.stderr)
        obj = directory / "letter.o"
        binary = directory / "letter"
        subprocess.run(["as", "--64", "-o", obj, "-"], input=result.stdout, check=True)
        subprocess.run(["ld", "-o", binary, obj], check=True)
        program = run([binary])
        results.append((program.stdout, program.returncode, program.stderr))
    assert results[0] == results[1] == (expected, status, b""), results


with tempfile.TemporaryDirectory() as folder:
    work = Path(folder)
    kernel = run(["build/stage1"],
                 b"Dear Kernel, Say Ask(180). Sincerely, Developer.")
    assert kernel.returncode == 0 and b"call read_byte" in kernel.stdout, kernel.stderr
    compare(Path("examples/hello.ltr").read_bytes(), work, b"Hello, world.\n")
    compare(b'Dear Main, Sincerely, Me.', work, b'')
    compare('Dear Main, Say "Olá, #!". Say "". Say "OK." # fim\n'
            'Return 7*6. Say 0. Sincerely, Test_2.'.encode(), work,
            'Olá, #!\n\nOK.\n'.encode(), 42)
    compare(b'Dear Main, Say 10-2-3. Say 2+3*4. Say -(3-6). '
            b'Say 9223372036854775807+1. Sincerely, A.', work,
            b'5\n14\n3\n-9223372036854775808\n')
    cases = [expression(3) for _ in range(100)]
    expected = ''.join(f"{value}\n" for _, value in cases)
    source = 'Dear Main,\n' + ''.join('Say '+case+'.\n' for case, _ in cases) + 'Sincerely, A.'
    compare(source.encode(), work, expected.encode())
    roots = [0, 1, 2, 2**63-1]
    for base in (2, 255, 65535, 2**30, 3037000499):
        roots.extend((base**2-1, base**2, base**2+1))
    roots.extend(RNG.randrange(2**63) for _ in range(500))
    source = 'Dear Main, From Math, import Sqrt.\n'
    source += ''.join(f'Say Sqrt({x}).\n' for x in roots) + 'Sincerely, Math.'
    expected = ''.join(f'{math.isqrt(x)}\n' for x in roots)
    compare(source.encode(), work, expected.encode())
    invalid = [
        b'', b'Dear Main,', b'Dear Main, Sincerely, 1.',
        b'Dear MainX, Sincerely, Me.', b'Dear Main, Return 1. Sincerely, A. tail',
        b'Dear Main, Say (1. Sincerely, A.', b'Dear Main, Say "no',
        b'Dear Main, Say 9223372036854775808. Sincerely, A.',
        b'Dear Main, Say 42+. Sincerely, A.', b'Dear Main, Say 42 Sincerely, A.',
    ]
    for bad in invalid:
        for compiler in ("build/mailman", "build/stage1"):
            assert run([compiler], bad).returncode == 1, (compiler, bad)
    assert run(["build/stage1"], b'x' * 57344).returncode == 2
    assert run(["build/stage1"], Path("compiler/mailman.ltr").read_bytes()).returncode == 0
    print("Stage 1: hello, texto, retornos, 100 expressões, 519 raízes e entradas inválidas OK")
