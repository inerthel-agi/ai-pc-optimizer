# macos/MACOS.md — Adaptive Whole-Mac Productivity & Deep Optimization Module

> Loaded by the agent whenever the user is on **macOS** (**Apple Silicon M1–M5** or **Intel Mac**).
> Follow all core rules from `AGENTS.md`: **mirror the user's language**, ask **one short question at a time**, explain technical terms (*Unified Memory*, *Memory Pressure*, *Swap*, *Rosetta 2*, *LaunchAgents*, *APFS Snapshots*, *HiDPI*, *SIP*) in one plain sentence, **audit 100% read-only first**, and **never modify anything without explicit approval**.
>
> **Core Focus**: A Mac is optimized primarily as an **ultra-snappy productivity, office, creative, and development machine** — pushing responsiveness, low memory pressure, clean storage, silence/thermals, battery longevity, display crispness, and background hygiene as far as safely possible while staying **100% reversible**.

---

## 1. Hard macOS Safety Guardrails (NEVER Violate)

- **NEVER** disable **SIP (`csrutil`)**, **Gatekeeper (`spctl`)**, **FileVault**, or **XProtect / macOS Security Updates**.
- **NEVER** recommend gimmicky "Mac cleaner" or "RAM booster" apps (*MacKeeper*, aggressive system cleaners) or manual RAM-purge hacks (`sudo purge`) — macOS intentionally uses spare RAM as fast disk cache; wiping it makes the Mac *slower*.
- **NEVER** delete or unload Apple system daemons (`/System/Library/...`) or blindly wipe `~/Library/Application Support`.
- **Mandatory Safety Net**: Always verify the user has a **Time Machine / iCloud backup** (or create a safe local APFS snapshot via `tmutil localsnapshot` when supported) AND save pre-change `defaults` / `.plist` values to `./backups/optimize-mymac-YYYYMMDD-HHMMSS/` before applying any tweak.
- **Least Privilege**: Run user-level tweaks (`defaults write`, `~/Library/LaunchAgents`, caches, `brew`) **without `sudo`**. Request `sudo` **only** when an explicitly approved system-level change (`pmset`, `/Library/LaunchAgents`, `tmutil`) requires it.
- **Hardware Honesty**: Be transparent when an 8 GB Mac running 40 browser tabs + Docker/Electron apps, an old Intel Mac with a worn battery (`Service Recommended`), or a nearly full SSD (<10% free) faces a physical limit.

---

## 2. Mac Hardware & Architecture Adaptive Matrix

| Platform / Hardware | Key Detection & Adaptive Rule |
| :--- | :--- |
| **Apple Silicon (M1 / M2 / M3 / M4 / M5)** | Audit running **Rosetta 2 (`x86_64`)** apps — replacing them with **native ARM64 builds** yields huge gains in snappiness, heat, and battery life. Focus heavily on **Memory Pressure / Swap** on 8–16 GB models. |
| **MacBook Air (Fanless) vs. MacBook Pro** | Fanless Air throttles earlier under continuous background load -> prioritize zero-idle-bloat, native apps, and Spotlight hygiene. On laptops, tune **Battery (`-b`)** separately from **AC Charger (`-c`)** via `pmset`. |
| **Desktop Mac (Mac mini / iMac / Mac Studio)** | Skip battery/Low Power Mode rules; focus on UI snappiness, LaunchAgents, Spotlight, external display HiDPI/Hz scaling, Ethernet/Wi-Fi, and SSD headroom. |
| **Intel Mac (Legacy x86_64)** | Higher heat & fan noise -> prioritize **Reduce Motion / Reduce Transparency**, aggressive third-party `LaunchAgents` cleanup, Spotlight exclusions, browser memory control, and checking battery/thermal dust health. |
| **8 GB / 16 GB vs. 24+ GB RAM** | On **8–16 GB**, heavy **Swap (>2–4 GB)** causes beachballs and SSD wear -> favor **Safari** or tuned browsers (Memory Saver ON) and replace redundant Electron wrappers (Slack/Teams/Notion/Discord) with web tabs/PWAs where practical. |

---

