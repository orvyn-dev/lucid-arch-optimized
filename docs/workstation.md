# Workstation configuration

Tested on the Intel-based Lucid workstation in December 2026. Apply individual sections only if missing; inspect existing configuration and keep a rollback copy. Commands are examples for Arch, not an all-in-one installer.

## Graphics, audio and session

```bash
sudo pacman -Syu --needed mesa vulkan-intel intel-media-driver libva-utils pipewire pipewire-pulse pipewire-alsa wireplumber alsa-utils upower bluez bluez-utils power-profiles-daemon lm_sensors smartmontools pacman-contrib
lspci -k
vainfo
wpctl status
```

Review package conflicts before accepting. Intel i915, Mesa and iHD VA-API were used; AV1 decode was not established on UHD 620. Brave Origin hardware video decode was checked in the original browser session. Do not force unsupported codecs, replace driver packages blindly, or disable browser sandboxing. PipeWire services were active, but actual speaker and webcam operation need separate tests.

Enable Bluetooth only if needed (sudo systemctl enable --now bluetooth.service). Keep the session's portal and Polkit agent from Lucid; do not launch competing agents. SDDM, Hypridle and WirePlumber were enabled on the tested system. Confirm the actual lock screen and suspend behavior rather than treating a running daemon as proof. Test loginctl lock-session with saved work and a known working password; confirm unlock. Fingerprint support was deferred; do not add a nonfunctional PAM module.

## Network and VPN

```bash
nmcli device status
nmcli device wifi list
nmcli --ask device wifi connect "YOUR_SSID"
nmcli -f NAME,TYPE,DEVICE connection show --active
```

The Intel Wi-Fi adapter was wlo1 on the reference host. Substitute the actual connection profile and interface. Only if Wi-Fi power saving causes instability or latency and the power trade-off is acceptable:

```bash
nmcli connection modify "YOUR_PROFILE" 802-11-wireless.powersave 2
```

Reconnect the profile to apply, preferably at the local console; check iw dev YOUR_INTERFACE get power_save. The tested home Wi-Fi and phone hotspot profiles used this setting. It may increase battery consumption. Do not disable IPv6 or replace DNS globally.

Install Proton VPN following the [provider's Arch instructions](https://protonvpn.com/support/linux-vpn-arch); verify current package names and support status. Use the GUI, log in interactively, keep auto-connect and persistent kill switch off if following the tested on-demand preference. The latter trades away fail-closed protection when the tunnel unexpectedly drops. Do not delete temporary VPN-managed interfaces while connected.

Before, during and after connection, inspect nmcli active connections, ip -4 route get 1.1.1.1, IPv4 and IPv6 connectivity and DNS. Use https://ipleak.net/ and an extended test at https://www.dnsleaktest.com/ while connected. Zero detected DNS servers is inconclusive. The final tested connection routed IPv4 through proton0, browser IPv4/IPv6 and WebRTC showed VPN addresses, and all 12 DNS results were labeled ProtonVPN. After disconnect, Wi-Fi routing and both IP families returned, with no active temporary kill-switch interfaces. UFW remained active. This is not independent system-wide IPv6 tunnel verification or a forced-drop test.

## Firewall and AppArmor

```bash
sudo pacman -Syu --needed ufw apparmor
sudo ufw status verbose
```

On a fresh local workstation with no inbound services, after reviewing existing rules, use default deny incoming and allow outgoing. Do not apply remotely without preserving management access.

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw logging low
sudo ufw enable
sudo systemctl enable --now ufw.service
```

IPv6 was retained; check UFW's IPV6 setting and effective rules. No SSH server or custom inbound allow rule was required. Do not run competing firewall managers. See [UFW](https://wiki.archlinux.org/title/Uncomplicated_Firewall).

For AppArmor, inspect current LSM configuration first. The tested GRUB kernel command line included lsm=landlock,lockdown,yama,integrity,apparmor,bpf. Merge appropriate LSM parameters rather than replacing unrelated boot flags, following [AppArmor](https://wiki.archlinux.org/title/AppArmor). Back up /etc/default/grub, regenerate and validate GRUB, enable apparmor.service and reboot. Confirm /sys/kernel/security/lsm and sudo aa-status. The audited kernel listed AppArmor active; not all applications had enforcing profiles. Do not switch every unconfined profile to enforce blindly. See [security guide](security.md) for sysctl, NTP and auditing.

## Authentication

Use password-required wheel sudo, visudo -c, YESCRYPT policy where supported, and an active secret-service/keyring integration. Check sudoers include permissions (the tested wheel drop-in was 0440). Retain PAM defaults unless a concrete problem warrants change; don't force password expiration or enable autologin. Wireshark group membership is optional privileged capture access; see the security guide.

## Power, cooling and memory

```bash
powerprofilesctl list
powerprofilesctl set balanced
powerprofilesctl get
sensors
free -h
swapon --show
```

Balanced was the final recommended everyday profile after the short thermal comparison; Performance remains an option for demanding work. The Intel P-state powersave governor is compatible with these profiles. Do not disable Turbo Boost or force fan PWM. The observed fan changed speeds and eventually stopped under lighter conditions; the Dell driver reports manual mode and BIOS control is not established. If temperature rises persistently with a stopped fan, stop heavy work and investigate cooling. Sustained-load testing was not performed.

The existing battery's 50–90% charge thresholds were retained; health was approximately 57.4% of original design capacity. Keep it while runtime is adequate; stop using a swollen, leaking or otherwise unsafe battery. A threshold may not immediately discharge an already-full battery. Avoid combining overlapping power management tools.

Use the README ZRAM configuration (half RAM, ZSTD, priority 100) only if needed. The final reboot showed 3.7 GiB logical swap, zero usage, and 3.4 GiB available RAM. Retain optimized Lucid visual settings and both shell processes; no evidence of a memory leak was established.
