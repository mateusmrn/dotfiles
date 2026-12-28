function switch-theme
  set -l theme_files $(find $DOTFILES/themes -name "*.nix" -not -name "default.nix")
  if not string length -q -- $theme_files
    echo "No theme files found"
    return 0
  end

  set -l themes $(path basename $theme_files | sed 's/\.nix$//')
  set -l choice $(printf '%s\n' $themes | rofi -dmenu -no-custom -p "theme")
  if not string length -q -- "$choice"
    return 0
  end

  set -l current_theme $(cat $DOTFILES/themes/default.nix | string match -rg 'active ?= ?"(.+)";$')
  if test $current_theme = $choice
    echo "Theme '$choice' is already selected"
    return 0
  end

  sed -i "s/active = \".*\";/active = \"$choice\";/" $DOTFILES/themes/default.nix

  sudo nixos-rebuild switch
  quickshell kill; quickshell -d
  tmux source-file ~/.config/tmux/tmux.conf
  set_color -f green --bold
  echo "✅Theme successfully set to '$choice'"
end
