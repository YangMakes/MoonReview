"""Run after moon build --release. Uses synthetic IDs and the Python standard library."""
from collections import Counter
import json
from pathlib import Path
import statistics
import subprocess
import time

binary = Path("_build/wasm/release/build/cmd/main/main.wasm")
for size, quota in [(50, 3), (160, 15), (200, 60)]:
    ids = list(map(str, range(size)))
    request = dict(
        reviewers=[dict(id=i, capacity=quota) for i in ids],
        papers=[dict(id=i, authors=[i], blocked=[], need=quota) for i in ids],
    )
    times = []
    for _ in range(5):
        start = time.monotonic()
        data = subprocess.check_output(
            ["moonrun", binary, "--", "solve", json.dumps(request)]
        )
        times.append((time.monotonic() - start) * 1000)
        plan = json.loads(data)
        rows = plan["assignments"]
        pairs = {(row["reviewer"], row["paper"]) for row in rows}
        assert not plan["missing"] and len(pairs) == len(rows) == size * quota
        assert all(a != b for a, b in pairs)
        for key in ("reviewer", "paper"):
            assert Counter(row[key] for row in rows) == dict.fromkeys(ids, quota)
    print(f"{size} x {quota}: {statistics.median(times):.2f} ms median")
