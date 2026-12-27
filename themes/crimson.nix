# Near-black, crimson and bone cream, from crimson_eye.png.
{
  wallpaper = ../wallpapers/crimson_eye.png;
  nvim = "crimson"; # nvim/lua/themes/crimson.lua
  tmuxAccent = "red"; # ANSI name closest to accent

  colors = {
    bg = "0b0607";
    surface = "160c0e";
    raised = "321a1e";
    accent = "e5344a";
    accentSoft = "f0717c"; # mostly translucent, for borders
    text = "f0e4e0";
    muted = "a9878a";
    onAccent = "1a0508";

    # Status signals, meant to stand out from the accent.
    recording = "ff5a5f";
    attention = "f5a623"; # paused stopwatch, maximized window
  };

  ansi = {
    normal = {
      black = "0b0607";
      red = "e5344a";
      green = "8fb573";
      yellow = "e8b45a";
      blue = "8a94c8";
      magenta = "c77ba8";
      cyan = "8fb5ae";
      white = "a9878a";
    };
    bright = {
      black = "6b474c";
      red = "ff7b7f";
      green = "abcb92";
      yellow = "f2cc85";
      blue = "a9b2de";
      magenta = "dda3c4";
      cyan = "aed0c9";
      white = "f0e4e0";
    };
  };
}
