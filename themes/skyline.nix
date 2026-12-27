# Night sky, blue city glow and red beacons, from neon_skyline.jpg.
{
  wallpaper = ../wallpapers/neon_skyline.jpg;
  nvim = "skyline"; # nvim/lua/themes/skyline.lua
  tmuxAccent = "blue"; # ANSI name closest to accent

  colors = {
    bg = "07060d";
    surface = "0d0d1a";
    raised = "1e2444";
    accent = "6c9bf5";
    accentSoft = "90b1e9"; # mostly translucent, for borders
    text = "e7ebf8";
    muted = "8d95ae";
    onAccent = "060a18";

    # Status signals, meant to stand out from the accent.
    recording = "ff5a5f";
    attention = "f5a623"; # paused stopwatch, maximized window
  };

  ansi = {
    normal = {
      black = "07060d";
      red = "f0505f";
      green = "7fc8a0";
      yellow = "e8cf8a";
      blue = "6c9bf5";
      magenta = "d07ab0";
      cyan = "7cc8e8";
      white = "8d95ae";
    };
    bright = {
      black = "4d5680";
      red = "ff7f88";
      green = "a0dcb9";
      yellow = "f5e2ae";
      blue = "90b1e9";
      magenta = "e3a2cb";
      cyan = "a9def3";
      white = "e7ebf8";
    };
  };
}
