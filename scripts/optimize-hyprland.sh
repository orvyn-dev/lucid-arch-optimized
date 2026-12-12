#!/usr/bin/env bash
set -euo pipefail
umask 077
[[ $EUID != 0 ]] || { echo 'Run as the desktop user, not root.' >&2; exit 1; }
command -v python3 >/dev/null
command -v hyprctl >/dev/null
hyprctl monitors >/dev/null
modules="$HOME/.config/hypr/modules"
mkdir -p "$HOME/lucid-backups"
backup=$(mktemp -d "$HOME/lucid-backups/lua-patch-$(date +%F)-XXXXXX")
cp -a "$modules/animations.lua" "$modules/decorations.lua" "$backup/"
echo "Rollback files: $backup"
python3 - "$modules" <<'PY'
import pathlib, re, sys
root = pathlib.Path(sys.argv[1])
a, d = root/'animations.lua', root/'decorations.lua'
for p in (a,d):
    if not p.is_file() or p.is_symlink(): raise SystemExit(f'Unexpected path: {p}')
animations, decorations = a.read_text(), d.read_text()
for leaf, speed in [('windowsOut','2.5'),('windowsIn','2.5'),('windows','3')]:
    pattern = rf'(^\s*hl\.animation\(\{{\s*leaf\s*=\s*"{leaf}"[^\n]*?\bspeed\s*=\s*)[0-9]+(?:\.[0-9]+)?(?=\s*,)'
    animations, n = re.subn(pattern, lambda m: m[1]+speed, animations, flags=re.M)
    if n != 1: raise SystemExit(f'Unexpected animation layout: {leaf} ({n} matches). No edits applied.')
pattern = r'(^[ \t]*blur\s*=\s*\{[^{}]*?^[ \t]*\},)'
blocks = list(re.finditer(pattern, decorations, re.M))
if len(blocks)!=1: raise SystemExit('Unexpected blur layout. No edits applied.')
m = blocks[0]; block=m[0]
for key,value in [('size','5'),('passes','2')]:
    block,n=re.subn(rf'(^[ \t]*{key}\s*=\s*)\d+(?=\s*,)',lambda x:x[1]+value,block,flags=re.M)
    if n!=1: raise SystemExit(f'Unexpected blur setting: {key}. No edits applied.')
decorations=decorations[:m.start()]+block+decorations[m.end():]
a.write_text(animations); d.write_text(decorations)
PY
if ! hyprctl reload; then
  cp -a "$backup/animations.lua" "$backup/decorations.lua" "$modules/"
  hyprctl reload || true
  echo 'Reload failed; original files restored.' >&2; exit 1
fi
errors=$(hyprctl configerrors)
if [[ -n ${errors//[[:space:]]/} ]]; then
  printf '%s\n' "$errors" >&2
  cp -a "$backup/animations.lua" "$backup/decorations.lua" "$modules/"
  hyprctl reload || true
  echo 'Configuration errors detected; original files restored.' >&2; exit 1
fi
hyprctl getoption decoration:blur:size
hyprctl getoption decoration:blur:passes
printf 'Review the desktop and use the backup if necessary.\n'
