# Cybersecurity and networking workstation

Selective Arch Linux setup tested on 14 December 2026. Intended for a personal development workstation and authorized security testing, not a production server. This guide reproduces tested manual steps; the full guide has not been run on a second fresh installation.

## Packages

Review the transaction and use full Arch upgrades. Package names and defaults may change.

```bash
sudo pacman -Syu --needed nmap arp-scan tcpdump bind ldns whois mtr traceroute iperf3 ethtool lsof strace openbsd-netcat socat lynis arch-audit wireshark-qt wireshark-cli
```

The BIND and iperf3 server services are not needed for client diagnostics. Keep them inactive unless intentionally hosting a service. No BlackArch repository, remote packet capture service, or additional firewall exception was required.

## Network and host inspection

```bash
ip -br link
nmcli -f NAME,TYPE,DEVICE connection show --active
sudo ss -tulpn
sudo ufw status verbose
systemctl is-active apparmor ufw
dig example.com A +short
dig example.com AAAA +short
drill example.com A
ping -4 -c 3 -W 2 1.1.1.1
ping -6 -c 3 -W 2 2606:4700:4700::1111
```

Both IP families and DNS worked on the tested hotspot. Lack of IPv6 on another network is not by itself a system failure. Inspect the actual wireless interface with iw and ethtool. Listening sockets must be interpreted with their owners and firewall policy. KDE Connect, Chromium-based browser mDNS, and DHCPv6 accounted for the observed sockets. A 30-second mDNS capture had no matching packets; this is not a comprehensive privacy or VPN leak test.

### Authorized localhost smoke test

Run in Bash as an ordinary user. The temporary server binds only to loopback. Choose an unused port; do not stop other applications if the port is occupied.

```bash
(
set -euo pipefail
umask 077
work=$(mktemp -d)
pid=""
cleanup() {
    if [ -n "$pid" ]; then
        kill "$pid" 2>/dev/null || true
        wait "$pid" 2>/dev/null || true
    fi
    rm -r -- "$work"
}
trap cleanup EXIT
if [ -n "$(ss -H -ltn 'sport = :18081')" ]; then
    echo "Port 18081 already in use"; exit 1
fi
printf 'Local security lab working\n' > "$work/index.html"
python -m http.server 18081 --bind 127.0.0.1 --directory "$work" > "$work/server.log" 2>&1 &
pid=$!
sleep 1
kill -0 "$pid"
curl --noproxy '*' --fail --max-time 5 http://127.0.0.1:18081
nmap -sT -p 18081 127.0.0.1
nc -zv -w 3 127.0.0.1 18081
lsof -nP -iTCP:18081 -sTCP:LISTEN
)
nmap -sT -p 18081 127.0.0.1
```

The original test found the port open during the test and closed after cleanup. Scan only systems you own or have permission to test.

## Packet analysis

```bash
ls -l /usr/bin/dumpcap
getcap /usr/bin/dumpcap
getent group wireshark
id
```

For occasional captures, use privileged Dumpcap only and analyze files as a normal user. Never run the Wireshark GUI as root. The tested workstation eventually used package-managed Wireshark group access for regular live capture:

```bash
sudo usermod -aG wireshark "$USER"
```

Log out and back in; verify with id and dumpcap -D. Group membership grants persistent privileged capture access, not merely permission to open the GUI. Do not grant it to untrusted accounts or manually relax Dumpcap permissions. To revoke: sudo gpasswd -d "$USER" wireshark, followed by a fresh login. Offline analysis does not need this group.

Loopback smoke test in Bash after group membership is effective:

```bash
(
set -euo pipefail
umask 077
work=$(mktemp -d)
trap 'rm -r -- "$work"' EXIT
(sleep 2; ping -4 -c 3 127.0.0.1 >/dev/null) &
dumpcap -i lo -p -f icmp -a duration:7 -w "$work/test.pcapng"
wait
capinfos "$work/test.pcapng"
tshark -r "$work/test.pcapng" -Y icmp
)
```

