{ pkgs, ... }:

{
  boot.loader.grub = {
    copyKernels = true;
    configurationLimit = 5;

    extraGrubInstallArgs = [
      "--modules=tpm"
      "--disable-shim-lock"
    ];

    extraInstallCommands = ''
      ${pkgs.sbctl}/bin/sbctl sign \
        /boot/EFI/NixOS-boot/grubx64.efi

      for kernel in /boot/kernels/*-bzImage; do
        [ -f "$kernel" ] || continue
        ${pkgs.sbctl}/bin/sbctl sign "$kernel"
      done
    '';
  };

  environment.systemPackages = with pkgs; [
    sbctl
    sbsigntool
    efibootmgr
    efitools
    tpm2-tools
    openssl
  ];

  programs.nh.clean.enable = false;
}
