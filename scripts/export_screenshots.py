import json
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

bundle, target = sys.argv[1], Path(sys.argv[2])
target.mkdir(parents=True, exist_ok=True)
with tempfile.TemporaryDirectory() as folder:
    subprocess.run(
        ["xcrun", "xcresulttool", "export", "attachments", "--path", bundle, "--output-path", folder],
        check=True, stdout=subprocess.DEVNULL,
    )
    for test in json.loads((Path(folder) / "manifest.json").read_text()):
        for attachment in test["attachments"]:
            name = attachment.get("suggestedHumanReadableName", "")
            match = re.match(r"((?:bigsur|middle|sequoia)-(?:light|dark)-[a-z]+)_.*\.png$", name)
            if match:
                shutil.copy(Path(folder) / attachment["exportedFileName"], target / f"{match.group(1)}.png")
print(f"screenshots: {len(list(target.glob('*.png')))} in {target}")
