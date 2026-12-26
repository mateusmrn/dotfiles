---
name: retheme-wallpaper
description: Change this NixOS/Hyprland desktop's wallpaper and re-derive the whole system color palette from it (Quickshell, Alacritty, rofi, Hyprland borders, hyprlock, tmux, Neovim). Use whenever the user wants a new wallpaper, a new theme or color scheme, different accent colors, or colors that match an image, even if they only hand over an image path. Also use when a theme change didn't show up after a rebuild, such as an old wallpaper, bar, or Neovim colors.
---

# Re-theme the desktop from a wallpaper

The palette is hardcoded in each config file, so a re-theme replaces the old hex
values with new ones everywhere at once. Work in `~/dotfiles`; script paths below
are relative to this skill's directory.

If the user only wants the wallpaper changed, do steps 1, 5 and 6 and leave the
colors alone. If the change is already made but isn't visible, go to
"When something still looks old".

## 1. Look at the image and the current state

Read the image so you can judge its mood, then sample its real colors:

```bash
nix shell nixpkgs#imagemagick -c magick IMAGE -resize 480x -alpha off -colors 24 -depth 8 \
  -format '%c' histogram:info: | sort -rn
```

Check `git status` too: the rebuild commits everything in the tree, including
unrelated work in progress. Tell the user if there is any.

## 2. Choose the palette

Read the current values from `rofi/theme.rasi` (named roles), the Alacritty
`colors` block in `nix/home-desktop.nix`, and the active theme in
`nvim/lua/themes/` (named in `nvim/lua/chadrc.lua`). The repo is the source of
truth; the crimson values are only an example of how roles map to colors.

| Role | Crimson | Notes |
|---|---|---|
| deepest background | `#0b0607` | tinted toward the image's hue |
| surface | `#160c0e` | terminal, bar and popup background |
| raised surface | `#321a1e` | hover, tracks, selected line |
| accent | `#e5344a` | cursor, active border, sliders, selection |
| soft accent | `#f0717c` | mostly used translucent, for borders |
| text | `#f0e4e0` | |
| muted text | `#a9878a` | |
| text on accent | `#1a0508` | |
| dim (bright black) | `#6b474c` | shell suggestions; must differ from raised surface |

Raw image colors are often too dark or dull for text. Keep the hue and adjust the
lightness, then check with `scripts/palette.py contrast FG BG`: aim for 4.5 or more
for text, muted text and accent on surface, and for text on accent.

Terminal and syntax colors carry meaning, so don't flatten them into the accent:

- Keep ANSI red, green, yellow, blue, magenta and cyan recognizable as those
  colors, tuned to the mood. Diffs, `ls` and prompts depend on it.
- One hex can serve several roles. In crimson, `#e5344a` is both the accent and
  ANSI red, so a blanket swap to a blue accent would turn errors blue. Fix those
  slots by hand (step 4).
- In the Neovim theme, keep errors (`base_30.red`), variables (`base08`) and
  functions (`base0D`) distinguishable from each other.
- Recording red (`#ff5a5f`) and the amber for paused/maximized (`#f5a623`) are
  status signals. Keep them unless they clash with the new accent.

## 3. Add the wallpaper and the Neovim theme

- Copy the image to `wallpapers/<descriptive_name>.<ext>` and update the
  `wallpaper` path at the top of `nix/home-desktop.nix`. hyprpaper and hyprlock
  both read it from there.
- Copy the active Neovim theme to `nvim/lua/themes/<name>.lua`, change the name in
  its `override_theme` call, and set `theme` in `nvim/lua/chadrc.lua`. Keep the old
  theme and wallpaper so the user can go back.
- `git add` the new files: flakes can't see untracked files.

## 4. Swap the colors

```bash
scripts/palette.py swap ~/dotfiles nvim/lua/themes/<name>.lua OLD=NEW OLD=NEW ...          # dry run
scripts/palette.py swap ~/dotfiles nvim/lua/themes/<name>.lua OLD=NEW OLD=NEW ... --write
```

It replaces all pairs in one pass, so a new color that equals another old color
isn't replaced twice. It handles alpha in either position (`#AARRGGBB` in QML,
`RRGGBBAA` in rofi and Hyprland) and edits only the config files and the theme you
name. SVG icons are included because their color is baked in.

Then adjust by hand:

- shared slots from step 2, in the Alacritty block and the Neovim theme
- `tmux/.tmux.conf`, which uses ANSI names; `status-left-style` should use the name
  closest to the accent
- comments that name the old color
- `hypr/hyprlock.conf` text, which uses decimal `rgba(255, 255, 255, ...)`; it only
  needs changing for a light theme

Review `git diff`, and grep for the old values to confirm none are left outside the
old theme file.

## 5. Verify without activating

```bash
cd ~/dotfiles/nix && nix build ".#nixosConfigurations.$(hostname).config.system.build.toplevel" --no-link
rofi -theme ~/dotfiles/rofi/theme.rasi -dump-theme >/dev/null
Hyprland --verify-config -c ~/dotfiles/hypr/hyprland.lua
```

## 6. Hand over the switch

Let the user run `sudo nixos-rebuild switch`. It needs their password, and it also
commits everything and pushes to this machine's backup branch, so say so.

After the switch, run `scripts/refresh_nvim.sh`. It is required: Neovim would
otherwise keep the old colors (see below). Open Neovim windows need a restart.

Finish with the new palette, anything that needs their eye, and what you could not
check on screen.

## When something still looks old

First confirm that the switch happened: compare `git log -1` with
`ls -l /run/current-system`, and check that the files in `~/.config` have the new
values.

- **Wallpaper:** hyprpaper reads its config only at startup. It runs as a systemd
  user service, started through `hyprland-session.target`, so a rebuild should
  restart it. Check `systemctl --user status hyprpaper` and `pgrep -a hyprpaper`; a
  process outside the service never gets restarted. To set the image right away:
  `hyprctl hyprpaper wallpaper "MONITOR,/path/to/image,cover"`, then
  `hyprctl hyprpaper listactive`.
- **Neovim:** two caches are involved. base46 stores compiled highlights in
  `~/.local/share/nvim/base46`. Neovim also stores compiled Lua in
  `~/.cache/nvim/luac` and checks only size and timestamp. Nix gives every file the
  same timestamp, so a same-length edit (`oceanic` to `crimson`, or any hex swap)
  goes unnoticed. Rebuilding base46 alone just reproduces the old colors.
  `scripts/refresh_nvim.sh` clears both in the right order.
- **Bar:** Hyprland launches Quickshell directly at login, so it may need a new
  login (`Super+Shift+E` logs out immediately; warn about unsaved work).
- **Window borders:** `hyprctl reload`.
- **tmux:** a running server keeps its old config until it is reloaded or restarted.
