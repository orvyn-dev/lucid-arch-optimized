# Quickshell / Qt compatibility repair

On 12 December 2026 the prebuilt Quickshell 0.3.2-1 reported build Qt 6.12.0 vs installed Qt 6.12.1. A stable package rebuilt from Arch's official packaging files resolved the warning. The mismatch was a confirmed compatibility problem, not a proven cause of all lag.

1. Update the full Arch system: `sudo pacman -Syu`.
2. Run `quickshell --private-check-compat`. If no warning, stop.
3. If the warning persists, install the tools: `sudo pacman -S --needed base-devel git devtools`.
4. Close heavy apps, make sure sufficient disk space and RAM/swap are available. Use a fresh build directory (do not overwrite a previous checkout).

```sh
mkdir -p ~/builds
cd ~/builds
pkgctl repo clone --protocol=https quickshell
cd quickshell
```

Inspect the PKGBUILD and source verification settings. Build as your ordinary user. For this 8 GB laptop, limit parallelism:

```sh
env MAKEFLAGS=-j2 CMAKE_BUILD_PARALLEL_LEVEL=2 makepkg -s
makepkg --packagelist
```

Install the main package using the exact path printed by the last command (not the debug package). For the original case it was:

```sh
sudo pacman -U quickshell-0.3.2-1-x86_64.pkg.tar.zst
```

If sudo times out after a successful build, install the existing package; do not compile again. Do not bypass signature or integrity checks. Arch packaging and Qt versions change; if the build fails, inspect the error rather than forcing dependencies or downgrading Qt independently. Local builds may be replaced by a repository upgrade. A clean chroot is generally preferred for reproducible package builds; this guide documents the local rebuild used to align with the installed Qt.

Verify `quickshell --private-check-compat`, `quickshell --version`, and `pacman -Q quickshell qt6-base qt6-declarative`. Save work and reboot to use the new executable in all shell processes. Verify again. Keep the binary locally only as a version-specific recovery aid.

References: [Arch build system](https://wiki.archlinux.org/title/Arch_build_system), [makepkg](https://wiki.archlinux.org/title/Makepkg), [Quickshell upstream](https://git.outfoxxed.me/quickshell/quickshell).
