# virtualisation.nix: KVM/QEMU virtualization via libvirtd + virt-manager
{ config, pkgs, lib, ... }:

{
  virtualisation.libvirtd.enable = true;

  # Installs virt-manager and enables the dconf support it needs
  programs.virt-manager.enable = true;

  # nixpkgs' libvirtd module unconditionally puts pkgs.cloud-hypervisor on virtchd's PATH
  # (nixos/modules/virtualisation/libvirtd.nix), so the system evaluates it even though
  # virtchd is never started here. cloud-hypervisor is currently marked insecure
  # (GHSA-v7p5-939x-236r), which breaks the whole rebuild. We only run QEMU/KVM, so drop
  # it instead of adding it to permittedInsecurePackages.
  systemd.services.virtchd.path = lib.mkForce [ ];

  # The `libvirtd` group for dan is declared in users.nix
}