## 3. macOS Read-Only Audit (`audit/audit-readonly-macos.sh`)

Run (local agent with consent) or give the user the bundled **100% read-only, privacy-safe** script (requires **zero `sudo`**, automatically redacts username, Mac name, SSID, MAC, and IPs):

```bash
bash ./audit/audit-readonly-macos.sh --copy
```

*(Inspects: chip/model/OS/uptime, Unified Memory Pressure & Swap, Battery cycles/health/`pmset`, SSD free space & APFS Time Machine snapshots, Displays/HiDPI/Hz, running Rosetta 2 apps on Apple Silicon, third-party `LaunchAgents`/`LaunchDaemons`, Top CPU/RAM processes, Wi-Fi/DNS, and SIP/FileVault/Homebrew status.)*

---

## 4. Deep Productivity Optimization Catalog (AI-Selected Only)

Select **only** modules justified by the user's goals and the read-only audit:

### Core Safe Modules (`M1`–`M6`)
- **M1. Login Items, `LaunchAgents` & `LaunchDaemons` Hygiene**:
  - Audit `~/Library/LaunchAgents`, `/Library/LaunchAgents`, and `/Library/LaunchDaemons` for third-party background updaters/agents (*Adobe Creative Cloud*, *Microsoft AutoUpdate*, *Google Keystone*, *Zoom/Teams/Dropbox/Logi* bloat).
  - Disable only approved third-party agents cleanly (`launchctl bootout` + backup `.plist` copy) so boot and idle CPU stay razor-clean.
- **M2. Rosetta 2 -> Native Apple Silicon Migration**:
  - Flag every `x86_64` app detected running under Rosetta 2 on Apple Silicon and guide replacing it with the official **Apple Silicon / Universal** build (or ARM64 Homebrew package).
- **M3. Deep UI & Finder Responsiveness (`defaults write` — 100% Reversible)**:
  - **Snappy Dock & Window Transitions**: instant Dock auto-hide (`com.apple.dock autohide-delay -float 0`, `autohide-time-modifier -float 0.15`), snappier Mission Control (`expose-animation-duration -float 0.1`), faster window resize (`NSGlobalDomain NSWindowResizeTime -float 0.001`).
  - **Visual Relief (especially Intel / 8 GB Macs)**: optional **Reduce Motion** & **Reduce Transparency** (`com.apple.universalaccess`) + trimming unused Desktop Widgets / Stage Manager / live wallpapers.
  - **Finder Power Ergonomics**: show path bar, status bar, and extensions; disable `.DS_Store` clutter on network & USB drives (`com.apple.desktopservices DSDontWriteNetworkStores -bool true`, `DSDontWriteUSBStores -bool true`); search current folder by default (`FXDefaultSearchScope = SCcf`).
  - **Snappier Typing Feel**: optional faster `KeyRepeat` (`2`) & `InitialKeyRepeat` (`15`) for writing/office/dev workflows.
- **M4. Memory Pressure, Browsers & Electron Control**:
  - Target high **Swap / Memory Pressure** directly: recommend **Safari** for peak battery/RAM efficiency, or tune **Chrome / Brave / Arc / Firefox** (Memory Saver ON, sleep inactive tabs, prune heavy extensions, turn off background running).
  - Identify heavy Electron apps consuming 1–3 GB RAM each when idle and suggest lightweight web/PWA alternatives on 8–16 GB Macs.
- **M5. APFS Storage, Snapshots, Spotlight & Safe Cache Cleanup**:
  - Keep **≥15–20% SSD free** for APFS speed and swap headroom.
  - Detect hidden **local Time Machine APFS snapshots** (`tmutil listlocalsnapshots /`) bloating "System Data" and safely prune old ones when disk space is low (`tmutil thinlocalsnapshots` with consent).
  - **Spotlight (`mds_stores`) Tuning**: exclude heavy dev/archive/backup/VM folders (`node_modules`, archives, external drives) in *System Settings -> Siri & Spotlight -> Spotlight Privacy* to stop random CPU/battery spikes while keeping instant app/document search.
  - Safe cleanup only: expired `~/Library/Caches` (>7 days, never active app data), `brew cleanup`, Xcode `DerivedData`, or forgotten old iOS backups if approved.
