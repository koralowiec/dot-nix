{ config, pkgs, ... }:
let
  rocmOverrideGfx = "10.3.0";
  rocmVisibleDevices = "0";
in
{
  imports = [ ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.supportedFilesystems = [ "ntfs" ];

  boot.kernelPackages = pkgs.linuxPackages;

  # Define your hostname
  networking.hostName = "microwave";

  # Disable IPv6
  networking.enableIPv6 = false;
  boot.kernelParams = [
    "ipv6.disable=1"
    # Log xHCI port status change events (raw PORTSC bits) to find out why the
    # USB hub behind xhci 0a:00.4 randomly disconnects after resume from suspend.
    # Remove once the cause is known.
    "xhci_hcd.dyndbg=\"file xhci-ring.c +p\""
  ];

  networking.firewall.allowedTCPPorts = [ 4096 ];

  # Boot splash; also draws the LUKS passphrase prompt graphically
  boot.plymouth.enable = true;

  # Configure video drivers for X server
  services.xserver.videoDrivers = [ "amdgpu" ];
  # Configure dedicated GPU as the first Device section for X server
  services.xserver.deviceSection = ''
    BusID "PCI:3:0:0"
  '';

  # GPU monitor and ROCm tooling; installed here rather than globally because only microwave has an AMD GPU
  environment.systemPackages = [
    pkgs.amdgpu_top
    pkgs.rocmPackages.rocminfo
    pkgs.rocmPackages.rocm-smi
    pkgs.rocmPackages.clr
  ];

  # Many ROCm tools look for the HIP runtime under /opt/rocm/hip
  systemd.tmpfiles.rules = [
    "L+ /opt/rocm/hip - - - - ${pkgs.rocmPackages.clr}"
  ];

  # ROCm has no rocblas kernels for this GPU's gfx1032 target (Ollama would
  # fall back to the CPU), so present it as the compatible gfx1030 instead. The
  # override applies to every ROCm device, so restrict ROCm programs to the
  # dedicated GPU (device 0) and keep them away from the iGPU (gfx90c).
  # Remove once ROCm ships gfx1032 support.
  environment.sessionVariables = {
    HSA_OVERRIDE_GFX_VERSION = rocmOverrideGfx;
    HIP_VISIBLE_DEVICES = rocmVisibleDevices;
  };
  services.ollama = {
    inherit rocmOverrideGfx;
    environmentVariables.HIP_VISIBLE_DEVICES = rocmVisibleDevices;
  };

  # Fix for audio crackling
  # https://discourse.nixos.org/t/strange-audio-issues-after-updating/57098/7
  services.pipewire = {
    extraConfig.pipewire = {
      "context.properties" = {
        "default.clock.rate" = 48000;
        "default.clock.quantum" = 2048;
        "default.clock.min-quantum" = 2048;
        "default.clock.max-quantum" = 8192;
      };
    };
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?
}
