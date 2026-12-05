#!/usr/bin/env python3
"""Compare the complete static site trees produced by Roma and Bazel."""

import argparse
import hashlib
from pathlib import Path


def manifest(root: Path) -> dict[str, str]:
    if root.is_symlink() or not root.is_dir():
        raise ValueError(f"Expected a site output directory: {root}")

    entries = {}
    pending = [root]
    while pending:
        directory = pending.pop()
        for entry in directory.iterdir():
            name = entry.relative_to(root).as_posix()
            if entry.is_symlink():
                raise ValueError(f"Unexpected symbolic link in site output: {entry}")
            if entry.is_dir():
                entries[name] = "directory"
                pending.append(entry)
            elif entry.is_file():
                digest = hashlib.sha256()
                with entry.open("rb") as source:
                    for chunk in iter(lambda: source.read(1024 * 1024), b""):
                        digest.update(chunk)
                entries[name] = digest.hexdigest()
            else:
                raise ValueError(f"Unexpected file type in site output: {entry}")
    if not any(value != "directory" for value in entries.values()):
        raise ValueError(f"Site output contains no files: {root}")
    return entries


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("roma", type=Path)
    parser.add_argument("bazel", type=Path)
    args = parser.parse_args()

    try:
        roma = manifest(args.roma)
        bazel = manifest(args.bazel)
    except (OSError, ValueError) as error:
        parser.exit(1, f"{error}\n")

    if roma == bazel:
        print(f"Site trees match across {sum(value != 'directory' for value in roma.values())} files.")
        return 0
    for name in sorted(roma.keys() | bazel.keys()):
        if roma.get(name) != bazel.get(name):
            print(f"{name!r}: Roma {roma.get(name, 'missing')}, Bazel {bazel.get(name, 'missing')}")
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