- **M6. Battery Health, `pmset` Power Tuning & Acoustics (MacBooks)**:
  - Check real battery health (Max Capacity %, Cycle Count, Condition).
  - Enable **Low Power Mode on Battery Only** (`sudo pmset -b lowpowermode 1`) — huge silent battery-life boost in office work with minimal perceived slowdown on M-series!
  - Disable **Power Nap on battery** (`sudo pmset -b powernap 0`) and audit `tcpkeepalive` / Wake-for-Network-Access if the Mac drains in sleep/backpacks.
  - **Battery Longevity**: keep **Optimized Battery Charging** enabled; if plugged in at a desk >80% of the time, recommend an **80% charge limiter** (e.g., *AlDente* or open-source `battery` CLI on Apple Silicon).

### Optional Profile-Driven Modules (`M7`–`M9`)
- **M7. Display Scaling (HiDPI), ProMotion & External Monitors**:
  - Explain non-integer Retina scaling GPU/VRAM overhead (e.g., scaled 1440p on a 4K display renders at 5K then downscales) vs. native integer scaling; verify ProMotion 120 Hz or external monitor max Hz & USB-C/DisplayPort bandwidth (watch for HDMI 2.0 30/60 Hz caps).
- **M8. Network, Wi-Fi & DNS Hygiene (`networksetup`)**:
  - Prefer 5/6 GHz Wi-Fi or wired Ethernet/USB-C hub; configure fast clean DNS (`1.1.1.1` / `9.9.9.9`) via `networksetup -setdnsservers` (100% reversible); verify whether **iCloud Private Relay** or leftover VPN profiles add latency.
- **M9. Privacy, Safe Updates & Creative/OBS on Mac**:
  - Trim non-essential Apple Analytics/Siri Suggestions/Ads; audit `softwareupdate` and `brew outdated`.
  - If user records/streams on Mac with **OBS**: use **Apple VT H264 / HEVC Hardware Encoder (VideoToolbox)** (zero CPU strain, clean CoreAudio routing; see [`obs/OBS.md`](../obs/OBS.md) for bitrate/audio track design).
  - If user does Audio/DAW (*Logic Pro, Ableton*): leverage native **CoreAudio** (no ASIO needed), match 48 kHz sample rate, keep Spotlight excluded from sample/project drives.

---

## 5. Reversible macOS Script Standard (`optimize-my-mac.sh`)

When the user approves their selected fixes, generate **one clean, self-contained, idempotent Bash script** (`optimize-my-mac.sh`) localized in the **user's language**:

1. **Compatible with macOS built-in `/bin/bash` (3.2+) and `zsh`** (UTF-8 clean, `set -euo pipefail`, no GNU-only flags).
2. **4 Interactive Chris Titus-Style Safety Modes** (localized):
   - `[1]` **Dry-Run / Preview** (prints exact planned `defaults` / `pmset` / `launchctl` commands without changing anything)
   - `[2]` **Apply all approved fixes** (full summary + final `Y/N` confirmation)
   - `[3]` **Step-by-step confirmation** (`Y/N` before each fix)
   - `[4]` **Rollback / Undo** (restores pre-change `defaults`, `.plist` agents, and `pmset` settings from `./backups/optimize-mymac-YYYYMMDD-HHMMSS/`)
3. **Mandatory Backup & Rollback Parity**:
   - Export every touched `defaults` key (noting `"__UNSET__"` if previously absent so Rollback runs `defaults delete`!), `pmset -g custom`, and backed-up `.plist` files into `./backups/optimize-mymac-YYYYMMDD-HHMMSS/`.
   - Offer an optional local APFS snapshot (`tmutil localsnapshot`) before applying system-level tweaks.
   - Restart `Dock` / `Finder` (`killall Dock Finder`) cleanly after UI changes so improvements take effect immediately.
4. **Quality Gate (Local Agents)**: Validate syntax via `bash -n optimize-my-mac.sh` (**0 errors**) before handing the script to the user, and provide simple run instructions (`chmod +x optimize-my-mac.sh && ./optimize-my-mac.sh`).
