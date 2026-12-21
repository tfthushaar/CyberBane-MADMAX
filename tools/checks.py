"""MADMAX's build checks, the same ones every repo in the CyberBane family runs.

Run from the repository root:  python -I tools/checks.py
Exits 1 if any check fails. Each check prints one line, and a line per problem it found.

  removed    every .reds file the repo has ever had still exists (a retired script becomes a stub; installing over an old
             version never deletes files, so a deleted one would stay on players' installs)
  abilities  nothing grants an NPC a cyberware power, stim, cooling, charge jump, reinforcement call or quickhack
  wraps      a wrapped game event (cb func) calls wrappedMethod as a statement and never keeps or returns its value
  talk ids   no two talk actions share an id
  settings   every setting has a label and a description in the English, and is read somewhere outside its class
  mod settings  Mod Settings is called only from Core/Bridge.reds, and only to register or unregister MADMAX's own
             listener: its other calls take a mod's name, and Mod Settings 0.2.24 and older crash when asked about a
             mod they have no page for (CyberBane 3.0.6 crashed every 2.31 player that way)
  guide      every guide page fits CyberBane's Hub in English with room for longer languages (twenty lines of seventy
             letters with its parts), and every part (-How, -Do, -Tips, -Settings) belongs to a page
"""
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "src" / "r6" / "scripts" / "CyberbaneMadmax"
SETTINGS = SRC / "Settings" / "Settings.reds"
ENGLISH = SRC / "Localization" / "en-us" / "English.reds"


def code_of(path: pathlib.Path) -> str:
    """The file without its comments, so a word in a comment never counts as code."""
    text = path.read_text(encoding="utf-8")
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    return re.sub(r"//[^\n]*", "", text)


def all_code() -> dict:
    return {p: code_of(p) for p in sorted(SRC.rglob("*.reds"))}


def check_removed() -> list:
    try:
        out = subprocess.run(["git", "log", "--all", "--name-only", "--pretty=format:", "--", "src"],
                             cwd=ROOT, capture_output=True, text=True, check=True).stdout
    except (OSError, subprocess.CalledProcessError):
        return []   # not a git checkout: nothing to compare against
    problems = []
    for line in sorted(set(out.split("\n"))):
        line = line.strip()
        if line.endswith(".reds") and not (ROOT / line).exists():
            problems.append(f"shipped script missing (make it a stub instead): {line}")
    return problems


FORBIDDEN = ["Kerenzikov", "Sandevistan", "SecondHeart", "Berserk", "OpticalCamo", "HealthMonitor", "Biomonitor",
             "CombatStim", "Cooling", "ChargeJump", "Reinforcement", "QuickHack"]


def check_abilities(code: dict) -> list:
    problems = []
    for path, text in code.items():
        for m in re.finditer(r't"Ability\.[A-Za-z0-9_]+"|AddAbility|GameplayAbility|ApplyAbility', text):
            problems.append(f"{path.relative_to(ROOT)}: grants an ability ({m.group(0)})")
        for word in FORBIDDEN:
            if re.search(r"\b" + word, text):
                problems.append(f"{path.relative_to(ROOT)}: names a forbidden power ({word})")
    return problems


def check_wraps(code: dict) -> list:
    problems = []
    for path, text in code.items():
        for m in re.finditer(r"@wrapMethod\([^)]*\)\s*(?:public |protected |private )?cb func [^{]*\{", text):
            depth, i = 1, m.end()
            while i < len(text) and depth:
                depth += {"{": 1, "}": -1}.get(text[i], 0)
                i += 1
            body = text[m.end():i]
            if re.search(r"(let\s+\w+\s*=|return)\s*wrappedMethod\(", body):
                problems.append(f"{path.relative_to(ROOT)}: a wrapped event keeps or returns wrappedMethod's value")
    return problems


def check_talk_ids(code: dict) -> list:
    ids = {}
    problems = []
    for path, text in code.items():
        for m in re.finditer(r"func (MMTalkAct\w*)\(\)\s*->\s*Int32\s*=\s*(\d+)", text):
            name, value = m.group(1), int(m.group(2))
            if value in ids:
                problems.append(f"talk action id {value} used by {ids[value]} and {name}")
            ids[value] = name
    return problems


