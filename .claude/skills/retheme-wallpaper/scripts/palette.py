#!/usr/bin/env python3
"""Palette helpers for the dotfiles repo.

palette.py contrast FG BG
palette.py swap REPO NVIM_THEME OLD=NEW [OLD=NEW ...] [--write]

Colors are six hex digits, with or without '#'. swap is a dry run unless
--write is given.
"""
import re
import sys
from pathlib import Path

HEX = re.compile(r"#?([0-9a-fA-F]{6})")
# A whole color token: '#' or 'rgba(' / 'rgb(' followed by 6 or 8 hex digits.
TOKEN = re.compile(r"(#|rgba?\()([0-9a-fA-F]{8}|[0-9a-fA-F]{6})(?![0-9a-zA-Z])")


def parse(value):
    match = HEX.fullmatch(value)
    if not match:
        sys.exit(f"not a six-digit hex color: {value!r}")
    return match[1].lower()


def luminance(color):
    channels = [int(color[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    r, g, b = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in channels]
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def contrast(fg, bg):
    hi, lo = sorted((luminance(parse(fg)), luminance(parse(bg))), reverse=True)
    print(f"{(hi + 0.05) / (lo + 0.05):.2f}")


def swap(repo, theme, pairs, write):
    repo = Path(repo).expanduser()
    mapping = {}
    for pair in pairs:
        old, sep, new = pair.partition("=")
        if not sep:
            sys.exit(f"expected OLD=NEW, got {pair!r}")
        old = parse(old)
        if old in mapping:
            sys.exit(f"{old} is mapped twice")
        mapping[old] = parse(new)

    files = [repo / p for p in ("nix/home-desktop.nix", "hypr/hyprland.lua",
                                "hypr/hyprlock.conf", "rofi/theme.rasi", theme)]
    files += sorted((repo / "quickshell").rglob("*.qml"))
    files += sorted((repo / "quickshell").rglob("*.svg"))
    missing = [str(f) for f in files if not f.is_file()]
    if missing:
        sys.exit("missing: " + ", ".join(missing))

    used = dict.fromkeys(mapping, 0)
    for path in files:
        text = path.read_text()
        alpha_first = path.suffix == ".qml"  # QML is #AARRGGBB, the rest RRGGBBAA
        hits = 0

        def replace(match):
            nonlocal hits
            prefix, digits = match.groups()
            start = 2 if len(digits) == 8 and alpha_first else 0
            old = digits[start:start + 6].lower()
            if old not in mapping:
                return match[0]
            hits += 1
            used[old] += 1
            return prefix + digits[:start] + mapping[old] + digits[start + 6:]

        result = TOKEN.sub(replace, text)
        if hits:
            print(f"{hits:4} {path.relative_to(repo)}")
            if write:
                path.write_text(result)

    for old, count in used.items():
        print(f"#{old} -> #{mapping[old]}: {count}" + ("" if count else "  (NOT FOUND)"))
    print("written" if write else "dry run, nothing written")


def main():
    args = sys.argv[1:]
    write = "--write" in args
    args = [a for a in args if a != "--write"]
    if len(args) == 3 and args[0] == "contrast":
        contrast(args[1], args[2])
    elif len(args) >= 4 and args[0] == "swap":
        swap(args[1], args[2], args[3:], write)
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main()
