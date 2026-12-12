#!/usr/bin/env python3
"""Fail the build when a pulled weed grows back.

Each check names the fix in its error. `--self-test` replays the historical
mistakes (tracked xcuserdata, the day-name array, the closing-soon comment,
the SeedLoader forwarder, the duplicate accent color, the broken
CONTRIBUTING link, and a zero-length hours range) and expects them to fail.
"""

from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

# Patterns that must stay in .gitignore. gitignore alone does not drop files
# that are already tracked; the tracked-file check below is what fails CI.
REQUIRED_GITIGNORE = (
    "seed-work/",
    ".DS_Store",
    "xcuserdata/",
    "*.xcuserstate",
    "DerivedData/",
    "__pycache__/",
)

JUNK_RES = (
    re.compile(r"(^|/)xcuserdata/"),
    re.compile(r"\.xcuserstate$"),
    re.compile(r"\.xcscmblueprint$"),
    re.compile(r"\.xccheckout$"),
    re.compile(r"(^|/)\.DS_Store$"),
    re.compile(r"(^|/)DerivedData/"),
    re.compile(r"\.moved-aside$"),
    re.compile(r"\.hmap$"),
    re.compile(r"\.ipa$"),
    re.compile(r"\.dSYM($|/)"),
    re.compile(r"\.pbxuser$"),
    re.compile(r"\.mode1v3$"),
    re.compile(r"\.mode2v3$"),
    re.compile(r"\.perspectivev3$"),
    re.compile(r"(^|/)xcdebugger/"),
    re.compile(r"timeline\.xctimeline$"),
    re.compile(r"(^|/)playground\.xcworkspace/"),
    re.compile(r"(^|/)\.build/"),
    re.compile(r"(^|/)__pycache__/"),
    re.compile(r"\.pyc$"),
)

JUNK_FIX = (
    "Untrack it with `git rm --cached` and ignore it in .gitignore. "
    "Do not commit Xcode user state (xcuserdata/, *.xcuserstate), "
    ".DS_Store, or DerivedData."
)

# Words that mark a comment as a constraint rather than a label.
CONSTRAINT_WORDS = {
    "not",
    "never",
    "only",
    "must",
    "unless",
    "because",
    "skip",
    "avoid",
    "without",
    "instead",
    "otherwise",
    "except",
    "until",
    "nil",
    "dont",
    "already",
    "missing",
    "incomplete",
    "closed",
    "no",
}

COMMENT_STOPWORDS = {
    "a",
    "an",
    "the",
    "for",
    "and",
    "or",
    "to",
    "of",
    "on",
    "in",
    "with",
    "via",
}

COMMENT_FIX = (
    "Delete it, or rewrite it as a constraint the code does not already state "
    "(what must stay true, and what breaks if it does not)."
)

HISTORICAL_JUNK = (
    "TerminalEats.xcodeproj/project.xcworkspace/xcuserdata/jeremeabernathy.xcuserdatad/UserInterfaceState.xcuserstate",
    "TerminalEats.xcodeproj/xcuserdata/jeremeabernathy.xcuserdatad/xcschemes/xcschememanagement.plist",
    ".DS_Store",
    "DerivedData/Build/Products/Debug/TerminalEats.app",
)

DAY_NAME_ARRAY = '["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]'


def junk_paths(paths: list[str]) -> list[str]:
    found = []
    for path in paths:
        if not any(pattern.search(path) for pattern in JUNK_RES):
            continue
        if "__pycache__" in path or path.endswith(".pyc"):
            found.append(
                f"{path}: Python bytecode is generated. Delete it and keep __pycache__/ and *.pyc in .gitignore."
            )
        else:
            found.append(f"{path}: generated or user-specific file is tracked. {JUNK_FIX}")
    return found


def gitignore_errors(text: str) -> list[str]:
    missing = [pattern for pattern in REQUIRED_GITIGNORE if pattern not in text]
    if not missing:
        return []
    listed = ", ".join(missing)
    return [
        ".gitignore is missing "
        f"{listed}. Add them so Xcode user files, .DS_Store, and DerivedData "
        "are not committed again. seed-work/ stays ignored too."
    ]


