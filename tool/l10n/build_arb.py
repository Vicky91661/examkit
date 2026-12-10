"""Builds lib/l10n/arb/app_<lang>.arb from tool/l10n/strings.py.

Checks that every translation uses exactly the same placeholders as the
English text, so a typo cannot break the generated code at runtime.
"""
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(__file__))
from strings import LANGS, S  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(ROOT, "lib", "l10n", "arb")


def placeholders(text):
    # Top-level {name} or {name, plural, ...}; ignores plural branch bodies.
    found, depth, i = set(), 0, 0
    while i < len(text):
        c = text[i]
        if c == "{":
            if depth == 0:
                m = re.match(r"\{(\w+)", text[i:])
                if m:
                    found.add(m.group(1))
            depth += 1
        elif c == "}":
            depth -= 1
        i += 1
    return found


def main():
    errors, keys = [], set()
    files = {lang: {"@@locale": lang} for lang in LANGS}
    for row in S:
        key, ph, texts = row[0], row[1], row[2:]
        if key in keys:
            errors.append(f"duplicate key {key}")
        keys.add(key)
        if len(texts) != len(LANGS):
            errors.append(f"{key}: expected {len(LANGS)} texts, got {len(texts)}")
            continue
        want = set(ph)
        for lang, text in zip(LANGS, texts):
            got = placeholders(text)
            if got != want:
                errors.append(f"{key} [{lang}]: placeholders {sorted(got)} != {sorted(want)}")
            if text.count("{") != text.count("}"):
                errors.append(f"{key} [{lang}]: unbalanced braces")
            files[lang][key] = text
        if ph:
            files["en"]["@" + key] = {"placeholders": {n: {"type": t} for n, t in ph.items()}}
    if errors:
        print("\n".join(errors))
        sys.exit(1)
    os.makedirs(OUT, exist_ok=True)
    for lang, data in files.items():
        with open(os.path.join(OUT, f"app_{lang}.arb"), "w", encoding="utf-8") as f:
            json.dump(data, f, ensure_ascii=False, indent=2)
            f.write("\n")
    print(f"{len(S)} strings x {len(LANGS)} languages written to {OUT}")


if __name__ == "__main__":
    main()
