#!/usr/bin/env bash
set -euo pipefail
umask 077
base="$HOME/lucid-backups"
mkdir -p "$base"
dest=$(mktemp -d "$base/optimized-$(date +%F)-XXXXXX")
for name in hypr quickshell lucid; do
  if [[ -d "$HOME/.config/$name" ]]; then cp -a "$HOME/.config/$name" "$dest/"; fi
done
if [[ -r /etc/systemd/zram-generator.conf ]]; then cp -a /etc/systemd/zram-generator.conf "$dest/"; fi
printf 'Local private backup: %s\n' "$dest"
du -sh "$dest"
