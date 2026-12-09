#!/usr/bin/env python3
# Copyright (c) 2026 The Board of Trustees of the University of Illinois.
# All Rights Reserved.
#
# SPDX-License-Identifier: MIT
#
# Licensed under the MIT License.
# See the LICENSE file for permissions and limitations.

"""Compare original and regenerated DGE exports by FlyBase ID (standard library only)."""
import argparse
import csv
import math
from pathlib import Path


def read_table(path):
    with path.open(encoding="utf-8-sig", newline="") as stream:
        reader = csv.DictReader(stream, delimiter="\t")
        required = {"FlyBaseID", "logFC", "PValue", "FDR", "regulation"}
        if not required.issubset(reader.fieldnames or []):
            raise ValueError(f"Missing expected columns in {path}")
        rows = {}
        for row in reader:
            key = row["FlyBaseID"]
            if not key or key in rows:
                raise ValueError(f"Missing/duplicate FlyBaseID in {path}: {key}")
            rows[key] = row
        return rows


def numerical_match(a, b, tolerance):
    # No absolute tolerance: even very small p-values must agree relatively.
    return math.isclose(float(a), float(b), rel_tol=tolerance, abs_tol=0.0)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("original", type=Path)
    parser.add_argument("regenerated", type=Path)
    parser.add_argument("--rtol", type=float, default=1e-7)
    args = parser.parse_args()
    if args.rtol < 0 or not math.isfinite(args.rtol):
        parser.error("--rtol must be finite and nonnegative")
    root = Path(__file__).resolve().parents[1]
    with (root / "metadata/contrasts.tsv").open() as stream:
        comparisons = [r["comparison"] for r in csv.DictReader(stream, delimiter="\t")]
    problems = 0
    for comparison in comparisons:
        for kind in ("All", "Up", "Dn"):
            name = f"{comparison}_{kind}_nc.txt"
            try:
                a, b = read_table(args.original / name), read_table(args.regenerated / name)
                only_a, only_b = a.keys() - b.keys(), b.keys() - a.keys()
                changed = []
                for key in a.keys() & b.keys():
                    x, y = a[key], b[key]
                    if x["regulation"] != y["regulation"] or not all(
                        numerical_match(x[col], y[col], args.rtol) for col in ("logFC", "PValue", "FDR")
                    ):
                        changed.append(key)
                failed = bool(only_a or only_b or changed)
                problems += int(failed)
                print(f"{'FAIL' if failed else 'PASS'}\t{name}\toriginal={len(a)}\tnew={len(b)}\tmissing={len(only_a)}\textra={len(only_b)}\tchanged={len(changed)}")
                if failed:
                    print("  Example affected IDs:", ", ".join(sorted(set(only_a) | set(only_b) | set(changed))[:10]))
            except (OSError, ValueError, TypeError) as exc:
                problems += 1
                print(f"FAIL\t{name}\t{exc}")
    print(f"{problems} of {len(comparisons)*3} exports failed or could not be compared.")
    return int(problems > 0)


if __name__ == "__main__":
    raise SystemExit(main())
