# Navy and bright cyan, from a_ship_in_the_water.jpg.
{
  wallpaper = ../wallpapers/a_ship_in_the_water.jpg;
  nvim = "oceanic"; # nvim/lua/themes/oceanic.lua
  tmuxAccent = "blue"; # ANSI name closest to accent

  colors = {
    bg = "0a1f2e";
    surface = "11293c";
    raised = "16324a";
    accent = "19b6ee";
    accentSoft = "5ec1eb"; # mostly translucent, for borders
    text = "eaf4fa";
    muted = "6f93a8";
    onAccent = "06202c";

    # Status signals, meant to stand out from the accent.
    recording = "ff5a5f";
    attention = "f5a623"; # paused stopwatch, maximized window
  };

  ansi = {
    normal = {
      black = "0a1f2e";
      red = "ff5a5f";
      green = "4ddba0";
      yellow = "ffd23f";
      blue = "0098e3";
      magenta = "b983e0";
      cyan = "19b6ee";
      white = "6f93a8";
    };
    bright = {
      black = "16324a";
      red = "ff7b7f";
      green = "6de8bc";
      yellow = "ffdc6b";
      blue = "5ec1eb";
      magenta = "d1a6ec";
      cyan = "5ec1eb";
      white = "eaf4fa";
    };
  };
}