Alternatively use sudo dumpcap with -w - and redirect stdout to a private file created by the ordinary user. Six packets were captured and decoded in the CLI test, with no drops; the GUI also captured six loopback ICMP packets without root. Do not retain or publish sensitive captures. A non-critical PackageKit integration warning was observed; Pacman remains the update mechanism.

## Selective security configuration

Keep the established AppArmor and UFW configuration. Do not enable conflicting firewall managers or blindly copy rules from another machine. For time synchronization, if no other NTP client is configured:

```bash
sudo timedatectl set-ntp true
timedatectl
timedatectl timesync-status
```

On the tested system this enabled systemd-timesyncd and corrected the clock. Confirm synchronization rather than just service startup.

Inspect existing sysctl configuration and back it up before making changes. The workstation retained the following local settings:

```ini
# /etc/sysctl.d/99-local-hardening.conf
kernel.kptr_restrict = 2
fs.protected_fifos = 2
fs.protected_regular = 2
```

```ini
# /etc/sysctl.d/99-local-coredump.conf
fs.suid_dumpable = 0
```

```ini
# /etc/sysctl.d/99-local-extra-hardening.conf
dev.tty.ldisc_autoload = 0
net.ipv4.conf.all.send_redirects = 0
net.ipv4.conf.default.send_redirects = 0
net.ipv4.conf.*.send_redirects = 0
```

The wildcard is intended for systemd-sysctl at boot/interface creation; do not assume procps sysctl -p supports this pattern. During the original session the exact existing interface keys were written individually. The TTY setting restricts unprivileged line-discipline module autoloading; specialized PPP/serial software may need manual module loading. Privileged core dumps are restricted while ordinary application core dumps remain available for debugging. The redirect settings are appropriate for the tested non-router host.

Verify effective values rather than assuming configuration order:

```bash
sysctl kernel.kptr_restrict fs.protected_fifos fs.protected_regular fs.suid_dumpable dev.tty.ldisc_autoload
grep -H . /proc/sys/net/ipv4/conf/*/send_redirects
systemctl is-active apparmor ufw systemd-timesyncd
systemctl --failed
systemctl --user --failed
```

Post-reboot persistence was confirmed on the normal kernel on 14 December 2026. VPN reconnection and clean disconnection passed afterwards, with IPv4 routing through proton0, no observed browser IPv4/IPv6 or WebRTC exposure of the ISP address, and all 12 extended DNS test results labeled ProtonVPN. Independent system-wide IPv6 routing and unexpected tunnel failure were not tested. See [workstation setup](workstation.md#network-and-vpn). If a setting causes a regression, restore the corresponding backed-up configuration, restore its previous runtime value or reboot, and verify. Do not disable kernel module loading globally. The tested machine retained restricted SysRq 16, unprivileged BPF disabled with value 2, the existing BPF JIT setting and martian logging defaults. No global PAM, USB, compiler or SSH permission changes were made.

## Security audit and maintenance

```bash
sudo lynis audit system --quick --no-colors
arch-audit -c
arch-audit -uc
checkupdates
```

Lynis 3.1.7 recorded 69/100 in both baseline and final audits; suggestions fell from 34 to 31 and one package vulnerability warning appeared after installing arch-audit. The score is not a security percentage. The additional scanner reported historical CVEs, some of which appear fixed in installed newer upstream versions; every reported CVE has not been independently verified. An empty upgradable-only result does not prove the absence of vulnerabilities. Compare individual installed versions with distribution and upstream advisories, keep normal system updates, and avoid downgrading core packages based solely on scanner output. Do not suppress warnings merely to raise the score.

Auditd, file integrity monitoring, extra malware scanners, specialized exploitation tools and guest virtualization were deferred. Maintain private encrypted backups, preserve diagnostic context, and do not publish raw audit logs, packet captures, credentials, IP/MAC inventories or private recovery archives.
