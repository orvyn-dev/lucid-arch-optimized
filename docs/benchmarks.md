# Performance notes — 12 December 2026

The following summaries are from the original Dell Latitude 5300 session. GPU Render/3D averages are weighted by sample duration; the short initial sample (under 0.5 s) is excluded. The raw logs are intentionally not published.

| Test | Full samples | Mean GPU busy | Median | Peak |
|---|---:|---:|---:|---:|
| Idle | 19 | 7.49% | 4.20% | 65.40% |
| Active desktop | 29 | 55.03% | 69.20% | 83.56% |
| Blur disabled | 29 | 22.31% | 4.24% | 72.98% |
| Optimized blur enabled | 29 | 3.86% | 1.34% | 36.31% |

The blur comparison is inconclusive: activity differed between recordings, with the enabled recording largely idle. These are not FPS measurements and do not rule out subsecond GPU saturation. The idle recording includes initial terminal interaction. No comparable pre-tuning GPU baseline was recorded. Do not interpret these as a quantified speedup.

NVMe utilization was 0.90–2.05% in the short interval test, with queue depths 0.01–0.03. This is not a SMART health test. CPU and memory showed no sustained saturation in the sampled workload. Final memory snapshot: 7.4 GiB total, 4.1 GiB used, 3.3 GiB available, 3.7 GiB ZRAM configured, 0 swap used. Final checks showed no Quickshell ABI warning, no Hyprland configuration errors and no failed system or user services. ZRAM was active; boot persistence was not independently verified after activation.

Subjective outcome: much smoother, no noticeable lag. The closing animation setting decreased from 2.05 s to 0.25 s (88% shorter configured duration, not an FPS improvement). No further visual reductions were necessary.

To repeat diagnostics: install intel-gpu-tools and sysstat using normal Arch full-update practices; run `sudo timeout -s INT 30s intel_gpu_top -J -s 1000 > gpu-active.json` during representative interaction and `iostat -xz 2 5`. Authenticate sudo first and compare repeatable workloads. Do not publish unredacted logs.
