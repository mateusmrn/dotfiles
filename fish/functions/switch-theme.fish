function switch-theme
  set -l theme_files $(find $DOTFILES/themes -name "*.nix" -not -name "default.nix")
  set -l theme_names $(path basename $theme_files | sed 's/\.nix$//')
  echo $theme_names

  echo $theme_names | rofi -dmenu -p "theme" -no-custom
end
