# sddm-theme.nix: login screen matching the waybar, wofi and mako themes

{ config, pkgs, lib, ... }:
let
  # Same picture hyprpaper uses. It is not in this repo, so without it the
  # login screen falls back to a plain dark background instead of failing the build.
  wallpaper = /home/dan/Pictures/cat_leaves.png;

  leaves = pkgs.runCommand "sddm-theme-leaves" { } ''
    theme=$out/share/sddm/themes/leaves
    mkdir -p $theme
    cp ${./sddm-theme}/* $theme/
    ${lib.optionalString (builtins.pathExists wallpaper) "cp ${wallpaper} $theme/background.png"}
  '';
in
{
  ############################
  # SDDM theme
  ############################
  # SDDM itself is enabled in hyprland.nix; fonts come from fonts.nix.
  services.displayManager.sddm.theme = "leaves";
  environment.systemPackages = [ leaves ];
}