def tracked_paths() -> list[str]:
    result = subprocess.run(
        ["git", "ls-files", "-z"],
        cwd=ROOT,
        check=True,
        capture_output=True,
    )
    return [path.decode() for path in result.stdout.split(b"\0") if path]


def comment_words(text: str) -> list[str]:
    normalized = text.replace("'", "")
    words = re.findall(r"[A-Za-z0-9]+", normalized)
    return [word.lower() for word in words if word.lower() not in COMMENT_STOPWORDS and not word.isdigit()]


def camel_tokens(text: str) -> set[str]:
    tokens = set()
    for ident in re.findall(r"[A-Za-z_][A-Za-z0-9_]*", text):
        parts = re.findall(r"[A-Z]+(?![a-z])|[A-Z]?[a-z]+|[0-9]+", ident)
        tokens.update(part.lower() for part in parts)
        tokens.add(ident.lower())
    return tokens


def word_in_tokens(word: str, tokens: set[str]) -> bool:
    if word in tokens:
        return True
    if len(word) > 3 and word.endswith("s") and word[:-1] in tokens:
        return True
    return False


def is_exempt_comment(comment: str) -> bool:
    # One quoted nickname ("open now") is still a label. Two or more quoted
    # tokens are an example list ("T4", "B", "INTL"), and e.g. marks an example.
    if re.search(r"\be\.g\b", comment, re.IGNORECASE) or comment.count('"') >= 4:
        return True
    words = set(comment_words(comment))
    return bool(words & CONSTRAINT_WORDS)


def comment_errors(path: str, text: str) -> list[str]:
    errors = []
    lines = text.splitlines()
    for index, line in enumerate(lines):
        if "closing soon" in line.lower():
            errors.append(
                f"{path}:{index + 1}: comment says \"closing soon\", but no such state exists. "
                "teAccentRed means closed, a tight layover, or re-security. Delete the comment."
            )

        match = re.match(r"^(\s*)//(?![/!])\s?(.*)$", line)
        trailing = False
        if match and line.strip().startswith("//"):
            comment = match.group(2).strip()
            code_context = next_code_lines(lines, index + 1, 3)
        else:
            code, sep, comment = line.partition("//")
            if not sep or comment.startswith("/") or comment.startswith("!"):
                continue
            trailing = True
            comment = comment.strip()
            code_context = [code]

        if not comment or comment.startswith("MARK"):
            continue
        if is_exempt_comment(comment):
            continue

        words = comment_words(comment)
        if not words:
            continue

        if len(words) <= 4:
            errors.append(f"{path}:{index + 1}: comment restates the code (`{comment}`). {COMMENT_FIX}")
            continue

        if trailing:
            continue

        tokens: set[str] = set()
        for code_line in code_context:
            tokens |= camel_tokens(code_line)
        if not tokens or not word_in_tokens(words[0], tokens):
            continue
        matched = sum(1 for word in words if word_in_tokens(word, tokens))
        if matched >= 2:
            errors.append(f"{path}:{index + 1}: comment restates the code (`{comment}`). {COMMENT_FIX}")
    return errors


def next_code_lines(lines: list[str], start: int, count: int) -> list[str]:
    found = []
    for line in lines[start:]:
        stripped = line.strip()
        if not stripped or stripped.startswith("//"):
            continue
        found.append(line)
        if len(found) == count:
            break
    return found


def swift_text_errors(path: str, text: str) -> list[str]:
    errors = []
    if re.search(r'\[\s*"Sun"\s*,\s*"Mon"\s*,\s*"Tue"', text):
        errors.append(
            f"{path}: weekday names are a parallel array. "
            "Use Weekday.shortName. Weekday is Sunday-based (raw value 0) and is the only day lookup."
        )
    if re.search(r"subscript\s*\(\s*safe\b", text):
        errors.append(
            f"{path}: Array[safe:] only existed to index the day-name array. "
            "Delete it and use Weekday.shortName."
        )
    if re.search(r"\bdayIndex\s*:\s*Int\b", text):
        errors.append(
            f"{path}: dayIndex must be Weekday, not Int. "
            "Weekday encodes Sunday = 0 and owns shortName, so a comment and a parallel name table cannot drift."
        )
    if not path.endswith("Airport.swift") and re.search(r'code\s*==\s*"ATL"', text):
        errors.append(
            f'{path}: launch airport is Airport.launch. Do not repeat code == "ATL". '
            "One lookup keeps Discover, Map, and My Flight on the same airport."
        )
    if re.search(r"try\?\s*(?:[A-Za-z_][A-Za-z0-9_]*\.)?fetchCount\b", text):
        errors.append(
            f"{path}: do not treat a failed restaurant count as zero (`try? fetchCount`). "
            "That re-seeds on top of a store that could not be read. Use `try` and let loadSync throw."
        )
    errors.extend(forwarder_errors(path, text))
    errors.extend(comment_errors(path, text))
    return errors


