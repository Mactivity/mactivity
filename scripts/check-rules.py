#!/usr/bin/env python3
"""Project rules that a regex over one Swift file can't check (part of `make lint`).

Each check prints what is wrong and how to put it right, and the script fails if any did.
"""
import glob
import json
import re
import sys

problems = []


def read(path):
    with open(path, encoding="utf-8") as handle:
        return handle.read()


def dependencies():
    """Only GRDB and Sparkle. Anything else needs the maintainer's yes first."""
    allowed = {"github.com/groue/GRDB.swift", "github.com/sparkle-project/Sparkle"}
    for path in ("Packages/MactivityKit/Package.swift", "project.yml"):
        for url in re.findall(r"url:\s*\"?(https?://[^\s\"',)]+)", read(path)):
            name = re.sub(r"^https?://|\.git$", "", url)
            if name not in allowed:
                problems.append(f"{path}: {url} is not an approved dependency (GRDB, Sparkle). Ask the maintainer before adding one.")


def simulated_twins():
    """Every data-source protocol in Core has a fake in Simulated, so previews, tests and
    Simulated data mode never need the real one."""
    # Protocols that are not data sources, or whose fake lives beside its tests. Don't add to this.
    exempt = {"AppLaunchStore", "RecordedAppsStore", "AudioChangeFailure", "HistoryExporting", "BuildHistoryStore"}
    core = "".join(read(path) for path in glob.glob("Packages/MactivityKit/Sources/Core/*.swift"))
    simulated = "".join(read(path) for path in glob.glob("Packages/MactivityKit/Sources/Simulated/**/*.swift", recursive=True))
    for name in re.findall(r"^public protocol (\w+)", core, re.M):
        conforms = re.search(r"(struct|class|actor|enum|extension) \w+[^{\n]*:[^{\n]*\b" + name + r"\b", simulated)
        if name not in exempt and not conforms:
            problems.append(f"Core protocol {name} has no implementation in Sources/Simulated. Add a Simulated{name.removesuffix('Source')} one.")


def release_notes():
    """The update window and the website's changelog read one `- ` line per change."""
    for path in sorted(glob.glob("docs/releases/*.md")):
        for number, line in enumerate(read(path).splitlines(), 1):
            if line.strip() and not line.startswith("- "):
                problems.append(f"{path}:{number}: every line of release notes starts with \"- \".")


def catalog_languages():
    """Every string that ships is translated into all ten languages (docs/localization/README.md
    has the steps: translations/<lang>.json, then scripts/translations.py validate and import)."""
    languages = ["de", "fr", "es", "it", "pt-BR", "nl", "ja", "ko", "zh-Hans", "zh-Hant"]
    catalogs = glob.glob("App/**/*.xcstrings", recursive=True) + glob.glob("Widgets/**/*.xcstrings", recursive=True)
    catalogs += glob.glob("Packages/MactivityKit/Sources/**/*.xcstrings", recursive=True)
    for path in sorted(catalogs):
        for key, entry in json.loads(read(path))["strings"].items():
            if entry.get("extractionState") == "stale" or entry.get("shouldTranslate") is False:
                continue
            missing = [language for language in languages if language not in entry.get("localizations", {})]
            if missing:
                problems.append(f"{path}: \"{key}\" has no translation for {', '.join(missing)}.")


for check in (dependencies, simulated_twins, release_notes, catalog_languages):
    check()
for problem in problems:
    print(problem, file=sys.stderr)
sys.exit(1 if problems else 0)
