{ pkgs, ... }:
let
  theme = import ../themes { inherit pkgs; };
  # Themes store bare hex digits; Alacritty wants a leading '#'.
  hex = builtins.mapAttrs (_: color: "#${color}");
  colors = hex theme.colors;
in
{
  home.pointerCursor = {
    enable = true;
    package = pkgs.adwaita-icon-theme;
    name = "Adwaita";
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };

  # Dark everywhere: colorScheme writes gtk-application-prefer-dark-theme into
  # both gtk-3.0 and gtk-4.0 settings.ini *and* sets the dconf key
  # org/gnome/desktop/interface color-scheme=prefer-dark, which is what
  # xdg-desktop-portal-gtk serves as org.freedesktop.appearance color-scheme --
  # the signal Firefox, Chromium/Electron and libadwaita apps follow. GTK3 apps
  # also need a genuinely dark theme, hence Adwaita-dark. Enabling this module
  # is also what finally applies home.pointerCursor's gtk cursor config above.
  gtk = {
    enable = true;
    colorScheme = "dark";
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
  };

  home.packages = [
    pkgs.grim
    pkgs.slurp
    pkgs.swappy
    pkgs.swayimg
    pkgs.wf-recorder
    # provides xdg-user-dir, used by hypr/scripts/toggle-recording.sh
    pkgs.xdg-user-dirs
    pkgs.wl-clipboard
    pkgs.kdePackages.dolphin
    pkgs.kdePackages.okular
    pkgs.obsidian
    pkgs.quickshell
    pkgs._1password-gui
    pkgs.spotify
    pkgs.gcc
    pkgs.drawio
    pkgs.discord
    pkgs.readest
    pkgs.vlc
    pkgs.google-chrome

    (pkgs.anki.withAddons [
      pkgs.ankiAddons.anki-connect
      (pkgs.anki-utils.buildAnkiAddon (finalAttrs: {
        pname = "advanced-review-bottombar";
        version = "3.6.1";
        src = pkgs.fetchFromGitHub {
          owner = "noobj2";
          repo = "Anki-Advanced-Review-Bottombar";
          tag = "v${finalAttrs.version}";
          hash = "sha256-ah51DWf1DbULF580hMj360R5qPh3fHnYM6KGBtJrgh8=";
        };
      }))
      (pkgs.anki-utils.buildAnkiAddon (finalAttrs: {
        pname = "ace";
        version = "0.2.0";
        src = pkgs.fetchzip {
          url = "https://github.com/mateusmrn/ace/releases/download/v${finalAttrs.version}/ace-${finalAttrs.version}.ankiaddon";
          extension = "zip";
          stripRoot = false;
          hash = "sha256-IfipI/s527cKIiN1XiE4iVCwaXpClSVWTk3d4aS+fbM=";
        };
      }))
    ])
  ];

  xdg.configFile."hypr/hyprland.lua".text = theme.renderFile ../hypr/hyprland.lua;
  xdg.configFile."hypr/scripts".source = ../hypr/scripts;
  xdg.configFile."quickshell".source = theme.renderDir "quickshell-config" ../quickshell;

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      # okular's own org.kde.okular.desktop only claims okular-archive; the
      # per-format okularApplication_*.desktop entries are what carry the
      # real mime types.
      "application/pdf" = "okularApplication_pdf.desktop";
      "image/png" = "swayimg.desktop";
      "image/jpeg" = "swayimg.desktop";
      "image/gif" = "swayimg.desktop";
      "image/webp" = "swayimg.desktop";
      "image/svg+xml" = "swayimg.desktop";
      "image/bmp" = "swayimg.desktop";
      "image/tiff" = "swayimg.desktop";
    };
  };

  programs.alacritty = {
    enable = true;
    settings = {
      font = {
        size = 16;
        bold.family = "Anthrosevka Mono";
        bold_italic = {
          family = "Anthrosevka Mono";
          style = "Italic";
        };
        italic = {
          family = "Anthrosevka Mono";
          style = "Italic";
        };
        normal.family = "Anthrosevka Mono";
        offset.y = 5;
      };

      window = {
        opacity = 0.88;
        padding = {
          x = 8;
          y = 8;
        };
      };

      colors = {
        primary = {
          background = colors.surface;
          foreground = colors.text;
        };
        cursor = {
          text = colors.surface;
          cursor = colors.accent;
        };
        normal = hex theme.ansi.normal;
        bright = hex theme.ansi.bright;
      };
    };
  };

  programs.hyprlock = {
    enable = true;
    # The background is a placeholder like the colors, so the lock screen always
    # uses the active theme's wallpaper from the store.
    extraConfig = theme.renderFile ../hypr/hyprlock.conf;
  };

  programs.rofi = {
    enable = true;
    font = "Anthrosevka Mono 12";
    modes = [
      "drun"
      "run"
    ];
    extraConfig = {
      show-icons = true;
    };
    theme = "${pkgs.writeText "rofi-theme.rasi" (theme.renderFile ../rofi/theme.rasi)}";
  };

  services.hyprpaper = {
    enable = true;
    settings = {
      splash = false;
      wallpaper = {
        monitor = "";
        path = theme.wallpaper;
        fit_mode = "cover";
      };
    };
  };

  # graphical-session.target refuses manual starts, so hyprland.lua starts this
  # target on "hyprland.start" to pull it in. That is what launches hyprpaper as
  # a systemd user service, letting a rebuild restart it when its config (and
  # so the wallpaper) changes. Don't also exec hyprpaper from hyprland.lua.
  systemd.user.targets.hyprland-session = {
    Unit = {
      Description = "Hyprland compositor session";
      BindsTo = [ "graphical-session.target" ];
      Wants = [ "graphical-session-pre.target" ];
      After = [ "graphical-session-pre.target" ];
    };
  };

  programs.firefox = {
    enable = true;
    languagePacks = [
      "en-US"
      "pt-BR"
    ];
    policies = {
      ExtensionSettings = {
        "trix@highlight" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/file/3972149/highlight_by_trix-4.0.3.xpi";
          installation_mode = "force_installed";
          updates_disabled = true;
          default_area = "navbar";
        };
        "{d7742d87-e61d-4b78-b8a1-b469842139fa}" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/file/4717567/vimium_ff-2.4.2.xpi";
          installation_mode = "force_installed";
          updates_disabled = true;
          default_area = "navbar";
        };
        "adguardadblocker@adguard.com" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/file/5229923/adguard_adblocker-5.5.4.55.xpi";
          installation_mode = "force_installed";
          updates_disabled = true;
          default_area = "navbar";
        };
        "{d634138d-c276-4fc8-924b-40a0ea21d284}" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/file/5266358/1password_x_password_manager-8.12.46.29.xpi";
          installation_mode = "force_installed";
          updates_disabled = true;
          default_area = "navbar";
        };
        # Markdown Viewer. Force-installing is what grants it file:///*; a
        # normal install doesn't, and about:addons has no switch for it. The
        # grant only happens on a fresh install, so remove any existing copy
        # first. "Access local files on your computer" is still set by hand.
        "markdown-viewer@outofindex.com" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/file/4186249/markdown_viewer_chrome-5.2.2.xpi";
          installation_mode = "force_installed";
          updates_disabled = true;
          default_area = "navbar";
        };
      };

      # Dark UI chrome, and advertise prefers-color-scheme: dark to pages.
      Preferences = {
        "ui.systemUsesDarkTheme" = {
          Value = 1;
          Status = "default";
        };
        "layout.css.prefers-color-scheme.content-override" = {
          Value = 0;
          Status = "default";
        };
      };

      Bookmarks = [
        {
          Title = "Awesome Wallpapers - wallhaven.cc";
          URL = "https://wallhaven.cc/";
          Placement = "toolbar";
          Folder = "Wallpapers";
        }
        {
          Title = "Access to Thousands of Awesome Free HD Wallpapers";
          URL = "https://wallpaperaccess.com/";
          Placement = "toolbar";
          Folder = "Wallpapers";
        }
        {
          Title = "Wallpaper Cave";
          URL = "https://wallpapercave.com/";
          Placement = "toolbar";
          Folder = "Wallpapers";
        }
        {
          Title = "Derek Taylor / Wallpapers · GitLab";
          URL = "https://gitlab.com/dwt1/wallpapers";
          Placement = "toolbar";
          Folder = "Wallpapers";
        }
        {
          Title = "lewdpatriot's Favorites - wallhaven.cc";
          URL = "https://wallhaven.cc/user/lewdpatriot/favorites/935888?page=2";
          Placement = "toolbar";
          Folder = "Wallpapers";
        }
        {
          Title = "dharmx/walls: All of my wallpapers in one repo.";
          URL = "https://github.com/dharmx/walls/tree/main";
          Placement = "toolbar";
          Folder = "Wallpapers";
        }
        {
          Title = "Wallpaper Abyss - The Best Cool HD Wallpapers And Backgrounds";
          URL = "https://wall.alphacoders.com/#google_vignette";
          Placement = "toolbar";
          Folder = "Wallpapers";
        }
        {
          Title = "BitterSweetcandyshop/wallpapers: r/unixporn's wallpaper channel plus personal db, 1080p+ abt 2gb";
          URL = "https://github.com/BitterSweetcandyshop/wallpapers";
          Placement = "toolbar";
          Folder = "Wallpapers";
        }
        {
          Title = "Wallpaperflare - awesome HD wallpapers free download";
          URL = "https://www.wallpaperflare.com/";
          Placement = "toolbar";
          Folder = "Wallpapers";
        }
      ];
    };

    profiles.default.search = {
      # Firefox rewrites search.json.mozlz4's symlink on every launch, so the
      # declared engines only stick with force; the profile's existing search
      # config is discarded in exchange.
      force = true;
      engines = {
        "Nix Options" = {
          definedAliases = [ "@no" ];
          icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
          urls = [ { template = "https://search.nixos.org/options?channel=unstable&query={searchTerms}"; } ];
        };
        "Nix Packages" = {
          definedAliases = [ "@np" ];
          icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
          urls = [ { template = "https://search.nixos.org/packages?channel=unstable&query={searchTerms}"; } ];
        };
        "NixOS Wiki" = {
          definedAliases = [ "@nw" ];
          icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
          urls = [ { template = "https://wiki.nixos.org/w/index.php?search={searchTerms}"; } ];
        };

      };
    };

  };
}
