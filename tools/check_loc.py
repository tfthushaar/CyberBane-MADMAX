"""Check MADMAX's localization: every key the code names is in the English, with as many slots as the code fills.

Run from the repository root:  python -I tools/check_loc.py
Exits 1 on any missing key or slot mismatch, so the build and validate scripts can stop on it.

What it reads:
  - English:  this.Text("Key", "value") in src/.../Localization/en-us/English.reds
  - Keys:     every n"CyberbaneMadmax-..." and "CyberbaneMadmax-..." literal in the other .reds files
  - Slots:    MMTf(n"Key", [a, b]) passes two slots, so the English must use {0} and {1} and nothing higher
It also lists English lines no code names (worth a look: a key built at run time is fine, a forgotten one is not).
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "src" / "r6" / "scripts" / "CyberbaneMadmax"
ENGLISH = SRC / "Localization" / "en-us" / "English.reds"

TEXT_RE = re.compile(r'this\.Text\(\s*"([^"]+)"\s*,\s*"((?:[^"\\]|\\.)*)"')
KEY_RE = re.compile(r'n?"(CyberbaneMadmax-[A-Za-z0-9-]+)"')
MMTF_RE = re.compile(r'MMTf\(\s*n"(CyberbaneMadmax-[A-Za-z0-9-]+)"\s*,\s*\[')
SLOT_RE = re.compile(r"\{(\d+)\}")


def count_args(text: str, start: int) -> int:
    """Count the top-level items of the array literal that opens at text[start] == '['."""
    depth = 0
    items = 0
    seen_any = False
    in_str = False
    i = start
    while i < len(text):
        c = text[i]
        if in_str:
            if c == "\\":
                i += 2
                continue
            if c == '"':
                in_str = False
        elif c == '"':
            in_str = True
            seen_any = True
        elif c in "[(":
            depth += 1
            if depth > 1:
                seen_any = True
        elif c in "])":
            depth -= 1
            if depth == 0:
                return items + (1 if seen_any else 0)
        elif c == "," and depth == 1:
            items += 1
        elif not c.isspace() and depth >= 1:
            seen_any = True
        i += 1
    return -1


def main() -> int:
    english = {}
    for key, value in TEXT_RE.findall(ENGLISH.read_text(encoding="utf-8")):
        if key in english:
            print(f"DUPLICATE English key: {key}")
        english[key] = value

    used = set()
    problems = 0
    for path in sorted(SRC.rglob("*.reds")):
        if path == ENGLISH:
            continue
        text = path.read_text(encoding="utf-8")
        for key in KEY_RE.findall(text):
            used.add(key)
            if key not in english:
                print(f"MISSING  {key}  ({path.relative_to(ROOT)})")
                problems += 1
        for m in MMTF_RE.finditer(text):
            key = m.group(1)
            passed = count_args(text, m.end() - 1)
            value = english.get(key)
            if value is None or passed < 0:
                continue
            slots = {int(s) for s in SLOT_RE.findall(value)}
            highest = max(slots) + 1 if slots else 0
            if highest != passed:
                print(f"SLOTS    {key}: the code passes {passed}, the English uses {highest}  ({path.relative_to(ROOT)})")
                problems += 1

    unused = sorted(k for k in english if k not in used)
    for key in unused:
        print(f"unused   {key}")
    print(f"{len(english)} English lines, {len(used)} keys named in code, {problems} problem(s), {len(unused)} unused.")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
