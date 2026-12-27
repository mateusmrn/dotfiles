# dotfiles

Personal configuration for a NixOS + Hyprland desktop, declared as a single Nix flake under
`nix/` and installed by a guided script (`install.sh`). The repo lives at `~/dotfiles`;
`install.sh` symlinks `/etc/nixos` → `~/dotfiles/nix`, so `nixos-rebuild switch` picks it up.
User-level config is home-manager, split in two modules. README.md is the user-facing install
doc — keep it in sync when the module split or the repo layout changes.

Nothing is symlinked by hand anymore: a config file matters only if some module under `nix/`
points at it. Editing a file nothing references changes nothing.

## The flake

- `nix/flake.nix` — inputs (nixpkgs `nixos-26.05`, home-manager) and two outputs:
  `nixosConfigurations.nixos` (the full machine; `install.sh` renames the attr to the host) and
  `homeConfigurations.mateus` (standalone home-manager importing only `home.nix`, for non-NixOS
  machines). The inline system module holds boot/locale/networking, pipewire, fonts (including
  an Anthrosevka Mono derivation fetched from GitHub), greetd + tuigreet, bluetooth/Qt, docker,
  system packages, and the `mateus` user (fish as login shell).
- `nix/home.nix` — portable user config: git, `gh`, fish (`l` theme), tmux, zoxide, mise,
  Neovim.
- `nix/home-desktop.nix` — desktop-only: Hyprland/Quickshell config files, Alacritty, rofi,
  hyprlock, hyprpaper, Firefox (policies, forced extensions, bookmarks), Anki (with add-ons
  built from source), Obsidian, cursor theme, screenshot/clipboard tooling.
- `nix/auto-commit.nix` — the `services.dotfilesAutoCommit` module (imported by `flake.nix`):
  an activation script that, on `nixos-rebuild switch` only, runs `git add -A` in `~/dotfiles`,
  commits as `Auto-commit after nixos-rebuild switch (<ISO timestamp>)` and pushes `HEAD` to this
  machine's backup branch. It ships inert (`enable = false`, `branch = ""`); `install.sh` `sed`s
  those two defaults into place for the host being installed and commits the result — so the copy
  tracked here is *this* desktop's (`enable = true`, `branch = "nixos-desktop"`), and the file's
  own header comment describes the pristine state rather than what you are reading.
- `nix/hardware-configuration.nix`, `nix/flake.lock` and `nix/auto-commit.nix` are the per-machine
  files, generated or rewritten at install time. They *are* tracked here, holding this desktop's
  copies, because `install.sh`'s backup-branch step committed them to the branch that became
  `main`. `hardware-configuration.nix` is the *only* thing declaring `fileSystems` and
  `swapDevices` — `install.sh` generates it from the live `/mnt` mounts (no `--no-filesystems`),
  so it is machine-specific and never portable between hosts. It is always regenerated,
  overwriting any committed copy; there is deliberately no option to reuse one, since a stale
  copy only ever produces an unbootable system.

There is no disko. Partitioning, formatting and mounting are manual steps done before
`install.sh` runs; the script only verifies that `/mnt` and `/mnt/boot` are mountpoints and
asks for confirmation. This was deliberate — the disko config that declared this desktop's
real dual-boot layout was reverted after an in-place `format,mount` run broke the Arch
install sharing the disk. Don't reintroduce automated partitioning without a very good
reason.

Flake evaluation only sees git-tracked content, which is why `install.sh` runs `git add -A`
before `nixos-install`. A brand-new file won't be picked up until it's at least staged.

## Themes

