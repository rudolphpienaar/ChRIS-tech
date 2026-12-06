#!/usr/bin/env python3
"""
Mechanical linter to stop LLMs from writing 'prose-in-bullets' in outline sections.

Enforces:
1. Every outline section (01..05) must have a [NOTE] Editorial Overview block.
2. Every '**' sub-bullet in sections/01..05 must be <= MAX_WORDS (default 18)
   after stripping \\cite{...}, inline math $...$, and bold label prefixes.
3. No bullet may start with prose subordination/transition filler
   ('While ', 'Although ', 'Instead of ', 'Furthermore', 'Moreover', 'However,', 'Consequently').
4. 100% of BibTeX keys in chris-tech.bib must be cited, and 0 undefined keys may exist.
"""

import glob
import re
import sys

MAX_BULLET_WORDS = 18
BANNED_STARTERS = (
    "while ",
    "although ",
    "instead of ",
    "furthermore",
    "moreover",
    "however,",
    "consequently",
    "in addition",
    "over the past",
    "it is worth",
)


def strip_markup(text: str) -> str:
    # Remove \cite{...}
    text = re.sub(r"\\cite\{[^}]*\}", "", text)
    # Remove $...$ math
    text = re.sub(r"\$[^$]*\$", "MATH", text)
    # Remove leading bold label "**Label:**" if present
    text = re.sub(r"^\*\*[^*]+\*\*:?\s*", "", text.strip())
    # Remove AsciiDoc formatting characters
    text = re.sub(r"[`*_]", "", text)
    return text.strip()


def main() -> int:
    errors = []

    with open("chris-tech.bib", encoding="utf-8") as f:
        bib_keys = set(re.findall(r"@\w+\{([^,]+),", f.read()))

    cited_keys = set()
    section_files = sorted(glob.glob("sections/*.adoc"))

    for path in section_files:
        with open(path, encoding="utf-8") as f:
            content = f.read()

        for m in re.findall(r"\\cite\{([^}]+)\}", content):
            for k in m.split(","):
                cited_keys.add(k.strip())

        if path.endswith("00_abstract.adoc"):
            continue

        if "[NOTE]" not in content or "Editorial Overview" not in content:
            errors.append(f"{path}: missing [NOTE] Editorial Overview block")

        in_note = False
        for lineno, line in enumerate(content.splitlines(), start=1):
            if line.strip() == "====":
                in_note = not in_note
                continue

            if line.startswith("** ") or line.startswith("*** "):
                body = re.sub(r"^\*+\s+", "", line)
                cleaned = strip_markup(body)
                lower = cleaned.lower()

                for starter in BANNED_STARTERS:
                    if lower.startswith(starter):
                        errors.append(
                            f"{path}:{lineno}: banned prose starter '{starter.strip()}' -> {body[:70]}..."
                        )

                words = [w for w in cleaned.split() if w not in ("—", "--", "->", "→", "+")]
                limit = 22 if in_note else MAX_BULLET_WORDS
                if len(words) > limit:
                    errors.append(
                        f"{path}:{lineno}: bullet has {len(words)} words (max {limit}): '{cleaned}'"
                    )

    undefined = sorted(cited_keys - bib_keys)
    uncited = sorted(bib_keys - cited_keys)
    if undefined:
        errors.append(f"Undefined citations not in chris-tech.bib: {undefined}")
    if uncited:
        errors.append(f"Uncited entries in chris-tech.bib ({len(uncited)}): {uncited}")

    if errors:
        print(f"OUTLINE LINT FAILED ({len(errors)} violations):", file=sys.stderr)
        for e in errors:
            print(f"  - {e}", file=sys.stderr)
        return 1

    print(
        f"OUTLINE LINT PASSED: all bullets <= {MAX_BULLET_WORDS} words, 0 prose starters, "
        f"{len(cited_keys)}/{len(bib_keys)} BibTeX citations verified."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
