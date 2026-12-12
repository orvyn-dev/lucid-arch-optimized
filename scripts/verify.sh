#!/usr/bin/env bash
set -u
printf '\n=== Quickshell compatibility ===\n'
quickshell --private-check-compat
quickshell --version
printf '\n=== Hyprland ===\n'
hyprctl configerrors
hyprctl getoption decoration:blur:enabled
hyprctl getoption decoration:blur:size
hyprctl getoption decoration:blur:passes
hyprctl animations
printf '\n=== Memory ===\n'
free -h
zramctl
swapon --show
sysctl vm.swappiness
printf '\n=== Failed services ===\n'
systemctl --failed --no-pager
systemctl --user --failed --no-pager
