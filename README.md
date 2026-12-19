# Mobile Application Pentest Environment

A **plug-and-play, cross-platform Docker environment** for Android *and* iOS mobile
application penetration testing. Build it once on Windows, macOS, or Linux and get a
ready-to-use toolbox — static analysis, dynamic instrumentation, reversing, secret
scanning, and device-side helpers — without hand-installing dozens of tools.

The image is **profile-driven**: an interactive builder asks *you* whether you want a
lean image or the full kitchen-sink, or lets you pick individual tool groups.

---

## Quick start

```bash
git clone https://github.com/Manif3stVoid/Mobile-Application-Pentest.git
cd Mobile-Application-Pentest

# Interactive build — pick lean / full / custom
./build.sh            # Linux / macOS
# or
.\build.ps1           # Windows PowerShell

# Launch it (mounts the current dir at /workspace)
./run.sh mobile-pentest:full
```

Non-interactive (CI friendly):

```bash
./build.sh --profile lean
./build.sh --profile full --tag mobile-pentest:full
./build.sh --profile custom --android 1 --ios 1 --dynamic 1 \
           --recon 1 --mobsf 0 --ghidra 0 --sdk 0
```

---

## Profiles

| Profile  | Size (approx) | What you get |
|----------|---------------|--------------|
| **lean** | ~2 GB  | Android static tools, Frida/objection, scanners, adb — fast build, covers most day-to-day work |
| **full** | ~6 GB+ | Everything: MobSF, Ghidra, full Android SDK, all iOS + dynamic tooling |
| **custom** | varies | You tick the tool groups you want |

Under the hood this is one parametrized `Dockerfile` driven by build args
(`PROFILE`, `INSTALL_IOS`, `INSTALL_GHIDRA`, …). `build.sh` / `build.ps1` just
translate your menu choices into `docker build --build-arg ...`.

---

## What a Linux container can and cannot do

Be realistic about mobile testing from a Linux image:

- ✅ **Runs fully in-container:** all static analysis, decompiling, secret scanning,
  Frida/objection *clients*, MobSF, Ghidra.
- 🔌 **Needs an external device/emulator** reachable over USB or TCP: live Android
  testing via `adb`, iOS device tools via `usbmuxd`/`libimobiledevice`, Frida on a
  jailbroken iPhone. Use `./run.sh` (USB passthrough on Linux hosts; `adb connect` /
  `frida -H` over TCP elsewhere).
- 🍎 **Not possible on Linux:** compiling/signing iOS apps (needs macOS + Xcode).
  Device-side iOS binaries (`fsmon`, `dumpdecrypted`, `keychain_dumper`) are **staged**
  under `/opt/ios-device` for you to push to a jailbroken device.

---

## Tool matrix

| Group | Tools |
|-------|-------|
| **Android static** | apktool, jadx (CLI+GUI), dex2jar, smali/baksmali, apksigner, zipalign, aapt2, apkeep |
| **Android SDK** | adb, fastboot (always); full cmdline-tools/build-tools (full profile) |
| **iOS** | libimobiledevice suite, ideviceinstaller, ipatool, class-dump, plistutil, **frida-ios-dump**, **bagbak**, device-side: **fsmon**, **dumpdecrypted**, **keychain_dumper** |
| **Dynamic / reversing** | Frida + frida-tools, objection, radare2, r2frida, drozer, house, medusa, RMS (Runtime Mobile Security), dexcalibur, bundled **frida-server** binaries (android-arm/arm64/x86_64, ios-arm64) |
| **Recon / scanning** | androguard, apkleaks, apkid, quark-engine, qark, MVT, semgrep, mitmproxy, nuclei, trufflehog |
| **Frameworks** | MobSF (Mobile Security Framework, web UI on :8000) |
| **Reverse engineering** | Ghidra (GUI + headless) |

---

## Inside the container

```
/workspace          your mounted APKs / IPAs
/opt/frida-server   frida-server binaries, push to device
/opt/ios-device     device-side iOS helpers (fsmon, dumpdecrypted, keychain)
/opt/tools          installed toolkits
check-updates       report outdated tools (see below)
mobsf 0.0.0.0:8000  start MobSF, then browse http://localhost:8000
```

Examples:

```bash
apktool d app.apk -o app_src          # disassemble
jadx -d out app.apk                    # decompile to Java
objection -g com.target.app explore    # runtime hooking (device connected)
nuclei -t mobile ...                   # template scanning
# push frida-server to an Android device:
adb push /opt/frida-server/frida-server-android-arm64 /data/local/tmp/frida-server
```

---

## Keeping tools up to date

A bundled checker compares the versions baked into the image (pinned in
[`tools.json`](tools.json)) against the latest upstream releases.

```bash
check-updates                 # full report, outdated highlighted
check-updates --group ios     # one group only
check-updates --json          # machine-readable
check-updates --update-manifest   # bump the pins in tools.json
```

Sources supported: GitHub Releases, PyPI, npm. Set `GITHUB_TOKEN` to avoid API rate
limits. Run it on a schedule (cron / CI) to get notified when a tool ships a new release.

---

## Repository layout

```
Dockerfile          profile-driven image definition
build.sh / build.ps1  interactive builders (Linux/macOS, Windows)
run.sh              launcher with workspace mount + USB/TCP device access
tools.json          release-source manifest for the update checker
install/            modular per-group install scripts (00-base … 70-ghidra)
scripts/            check-updates.sh, banner.sh
```

---

## ⚠️ Legal / ethical use

This toolkit is for **authorized security testing and education only** — your own apps,
engagements you have written permission for, CTFs, and research. Testing applications
without authorization is illegal. You are responsible for how you use it.

## License

MIT — see [LICENSE](LICENSE).
