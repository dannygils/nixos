# flatpak.nix: Flatpak runtime, for apps with no nixpkgs package (Lumoria)

{ config, pkgs, lib, ... }:
{
  ############################
  # Flatpak
  ############################
  # Installs the flatpak CLI + fuse3, the system-wide installation under
  # /var/lib/flatpak, the dbus/systemd units and the polkit rules, and adds
  # both exports dirs to environment.profiles so installed apps land in
  # $PATH and in the launcher's .desktop search path.
  #
  # Deliberately not repeated here:
  #   - xdg.portal: programs.hyprland already enables it with the hyprland
  #     and gtk portals (see hyprland.nix). The flatpak module asserts
  #     xdg.portal.enable == true, which that satisfies.
  #   - fonts.fontDir.enable: the flatpak module turns it on itself, so host
  #     fonts from fonts.nix are visible inside the sandbox. It materialises
  #     /run/current-system/sw/share/X11/fonts on the next switch.
  #
  # Remotes and apps are *not* declarative. This is a channel-based config
  # with no home-manager, so there is no nix-flatpak module to drive them;
  # add them once per user with `flatpak remote-add --user` /
  # `flatpak install --user` (see the notes below).
  services.flatpak.enable = true;

  ############################
  # Notes
  ############################
  # Lumoria (FFXI installer/launcher, https://github.com/Windower/Lumoria)
  # is distributed on Flathub as net.windower.Lumoria:
  #
  #   flatpak remote-add --user --if-not-exists flathub \
  #     https://dl.flathub.org/repo/flathub.flatpakrepo
  #   flatpak install --user -y flathub net.windower.Lumoria
  #   flatpak run net.windower.Lumoria
  #
  # NVIDIA caveat: flatpak needs a GL extension matching the *exact* host
  # driver version (org.freedesktop.Platform.GL.nvidia-<ver>). nvidia.nix
  # tracks nvidiaPackages.latest and cleanup.nix auto-upgrades at 04:00, so
  # a driver bump can leave the extension behind. After any driver change:
  #
  #   cat /sys/module/nvidia/version          # host driver
  #   flatpak list --user | grep -i nvidia    # installed extension
  #   flatpak update --user                   # pull the matching one
}