def forwarder_errors(path: str, text: str) -> list[str]:
    errors = []
    type_pattern = re.compile(r"\b(actor|class|struct|enum)\s+([A-Za-z_][A-Za-z0-9_]*)\b")
    for match in type_pattern.finditer(text):
        kind, name = match.group(1), match.group(2)
        body = brace_body(text, match.end())
        if body is None:
            continue
        if kind == "actor" and actor_has_only_static_api(body):
            errors.append(
                f"{path}: actor {name} has only static methods, so it isolates nothing. "
                "Make it an enum (it cannot be instantiated) unless it gains real instance isolation. "
                "Delete any async method that only forwards to the sync one."
            )
        errors.extend(single_call_forwarders(path, body))
    return errors


def brace_body(text: str, open_from: int) -> str | None:
    start = text.find("{", open_from)
    end = brace_end(text, open_from)
    if start < 0 or end is None:
        return None
    return text[start + 1 : end - 1]


def actor_has_only_static_api(body: str) -> bool:
    func_matches = list(re.finditer(r"\bfunc\s+", body))
    if not func_matches:
        return False
    for match in func_matches:
        prefix = body[max(0, match.start() - 80) : match.start()]
        if not re.search(r"\bstatic\s+$", prefix):
            return False
    leftover = strip_function_bodies(body)
    for line in leftover.splitlines():
        code = re.sub(r"//.*", "", line).strip()
        if re.match(r"(?:(?:public|private|internal|fileprivate|open|final)\s+)*(?:var|let)\s+", code):
            if not code.startswith("static "):
                return False
    return True


def strip_function_bodies(body: str) -> str:
    result: list[str] = []
    index = 0
    while True:
        match = re.search(r"\bfunc\s+", body[index:])
        if not match:
            result.append(body[index:])
            break
        start = index + match.start()
        result.append(body[index:start])
        end = brace_end(body, index + match.end())
        if end is None:
            break
        index = end
    return "".join(result)


def brace_end(text: str, open_from: int) -> int | None:
    start = text.find("{", open_from)
    if start < 0:
        return None
    depth = 0
    for index in range(start, len(text)):
        char = text[index]
        if char == "{":
            depth += 1
        elif char == "}":
            depth -= 1
            if depth == 0:
                return index + 1
    return None


def single_call_forwarders(path: str, body: str) -> list[str]:
    errors = []
    for match in re.finditer(r"\bfunc\s+([A-Za-z_][A-Za-z0-9_]*)\b", body):
        func_body = brace_body(body, match.end())
        if func_body is None:
            continue
        if "{" in func_body or "}" in func_body:
            continue
        flattened = re.sub(r"//[^\n]*", "", func_body)
        flattened = re.sub(r"\s+", " ", flattened).strip()
        if re.fullmatch(
            r"(?:try\??\s+|try!\s+|await\s+|return\s+)*[A-Za-z_][A-Za-z0-9_]*\([^()]*\)",
            flattened,
        ):
            errors.append(
                f"{path}: `{match.group(1)}` only forwards to another call. "
                "Delete the wrapper and call that method directly."
            )
    return errors


