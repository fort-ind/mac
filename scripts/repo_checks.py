import io
import json
import plistlib
import re
import subprocess
import sys
import tokenize
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CATALOG = ROOT / "fort.desktop/Resources/Localizable.xcstrings"
SYMBOLS = ROOT / "fort.desktop/Core/Symbols.swift"
GLYPHS = Path("/System/Library/CoreServices/CoreGlyphs.bundle/Contents/Resources/name_availability.plist")

SWIFT_TOKEN = re.compile(
    r'(?P<raw>(?P<hashes>#+)"(?:"")?.*?"(?:"")?(?P=hashes))'
    r'|(?P<multi>"""(?:\\.|[^\\])*?""")'
    r'|(?P<string>"(?:\\\((?:[^()"]|"[^"\n]*"|\([^()]*\))*\)|\\.|[^"\\\n])*")'
    r"|(?P<comment>//[^\n]*|/\*.*?\*/)",
    re.S,
)
HASH_TOKEN = re.compile(r"""'[^'\n]*'|"(?:\\.|[^"\\])*"|(?P<comment>(?:(?<=\s)|^)#[^\n]*)""", re.S | re.M)
MARKUP_TOKEN = re.compile(r"(?P<comment><!--.*?-->)", re.S)

DISPLAY = re.compile(
    r'(?:\b(?:Text|Label|Button|Toggle|Menu|CommandMenu|Section|TextField|SecureField|Picker|Link|text)\(\s*(?:verbatim:\s*)?'
    r'|\.(?:help|navigationTitle|accessibilityLabel|accessibilityHint)\(\s*)'
    r'"((?:\\.|[^"\\\n])*)"'
)
SYMBOL_NAME = re.compile(r'\b(?:systemName|systemImage|systemSymbolName)\s*:\s*"')
TAHOE = re.compile(
    r"glassEffect|GlassEffectContainer|NSGlassEffectView|ToolbarSpacer|DefaultToolbarItem|ControlWidget"
    r"|UIDesignRequiresCompatibility|\.glass\b|\.glassProminent\b|macOS\s*\(?\s*26"
)


def repository_files():
    listing = subprocess.run(
        ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard"],
        cwd=ROOT, capture_output=True, check=True,
    ).stdout.decode()
    return sorted({ROOT / name for name in listing.split("\0") if name and (ROOT / name).is_file()})


def line_of(text, offset):
    return text.count("\n", 0, offset) + 1


def matched_comments(pattern, text):
    for match in pattern.finditer(text):
        if match.group("comment") is not None:
            yield match.start(), match.group("comment")


def comments(path, text):
    if path.suffix == ".py":
        for token in tokenize.generate_tokens(io.StringIO(text).readline):
            if token.type == tokenize.COMMENT:
                yield token.start[0]
    elif path.suffix in {".swift", ".xcconfig"}:
        for offset, _ in matched_comments(SWIFT_TOKEN, text):
            yield line_of(text, offset)
    elif path.suffix in {".sh", ".yml", ".yaml"}:
        for offset, comment in matched_comments(HASH_TOKEN, text):
            if not (offset == 0 and comment.startswith("#!")):
                yield line_of(text, offset)
    elif path.suffix in {".plist", ".entitlements"}:
        for offset, _ in matched_comments(MARKUP_TOKEN, text):
            yield line_of(text, offset)


def check_text(path, text, keys):
    for line in comments(path, text):
        yield line, "comment; reasons belong in .claude/rules/notes"
    if path.suffix in {".swift", ".plist"}:
        for match in TAHOE.finditer(text):
            yield line_of(text, match.start()), f"macOS 26 name: {match.group()}"
    if path.suffix == ".swift" and path.is_relative_to(ROOT / "fort.desktop"):
        for match in DISPLAY.finditer(text):
            if match.group(1) not in keys:
                yield line_of(text, match.start()), f"not a key in Localizable.xcstrings: {match.group(1)}"
        if path != SYMBOLS:
            for match in SYMBOL_NAME.finditer(text):
                yield line_of(text, match.start()), "symbol name outside Symbols.swift"


def check_source():
    keys = set(json.loads(CATALOG.read_text())["strings"])
    problems = []
    for path in repository_files():
        if path.suffix in {".swift", ".xcconfig", ".sh", ".yml", ".yaml", ".py", ".plist", ".entitlements"}:
            for line, problem in check_text(path, path.read_text(), keys):
                problems.append(f"{path.relative_to(ROOT)}:{line}: {problem}")
    return problems


def check_symbols():
    names = re.findall(r'case \w+ = "([^"]+)"', SYMBOLS.read_text())
    availability = plistlib.loads(GLYPHS.read_bytes())
    problems = [] if names else ["Symbols.swift: no symbols found"]
    for name in names:
        year = availability["symbols"].get(name)
        if year is None:
            problems.append(f"Symbols.swift: {name} is not an SF Symbol on this Mac")
            continue
        version = availability["year_to_release"][year]["macOS"]
        if tuple(map(int, version.split("."))) > (11, 0):
            problems.append(f"Symbols.swift: {name} needs macOS {version}")
    return problems


def main():
    checks = {"source": check_source, "symbols": check_symbols}
    if len(sys.argv) != 2 or sys.argv[1] not in checks:
        sys.exit("usage: repo_checks.py source|symbols")
    problems = checks[sys.argv[1]]()
    print("\n".join(problems), end="\n" if problems else "")
    sys.exit(1 if problems else 0)


main()
