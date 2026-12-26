-- Custom theme matching the system-wide palette (wallpaper-derived,
-- shared with the Quickshell statusbar and Alacritty's color scheme).

local M = {}

M.base_30 = {
  white = "#f0e4e0",
  darker_black = "#0b0607",
  black = "#160c0e", -- nvim bg (matches Alacritty's background)
  black2 = "#321a1e",
  one_bg = "#160c0e", -- real bg
  one_bg2 = "#321a1e",
  one_bg3 = "#321a1e",
  grey = "#6b474c",
  grey_fg = "#a9878a",
  grey_fg2 = "#a9878a",
  light_grey = "#a9878a",
  red = "#ff5a5f",
  baby_pink = "#dda3c4",
  pink = "#c77ba8",
  line = "#321a1e", -- for lines like vertsplit
  green = "#8fb573",
  vibrant_green = "#abcb92",
  nord_blue = "#8a94c8",
  blue = "#e5344a",
  yellow = "#e8b45a",
  sun = "#f2cc85",
  purple = "#dda3c4",
  dark_purple = "#c77ba8",
  teal = "#8fb5ae",
  orange = "#ff7b7f",
  cyan = "#8fb5ae",
  statusline_bg = "#160c0e",
  lightbg = "#321a1e",
  pmenu_bg = "#e5344a",
  folder_bg = "#e5344a",
}

M.base_16 = {
  base00 = "#160c0e",
  base01 = "#321a1e",
  base02 = "#321a1e",
  base03 = "#a9878a",
  base04 = "#a9878a",
  base05 = "#f0e4e0",
  base06 = "#f0e4e0",
  base07 = "#f0e4e0",
  base08 = "#f0a3a0",
  base09 = "#e8b45a",
  base0A = "#f2cc85",
  base0B = "#8fb573",
  base0C = "#8fb5ae",
  base0D = "#e5344a",
  base0E = "#c77ba8",
  base0F = "#ff7b7f",
}

M.type = "dark"

M = require("base46").override_theme(M, "crimson")

return M
