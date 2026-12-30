# Frederik's NixOS systems

One flake pins nixpkgs and the Nixvim overlay for both workstations.
The workstation profile selects `linuxPackages_7_3`. The current lock file
provides Linux 7.3.11. Check the kernel version when updating inputs.

| Output | Local settings | State version |
| --- | --- | --- |
| `nixos-battlestation` | NVIDIA, HDR, boot timeout | 25.05 |
| `nixos-ideapad` | AMD, LUKS, power and lid policy, Tailscale, embedded debugging | 25.11 |

## Where settings live

- `flake.nix` maps each hostname to its entry point and applies the overlay.
  Each generated hardware file supplies its host platform.
- `hosts/<device>/configuration.nix` selects imports, NFS exports, autologin
  and state version. Generated hardware files stay with their device.
- `modules/hardware/nvidia.nix` sets up the open NVIDIA driver and VA-API.
  Override the default driver with `hardware.nvidia.package` if needed.
  Import `modules/graphics/hdr.nix` for HDR support.
- `modules/tweaks.nix` collects tuning and compatibility workarounds under
  `personal.tweaks`. Common enables Nix download tuning. Workstation adds
  low-latency audio and Bluetooth tuning. Only the Battlestation disables
  WebKit compositing. Override any profile default in a host file, for
  example with `personal.tweaks.lowLatencyAudio = false;`.
- `modules/hardware/amd.nix` enables AMD microcode, active P-state control
  and graphics with 32-bit support. `modules/power/laptop.nix` handles
  power profiles, battery settings and lid behavior.
- `profiles/common.nix` sets Nix, garbage collection, time and locale.
  `profiles/workstation.nix` imports common and adds the kernel, EFI boot,
  networking, desktop services, tools and workstation access policy.
- `users/frederik.nix` defines the account and shared groups.
  `modules/embedded-debug.nix` adds dialout and USB rules on the IdeaPad.
- `modules/storage.nix` turns each local path in `personal.nfsShares` into
  an NFS automount. The IdeaPad has separate LAN and Tailscale paths.
- Gaming and workstation firewall exceptions are explicit imports.
  Review the Steam and game ports in `modules/gaming.nix` and the additional
  ports and reverse-path setting in `modules/workstation-firewall.nix`
  before reusing them on another network.

Both machines rely on an external Home Manager configuration to start
Hyprland via zsh. This flake installs the Home Manager CLI.

## Adding a machine

Create a directory under `hosts/` with the machine's generated hardware file
and a configuration importing that file. Select a profile, user and optional
modules. Set the installation's own state version. Register the hostname in
`flake.nix` and add new files to Git before evaluating.

## Checking and deploying

Run these checks from the repository root after changing shared modules
or updating inputs with `nix flake update`.

```sh
nix flake check --no-build
for host in nixos-battlestation nixos-ideapad; do
  nix eval --raw ".#nixosConfigurations.$host.config.boot.kernelPackages.kernel.version"
  echo
  nix build --no-link --print-out-paths ".#nixosConfigurations.$host.config.system.build.toplevel" || exit 1
done
```

On an existing machine, install the matching boot entry and reboot to test
the kernel. Keep a working generation available in the boot menu.

```sh
sudo nixos-rebuild boot --flake ".#$(hostname)"
```

After rebooting, check `uname -r`, graphics, login, networking and mounts.
Verify suspend on the IdeaPad and NVIDIA on the desktop. Roll out the same
commit to the second device after the first passes its checks.
