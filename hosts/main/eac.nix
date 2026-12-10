{ pkgs, lib, ... }:
{
  programs.eac-nix = {
    enable = true;
    nvidia.enable = true;
  };

  hardware.graphics.enable32Bit = true;

  hardware.xone.enable = lib.mkForce false;

  programs.obs-studio.enableVirtualCamera = lib.mkForce false;

  programs.nh.clean.enable = lib.mkForce false;

  environment.systemPackages = with pkgs; [
    sbctl
    sbsigntool
    efibootmgr
    tpm2-tools
    keyutils
    mokutil
    vulkan-tools
    umu-launcher
  ];
}
