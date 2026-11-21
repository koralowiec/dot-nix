{ pkgs, pkgs-unstable, ... }:
{
  environment.systemPackages = [
    pkgs-unstable.handy
    # Used by Handy to type text on Wayland
    pkgs.wtype
  ];

  # rdev grab() creates virtual input devices via /dev/uinput, which defaults
  # to root-only. Mirrors the udev rule from Handy's upstream NixOS module.
  services.udev.extraRules = ''
    KERNEL=="uinput", GROUP="input", MODE="0660"
  '';
}
