function switch-theme
  if not fish_is_root_user
    set_color -f white -b red
    echo "This script must be run as root!"
    set_color normal
  end
end
