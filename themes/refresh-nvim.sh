#!/usr/bin/env bash
# Make Neovim pick up a changed config and theme. Run by home-manager whenever
# ~/.config/nvim changes (nix/home.nix); safe to run by hand.
#
# Neovim caches compiled Lua and only compares size and mtime. Every file in the
# Nix store has the same mtime, so a same-length edit goes unnoticed. Order
# matters: with stale bytecode, base46 would just recompile the old theme.
set -euo pipefail

luac="${XDG_CACHE_HOME:-$HOME/.cache}/nvim/luac"
if [ -d "$luac" ]; then
    find "$luac" -maxdepth 1 -type f -name '*.config%2fnvim*' -delete
fi

# On a fresh install the plugins aren't there yet; the first start builds this.
if [ ! -f "${XDG_DATA_HOME:-$HOME/.local/share}/nvim/base46/defaults" ]; then
    exit 0
fi

timeout 60 nvim --headless \
    "+lua local ok, err = pcall(function() require('base46').load_all_highlights() end); if not ok then print(err); vim.cmd('cquit 1') end" \
    "+lua print('Neovim theme: ' .. require('nvconfig').base46.theme)" \
    +qa </dev/null
echo