def markdown_link_errors(path: Path, text: str) -> list[str]:
    errors = []
    base = path.parent
    targets = re.findall(r"\[[^\]]*\]\(([^)]+)\)", text)
    targets += re.findall(r"<img[^>]+src=[\"']([^\"']+)[\"']", text)
    for raw in targets:
        target = raw.strip().split()[0]
        if not target or target.startswith("#") or re.match(r"^[a-z][a-z0-9+.-]*:", target, re.I):
            continue
        target = target.split("#", 1)[0].split("?", 1)[0]
        if not target:
            continue
        resolved = (base / target).resolve()
        if not resolved.exists():
            errors.append(
                f"{path.relative_to(ROOT)}: broken relative link `{raw}`. "
                "Add the file or remove the link."
            )
    return errors


def colorset_findings(contents: dict[str, str], referenced: set[str]) -> list[str]:
    errors = []
    normalized = {name: re.sub(r"\s+", "", payload) for name, payload in contents.items()}
    for name in normalized:
        if name not in referenced:
            errors.append(
                f"Assets.xcassets/{name}.colorset: colorset `{name}` is not referenced by Color(\"{name}\") "
                "or ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME. "
                "Delete it. Do not keep a second copy of Accent (the app accent is the Accent colorset)."
            )
    seen: dict[str, str] = {}
    for name, payload in normalized.items():
        if payload in seen:
            errors.append(
                f"Assets.xcassets/{name}.colorset: identical contents to {seen[payload]}.colorset. "
                "Delete the unreferenced copy instead of keeping two names for one color."
            )
        else:
            seen[payload] = name
    return errors


def colorset_errors(catalog: Path) -> list[str]:
    if not catalog.exists():
        return []
    referenced = set()
    for swift in (ROOT / "TerminalEats").rglob("*.swift"):
        referenced.update(re.findall(r'Color\(\s*"([^"]+)"\s*\)', swift.read_text()))
    pbx = ROOT / "TerminalEats.xcodeproj" / "project.pbxproj"
    if pbx.exists():
        referenced.update(
            re.findall(r"ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = ([A-Za-z0-9_]+);", pbx.read_text())
        )
    contents = {
        folder.name.removesuffix(".colorset"): (folder / "Contents.json").read_text()
        for folder in sorted(catalog.glob("*.colorset"))
    }
    return colorset_findings(contents, referenced)


def hours_errors(restaurant_id: str, hours: list[dict]) -> list[str]:
    errors = []
    days = [entry.get("dayIndex") for entry in hours]
    if sorted(days) != list(range(7)):
        errors.append(
            f"{restaurant_id}: openingHours must list each weekday 0...6 once "
            "(Weekday raw values, Sunday = 0). "
            "Restaurant.isOpenNow treats a missing day as open; do not rely on that in the seed."
        )
    for entry in hours:
        day = entry.get("dayIndex")
        try:
            open_hour = int(entry["openHour"])
            open_minute = int(entry["openMinute"])
            close_hour = int(entry["closeHour"])
            close_minute = int(entry["closeMinute"])
        except (KeyError, TypeError, ValueError):
            errors.append(f"{restaurant_id}: day {day} hours must be integers. Fix the seed entry.")
            continue
        if not (0 <= open_hour <= 23 and 0 <= close_hour <= 23 and 0 <= open_minute <= 59 and 0 <= close_minute <= 59):
            errors.append(
                f"{restaurant_id}: day {day} clock fields are out of range. "
                "Use 24-hour hours 0...23 and minutes 0...59."
            )
            continue
        open_total = open_hour * 60 + open_minute
        close_total = close_hour * 60 + close_minute
        if open_total == close_total:
            if (open_hour, open_minute, close_hour, close_minute) != (0, 0, 0, 0):
                errors.append(
                    f"{restaurant_id}: day {day} has a zero-length window that is not 00:00–00:00. "
                    "DayHours.isClosedAllDay treats only 00:00–00:00 as closed "
                    "(Chick-fil-A Sunday uses that). Do not use another equal open and close to mean 24 hours."
                )
        elif close_total < open_total:
            errors.append(
                f"{restaurant_id}: day {day} closes before it opens. "
                "DayHours.isOpen assumes close is later the same day. "
                "Extend isOpen before seeding an overnight range."
            )
    return errors


