---
name: retheme-wallpaper
description: Create or switch themes on this NixOS/Hyprland desktop - a wallpaper plus the system color palette derived from it (Quickshell, Alacritty, rofi, Hyprland borders, hyprlock, tmux, Neovim). Use whenever the user wants a new wallpaper, a new theme or color scheme, different accent colors, colors that match an image (even if they only hand over an image path), or to switch or go back to an earlier theme such as ocean or crimson. Also use when a theme change didn't show up after a rebuild, such as an old wallpaper, bar, or Neovim colors.
---

# Themes for the desktop

Each theme is one file, `~/dotfiles/themes/<name>.nix`, holding its colors,
wallpaper, Neovim theme name and tmux accent. The `active` line in
`themes/default.nix` picks one. The configs contain placeholders such as
`@accent@`, filled in at build time, so a theme never requires editing them. Work
in `~/dotfiles`; script paths below are relative to this skill's directory.

- **Switch to an existing theme:** change `active`, then steps 4 and 5.
- **Only a new wallpaper:** add the image and change `wallpaper` in the active
  theme's file, then steps 4 and 5.
- **New theme:** all the steps.
- **A change isn't visible:** go to "When something still looks old".

## 1. Look at the image and the current state

Read the image so you can judge its mood, then sample its real colors:

```bash
nix shell nixpkgs#imagemagick -c magick IMAGE -resize 480x -alpha off -colors 24 -depth 8 \
  -format '%c' histogram:info: | sort -rn
```

Check `git status` too: the rebuild commits everything in the tree, including
unrelated work in progress. Tell the user if there is any.

## 2. Create the theme file

Copy the image to `wallpapers/<descriptive_name>.<ext>`, then copy an existing
theme to `themes/<name>.nix` and change its values. Keep every name, since the
build fails if a config uses a color that the theme lacks. Colors are six hex
digits without `#`.

| Name | Used for |
|---|---|
| `bg` | deepest background, tinted toward the image's hue |
| `surface` | terminal, bar and popup background |
| `raised` | hover, slider tracks |
| `accent` | cursor, active border, sliders, selection |
| `accentSoft` | mostly translucent, for borders |
| `text`, `muted` | main and secondary text |
| `onAccent` | text on top of the accent |
| `recording`, `attention` | status signals; keep them distinct from the accent |

Raw image colors are often too dark or dull for text. Keep the hue and adjust the
lightness, then run `scripts/check_theme.py ~/dotfiles/themes/<name>.nix`.

The `ansi` colors carry meaning in diffs, `ls` and prompts. Keep each one
recognizable as its name, tuned to the mood, rather than turning them all into the
accent. `tmuxAccent` is the ANSI name closest to the accent.

## 3. Create the Neovim theme

Copy an existing `nvim/lua/themes/*.lua` to `nvim/lua/themes/<name>.lua`, change
its colors and the name in its `override_theme` call, and set `nvim` in the theme
file to that name. Keep errors (`base_30.red`), variables (`base08`) and functions
(`base0D`) distinguishable from each other.

Then set `active` in `themes/default.nix`, and `git add` the new files: flakes
can't see untracked files.

## 4. Verify without activating

```bash
cd ~/dotfiles/nix && nix build ".#nixosConfigurations.$(hostname).config.system.build.toplevel" --no-link --print-out-paths
```

To inspect the filled-in configs, find `home-manager-files` in
`nix-store -qR <that path>`. `Hyprland --verify-config -c` works on the built
`.config/hypr/hyprland.lua`; the one in the repo has placeholders.

## 5. Hand over the switch

Let the user run `sudo nixos-rebuild switch`. It needs their password, and it also
commits everything and pushes to this machine's backup branch, so say so. It
restarts hyprpaper and refreshes Neovim's caches by itself. Open Neovim windows
need a restart.

Finish with the palette, anything that needs their eye, and what you could not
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
- **Neovim:** run `themes/refresh-nvim.sh`, which home-manager also runs whenever
  the Neovim config changes. Its comments explain the two caches involved. If it
  fails during a rebuild, the message is in `journalctl -u home-manager-$USER`.
- **Bar:** Hyprland launches Quickshell directly at login, so it may need a new
  login (`Super+Shift+E` logs out immediately; warn about unsaved work).
- **Window borders:** `hyprctl reload`.
- **tmux:** a running server keeps its old config until it is reloaded or restarted.
