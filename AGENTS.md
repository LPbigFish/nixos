# Agent guide: NixOS fleet

## Wiring and sources of truth

- `flake.nix` validates `infra/`, imports `modules/profiles.nix`, and generates
  `nixosConfigurations`, deploy-rs nodes, and deploy-rs checks.
- `modules/profiles.nix` decides which modules actually reach each host.
  Its shared modules include `modules/default.nix` and `modules/infrastructure/`
  on servers too. A module file existing or being imported does not imply enablement:
  Orange Pi's scanner is disabled; Nextcloud is not imported.
- Module arguments `inputs`, `infra`, and `hostName` come from `mkHost`;
  `hostName` is the profile key, not necessarily `networking.hostName`.
- Adding a host requires matching entries in `infra/hosts.nix`,
  `modules/profiles.nix`, and `hosts/<name>/`. Deploy hosts also require
  `deploy = true`, `sshHostname`, and `sshUser`.
- `modules/{sops,nvim,flatpak,grub,devkit}` are local flake inputs.
  Rust/Python projects under `modules/devkit/` are starter templates, not fleet tests.

## Verification

Run from the repository root. Replace `netcup` with the affected profile:
`main`, `laptop`, `wsl`, `minimal`, `netcup` (x86_64), or `orangepi5pro` (aarch64).

```sh
nixfmt path/to/changed.nix
# Focused evaluation, without building or activating:
nix eval --raw --no-write-lock-file .#nixosConfigurations.netcup.config.system.build.toplevel.drvPath
# Fleet evaluation and current-system deploy-rs check evaluation:
nix flake check --no-build --no-write-lock-file
# Build one system without activation or a result symlink:
nix build --no-link --no-write-lock-file .#nixosConfigurations.netcup.config.system.build.toplevel
```

- Omit `--no-build` to run the flake's deploy-rs checks; these are not full
  system builds. Uncached Orange Pi builds need an aarch64 builder or emulation.
- `--all-systems` currently fails: `flake.nix` maps deploy-rs libraries including
  `x86_64-darwin`, which the pinned nixpkgs no longer supports. Use focused host
  evaluation above for Orange Pi; do not change inputs just to bypass this.
- Fetching uncached inputs or updating the lockfile requires GitHub SSH access
  for `LPbigFish/PolymarketScanner`, even while its service is disabled.
- `.github/workflows/update.yml` only updates and commits `flake.lock`; it does
  not run checks. Keep lockfile updates separate from unrelated changes.

## Activation and deployment

Only activate when requested, after validation; target affected hosts explicitly.

```sh
sudo nixos-rebuild switch --flake .#main
nh os switch -H main .  # also wrapped by: nhswitch main
nix run github:serokell/deploy-rs -- .#netcup
nix run github:serokell/deploy-rs -- .#orangepi5pro
```

- Pass `.` to `nh`: its configured default flake is
  `/home/lpbigfish/.config/nixos`, not `/etc/nixos`.
- Orange Pi deploys directly to LAN `192.168.18.76`, with no ProxyJump.
  `readme.md`'s jump comment and `opi5pro` install target are stale.
- No `system.autoUpgrade` is currently configured, despite comments in
  `infra/hosts.nix`. Do not change `system.stateVersion` or `home.stateVersion`
  during routine upgrades.

## Network exposure

- Public traffic goes through `netcup` (`37.120.168.146`, WG `10.100.0.1`)
  over `wg0` to `orangepi5pro` (`10.100.0.2`).
- For shared gateway exposure, enable the backend and declare it in
  `infra/services.nix`. `modules/infrastructure/gateway.nix` generates nginx,
  ACME, TCP/UDP forwarding, and public ports; `service-firewall.nix` opens
  backend ports only on `wg0`. Do not duplicate those openings globally.
- Check backend bind addresses and host-local firewall rules as well as the
  registry; evaluate/build both gateway and backend before deploying either.
- `infra/default.nix` rejects unknown service keys, invalid/duplicate ports or
  domains, and public ports reserved for SSH/HTTP/HTTPS/WireGuard.
  `udp.proxy = false` skips forwarding but still opens the gateway UDP port.
- WireGuard interfaces/peers are separate from the registry:
  `hosts/netcup/configuration.nix` and `hosts/orangepi5pro/wireguard.nix`.
- CouchDB/Obsidian LiveSync uses backend `5984` and
  `obsidian.lpbigfish.xyz`; preserve its long-polling proxy settings.

## Secrets and boot constraints

- SOPS defaults to `secrets/secrets.yaml`; service modules may select other files.
  Use `sops edit` / `sops updatekeys`; keep plaintext out of the repo, Nix store,
  and logs. Changing `.sops.yaml` recipients can lock hosts out.
- `modules/sops/flake.nix` bind-mounts `/nix/persist/etc/ssh` at `/etc/ssh`
  for host-key decryption; `SOPS_AGE_KEY_FILE` points to
  `/nix/persist/var/lib/sops-nix/key.txt` and key generation is disabled.
- Desktop OpenCode config comes from `secrets/opencode.yaml` via SOPS in the
  main/laptop host modules; `modules/opencode.json` is only a schema stub.
- Orange Pi boots via U-Boot/extlinux, not GRUB/systemd-boot. Its SD card holds
  `/boot`, separately from the NVMe Disko layout in
  `hosts/orangepi5pro/orange-disk.nix`; do not repartition it as a generic PC.
