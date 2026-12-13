# Maintenance, final verification and recovery checklist

Final observations recorded 14 December 2026. These checks are not a guarantee of security, hardware lifetime or future compatibility. Commands are for the tested Arch workstation and may need adaptation.

## Routine updates

Read [Arch news](https://archlinux.org/news/) before upgrades and keep a current recovery copy. Use normal full system upgrades; avoid partial upgrades and blindly replacing pacman-managed packages. Review AUR/local builds separately.

```bash
checkupdates
sudo pacman -Syu
sudo pacman -Dk
sudo pacdiff
```

Review .pacnew/.pacsave merges individually; pacdiff is interactive, not a command to accept every replacement. Restart applications or reboot after relevant updates. Rebuild Quickshell only if the compatibility check actually reports a mismatch; see [repair guide](quickshell.md).

## Periodic health checks

```bash
systemctl list-timers --all
systemctl --failed
systemctl --user --failed
df -h /
free -h
swapon --show
cat /proc/pressure/memory
sensors
sudo smartctl -H -A /dev/nvme0
sudo smartctl -l error,16 /dev/nvme0
```

Use the correct device. Enable fstrim.timer for supported SSD filesystems and paccache.timer (pacman-contrib) if not already configured. The tested timers ran weekly and retained the default three cached package versions. Do not clear the entire cache or prune containers automatically. Keep Linux and Linux LTS installed; review kernel/initramfs boot files and GRUB entries after relevant updates.

For security, rerun Lynis and arch-audit periodically and verify individual CVEs against current advisories; do not treat an unchanged score or empty update list as proof of security. Check UFW and AppArmor, time synchronization, and actual listening ports. See [security](security.md).

## Post-reboot validation

```bash
uname -r
systemd-analyze
hyprctl configerrors
quickshell --private-check-compat
swapon --show
powerprofilesctl get
systemctl is-active apparmor ufw systemd-timesyncd
timedatectl
sysctl kernel.kptr_restrict fs.protected_fifos fs.protected_regular fs.suid_dumpable dev.tty.ldisc_autoload
grep -H . /proc/sys/net/ipv4/conf/*/send_redirects
systemctl --user is-active hypridle pipewire pipewire-pulse wireplumber
systemctl --failed
systemctl --user --failed
```

Check IPv4/IPv6/DNS, VPN connection and disconnection, screen locking/unlocking, playback, webcam and sleep/resume as needed. Verify the preferred profile and charge thresholds after a later reboot; Balanced was selected after the last documented reboot, so its persistence was not confirmed. Verify both Linux boot options after changes affecting boot. Do not infer actual lock or audio behavior solely from active services.

## Recovery strategy

1. If normal kernel boot fails, choose LTS from GRUB Advanced options. If neither works, boot verified Arch live media.
2. Identify actual partitions and mount them deliberately. Use arch-chroot when appropriate; never run a bootloader repair on an unverified EFI partition.
3. If storage fails, install a working base system on replacement storage. Use package inventories to install current versions and merge reviewed settings. Do not blindly overwrite /etc, users, passwords, keyrings, PAM, sudoers, fstab or EFI files.
4. Maintain independently stored encrypted configuration archives with SHA-256 manifests, plus separate personal data/project backups and an offline copy. Verify the encrypted archive after upload and download; verify decryption and inner file checksums in a private staging directory. A colocated checksum is not an independent signature. Never upload plaintext secrets, raw diagnostics, packet captures, machine IDs, serials or private configuration to a public repository.
5. Test restoration in an isolated environment when possible. Keep live media and access to credentials independent of the laptop. Configuration archives are not bootable or full disk images.

## Remaining limitations

The original normal and LTS kernels were boot-tested; the final standard-kernel reboot verified hardening, ZRAM, desktop compatibility and networking. The final LTS boot after all hardening, Windows reboot, Balanced profile persistence, sustained-load thermals, automatic fan management, actual auto-lock/suspend/audio/webcam, complete CVE verification, independent system-wide IPv6 VPN routing and forced-drop leak tests, and full recovery restoration were not verified. Offline USB recovery media and separate full personal-data backups are recommended, not demonstrated. Secure Boot and full disk encryption were not configured in this project; evaluate according to the physical threat model.

References: [Arch maintenance](https://wiki.archlinux.org/title/System_maintenance), [troubleshooting](https://wiki.archlinux.org/title/General_troubleshooting), [Arch security tracker](https://security.archlinux.org/).
