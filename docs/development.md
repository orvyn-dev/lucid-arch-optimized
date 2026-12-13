# Development environment on Arch Linux

A reproducible, lightweight setup tested on the Lucid/Hyprland workstation on 13–14 December 2026. Commands below reproduce the successful manual configuration; the entire guide has not been executed on a second fresh installation. Package versions and defaults may change over time.

## 1. Install tools

Use the official Arch repositories and full system upgrades; review the transaction before accepting. If a package has been renamed or retired, select its supported replacement. On the tested installation, Node.js 24 LTS was supplied by nodejs-lts-krypton.

```bash
sudo pacman -Syu --needed base-devel git github-cli gcc clang make cmake ninja gdb python python-pip uv go sqlite less ripgrep fd tree wget curl jq nodejs-lts-krypton npm pnpm zed podman crun netavark aardvark-dns passt
```

Keep the system package manager responsible for these tools. Do not use upstream shell installers to replace pacman-managed npm, pnpm or uv. Do not install project dependencies into system Python using sudo pip or --break-system-packages.

## 2. Git and project layout

```bash
git config --global init.defaultBranch main
gh auth login
gh auth setup-git
mkdir -p ~/Projects/{python,web,cpp,go,rust,ai-ml,cybersecurity}
```

The brace expansion above works in Bash and Fish. Set your own Git author name and email (a GitHub no-reply address is an option). Never commit tokens, credentials, private keys, or raw configuration archives.

## 3. Python

```bash
cd ~/Projects/python
uv init environment-test
cd environment-test
uv add requests
uv run python -c "import sys, requests; print(requests.__version__); print(sys.prefix != sys.base_prefix)"
```

Expected: a Requests version and True. Keep pyproject.toml and uv.lock in project version control; do not commit .venv. Use project-specific Python versions if an AI or scientific dependency requires a different interpreter.

## 4. JavaScript and TypeScript

```bash
node --version
npm --version
pnpm --version
cd ~/Projects/web
mkdir -p environment-test
cd environment-test
npm init -y
pnpm add -D typescript --ignore-scripts
printf 'const message: string = "TypeScript is working";\nconsole.log(message);\n' > index.ts
pnpm exec tsc index.ts
node index.js
```

Expected: TypeScript is working. Use a project-local compiler, retain the lockfile, and exclude node_modules. The test skips dependency lifecycle scripts; real projects may require reviewed build scripts.

## 5. Zed editor

Arch's packaged launcher is zeditor. For Fish, optionally run:

```fish
alias --save zed zeditor
```

Launch with `zeditor ~/Projects/python/environment-test`. Trust only repositories you know. Select the project .venv/bin/python through the toolchain selector. Basedpyright and Ruff started automatically on the tested setup. The TypeScript project also opened and executed successfully.

Example settings for ~/.config/zed/settings.json (merge with existing settings; do not overwrite blindly):

```json
{
  "theme": "One Dark",
  "ui_font_size": 14,
  "buffer_font_size": 14,
  "disable_ai": true,
  "telemetry": {"diagnostics": false, "metrics": false},
  "terminal": {
    "shell": {"program": "/usr/bin/fish"},
    "font_size": 13,
    "dock": "bottom"
  },
  "project_panel": {"dock": "left"}
}
```

Use the built-in settings UI if options change. The privacy settings do not guarantee an offline editor; language servers can still download dependencies and have their own behavior. Independent telemetry and intentional-error detection were not fully verified. GPU access was confirmed on Intel UHD 620; no graphics overrides were needed.

## 6. Rootless Podman

Run these checks as the ordinary desktop user, without sudo:

```bash
grep "^$(id -un):" /etc/subuid /etc/subgid
sysctl user.max_user_namespaces
command -v newuidmap newgidmap
podman info
podman unshare cat /proc/self/uid_map
podman unshare cat /proc/self/gid_map
```

The tested host already had a 65536-ID subordinate range for both UIDs and GIDs, cgroups v2, native OverlayFS, crun, Netavark and pasta. Do not assign overlapping subordinate ranges or change host security settings blindly. Host AppArmor was active, but Podman reported container AppArmor disabled in rootless mode; Seccomp was active. No daemon or socket is required for CLI use.

Minimal smoke test (the image is downloaded from Docker Hub, and the container is removed at exit):

```bash
podman run --rm --memory=128m --cpus=1 --cap-drop=ALL --security-opt=no-new-privileges docker.io/library/alpine:latest sh -c 'id; grep -E "CapEff|NoNewPrivs|Seccomp:" /proc/self/status; cat /sys/fs/cgroup/memory.max /sys/fs/cgroup/cpu.max'
```

Expected: zero effective capabilities, NoNewPrivs 1, Seccomp 2, memory.max 134217728 and CPU quota equal to its period. Container UID 0 is mapped to the unprivileged host user in the tested default mapping. Remove the test image only if it was not present before testing and is not needed: `podman rmi docker.io/library/alpine:latest`. Never run broad prune or force-removal commands on a populated development host.

A separate custom image build with Alpine busybox-extras and an HTTP server succeeded, with port 8080 published only to 127.0.0.1:18080. Both test images and the container were removed; podman system df reported no images, containers or volumes. Use explicit loopback bindings for local services and verify with podman port. Rootless containers share the host kernel and are not a strong sandbox for hostile code.

## 7. Verification and maintenance

```bash
git --version
python --version
uv --version
gcc --version
clang --version
go version
node --version
pnpm --version
zeditor --version
podman --version
systemctl --failed
systemctl --user --failed
df -h /
free -h
```

C, C++, Clang and Go compilation/execution, SQLite queries, Python isolation, TypeScript compilation and rootless container building/networking passed on the original workstation. CMake, Ninja and GDB were checked for version availability. QEMU/KVM guest tooling, Rust, Java and PostgreSQL were deferred; no additional virtualization services are required for the current scope.

Back up reviewed settings and package inventories separately from project source files. Keep personal logs, tokens, complete home-directory archives and private recovery material out of public repositories.
