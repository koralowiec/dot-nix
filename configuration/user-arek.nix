{ pkgs, ... }:
{
  # My user
  users.users.arek = {
    isNormalUser = true;
    description = "arek";
    extraGroups = [
      "docker"
      "input"
      "libvirtd"
      "networkmanager"
      "wheel"
    ];
    packages = with pkgs; [
      firefox
    ];
  };
}

