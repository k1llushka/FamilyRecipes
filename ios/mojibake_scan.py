"""Detect CP866-mojibake (UTF-8 bytes misread as CP866) in .cs sources.

A mojibake run looks like box-drawing characters (U+2500..U+257F) glued into
what should be Russian text. Valid code should not contain them outside comments
that intentionally draw boxes.
"""
import glob
import os
import re

BAD = re.compile(r"[\u2500-\u257F]{2,}")


def looks_like_mojibake(text: str) -> bool:
    return bool(BAD.search(text))


def repair(text: str) -> str:
    return text.encode("cp866", errors="strict").decode("utf-8", errors="strict")


def main() -> None:
    hits = []
    for path in glob.glob("FamilyRecipes.Api/**/*.cs", recursive=True):
        if "\\obj\\" in path or "\\bin\\" in path:
            continue
        raw = open(path, encoding="utf-8").read()
        if not looks_like_mojibake(raw):
            continue
        try:
            fixed = repair(raw)
            ok = "OK"
        except (UnicodeEncodeError, UnicodeDecodeError) as exc:
            fixed = ""
            ok = f"UNREPAIRABLE ({exc.__class__.__name__})"
        hits.append((path, raw.count("╨"), ok))

    hits.sort(key=lambda x: -x[1])
    for path, count, status in hits:
        print(f"{count:6d}  {status:12s}  {path}")
    print(f"\nfiles with mojibake: {len(hits)}")


if __name__ == "__main__":
    main()
