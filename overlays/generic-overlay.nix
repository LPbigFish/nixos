final: prev: {
  orchis-theme = prev.callPackage ../packages/orchis-theme.nix { };
  resolve-convert = prev.callPackage ../packages/resolve-convert.nix { };
  terraria-server = prev.callPackage ../packages/terraria-server.nix { };
  gstack = prev.callPackage ../packages/gstack.nix { };
  flowsurface = prev.callPackage ../packages/flowsurface.nix { };
  reboot-gaming = (
    prev.writeShellApplication {
      name = "reboot-gaming";

      runtimeInputs = [ prev.systemd ];

      text = ''
        sudo eac-nix-boot-next
        systemctl reboot
      '';
    }
  );
}
