"""Run after moon build --release. Uses synthetic IDs and the Python standard library."""
from collections import Counter
import json
from pathlib import Path
import statistics
import subprocess
import time

binary = Path("_build/wasm/release/build/cmd/main/main.wasm")
for command, size, quota, capacity in [
    ("solve", 50, 3, 3),
    ("solve", 160, 15, 15),
    ("solve", 200, 60, 60),
    ("balance", 50, 3, 3),
    ("balance", 160, 15, 15),
    ("balance", 200, 60, 60),
    ("balance", 200, 60, 120),
]:
    ids = list(map(str, range(size)))
    request = dict(
        reviewers=[dict(id=i, capacity=capacity) for i in ids],
        papers=[dict(id=i, authors=[i], blocked=[], need=quota) for i in ids],
    )
    times = []
    for _ in range(5):
        start = time.monotonic()
        data = subprocess.check_output(
            ["moonrun", binary, "--", command, json.dumps(request)]
        )
        times.append((time.monotonic() - start) * 1000)
        plan = json.loads(data)
        rows = plan["assignments"]
        pairs = {(row["reviewer"], row["paper"]) for row in rows}
        assert not plan["missing"] and len(pairs) == len(rows) == size * quota
        assert all(a != b for a, b in pairs)
        for key in ("reviewer", "paper"):
            assert Counter(row[key] for row in rows) == dict.fromkeys(ids, quota)
    print(f"{command} {size} x {quota} cap={capacity}: {statistics.median(times):.2f} ms median")
