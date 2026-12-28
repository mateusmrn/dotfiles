-- Custom theme matching the system-wide palette (wallpaper-derived,
-- shared with the Quickshell statusbar and Alacritty's color scheme).

local M = {}

M.base_30 = {
  white = "#e3e9fb",
  darker_black = "#060916",
  black = "#0b1024", -- nvim bg (matches Alacritty's background)
  black2 = "#1c2852",
  one_bg = "#0b1024", -- real bg
  one_bg2 = "#1c2852",
  one_bg3 = "#1c2852",
  grey = "#505f96",
  grey_fg = "#8f9cc4",
  grey_fg2 = "#8f9cc4",
  light_grey = "#8f9cc4",
  red = "#ea5455",
  baby_pink = "#d7a9ec",
  pink = "#c084dc",
  line = "#1c2852", -- for lines like vertsplit
  green = "#78c9ae",
  vibrant_green = "#9fdfca",
  nord_blue = "#5f74dc",
  blue = "#8495f2",
  yellow = "#e6cd92",
  sun = "#f3e0b3",
  purple = "#d7a9ec",
  dark_purple = "#c084dc",
  teal = "#5fb8e6",
  orange = "#ff8580",
  cyan = "#5fb8e6",
  statusline_bg = "#0b1024",
  lightbg = "#1c2852",
  pmenu_bg = "#8495f2",
  folder_bg = "#8495f2",
}

M.base_16 = {
  base00 = "#0b1024",
  base01 = "#1c2852",
  base02 = "#1c2852",
  base03 = "#8f9cc4",
  base04 = "#8f9cc4",
  base05 = "#e3e9fb",
  base06 = "#e3e9fb",
  base07 = "#e3e9fb",
  base08 = "#f2aeb0",
  base09 = "#e6cd92",
  base0A = "#f3e0b3",
  base0B = "#78c9ae",
  base0C = "#5fb8e6",
  base0D = "#8495f2",
  base0E = "#c084dc",
  base0F = "#ff8580",
}

M.type = "dark"

M = require("base46").override_theme(M, "perfect-blue")

return M
