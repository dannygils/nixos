# nvidia.nix

{ config, pkgs, ... }:
{
  ############################
  # NVIDIA Video Driver
  ############################
  services.xserver.videoDrivers = [ "nvidia" ];

  ############################
  # NVIDIA Configuration
  ############################
  hardware.nvidia = {
    modesetting.enable = true;
    # This machine is never suspended (no sleep events in the journal),
    # so the suspend/resume hooks are not needed.
    powerManagement.enable = false;
    nvidiaSettings = true;
    # PINNED, deliberately. Previously `nvidiaPackages.latest`, which combined
    # with cleanup.nix's 04:00 autoUpgrade meant the driver could move on any
    # night. That silently breaks FFXI: the Flatpak sandbox needs
    # org.freedesktop.Platform.GL{,32}.nvidia-<exact version>, and NVIDIA's
    # userspace must match the kernel module exactly. When they desync the
    # symptom is only visible deep in a Wine log:
    #   err:wgl:X11DRV_WineGL_InitOpenglInfo couldn't initialize OpenGL
    #
    # To move the driver deliberately:
    #   1. bump the version + hashes below (see nixpkgs
    #      pkgs/os-specific/linux/nvidia-x11/default.nix)
    #   2. sudo nixos-rebuild switch
    #   3. flatpak update --user      <-- pulls the matching GL extensions
    #   4. verify: cat /sys/module/nvidia/version
    #              flatpak list | grep nvidia
    package = config.boot.kernelPackages.nvidiaPackages.mkDriver {
      version            = "595.112.07";
      sha256_64bit       = "sha256-Gjjs1Tii2mIypzMBhAY69Z6fyUbJCMylVb0HkJhIufA=";
      sha256_aarch64     = "sha256-7qQuOKX9xS/wpKa+bEOqsS2euJjJu182vl+6UU6bxR0=";
      openSha256         = "sha256-nQnXGCcvo4i7eGaVft3Xc9dRUPPH0v9Zi87cfI4i/Ys=";
      settingsSha256     = "sha256-2bWSou/9J3EojhSRXBol/+yGGu2XZ6EuCptb5qXHM14=";
      persistencedSha256 = "sha256-cGMEUXN7WPu822zZDLTSu6Owj8VXG4PNmhe9oKqMMKI=";
    };
    # RTX 3090 Ti (Ampere) supports the open modules; the proprietary ones
    # still build and work on this branch, so leaving as-is. Flip to true if
    # a future driver drops proprietary support for Turing+.
    open = false;
    # Keeps the driver initialised so the GPU doesn't re-init per client
    nvidiaPersistenced = true;
  };

  ############################
  # Graphics Support
  ############################
  hardware.graphics.enable      = true;
  hardware.graphics.enable32Bit = true;
  hardware.graphics.extraPackages = with pkgs; [
    nvidia-vaapi-driver   # VA-API -> NVDEC bridge for hardware video decode
  ];

  ############################
  # Environment: VA-API + EGL
  ############################
  # No LD_LIBRARY_PATH here: a session-wide value leaks into every child
  # process (Steam runtime, 32-bit apps, nix-shell). Nix-built programs that
  # need the driver already have /run/opengl-driver/lib in their RUNPATH.
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME         = "nvidia";
    NVD_BACKEND               = "direct";
    GBM_BACKEND               = "nvidia-drm";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
  };
}
