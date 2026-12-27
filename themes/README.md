# Themes

Each theme is one file in this directory: its colors, wallpaper, Neovim theme name and tmux
accent. Themes are applied at build time, so any change here needs a rebuild.

## Switching themes

Set `active` in `default.nix` to a theme's file name, without `.nix`, and run
`sudo nixos-rebuild switch`. On a machine with auto-commit enabled, that also commits and pushes
the repo.

The wallpaper, Alacritty and newly opened Neovim windows follow by themselves. These only read
their config at startup:

- Quickshell: `quickshell kill; quickshell -d`
- tmux: `tmux source-file ~/.config/tmux/tmux.conf`
- Neovim windows that are already open: restart them

## Color roles

Every theme defines these ten under `colors`, as six hex digits without `#`.

| Role | Used for |
|---|---|
| `bg` | Deepest background. Only rofi's theme defines it, and nothing displays it at the moment |
| `surface` | Terminal, bar, popup and rofi backgrounds |
| `raised` | Hover highlights, slider tracks, rofi's search box |
| `accent` | Cursor, active window border, sliders, selected items, lock screen input border |
| `accentSoft` | Running stopwatch; at low opacity, borders, dividers and the inactive window border |
| `text` | Main text and icons |
| `muted` | Secondary text |
| `onAccent` | Text on top of `accent`, like the active workspace number |
| `recording` | Screen recording indicator |
| `attention` | Paused stopwatch, maximized window border |

`recording` and `attention` are status signals, so keep them distinct from the accent.

## Terminal colors

`ansi.normal` and `ansi.bright` each hold the eight standard colors: black, red, green, yellow,
blue, magenta, cyan and white. Diffs, `ls` and prompts rely on their meaning, so each should stay
recognizable as its name. `bright.black` is often used for shell suggestions and has to be
visible on `surface`.

`tmuxAccent` is the name of the terminal color closest to `accent`. tmux uses it behind the
session name.

## Neovim

Neovim doesn't read the roles. Its colors are in `nvim/lua/themes/<name>.lua`, which the theme
file's `nvim` value points to. **The two are matched by hand**: after changing a color here,
change it there too.

## Using a color in a config

Files in `hypr/`, `quickshell/`, `rofi/`, `tmux/` and `nvim/` can contain placeholders, which
`default.nix` replaces with the active theme's values:

- `@accent@`: any role
- `@normal.red@`, `@bright.red@`: any terminal color
- `@wallpaper@`, `@tmuxAccent@`, `@nvimTheme@`

The `#` and the opacity belong to the config, since programs write them differently:
`"#e0@surface@"` in QML, `rgba(@accent@e6)` in Hyprland, `#@surface@e0` in rofi. The build fails
if a placeholder isn't defined. To see the final values, look at the files in `~/.config`.

Alacritty's colors are set directly in `nix/home-desktop.nix`.

## Adding a theme

1. Put the wallpaper in `wallpapers/`.
2. Copy an existing theme file and change its values, keeping every name.
3. Copy a file in `nvim/lua/themes/`, change its colors and the name in its `override_theme`
   call, and set `nvim` in the theme file to that name.
4. Check that the text is readable:
   `.claude/skills/retheme-wallpaper/scripts/check_theme.py themes/<name>.nix`
5. `git add` the new files, because Nix ignores untracked ones. Then switch to the theme.

To add a role, define it in every theme file before using it in a config.
