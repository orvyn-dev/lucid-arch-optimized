# Performance notes — 12 December 2026

The following summaries are from the original Dell Latitude 5300 session. GPU Render/3D averages are weighted by sample duration; the short initial sample (under 0.5 s) is excluded. The raw logs are intentionally not published.

| Test | Full samples | Mean GPU busy | Median | Peak |
|---|---:|---:|---:|---:|
| Idle | 19 | 7.49% | 4.20% | 65.40% |
| Active desktop | 29 | 55.03% | 69.20% | 83.56% |
| Blur disabled | 29 | 22.31% | 4.24% | 72.98% |
| Optimized blur enabled | 29 | 3.86% | 1.34% | 36.31% |

The blur comparison is inconclusive: activity differed between recordings, with the enabled recording largely idle. These are not FPS measurements and do not rule out subsecond GPU saturation. The idle recording includes initial terminal interaction. No comparable pre-tuning GPU baseline was recorded. Do not interpret these as a quantified speedup.

NVMe utilization was 0.90–2.05% in the short interval test, with queue depths 0.01–0.03. This is not a SMART health test. CPU and memory showed no sustained saturation in the sampled workload. Final memory snapshot: 7.4 GiB total, 4.1 GiB used, 3.3 GiB available, 3.7 GiB ZRAM configured, 0 swap used. Final checks showed no Quickshell ABI warning, no Hyprland configuration errors and no failed system or user services. ZRAM was active in this initial session; persistence was subsequently verified on 14 December (see below).

Subjective outcome: much smoother, no noticeable lag. The closing animation setting decreased from 2.05 s to 0.25 s (88% shorter configured duration, not an FPS improvement). No further visual reductions were necessary.

To repeat diagnostics: install intel-gpu-tools and sysstat using normal Arch full-update practices; run `sudo timeout -s INT 30s intel_gpu_top -J -s 1000 > gpu-active.json` during representative interaction and `iostat -xz 2 5`. Authenticate sudo first and compare repeatable workloads. Do not publish unredacted logs.


## Final workstation audit — 14 December 2026

| Metric | Observation |
| --- | --- |
| Boot including firmware and loader | 22.973 s before final reboot; 25.657 s after |
| Userspace | 4.530 s before; 4.867 s after |
| Memory after reboot | 7.4 GiB total, 4.1 GiB used, 3.4 GiB available |
| ZRAM after reboot | 3.7 GiB, ZSTD, priority 100, zero swap used |
| Linux root storage | 19 GiB used, 30 GiB available, 39% utilization |
| SSD | SMART passed, 100% spare, 6% endurance used, zero media errors |
| SSD error log | 5656 lifetime entries; two retained entries reported Invalid Field in Command; exact originating commands unknown |
| Battery | 34.42 Wh full capacity vs 60.00 Wh design (57.4%); thresholds 50–90% |
| Failed units / package database | Zero failed system and user units; pacman database check reported no errors |

The light-use pre-reboot PSS measurements were approximately 169 MiB for Hyprland, 529 MiB for Quickshell, and 170 MiB for the separate Lumen configuration. These are proportional memory measurements, not a sum of raw RSS. Brave remained open. Memory pressure averages were zero and swap usage was minimal. No leak was established.

### Thermal comparison

| Profile | Samples (°C) | Mean | Range |
| --- | --- | ---: | --- |
| Performance | 69, 74, 72, 70, 71, 72, 72, 72, 79 | 72.3°C | 69–79°C |
| Balanced | 69, 66, 66, 58, 55, 55 | 61.5°C | 55–69°C |

The sampled mean difference was 10.8°C. The tests were short, sequential and not controlled for workload, ambient temperature or thermal history. Balanced was selected for daily use; no application performance benchmark was performed. The fan later stopped under lighter use, but the Dell driver still reported manual mode. Automatic firmware control and sustained-load cooling were not established. Do not force fan PWM.

### Network and security

Three IPv4 ping requests per VPN state showed mean latency 51.018 ms before, 64.029 ms connected, and 40.812 ms after disconnect, all with zero loss. These are short observations, not throughput or VPN latency benchmarks. The final connected browser tests showed VPN addresses and 12 VPN-labeled DNS servers. Temporary interfaces disappeared from the active list after disconnect, and IPv4, IPv6 and DNS recovered. No forced-drop or independent IPv6 tunnel verification.

Lynis remained 69/100 after selective hardening, with 31 suggestions and one warning from newly installed arch-audit. The score is not a security percentage; not all historical CVEs were individually checked. Sysctl changes persisted across the final normal-kernel reboot, and AppArmor, UFW and NTP were active. See [maintenance](maintenance.md) for limitations and remaining checks.
