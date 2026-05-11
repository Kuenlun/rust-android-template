#!/usr/bin/env python3
"""Verify a cargo-llvm-cov JSON report shows 100% on the gated metrics.

Requires functions, lines, and regions to be 100% covered. Branches are
treated as vacuously satisfied when count == 0 (no conditional branches in
the workspace, or branch instrumentation unavailable on the active
toolchain). Branches with count > 0 must be 100% covered.

Usage: scripts/check-coverage.py path/to/cov.json
"""

from __future__ import annotations

import json
import sys

GATED_METRICS = ("functions", "lines", "regions", "branches")


def main(path: str) -> int:
    try:
        with open(path, encoding="utf-8") as fh:
            data = json.load(fh)
    except (OSError, ValueError) as exc:
        print(f"  FAIL  could not read coverage JSON: {exc}")
        return 1

    entries = data.get("data") or []
    if not entries:
        print("  FAIL  coverage report contains no data entries")
        return 1

    failed = False

    for index, entry in enumerate(entries):
        totals = entry.get("totals") or {}
        files = entry.get("files") or []
        if not files:
            print(f"  FAIL  entry {index} has no files")
            failed = True
            continue
        for metric in GATED_METRICS:
            bucket = totals.get(metric) or {}
            count = bucket.get("count", 0)
            covered = bucket.get("covered", 0)
            percent = bucket.get("percent", 0.0)
            if not isinstance(count, int) or not isinstance(covered, int):
                print(f"  FAIL  {metric}: malformed entry {bucket!r}")
                failed = True
                continue
            if count == 0:
                if metric == "branches":
                    print(f"  OK    {metric}: 0/0 (vacuous)")
                    continue
                print(f"  FAIL  {metric}: count is 0")
                failed = True
            elif covered != count:
                print(f"  FAIL  {metric}: {covered}/{count} ({percent:.4f}%)")
                failed = True
            else:
                print(f"  OK    {metric}: {covered}/{count} (100%)")

    return 1 if failed else 0


if __name__ == "__main__":
    if len(sys.argv) != 2:
        print(__doc__, file=sys.stderr)
        sys.exit(2)
    sys.exit(main(sys.argv[1]))
