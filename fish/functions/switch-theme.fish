function switch-theme
  set -l theme_files $(find $DOTFILES/themes -name "*.nix" -not -name "default.nix")
  set -l theme_names $(echo $theme_files | path basename $theme_files | sed 's/\.nix$//')
  echo $theme_names

  echo $theme_names | rofi -dmenu -p "choose your theme"
end
