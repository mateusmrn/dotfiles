#!/usr/bin/env python3
"""Check that a theme's text colors are readable.

check_theme.py THEME_FILE      e.g. ~/dotfiles/themes/crimson.nix
"""
import json
import subprocess
import sys
from pathlib import Path


def luminance(color):
    channels = [int(color[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    r, g, b = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in channels]
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def contrast(a, b):
    hi, lo = sorted((luminance(a), luminance(b)), reverse=True)
    return (hi + 0.05) / (lo + 0.05)


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    path = Path(sys.argv[1]).expanduser().resolve()
    # Leave the wallpaper out: evaluating it would copy the image to the store.
    result = subprocess.run(
        ["nix", "eval", "--json", "--file", str(path), "--apply", "t: { inherit (t) colors ansi; }"],
        stdout=subprocess.PIPE, text=True)
    if result.returncode:
        sys.exit(result.returncode)
    theme = json.loads(result.stdout)
    colors, ansi = theme["colors"], theme["ansi"]

    checks = [(name, colors[name], "surface", 4.5) for name in ("text", "muted", "accent")]
    checks += [("onAccent", colors["onAccent"], "accent", 4.5)]
    checks += [("muted", colors["muted"], "raised", 3.0)]
    checks += [(f"normal.{n}", c, "surface", 3.0) for n, c in ansi["normal"].items() if n != "black"]
    checks += [(f"bright.{n}", c, "surface", 3.0) for n, c in ansi["bright"].items() if n != "black"]
    # Shell suggestions: deliberately dim, but they have to be visible.
    checks += [("bright.black", ansi["bright"]["black"], "surface", 1.8)]

    low = 0
    for name, fg, background, minimum in checks:
        ratio = contrast(fg, colors[background])
        low += ratio < minimum
        print(f"{'ok ' if ratio >= minimum else 'LOW'} {ratio:5.2f}  (min {minimum})  {name} on {background}")
    sys.exit(1 if low else 0)


if __name__ == "__main__":
    main()
