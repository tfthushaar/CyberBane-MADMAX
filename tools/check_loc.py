"""Check MADMAX's localization, so every line a player reads can be translated.

Run from the repository root:
  python -I tools/check_loc.py                      check
  python -I tools/check_loc.py --changed-since REF  also list keys added or changed since a git ref (for translators)
Exits 1 on any problem, so the build and validate scripts can stop on it.

What it checks, over src/r6/scripts/CyberbaneMadmax:
  - every key the code names (n"CyberbaneMadmax-..." or "CyberbaneMadmax-...") is defined in
    Localization/en-us/English.reds, and no key is defined twice;
  - MMTf(n"Key", [a, b]) passes as many slots as the English uses ({0} {1} ...), and a line read with MMT uses none;
  - every Define method of the English class is called from DefineTexts, and every call has its method.
A this.Text line outside the English file (the loader's own test package) defines its key there and is not a use.
It also lists English lines no code names: a key built at run time is fine, a forgotten one is not. A guide page's parts
(-How, -Do, -Tips, -Settings) are found by CyberBane from the page's key, so they count as named when the page is.
"""
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "src" / "r6" / "scripts" / "CyberbaneMadmax"
ENGLISH = SRC / "Localization" / "en-us" / "English.reds"

# A line: this.Text("Key", "text") or, for a female and a male V, this.Text("Key", "female", "male").
TEXT_RE = re.compile(r'this\.Text\(\s*"([^"]+)"\s*,\s*"((?:[^"\\]|\\.)*)"(?:\s*,\s*"((?:[^"\\]|\\.)*)")?\s*\)')
KEY_RE = re.compile(r'n?"(CyberbaneMadmax-[A-Za-z0-9-]+)"')
MMTF_RE = re.compile(r'MMTf\(\s*n"(CyberbaneMadmax-[A-Za-z0-9-]+)"\s*,\s*\[')
MMT_RE = re.compile(r'MMT\(\s*n"(CyberbaneMadmax-[A-Za-z0-9-]+)"\s*\)')
SLOT_RE = re.compile(r"\{(\d+)\}")
GUIDE_PART_RE = re.compile(r"(CyberbaneMadmax-Guide-.+)-(?:How|Do|Tips|Settings)$")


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


def english_lines(text: str) -> dict:
    out = {}
    for m in TEXT_RE.finditer(text):
        key = m.group(1)
        if key in out:
            print(f"DUPLICATE English key: {key}")
        out[key] = m.group(2) + (m.group(3) or "")
    return out


def check_defines(text: str) -> int:
    """Every Define method is called from DefineTexts, and every call has a method."""
    body = re.search(r"func DefineTexts\(\)[^{]*\{(.*?)\n  \}", text, re.S)
    called = set(re.findall(r"this\.(Define\w+)\(\)", body.group(1))) if body else set()
    defined = set(re.findall(r"private func (Define\w+)\(\)", text))
    problems = 0
    for name in sorted(defined - called):
        print(f"UNCALLED {name}: its lines never load")
        problems += 1
    for name in sorted(called - defined):
        print(f"NO METHOD {name}: DefineTexts calls it")
        problems += 1
    return problems


def changed_since(ref: str, english: dict) -> None:
    try:
        old_text = subprocess.run(["git", "show", f"{ref}:{ENGLISH.relative_to(ROOT).as_posix()}"], cwd=ROOT,
                                  capture_output=True, text=True, encoding="utf-8", check=True).stdout
    except (subprocess.CalledProcessError, OSError) as e:
        print(f"Could not read English.reds at {ref}: {e}")
        return
    old = {m.group(1): m.group(2) + (m.group(3) or "") for m in TEXT_RE.finditer(old_text)}
    added = sorted(k for k in english if k not in old)
    changed = sorted(k for k in english if k in old and old[k] != english[k])
    removed = sorted(k for k in old if k not in english)
    print(f"--- since {ref}: {len(added)} added, {len(changed)} changed, {len(removed)} removed")
    for k in added:
        print(f"added    {k}")
    for k in changed:
        print(f"changed  {k}")
    for k in removed:
        print(f"removed  {k}")


def main() -> int:
    english_text = ENGLISH.read_text(encoding="utf-8")
    english = english_lines(english_text)
    problems = check_defines(english_text)

    used = set()
    for path in sorted(SRC.rglob("*.reds")):
        if path == ENGLISH:
            continue
        text = path.read_text(encoding="utf-8")
        uses = "\n".join(line for line in text.split("\n") if 'this.Text("' not in line)
        for key in KEY_RE.findall(uses):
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
        for m in MMT_RE.finditer(text):
            value = english.get(m.group(1))
            if value is not None and SLOT_RE.search(value):
                print(f"SLOTS    {m.group(1)}: read with MMT, but the English has a slot  ({path.relative_to(ROOT)})")
                problems += 1

    for key in english:
        part = GUIDE_PART_RE.match(key)
        if part and part.group(1) in used:
            used.add(key)

    unused = sorted(k for k in english if k not in used)
    for key in unused:
        print(f"unused   {key}")
    if "--changed-since" in sys.argv:
        i = sys.argv.index("--changed-since")
        if i + 1 < len(sys.argv):
            changed_since(sys.argv[i + 1], english)
    print(f"{len(english)} English lines, {len(used)} keys named in code, {problems} problem(s), {len(unused)} unused.")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
