"""Run every complete letter from each localized guide and compare its output."""
import re
import subprocess
import tempfile
from pathlib import Path

guides = ("docs/first-letter.md", "docs/primeira-carta.md", "docs/primera-carta.es.md")
inputs = ["", "", "ssns\n"]
with tempfile.TemporaryDirectory() as directory:
    path = Path(directory) / "letter.ltr"
    for filename in guides:
        guide = Path(filename).read_text(encoding="utf-8")
        letters = re.findall(r"```latter\n(.*?)```", guide, re.S)
        outputs = re.findall(r"```output\n(.*?)```", guide, re.S)
        assert len(letters) == len(outputs) == len(inputs), filename
        for source, expected, data in zip(letters, outputs, inputs):
            path.write_text(source, encoding="utf-8")
            result = subprocess.run(["./mailman", "run", path], input=data, text=True,
                                    capture_output=True, timeout=5, check=True)
            assert result.stdout == expected, (filename, result.stdout, expected)
        print(f"{filename}: {len(letters)} letters verified.")
