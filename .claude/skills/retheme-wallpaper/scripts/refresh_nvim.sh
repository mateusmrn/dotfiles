#!/usr/bin/env bash
# Make Neovim pick up a changed theme after nixos-rebuild switch.
# Order matters: with stale Lua bytecode, base46 recompiles the old theme.
set -euo pipefail

luac="${XDG_CACHE_HOME:-$HOME/.cache}/nvim/luac"
if [ -d "$luac" ]; then
    find "$luac" -maxdepth 1 -type f -name '*.config%2fnvim*' -delete
fi

nvim --headless \
    "+lua local ok, err = pcall(function() require('base46').load_all_highlights() end); if not ok then print(err); vim.cmd('cquit 1') end" \
    "+lua print('theme: ' .. require('nvconfig').base46.theme .. string.format(', background: #%06x', vim.api.nvim_get_hl(0, { name = 'Normal' }).bg or 0))" \
    +qa
echo
