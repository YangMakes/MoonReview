"""Bundle the compiled MoonBit solver into one standalone, offline page."""
from pathlib import Path
from base64 import b64encode
import subprocess

root = Path(__file__).resolve().parents[1]
subprocess.run(["moon", "build", "--target", "js", "--release"], cwd=root, check=True)
module = (root / "_build/js/release/build/demo/demo.js").read_bytes()
page = (root / "demo/index.html").read_text()
page = page.replace("/* workspace */", (root / "demo/workspace.css").read_text())
workspace = (root / "demo/workspace.mjs").read_bytes()
page = page.replace("./workspace.mjs", "data:text/javascript;base64," + b64encode(workspace).decode())
csv = (root / "demo/csv.mjs").read_bytes()
page = page.replace("./csv.mjs", "data:text/javascript;base64," + b64encode(csv).decode())
(root / "_build/MoonReview.html").write_text(
    page.replace("./demo.js", "data:text/javascript;base64," + b64encode(module).decode())
)