`themes/<name>.nix` holds one theme: colors, ANSI palette, wallpaper, Neovim theme name and
tmux accent. The `active` line in `themes/default.nix` picks the one in use; both home-manager
modules import that file. The configs contain placeholders (`@accent@`, `@normal.red@`,
`@wallpaper@`...) that `renderFile`/`renderDir` fill in at build time, and the build fails on
one the theme doesn't define. So don't hardcode colors in `hypr/`, `quickshell/`, `rofi/` or
`tmux/`, and don't expect those files to run straight from the repo. Neovim's colors live in
`nvim/lua/themes/`. `themes/refresh-nvim.sh` runs when the Neovim config changes, because Neovim
caches compiled Lua by size and mtime and misses same-length edits in the Nix store. The
`retheme-wallpaper` skill covers creating and switching themes, and `themes/README.md` documents
the color roles — keep it in sync when they change.

## Config files the modules point at

- `hypr/` — `hyprland.lua` (Hyprland's Lua config and its `hl` API, not the stock
  `hyprland.conf`) plus helper `scripts/`; terminal, launcher, file manager and keybindings are
  all defined there. `hyprlock.conf` is read in as `extraConfig`.
- `quickshell/` — QML shell/bar: workspaces, volume, network, bluetooth, Spotify, system usage,
  stopwatch, dock, and a popup per module.
- `fish/` — `config.fish` is inlined as `shellInit`; `fish/functions/` is symlinked as-is.
- `tmux/.tmux.conf` — read in as `extraConfig`; plugins come from `pkgs.tmuxPlugins`, not TPM.
- `nvim/` — NvChad-based config, whole directory rendered into the store and symlinked.
- `rofi/theme.rasi` — the rofi theme (its settings are declared in Nix).
- `wallpapers/` — referenced as a Nix path from each theme file, so the active one is copied
  into the store rather than needing to exist elsewhere on disk.

## Arch-era leftovers

`greetd/`, `hypr/hyprpaper.conf`, `rofi/config.rasi`, and `fish/functions/{fsp,spl}.fish` were
removed once superseded by their Nix equivalents (`services.greetd`/`services.hyprpaper` in
`flake.nix`/`home-desktop.nix`, inline rofi settings) or found calling `pacman`/`yay` and writing
the deleted `packages/` lists.

Still kept, deliberately, wired to nothing in the flake:

- `code/` — VS Code settings, keybindings and `extensions.txt`. No module reads it (VS Code
  isn't installed by the flake either); kept while still deciding what to do with it.
- `fish/functions/ucel.fish` — maintains `code/extensions.txt` via `code --list-extensions`.
  Kept alongside `code/` for the same reason. Doesn't call `pacman`/`yay`, so unlike `fsp`/`spl`
  it'd still work as-is if `code` were ever installed.

## Branches

- `main` (current) — the live NixOS config, and the branch this file describes. The rewrite
  landed here through `Merge branch 'nixos-desktop'`, so `main` is no longer the older Arch +
  i3/polybar state that earlier revisions of this file warned about.
- `nixos-desktop` — this desktop's per-host backup branch, and the push target of
  `services.dotfilesAutoCommit`. `main`, `origin/main` and `origin/nixos-desktop` all sit on the
  same commit (as of 2026-12-03), so working on `main` here keeps both in step.
- `arch-laptop` — per-host branch for a non-NixOS laptop (last touched 2026-10-31). A machine
  like that installs the standalone `homeConfigurations.mateus` output, not the NixOS one.
- The `nixos-migration` and `desktop` branches that earlier revisions of this file described no
  longer exist, locally or on the remote.
- `install.sh` never switches branches — it installs whatever is checked out. Its backup-branch
  step creates or reuses a per-host branch and commits that machine's files to it.

## Conventions

- Never append `Co-Authored-By` trailers to commit messages (see `.claude/CLAUDE.md`).
- `Auto-commit after nixos-rebuild switch (<ISO timestamp>)` commits are automated, written by
  `services.dotfilesAutoCommit` on every switch, not manual work. They dominate the recent log.
- `[YYYY-MM-DD_HH:MM] updating packages list` commits are the older automated kind, from the
  Arch-era pacman hook; they only appear deeper in `main`'s history.
