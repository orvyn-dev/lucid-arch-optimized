# Lucid Arch Optimized

Personal reproducibility guide for [Lucid](https://github.com/Sn3akyy1/lucid) on Arch Linux. This is an independent tuning companion, not a fork or replacement for Lucid. Install Lucid using its upstream instructions first. Tested baseline (12 December 2026): Dell Latitude 5300, i5-8365U, Intel UHD 620, 8 GB RAM, Hyprland 0.57.2 (Lua configuration), Quickshell 0.3.2, Qt 6.12.1, dual 1080p displays at 60 and 144 Hz. The user reported no noticeable lag after tuning. Other releases/hardware may differ.

## Quick start

Run as your normal desktop user from this repository, in a terminal inside Hyprland. Scripts explicitly use Bash; they can be launched from Fish too.

```sh
bash scripts/verify.sh
bash scripts/optimize-hyprland.sh
```

The optimization script checks the expected Lua layout, backs up the two modified files, applies targeted edits, then reloads Hyprland. If the layout has changed it stops instead of blindly replacing settings. Review any changes. It does not install Lucid or copy private dotfiles.

| Setting | Original | Optimized |
|---|---:|---:|
| windowsOut | 20.5 | 2.5 |
| windowsIn | 3.5 | 2.5 |
| windows (parent, including inherited movement) | 6 | 3 |
| blur size | 9 | 5 |
| blur passes | 3 | 2 |

Hyprland speed units here represent tenths of a second. Glass effects, rounded corners, existing cursor plugin, OpenGL, and monitor refresh rates are left unchanged. No GPU clock or kernel tweaks.

## ZRAM (optional, if not already configured)

Check `swapon --show` and inspect any existing `/etc/systemd/zram-generator.conf` and drop-ins first. Do not replace an existing swap configuration blindly. On a fresh setup without ZRAM:

```sh
sudo pacman -Syu --needed zram-generator
sudo install -Dm644 config/zram-generator.conf /etc/systemd/zram-generator.conf
sudo modprobe zram
sudo systemctl daemon-reload
sudo systemctl start dev-zram0.swap
zramctl
swapon --show
```

Expected on the tested laptop: ~3.7 GiB logical capacity, ZSTD, priority 100. Default swappiness 60 was retained. Recheck after reboot. The configured size is not preallocated RAM. If activation fails, inspect `journalctl -b -u systemd-zram-setup@zram0.service -u dev-zram0.swap`. Do not force swapoff under memory pressure; removing this configuration should be planned with enough free memory and a reboot.

## Quickshell compatibility

See [repair guide](docs/quickshell.md). Rebuild only if the compatibility check actually reports a mismatch; never blindly reinstall the December 2026 binary after a later Qt update.

## Backup and rollback

```sh
bash scripts/backup.sh
```

Backups are local, potentially private, and stored outside this repository. The patch script prints its own backup directory. To undo just the Lua edits, copy `animations.lua` and `decorations.lua` from that directory into `~/.config/hypr/modules/` and run `hyprctl reload`. Check `hyprctl configerrors`. Do not copy an entire old config over a newer Lucid version without review.

## Development environment

See the [development setup guide](docs/development.md) for Git, Python/uv, C/C++, Go, Node.js/TypeScript, Zed and rootless Podman. The guide contains sanitized reproduction steps and test limitations, not private configuration backups. Virtual machines are optional and were deferred.

## Cybersecurity and networking

See the [security setup guide](docs/security.md) for network diagnostics, authorized localhost testing, Wireshark permissions, Lynis and arch-audit, selective kernel hardening, and documented limitations. Raw security reports and recovery archives are not published here.

## Maintenance

After Arch updates, check `quickshell --private-check-compat`, `hyprctl configerrors`, and `swapon --show`. Lucid updates may replace edited files. Review upstream differences before reapplying. Keep a local backup of any rebuilt package matching the installed Qt version; do not freeze Qt or use partial upgrades. If performance remains good, avoid unnecessary further tuning.

See [measured results](docs/benchmarks.md) for the limitations of the tests and [upstream references](https://wiki.archlinux.org/title/Arch_build_system).

This repository deliberately contains no complete upstream dotfiles, personal configuration, raw diagnostic logs, or compiled packages. The scripts are a new reproduction of the successful manual steps, not a claim that every script has run on the target laptop.
