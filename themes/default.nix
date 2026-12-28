# Theme loader. To switch themes, change `active` to the name of another file
# in this directory and rebuild.
#
# The configs under hypr/, quickshell/, rofi/, tmux/ and nvim/ carry placeholders
# that are filled in here at build time:
#   @accent@, @text@, ...   any name in the theme's `colors`
#   @normal.red@, ...       any name in its `ansi` sets
#   @wallpaper@, @nvimTheme@, @tmuxAccent@
# Colors are six hex digits without '#', so a config can add its own prefix and
# alpha ("#e0@surface@" in QML, "rgba(@accent@e6)" in Hyprland).
{ pkgs }:
let
  active = "perfect-blue";

  inherit (pkgs) lib;
  theme = import (./. + "/${active}.nix");

  # As a string rather than a Nix path: hyprpaper's settings are rendered by
  # toHyprconf, whose scalar leaves go through generators.mkValueStringDefault,
  # which aborts on a path value.
  wallpaper = "${theme.wallpaper}";

  ansiTokens = lib.concatMapAttrs (
    set: lib.mapAttrs' (name: lib.nameValuePair "${set}.${name}")
  ) theme.ansi;

  tokens = lib.mapAttrs' (name: lib.nameValuePair "@${name}@") (
    theme.colors
    // ansiTokens
    // {
      inherit wallpaper;
      inherit (theme) tmuxAccent;
      nvimTheme = theme.nvim;
    }
  );

  # Lowercase first letter, so wpctl's @DEFAULT_AUDIO_SINK@ is not a placeholder.
  placeholder = "@[a-z][a-zA-Z.]*@";
in
{
  inherit wallpaper;
  inherit (theme) colors ansi;

  # Contents of a single file with its placeholders filled in.
  renderFile =
    file:
    let
      text = builtins.replaceStrings (lib.attrNames tokens) (lib.attrValues tokens) (
        builtins.readFile file
      );
      unknown = lib.concatLists (lib.filter lib.isList (builtins.split "(${placeholder})" text));
    in
    lib.throwIf (
      unknown != [ ]
    ) "${toString file}: theme \"${active}\" does not define ${toString unknown}" text;

  # Copy of a whole directory with the placeholders in every file filled in.
  renderDir =
    name: dir:
    pkgs.runCommand name
      {
        script = lib.concatStrings (
          lib.mapAttrsToList (token: value: "s|${lib.escapeRegex token}|${value}|g\n") tokens
        );
        passAsFile = [ "script" ];
      }
      ''
        cp -r ${dir} $out
        chmod -R u+w $out
        find $out -type f -exec sed -i -f "$scriptPath" {} +
        if grep -rnE '${placeholder}' $out; then
          echo 'theme "${active}" does not define the placeholders above' >&2
          exit 1
        fi
      '';
}
