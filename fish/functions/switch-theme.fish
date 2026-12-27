function switch-theme
  if not fish_is_root_user
    set_color -f red --bold
    echo "This script must be run as root!" >&2
    set_color normal
    return 1
  end

  set -l themes_dir $DOTFILES/themes
  set -l theme_files $(find $DOTFILES/themes -name "*.nix" -not -name "default.nix")

  echo $theme_files
end
