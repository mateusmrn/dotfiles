function switch-theme
  set -l theme_files $(find $DOTFILES/themes -name "*.nix" -not -name "default.nix")
  set -l theme_names $(path basename $theme_files | sed 's/\.nix$//')

  set -l choice $(string join '|' $theme_names | rofi -dmenu -sep '|' -no-custom -p "theme")

  # no option was chosen
  if not string length -q -- "$choice"
    return 0
  end

  sed -i "s/active = \".*\";/active = \"$choice\";/" $DOTFILES/themes/default.nix
  if not sudo -n true 2>/dev/null
    echo "Prompting for password because switching theme requires sudo..."
  end
  sudo nixos-rebuild switch
  set_color -f green --bold
  echo "✅Theme successfully set to '$choice'"
end

switch-theme
