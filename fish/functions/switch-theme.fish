function switch-theme
  set -l theme_files $(find $DOTFILES/themes -name "*.nix" -not -name "default.nix")
  set -l theme_names $(path basename $theme_files | sed 's/\.nix$//')

  echo $theme_names

  echo $(string join '|' $theme_names)

  set -l choice $(string join '|' $theme_names | rofi -dmenu -sep '|' -no-custom)

  echo $choice
end
