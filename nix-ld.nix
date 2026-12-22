# nix-ld.nix: run generic prebuilt (non-Nix) dynamically linked binaries
{ config, pkgs, lib, ... }:

{
  ############################
  # nix-ld
  ############################
  # Replaces the /lib64/ld-linux-x86-64.so.2 stub (environment.ldso) with a shim that
  # redirects to Nix's glibc loader, so binaries built for generic Linux can start.
  #
  # Needed by the Claude Code VS Code extension: its sign-in, workspace-trust and logout
  # checks always spawn the bundled
  # ~/.vscode/extensions/anthropic.claude-code-*/resources/native-binary/claude,
  # which hard-codes the generic interpreter path. The nixpkgs `claude-code` package in
  # packages.nix is patchelf'd and unaffected; keep both.
  #
  # The module's default `libraries` set (zlib, stdenv.cc.cc, openssl, systemd, ...) already
  # covers that binary's needs (glibc only). Add to programs.nix-ld.libraries if some other
  # prebuilt binary later reports a missing .so.
  programs.nix-ld.enable = true;
}
