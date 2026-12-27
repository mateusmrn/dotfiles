-- Custom theme matching the system-wide palette (wallpaper-derived,
-- shared with the Quickshell statusbar and Alacritty's color scheme).

local M = {}

M.base_30 = {
  white = "#e7ebf8",
  darker_black = "#07060d",
  black = "#0d0d1a", -- nvim bg (matches Alacritty's background)
  black2 = "#1e2444",
  one_bg = "#0d0d1a", -- real bg
  one_bg2 = "#1e2444",
  one_bg3 = "#1e2444",
  grey = "#4d5680",
  grey_fg = "#8d95ae",
  grey_fg2 = "#8d95ae",
  light_grey = "#8d95ae",
  red = "#f0505f",
  baby_pink = "#e3a2cb",
  pink = "#d07ab0",
  line = "#1e2444", -- for lines like vertsplit
  green = "#7fc8a0",
  vibrant_green = "#a0dcb9",
  nord_blue = "#4f7fe0",
  blue = "#6c9bf5",
  yellow = "#e8cf8a",
  sun = "#f5e2ae",
  purple = "#e3a2cb",
  dark_purple = "#d07ab0",
  teal = "#7cc8e8",
  orange = "#ff7f88",
  cyan = "#7cc8e8",
  statusline_bg = "#0d0d1a",
  lightbg = "#1e2444",
  pmenu_bg = "#6c9bf5",
  folder_bg = "#6c9bf5",
}

M.base_16 = {
  base00 = "#0d0d1a",
  base01 = "#1e2444",
  base02 = "#1e2444",
  base03 = "#8d95ae",
  base04 = "#8d95ae",
  base05 = "#e7ebf8",
  base06 = "#e7ebf8",
  base07 = "#e7ebf8",
  base08 = "#f0a8b4",
  base09 = "#e8cf8a",
  base0A = "#f5e2ae",
  base0B = "#7fc8a0",
  base0C = "#7cc8e8",
  base0D = "#6c9bf5",
  base0E = "#d07ab0",
  base0F = "#ff7f88",
}

M.type = "dark"

M = require("base46").override_theme(M, "skyline")

return M
