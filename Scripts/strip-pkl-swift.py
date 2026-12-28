#!/usr/bin/env python3
"""Strip unused PklSwift runtime bindings from generated Swift token files.

Post-processes all `*.swift` files in the target directory emitted by
`pkl run @pkl.swift/gen.pkl`, removing:
- `import PklSwift`
- `PklRegisteredType` protocol conformances
- `public static let registeredIdentifier: String = ...` properties
- `public static func loadFrom(...)` methods and their doc comments

Fails with a non-zero exit code if any generated file still references
`PklSwift`, `ModuleSource`, `PklRegisteredType`, `registeredIdentifier`,
or `loadFrom`.
"""

from __future__ import annotations

import pathlib
import re
import sys

FORBIDDEN_PATTERNS: list[tuple[str, re.Pattern[str]]] = [
    ("PklSwift", re.compile(r"\bPklSwift\b")),
    ("ModuleSource", re.compile(r"\bModuleSource\b")),
    ("PklRegisteredType", re.compile(r"\bPklRegisteredType\b")),
    ("registeredIdentifier", re.compile(r"\bregisteredIdentifier\b")),
    ("loadFrom", re.compile(r"\bloadFrom\b")),
]

IMPORT_RE = re.compile(r"^[ \t]*import[ \t]+PklSwift[ \t]*\r?\n", re.MULTILINE)
REGISTERED_TYPE_LEADING_RE = re.compile(r"\bPklRegisteredType[ \t]*,[ \t]*")
REGISTERED_TYPE_TRAILING_RE = re.compile(r",[ \t]*PklRegisteredType\b")
REGISTERED_TYPE_ONLY_RE = re.compile(r":[ \t]*PklRegisteredType\b")
REGISTERED_ID_RE = re.compile(
    r"^[ \t]*public static let registeredIdentifier:[ \t]*String[ \t]*=[^\n]*\r?\n(?:[ \t]*\r?\n)?",
    re.MULTILINE,
)
LOAD_FROM_START_RE = re.compile(r"^[ \t]*public static func loadFrom\b")
DOC_COMMENT_RE = re.compile(r"^[ \t]*///")


def strip_load_from_methods(text: str) -> str:
    """Remove all `public static func loadFrom(...)` methods and their doc comments."""
    lines = text.splitlines(keepends=True)
    out: list[str] = []
    i = 0
    n = len(lines)

    while i < n:
        if LOAD_FROM_START_RE.match(lines[i]):
            # Remove immediately preceding doc comments for this loadFrom method.
            while out and DOC_COMMENT_RE.match(out[-1]):
                out.pop()
            # Remove blank lines separating the previous member from this loadFrom method.
            while out and out[-1].strip() == "":
                out.pop()

            # Skip the entire function signature and balanced-brace body.
            depth = 0
            seen_open_brace = False
            while i < n:
                line = lines[i]
                for ch in line:
                    if ch == "{":
                        depth += 1
                        seen_open_brace = True
                    elif ch == "}":
                        depth -= 1
                i += 1
                if seen_open_brace and depth == 0:
                    break

            # Skip any blank lines immediately following the removed method.
            while i < n and lines[i].strip() == "":
                i += 1
            continue

        out.append(lines[i])
        i += 1

    return "".join(out)


def strip_file_content(text: str) -> str:
    text = IMPORT_RE.sub("", text)
    text = REGISTERED_TYPE_LEADING_RE.sub("", text)
    text = REGISTERED_TYPE_TRAILING_RE.sub("", text)
    text = REGISTERED_TYPE_ONLY_RE.sub("", text)
    text = REGISTERED_ID_RE.sub("", text)
    text = strip_load_from_methods(text)
    return text


def verify_clean(path: pathlib.Path, text: str) -> list[str]:
    errors: list[str] = []
    for lineno, line in enumerate(text.splitlines(), start=1):
        for label, pattern in FORBIDDEN_PATTERNS:
            if pattern.search(line):
                errors.append(f"{path}:{lineno}: forbidden reference to `{label}`: {line.strip()}")
    return errors


def main(argv: list[str]) -> int:
    if len(argv) != 2:
        print(f"Usage: {argv[0]} <generated-swift-dir>", file=sys.stderr)
        return 2

    target_dir = pathlib.Path(argv[1])
    if not target_dir.is_dir():
        print(f"Error: directory not found: {target_dir}", file=sys.stderr)
        return 1

    swift_files = sorted(target_dir.glob("*.swift"))
    if not swift_files:
        print(f"Error: no Swift files found in {target_dir}", file=sys.stderr)
        return 1

    all_errors: list[str] = []
    for swift_file in swift_files:
        original = swift_file.read_text(encoding="utf-8")
        stripped = strip_file_content(original)
        if stripped != original:
            swift_file.write_text(stripped, encoding="utf-8")
        all_errors.extend(verify_clean(swift_file, stripped))

    if all_errors:
        print("Error: PklSwift references remain in generated files:", file=sys.stderr)
        for err in all_errors:
            print(f"  {err}", file=sys.stderr)
        return 1

    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
