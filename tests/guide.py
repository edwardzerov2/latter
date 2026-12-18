"""Run every complete letter from the guide and compare its documented output."""
import re
import subprocess
import tempfile
from pathlib import Path

guide = Path('docs/primeira-carta.md').read_text()
letters = re.findall(r'```latter\n(.*?)```', guide, re.S)
outputs = re.findall(r'```output\n(.*?)```', guide, re.S)
inputs = ['', '', 'ssns\n']
assert len(letters) == len(outputs) == len(inputs)
with tempfile.TemporaryDirectory() as directory:
    path = Path(directory) / 'carta.ltr'
    for source, expected, data in zip(letters, outputs, inputs):
        path.write_text(source)
        result = subprocess.run(['./mailman', 'run', path], input=data, text=True,
                                capture_output=True, timeout=5, check=True)
        assert result.stdout == expected, (result.stdout, expected)
print(f'Guia: {len(letters)} cartas verificadas.')
