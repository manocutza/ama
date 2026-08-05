#!/usr/bin/env python3
"""Extract O-NET Science (95) school vs national means from SbjStatbySchool PDFs."""

from __future__ import annotations

import argparse
import json
import re
from pathlib import Path

import fitz


def parse_row(lines: list[str], start_idx: int) -> dict | None:
    nums: list[float] = []
    j = start_idx + 1
    while j < len(lines) and len(nums) < 7:
        line = lines[j]
        if line == "*":
            j += 1
            continue
        if re.match(r"^(โรงเร|ขนาด|ท|จ.?งหว|เขต|ส.?งก|ภาค|ประเทศ|กระทรวง|ศธ|วตชา)", line):
            break
        if re.match(r"^[\d,]+\.?\d*$", line.replace(",", "")):
            nums.append(float(line.replace(",", "")))
        elif nums:
            break
        j += 1
    if len(nums) < 3:
        return None
    return {
        "max": nums[0],
        "min": nums[1],
        "mean": nums[2],
        "sd": nums[3] if len(nums) > 3 else None,
        "median": nums[4] if len(nums) > 4 else None,
        "mode": nums[5] if len(nums) > 5 else None,
        "n": int(nums[6]) if len(nums) > 6 else None,
    }


def extract_science(path: Path) -> dict:
    doc = fitz.open(path)
    full = "\n".join(page.get_text() for page in doc)
    doc.close()

    year = int(re.search(r"(255[1-9]|256[0-8])", path.name).group())
    idx = full.find("(95)")
    if idx < 0:
        raise ValueError(f"Science (95) not found in {path.name}")

    section = full[idx:]
    next_subj = re.search(r"\(9[6-8]\)", section[10:])
    if next_subj:
        section = section[: 10 + next_subj.start()]

    lines = [line.strip() for line in section.split("\n") if line.strip()]
    level_keys: dict[str, int] = {}
    for i, line in enumerate(lines):
        if line in ("โรงเรียน", "โรงเรรยน") or (
            re.match(r"^โรงเร", line) and "ขนาด" not in line and len(line) <= 12
        ):
            level_keys.setdefault("school", i)
        elif line == "ประเทศ":
            level_keys["national"] = i

    school = parse_row(lines, level_keys["school"])
    national = parse_row(lines, level_keys["national"])
    if not school or not national:
        raise ValueError(f"Could not parse school/national rows in {path.name}")

    return {
        "year": year,
        "ce_year": year - 543,
        "school_mean": school["mean"],
        "national_mean": national["mean"],
        "school_sd": school["sd"],
        "national_sd": national["sd"],
        "school_median": school["median"],
        "national_median": national["median"],
        "school_max": school["max"],
        "school_min": school["min"],
        "n_school": school["n"],
        "n_national": national["n"],
        "diff": round(school["mean"] - national["mean"], 2),
    }


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--pdf-dir",
        type=Path,
        default=Path("/home/ubuntu/.cursor/projects/workspace/uploads"),
        help="Directory containing SbjStatbySchool_*.pdf files",
    )
    parser.add_argument(
        "--out",
        type=Path,
        default=Path(__file__).resolve().parent / "data.json",
        help="Output JSON path",
    )
    args = parser.parse_args()

    rows = []
    for pdf in sorted(args.pdf_dir.glob("SbjStatbySchool_*.pdf")):
        row = extract_science(pdf)
        print(
            f"{row['year']}: school={row['school_mean']:.2f} "
            f"national={row['national_mean']:.2f} diff={row['diff']:+.2f}"
        )
        rows.append(row)

    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(rows, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"Wrote {len(rows)} rows -> {args.out}")


if __name__ == "__main__":
    main()