def seed_errors(payload: object) -> list[str]:
    if not isinstance(payload, list):
        return ["seed_restaurants.json must be a JSON array of restaurants."]
    errors = []
    for restaurant in payload:
        if not isinstance(restaurant, dict):
            errors.append("seed entry is not an object.")
            continue
        restaurant_id = str(restaurant.get("id", "<missing id>"))
        errors.extend(hours_errors(restaurant_id, restaurant.get("openingHours") or []))
    return errors


def collect_repo_errors() -> list[str]:
    errors = []
    gitignore = ROOT / ".gitignore"
    errors.extend(gitignore_errors(gitignore.read_text() if gitignore.exists() else ""))
    errors.extend(junk_paths(tracked_paths()))

    for swift in sorted((ROOT / "TerminalEats").rglob("*.swift")):
        errors.extend(swift_text_errors(str(swift.relative_to(ROOT)), swift.read_text()))

    for markdown in sorted(ROOT.rglob("*.md")):
        if ".git" in markdown.parts:
            continue
        errors.extend(markdown_link_errors(markdown, markdown.read_text()))

    errors.extend(colorset_errors(ROOT / "TerminalEats" / "Resources" / "Assets.xcassets"))

    seed_path = ROOT / "TerminalEats" / "Resources" / "seed_restaurants.json"
    errors.extend(seed_errors(json.loads(seed_path.read_text())))
    return errors