def check_settings(code: dict) -> list:
    problems = []
    english = set(re.findall(r'this\.Text\(\s*"([^"]+)"', ENGLISH.read_text(encoding="utf-8")))
    settings_text = SETTINGS.read_text(encoding="utf-8")
    blocks = re.findall(r'((?:\s*@runtimeProperty\([^)]*\)\s*)+)\s*public let (\w+)\s*:', settings_text)
    others = "\n".join(t for p, t in code.items() if p != SETTINGS)
    for annotations, field in blocks:
        for prop in ("displayName", "description"):
            m = re.search(r'"ModSettings\.' + prop + r'",\s*"([^"]+)"', annotations)
            if not m:
                problems.append(f"setting {field} has no {prop}")
            elif m.group(1) not in english:
                problems.append(f"setting {field}: {prop} key {m.group(1)} is not in the English")
        if not re.search(r"\.\s*" + field + r"\b", others):
            problems.append(f"setting {field} is never read: changing it would do nothing")
    if not blocks:
        problems.append("no settings found")
    return problems


MOD_SETTINGS_FILE = SRC / "Core" / "Bridge.reds"
MOD_SETTINGS_ALLOWED = {"RegisterListenerToClass", "RegisterListenerToModifications",
                        "UnregisterListenerToClass", "UnregisterListenerToModifications"}


def check_mod_settings(code: dict) -> list:
    problems = []
    for path, text in code.items():
        where = path.relative_to(SRC).as_posix()
        for no, line in enumerate(text.splitlines(), 1):
            for call in re.findall(r"\bModSettings\.(\w+)\s*\(", line):
                if path != MOD_SETTINGS_FILE:
                    problems.append(f"{where}:{no}: calls Mod Settings ({call}) outside Core/Bridge.reds")
                elif call not in MOD_SETTINGS_ALLOWED:
                    problems.append(f"{where}:{no}: calls Mod Settings' {call}, which can crash it for a mod it lacks")
    return problems


GUIDE_LINES, GUIDE_WIDTH = 20, 70   # CyberBane's room for a page (its tools/check_loc.py)


def guide_lines(english: dict, page: str) -> int:
    lines = [english.get(page + "-Text", "")]
    for part in ("How", "Do", "Tips", "Settings"):
        points = [p for p in english.get(f"{page}-{part}", "").split("\\n") if p]
        if points:
            lines += ["", "HEADING"] + ["- " + p for p in points]
    total = 0
    for line in lines:
        total += 1
        run = 0
        for word in line.replace('\\"', '"').split(" "):
            need = len(word) if run == 0 else run + 1 + len(word)
            if need > GUIDE_WIDTH:
                total += 1
                need = len(word)
            run = need
    return total


def check_guide() -> list:
    problems = []
    english = dict(re.findall(r'this\.Text\(\s*"([^"]+)"\s*,\s*"((?:[^"\\]|\\.)*)"\s*\)', ENGLISH.read_text(encoding="utf-8")))
    pages = [k[:-5] for k in english if k.startswith("CyberbaneMadmax-Guide-") and k.endswith("-Text")]
    for page in pages:
        n = guide_lines(english, page)
        if n > GUIDE_LINES:
            problems.append(f"{page} takes {n} lines on the Hub with its parts, over {GUIDE_LINES}")
    for key in english:
        part = re.match(r"(CyberbaneMadmax-Guide-.+)-(?:How|Do|Tips|Settings)$", key)
        if part and part.group(1) not in pages:
            problems.append(f"{key} belongs to no page")
    if not pages:
        problems.append("no guide pages found")
    return problems


def main() -> int:
    code = all_code()
    failed = 0
    for name, problems in (("removed", check_removed()), ("abilities", check_abilities(code)),
                           ("wraps", check_wraps(code)), ("talk ids", check_talk_ids(code)),
                           ("settings", check_settings(code)), ("mod settings", check_mod_settings(code)),
                           ("guide", check_guide())):
        print(f"{name}: {'ok' if not problems else str(len(problems)) + ' problem(s)'}")
        for p in problems:
            print(f"  {p}")
        failed += len(problems)
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
