# Deep navy water, periwinkle lilies and red-striped tetras, from blue_lilies.jpg.
{
  wallpaper = ../wallpapers/blue_lilies.jpg;
  nvim = "perfect-blue"; # nvim/lua/themes/perfect-blue.lua
  tmuxAccent = "blue"; # ANSI name closest to accent

  colors = {
    bg = "060916";
    surface = "0b1024";
    raised = "1c2852";
    accent = "8495f2";
    accentSoft = "a9b8f5"; # mostly translucent, for borders
    text = "e3e9fb";
    muted = "8f9cc4";
    onAccent = "070b1e";

    # Status signals, meant to stand out from the accent.
    recording = "ff5a5f";
    attention = "f5a623"; # paused stopwatch, maximized window
  };

  ansi = {
    normal = {
      black = "060916";
      red = "ea5455";
      green = "78c9ae";
      yellow = "e6cd92";
      blue = "8495f2";
      magenta = "c084dc";
      cyan = "5fb8e6";
      white = "8f9cc4";
    };
    bright = {
      black = "505f96";
      red = "ff8580";
      green = "9fdfca";
      yellow = "f3e0b3";
      blue = "a9b8f5";
      magenta = "d7a9ec";
      cyan = "95d4f4";
      white = "e3e9fb";
    };
  };
}
