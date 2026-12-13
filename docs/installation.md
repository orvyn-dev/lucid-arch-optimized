# Arch Linux installation and rebuild checklist

Reference workstation: UEFI Dell Latitude 5300, Intel CPU/iGPU, 8 GB RAM, Windows/Arch dual boot, ext4 root and separate Arch EFI system partition mounted at /boot/efi. This is a guided rebuild, not an unattended installer. The original installation and subsequent tuning were performed manually; the complete sequence below has not been retested on a blank disk.

## 1. Before installation

- Back up Windows, Linux personal files and project source independently; configuration snapshots are not disk images. Verify recovery keys for any Windows device encryption or BitLocker before changing firmware or partitions.
- Obtain and verify the current official Arch ISO, prepare a live USB and boot it in UEFI mode. Follow the [Arch installation guide](https://wiki.archlinux.org/title/Installation_guide).
- If preserving Windows, shrink its partition from Windows only if needed. Disable Windows Fast Startup if sharing NTFS; never write to a hibernated Windows filesystem.
- Decide on disk encryption before creating filesystems. The tested Linux root was plain ext4; Secure Boot was disabled. Neither is a recommendation against enabling these protections on a new installation.
- Keep the Windows EFI, Microsoft reserved, Windows OS and recovery partitions intact. Do not reuse partition numbers or UUIDs from screenshots or old backups.

## 2. Live environment

```bash
cat /sys/firmware/efi/fw_platform_size
lsblk -o NAME,SIZE,FSTYPE,PARTTYPENAME,MOUNTPOINTS
timedatectl
ip link
```

For Wi-Fi use iwctl in the live environment: list devices, scan the selected device, list networks and connect interactively. Verify connectivity with ping and DNS. Confirm the selected Linux root and Arch EFI partition using size, type and ownership. Partitioning and formatting are intentionally not automated here: follow the official guide and stop if disk identity is uncertain.

Mount the verified Linux root at /mnt and Arch EFI partition at /mnt/boot/efi (create the directory after mounting root). Inspect with findmnt -R /mnt and lsblk. For a new encrypted layout follow the appropriate ArchWiki dm-crypt instructions instead.

## 3. Install base packages

From the live system, only after correct mounts are confirmed:

```bash
pacstrap -K /mnt base base-devel linux linux-lts linux-firmware intel-ucode mesa vulkan-intel networkmanager sudo git vim grub efibootmgr os-prober
genfstab -U /mnt > /mnt/etc/fstab
cat /mnt/etc/fstab
arch-chroot /mnt
```

Use genfstab output for a fresh install only; review existing fstab before replacing it on a recovery system. Verify that both Linux mounts are correct and no unintended Windows partitions are included. Install the appropriate firmware/microcode instead on non-Intel hardware.

Inside the chroot, set timezone and locale according to preference. Example for India:

```bash
ln -sf /usr/share/zoneinfo/Asia/Kolkata /etc/localtime
hwclock --systohc
```

Uncomment en_US.UTF-8 UTF-8 in /etc/locale.gen, run locale-gen, write LANG=en_US.UTF-8 to /etc/locale.conf, and set a chosen hostname in /etc/hostname. Set the root password interactively with passwd. Create an ordinary account using useradd -m -G wheel -s /bin/bash YOUR_USER (replace YOUR_USER), then passwd YOUR_USER. Use EDITOR=vim visudo to enable password-required wheel sudo access, and visudo -c to check syntax. Avoid NOPASSWD. Enable NetworkManager.

```bash
systemctl enable NetworkManager.service
```

## 4. GRUB and fallback kernel

Verify the Arch EFI mount and UEFI mode again. These commands target the installed Arch EFI, not Windows EFI:

```bash
findmnt /boot/efi
grub-install --target=x86_64-efi --efi-directory=/boot/efi --bootloader-id=Arch
```

Review /etc/default/grub. The tested policy was GRUB_DEFAULT=0, GRUB_TIMEOUT=5, GRUB_TOP_LEVEL="/boot/vmlinuz-linux", with an accessible menu. For dual boot, inspect and mount the Windows EFI separately as needed for os-prober, and explicitly opt into GRUB_DISABLE_OS_PROBER=false only when probing trusted installed systems. Consult [GRUB](https://wiki.archlinux.org/title/GRUB) for current instructions. Preserve Windows Boot Manager and never format its EFI partition.

```bash
grub-mkconfig -o /boot/grub/grub.cfg
grub-script-check /boot/grub/grub.cfg
```

Inspect the generated menu for normal and LTS kernels, microcode/initramfs and Windows if applicable. Exit the chroot, unmount cleanly, reboot and verify a normal login. Test LTS via Advanced options and Windows separately. Do not remove the working kernel or live media before both Linux boot paths work.

## 5. Desktop and workstation

- Install current Hyprland and Quickshell, and follow the reviewed upstream [Lucid instructions](https://github.com/Sn3akyy1/lucid). Do not pipe an unreviewed installer into a shell. The tested versions were Hyprland 0.57.2 and Quickshell 0.3.2; do not pin these versions.
- Select the intended session in SDDM. Confirm a working terminal and network before applying visual tuning. The tested desktop used Kitty, Fish, Thunar and Brave Origin; obtain browser packages from trusted sources and review any AUR build.
- Follow [workstation setup](workstation.md), then the repository [optimization steps](../README.md), [Quickshell repair](quickshell.md) only if needed, [development](development.md), and [security](security.md).
- Finish with [maintenance and verification](maintenance.md). Restore reviewed settings from private recovery archives only after a working base installation, not by extracting over /.

Reference: [ArchWiki installation](https://wiki.archlinux.org/title/Installation_guide), [Windows dual boot](https://wiki.archlinux.org/title/Dual_boot_with_Windows), [GRUB](https://wiki.archlinux.org/title/GRUB).
