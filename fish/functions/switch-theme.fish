function switch-theme
  set -l theme_files $(find $DOTFILES/themes -name "*.nix" -not -name "default.nix")
  set -l theme_names $(path basename $theme_files | sed 's/\.nix$//')

  set -l choice $(printf '%s\n' $theme_names | rofi -dmenu -no-custom -p "theme")
  # no option was chosen
  if not string length -q -- "$choice"
    return 0
  end

  sed -i "s/active = \".*\";/active = \"$choice\";/" $DOTFILES/themes/default.nix

  sudo nixos-rebuild switch
  quickshell kill; quickshell -d
  tmux source-file ~/.config/tmux/tmux.conf
  set_color -f green --bold
  echo "✅Theme successfully set to '$choice'"
end

switch-theme
