#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Checks the String Catalogs in Origami/Resources.

For every string in every catalog:

  * each language in LANGUAGES has a translation, marked "translated";
  * no value is empty;
  * the placeholders (%@, %lld, %1$@, ${applicationName}, ...) of each
    translation are the same set as the English source's, so a translation
    can reorder them with %1$@ but cannot drop, add or retype one.

OrigamiTests/LocalizationTests.swift makes the same checks on a Mac. This
script needs only Python 3, so it also runs in CI on Linux.

    python3 scripts/check-strings.py
"""

import json
import pathlib
import re
import sys
from collections import Counter

SOURCE = "en"
LANGUAGES = ["de", "fr", "es", "it", "ja", "zh-Hans", "tr", "fa", "ar"]
CATALOGS = ["Localizable.xcstrings", "AppShortcuts.xcstrings"]

# A printf-style specifier: optional position, flags, width, precision,
# length and conversion. "%%" is a literal per cent sign and is skipped.
SPECIFIER = re.compile(
    r"%(?:(\d+)\$)?([-+ 0#]*\d*(?:\.\d+)?(?:hh|h|ll|l|q|z|t|j)?[@dDiuUxXoOfFeEgGcCsSaAp])|%%"
)
# An App Shortcuts parameter, such as ${applicationName}.
TOKEN = re.compile(r"\$\{[A-Za-z_][A-Za-z0-9_]*\}")


def placeholders(text):
    """The placeholders in `text` as a multiset of (position, type)."""
    found = Counter()
    next_position = 1
    for match in SPECIFIER.finditer(text):
        if match.group(0) == "%%":
            continue
        if match.group(1):
            position = int(match.group(1))
        else:
            position = next_position
            next_position += 1
        found[(position, match.group(2))] += 1
    for token in TOKEN.findall(text):
        found[("token", token)] += 1
    return found


def values(localization):
    """The strings of one localization and their states."""
    if "stringUnit" in localization:
        unit = localization["stringUnit"]
        return [unit.get("value", "")], unit.get("state")
    if "stringSet" in localization:
        group = localization["stringSet"]
        return list(group.get("values", [])), group.get("state")
    return [], None


def check(path):
    errors = []
    catalog = json.loads(path.read_text(encoding="utf-8"))
    if catalog.get("sourceLanguage") != SOURCE:
        errors.append(f"{path.name}: sourceLanguage is not {SOURCE!r}")
    strings = catalog.get("strings", {})
    if not strings:
        errors.append(f"{path.name}: no strings")
    for key, entry in strings.items():
        localizations = entry.get("localizations", {})
        source_values, _ = values(localizations.get(SOURCE, {}))
        if not source_values:
            source_values = [key]
        expected = placeholders(source_values[0])
        for value in source_values:
            if placeholders(value) != expected:
                errors.append(f"{path.name}: {key!r}: English values disagree on placeholders")
        for language in LANGUAGES:
            where = f"{path.name}: {key!r} [{language}]"
            if language not in localizations:
                errors.append(f"{where}: missing")
                continue
            translated, state = values(localizations[language])
            if state != "translated":
                errors.append(f"{where}: state is {state!r}, not 'translated'")
            if not translated:
                errors.append(f"{where}: no value")
            for value in translated:
                if not value.strip():
                    errors.append(f"{where}: empty value")
                elif placeholders(value) != expected:
                    errors.append(
                        f"{where}: placeholders {sorted(placeholders(value))} "
                        f"differ from the source's {sorted(expected)}"
                    )
        extra = set(localizations) - set(LANGUAGES) - {SOURCE}
        if extra:
            errors.append(f"{path.name}: {key!r}: unexpected languages {sorted(extra)}")
    return len(strings), errors


def main():
    resources = pathlib.Path(__file__).resolve().parent.parent / "Origami" / "Resources"
    failures = []
    for name in CATALOGS:
        count, errors = check(resources / name)
        print(f"{name}: {count} strings, {len(LANGUAGES)} languages, {len(errors)} problems")
        failures += errors
    for line in failures:
        print(f"error: {line}", file=sys.stderr)
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
