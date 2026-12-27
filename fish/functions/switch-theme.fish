function switch-theme
  if not fish_is_root_user
    echo "This script must be run as root!"
  end
end
