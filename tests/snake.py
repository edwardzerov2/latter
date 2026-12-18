"""Optional end-to-end test: follow a Hamiltonian cycle until the board fills."""
import subprocess
import tempfile
from pathlib import Path

route = [(0, y) for y in range(10)]
for y in reversed(range(10)):
    for x in (range(1, 20) if y % 2 else range(19, 0, -1)):
        route.append((x, y))
start = route.index((5, 5))
route = route[start:] + route[:start]
directions = {(0, 1): "s", (0, -1): "w", (1, 0): "d", (-1, 0): "a"}
cycle = "".join(directions[x2-x, y2-y]
                for (x, y), (x2, y2) in zip(route, route[1:] + route[:1]))

with tempfile.TemporaryDirectory() as folder:
    exe = Path(folder) / "snake"
    subprocess.run(["./mailman", "build", "examples/snake.ltr", exe], check=True)

    def play(keys):
        return subprocess.run([exe], input=keys.encode(), stdout=subprocess.PIPE,
                              timeout=30, check=True).stdout

    win = play(cycle * 197)
    assert b"Tabuleiro completo!\n197\n" in win
    print("Vitória com 197 frutas em", win.count(b"WASD"), "turnos")