def self_test() -> int:
    failures = []

    def expect_fail(label: str, errors: list[str], needle: str) -> None:
        if not any(needle in error for error in errors):
            failures.append(f"{label}: expected an error containing {needle!r}, got {errors}")

    def expect_pass(label: str, errors: list[str]) -> None:
        if errors:
            failures.append(f"{label}: expected no errors, got {errors}")

    expect_fail("historical xcuserstate", junk_paths(list(HISTORICAL_JUNK)), "UserInterfaceState.xcuserstate")
    expect_fail("historical scheme plist", junk_paths(list(HISTORICAL_JUNK)), "xcschememanagement.plist")
    expect_fail("DS_Store", junk_paths(list(HISTORICAL_JUNK)), ".DS_Store")
    expect_fail("DerivedData", junk_paths(list(HISTORICAL_JUNK)), "DerivedData")
    expect_fail(
        "pycache",
        junk_paths(["scripts/__pycache__/check_gardening.cpython-312.pyc"]),
        "Python bytecode",
    )
    expect_pass("source file path", junk_paths(["TerminalEats/Domain/Models/Restaurant.swift"]))
    expect_fail("thin gitignore", gitignore_errors("seed-work/\n"), "xcuserdata/")
    expect_pass("full gitignore", gitignore_errors("\n".join(REQUIRED_GITIGNORE) + "\n"))

    hero = "                    // Hero\n                    heroSection\n"
    expect_fail("hero label", comment_errors("RestaurantDetailView.swift", hero), "restates")
    constraint = (
        "        // A non-empty store means the seed already ran. Do not insert again.\n"
        "        guard count == 0 else { return }\n"
    )
    expect_pass("constraint comment", comment_errors("SeedLoader.swift", constraint))
    iata = '    let code: String          // IATA e.g. "ORD"\n'
    expect_pass("iata example", comment_errors("Airport.swift", iata))
    closing = '    static let teAccentRed = Color("AccentRed")       // "closing soon"\n'
    expect_fail("closing soon", comment_errors("Colors.swift", closing), "closing soon")
    open_now = '    static let teAccentGreen = Color("AccentGreen")     // "open now"\n'
    expect_fail("open now nickname", comment_errors("Colors.swift", open_now), "restates")

    day_lookup = (
        "extension Array {\n"
        "    subscript(safe index: Int) -> Element? {\n"
        f"        {DAY_NAME_ARRAY}[safe: index] ?? \"—\"\n"
        "    }\n"
        "}\n"
    )
    expect_fail("day-name array", swift_text_errors("RestaurantDetailView.swift", day_lookup), "Weekday.shortName")
    expect_fail("safe subscript", swift_text_errors("RestaurantDetailView.swift", day_lookup), "Array[safe:]")
    expect_fail(
        "raw dayIndex",
        swift_text_errors("Restaurant.swift", "var dayIndex: Int   // 0 = Sunday\n"),
        "dayIndex must be Weekday",
    )
    expect_fail(
        "copied ATL lookup",
        swift_text_errors("DiscoverView.swift", 'Airport.all.first(where: { $0.code == "ATL" })\n'),
        "Airport.launch",
    )
    expect_pass(
        "launch lookup in Airport",
        swift_text_errors("Airport.swift", 'static var launch: Airport? { find("ATL") }\n'),
    )

    actor = """
actor SeedLoader {
    static func loadIfNeeded(into modelContext: ModelContext) async throws {
        try loadSync(into: modelContext)
    }
    static func loadSync(into modelContext: ModelContext) throws {}
}
"""
    expect_fail("static actor", swift_text_errors("SeedLoader.swift", actor), "isolates nothing")
    expect_fail("forwarder", swift_text_errors("SeedLoader.swift", actor), "only forwards")
    expect_fail(
        "swallowed fetch count",
        swift_text_errors("SeedLoader.swift", "let count = (try? modelContext.fetchCount(descriptor)) ?? 0\n"),
        "try? fetchCount",
    )

    link_root = ROOT / "README.md"
    expect_fail(
        "missing CONTRIBUTING.md",
        markdown_link_errors(link_root, "See [CONTRIBUTING.md](CONTRIBUTING.md).\n"),
        "CONTRIBUTING.md",
    )
    # Accent.colorset and AccentColor.colorset were byte-identical, and only Accent is referenced.
    accent_json = (
        '{ "colors" : [ { "color" : { "color-space" : "srgb", "components" : '
        '{ "alpha" : "1.000", "blue" : "0.196", "green" : "0.706", "red" : "1.000" } } } ] }'
    )
    expect_fail(
        "duplicate AccentColor",
        colorset_findings({"Accent": accent_json, "AccentColor": accent_json}, {"Accent"}),
        "AccentColor",
    )
    expect_fail(
        "identical accent contents",
        colorset_findings({"Accent": accent_json, "AccentColor": accent_json}, {"Accent"}),
        "identical contents",
    )
    expect_pass("referenced accent only", colorset_findings({"Accent": accent_json}, {"Accent"}))

    closed_sunday = [
        {"dayIndex": day, "openHour": 0, "openMinute": 0, "closeHour": 0, "closeMinute": 0}
        if day == 0
        else {"dayIndex": day, "openHour": 6, "openMinute": 0, "closeHour": 21, "closeMinute": 0}
        for day in range(7)
    ]
    expect_pass("closed sunday", hours_errors("ont-chick-fil-a-terminal-2", closed_sunday))
    bogus = [dict(entry) for entry in closed_sunday]
    bogus[0] = {"dayIndex": 0, "openHour": 12, "openMinute": 0, "closeHour": 12, "closeMinute": 0}
    expect_fail("noon-to-noon", hours_errors("example", bogus), "00:00–00:00")
    overnight = [dict(entry) for entry in closed_sunday]
    overnight[1] = {"dayIndex": 1, "openHour": 22, "openMinute": 0, "closeHour": 2, "closeMinute": 0}
    expect_fail("overnight", hours_errors("example", overnight), "closes before it opens")

    if failures:
        print("self-test failed:", file=sys.stderr)
        for failure in failures:
            print(f"- {failure}", file=sys.stderr)
        return 1
    print(
        "self-test passed: historical xcuserdata, .DS_Store, DerivedData, "
        "the day-name array, dayIndex: Int, closing-soon, the static SeedLoader actor, "
        "the loadIfNeeded forwarder, try? fetchCount, the broken CONTRIBUTING.md link, "
        "the duplicate AccentColor colorset, and noon-to-noon hours are all still rejected."
    )
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--self-test",
        action="store_true",
        help="replay the historical weeds and require the checks to reject them",
    )
    args = parser.parse_args()
    if args.self_test:
        return self_test()

    errors = collect_repo_errors()
    if not errors:
        print("gardening checks passed")
        return 0
    print(f"{len(errors)} gardening check(s) failed:", file=sys.stderr)
    for error in errors:
        print(f"- {error}", file=sys.stderr)
    return 1


if __name__ == "__main__":
    sys.exit(main())
