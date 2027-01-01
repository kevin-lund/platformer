#!/usr/bin/env python3
"""Factual Scope Receipt & Track-Lock Validator for Boss Studio JSON files.

Compares modified files under `game/resources/bosses/` against a base git ref,
verifies that no track listed in `locked_tracks` was modified, optionally enforces
explicit allowlists (`--allow-moves`, `--allow-tracks`), and prints a crisp
machine-verified Scope Receipt.
"""

from __future__ import annotations

import argparse
import json
import pathlib
import subprocess
import sys
from typing import Any

TRACK_KEYS = ("timing", "motion", "telegraph", "hitboxes", "projectiles", "art")


def _git_output(args: list[str]) -> str:
    res = subprocess.run(["git", *args], check=True, capture_output=True, text=True)
    return res.stdout


def _load_git_json(ref: str, rel_path: str) -> dict[str, Any] | None:
    proc = subprocess.run(
        ["git", "show", f"{ref}:{rel_path}"], capture_output=True, text=True, check=False
    )
    if proc.returncode != 0:
        return None
    return json.loads(proc.stdout)


def _changed_boss_files(base_ref: str) -> list[str]:
    out = _git_output(["diff", "--name-only", base_ref, "--", "game/resources/bosses"])
    untracked = _git_output(
        ["ls-files", "--others", "--exclude-standard", "--", "game/resources/bosses"]
    )
    files = sorted({line.strip() for line in (out + "\n" + untracked).splitlines() if line.strip()})
    return files


def main() -> int:
    parser = argparse.ArgumentParser(description="Verify Boss Studio edit scope and print receipt.")
    parser.add_argument("--base", default="HEAD", help="Git ref to diff against (default: HEAD)")
    parser.add_argument(
        "--allow-moves", default="", help="Comma-separated move IDs allowed to change"
    )
    parser.add_argument(
        "--allow-tracks", default="", help="Comma-separated track keys allowed to change"
    )
    args = parser.parse_args()

    allow_moves = {m.strip() for m in args.allow_moves.split(",") if m.strip()}
    allow_tracks = {t.strip() for t in args.allow_tracks.split(",") if t.strip()}

    changed_files = _changed_boss_files(args.base)
    if not changed_files:
        print("Scope Receipt: 0 boss files modified.")
        return 0

    violations: list[str] = []
    receipt_lines: list[str] = []

    for rel_path in changed_files:
        path = pathlib.Path(rel_path)
        if not path.exists():
            receipt_lines.append(f"- {rel_path}: DELETED")
            continue
        if path.suffix != ".json":
            receipt_lines.append(f"- {rel_path}: modified (non-JSON)")
            continue

        new_data = json.loads(path.read_text())
        old_data = _load_git_json(args.base, rel_path)

        # Check move files specifically for track-level diffs and padlocks.
        if path.parent.name == "moves":
            move_id = str(new_data.get("id", path.stem))
            if allow_moves and move_id not in allow_moves:
                violations.append(f"Move '{move_id}' modified outside --allow-moves.")

            if old_data is None:
                receipt_lines.append(f"- {rel_path} (move:{move_id}): NEW MOVE")
                continue

            old_locks = set(old_data.get("locked_tracks", []))
            touched_tracks = [k for k in TRACK_KEYS if old_data.get(k) != new_data.get(k)]
            untouched_tracks = [k for k in TRACK_KEYS if k not in touched_tracks]
            meta_changed = [
                k
                for k in ("display_name", "description", "locked_tracks")
                if old_data.get(k) != new_data.get(k)
            ]

            for track in touched_tracks:
                if track in old_locks:
                    violations.append(
                        f"Locked track '{track}' was modified in {rel_path} (padlock active)."
                    )
                if allow_tracks and track not in allow_tracks:
                    violations.append(
                        f"Track '{track}' modified in {rel_path} outside --allow-tracks."
                    )

            touched_str = ", ".join(touched_tracks + meta_changed) or "(formatting only)"
            untouched_str = ", ".join(untouched_tracks)
            receipt_lines.append(
                f"- {rel_path} (move:{move_id}): touched=[{touched_str}] | untouched=[{untouched_str}]"
            )
        else:
            if allow_moves:
                violations.append(f"Non-move file {rel_path} modified while --allow-moves is set.")
            receipt_lines.append(f"- {rel_path}: modified")

    print(f"Scope Receipt ({len(changed_files)} boss file(s) changed):")
    for line in receipt_lines:
        print(line)

    if violations:
        print("\nSCOPE VIOLATIONS:", file=sys.stderr)
        for v in violations:
            print(f"  - {v}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
