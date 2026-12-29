require "nvchad.autocmds"

-- `autoread` only takes effect when something tells Neovim to check the file,
-- so poll for external changes (e.g. Claude Code editing an open buffer) on
-- the events most likely to catch it: switching focus/buffers or sitting idle
-- (updatetime, set by NvChad, is 250ms).
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
  pattern = "*",
  command = "if mode() != 'c' | checktime | endif",
})

-- Python indentation relies on Vim's legacy `python#GetIndent`, which finds the
-- enclosing bracket by walking backwards and skipping brackets inside strings --
-- a test it makes with `synID()`. Treesitter highlighting leaves the buffer's
-- `syntax` empty, so `synID()` returns nothing, no bracket is ever considered
-- quoted, and a stray '[' in a string literal (an ANSI escape such as
-- "\x1b[0m", say) reads as permanently unclosed: every following line in the
-- file then aligns to that bracket's column instead of indenting. Load the
-- legacy syntax engine alongside treesitter so the string test works again.
-- Treesitter still wins the highlighting; this only costs a second parse.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "python",
  callback = function()
    vim.bo.syntax = "python"
  end,
})
