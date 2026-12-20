# Optimize My PC — Universal AI-Adaptive Windows & macOS Optimizer

> The [license](LICENSE) prohibits using Claude, including Claude Code, on this repository’s content. References to Claude describe compatibility only.

A lightweight, **model-agnostic AI agent playbook** that turns **Claude Code**, **OpenAI Codex**, **Google Antigravity**, **Gemini CLI**, **Cursor**, or web AI chats (**ChatGPT / Claude / Gemini**) into a safe, beginner-friendly **whole-machine optimization coach** for **Windows 10 & 11** and **macOS (Apple Silicon & Intel)**.

Inspired by the transparency and safety ethos of **Chris Titus Tech (WinUtil)** — upgraded with **AI-driven deep hardware & OS auditing** so every recommendation and generated script is tailored to **your exact machine**, never a blind tweak pack.

---

## Why This Repo?

- **Zero blind presets**: Audits your real CPU, GPU, RAM, storage, displays, drivers, running processes, and Event Logs (**100% read-only**) before proposing anything.
- **Beginner-friendly**: Asks **one short question at a time** and explains technical terms (*stuttering*, *latency*, *XMP/EXPO*, *P-state*, *BIOS*, *UAC*) in plain language.
- **Multilingual by default**: The repo specs are in English, **but you can talk to the AI in any language** (English, Français, Deutsch, 中文, Español, 日本語, etc.) — every question, explanation, and generated PowerShell menu automatically mirrors your language.
- **Safe & reversible**: Generates a custom, **UAC self-elevating Admin PowerShell 5.1 script** (`Optimize-MyPC.ps1` on Windows) or **reversible Bash script** (`optimize-my-mac.sh` on macOS) with **Dry-Run**, **Step-by-Step confirmation**, **Restore Point / APFS Snapshot**, **timestamped backups**, and **1-click Rollback**.
- **Minimalist & modular repo**: Plain Markdown guides + two optional 100% read-only audit scripts (Windows & macOS) — no binaries, no closed-source executables, no mystery installers. Specialized modules load on demand so the AI stays fast and focused.

---

## Repository Structure

| File | Purpose |
| :--- | :--- |
| `README.md` | Setup and usage manual (this file). |
| `AGENTS.md` | Universal AI agent core brain with Windows/macOS routing (auto-loaded by Codex, Antigravity, Cursor, Gemini CLI, etc.). |
| `CLAUDE.md` | Entry point that redirects **Claude Code** directly to `AGENTS.md`. |
| `audit/Audit-ReadOnly.ps1` | **Windows 100% Read-Only Privacy-Safe Audit** (9-axis snapshot with automatic username/PC/IP/SSID redaction & clipboard copy). |
| `audit/audit-readonly-macos.sh` | **macOS 100% Read-Only Privacy-Safe Audit** (zero `sudo`, Apple Silicon/Intel, Memory Pressure/Swap, Rosetta 2, LaunchAgents, Battery/`pmset`, APFS snapshots, clipboard copy). |
| `macos/MACOS.md` | **macOS Deep Productivity Module** (Apple Silicon & Intel, Rosetta 2 native migration, Memory Pressure/Swap, LaunchAgents, deep Dock/Finder/UI snappiness, APFS/Spotlight, HiDPI, `pmset` battery longevity, reversible `optimize-my-mac.sh`). |
| `obs/OBS.md` | **OBS Studio Streaming & Recording** (Single/Dual-PC, platforms, bitrates, Wi-Fi & ADSL survival tiers, multistream, CQP recording & editor codec compatibility, audio tracks, Advanced OBS settings, scene layouts, RTSS black-screen fix). |
| `gaming/GAMING.md` | **Gaming Fluidity & Latency** (CPU- vs. GPU-bound diagnosis, FPS vs. AAA/UE5 matrix, G-SYNC/FreeSync + V-Sync + Reflex, Upscaling vs. Frame Gen, VRAM & shader cache, anti-cheat rules). |
| `network/NETWORK.md` | **Network & Online Latency** (Bufferbloat & router QoS/SQM, Ethernet vs. Wi-Fi 5/6/6E/7, safe NIC & DNS tuning, local vs. ISP lag triage). |
| `thermals/THERMALS_BIOS.md` | **Thermals, Fan Curves & Safe BIOS Guide** (Idle vs. load triage, CPU/GPU Core vs. Hotspot temps, hysteresis & *FanControl*, EXPO/XMP, ReBAR, Clear CMOS recovery). |
| `peripherals/PERIPHERALS_AUDIO.md` | **Peripherals, OLED/HDR, RGB Offload & Audio** (1k vs. 4k/8k Hz mouse trap, USB 3.0 vs. 2.4 GHz dongle interference, OLED burn-in & HDR calibration, onboard RGB offload, 48 kHz/24-bit audio & Equalizer APO). |
| `profiles/CREATOR_LAPTOP.md` | **Non-Gaming & Specialized Profiles** (Video editing, Audio/DAW ASIO & DPC latency, laptop AC/DC/MUX/80% battery health, honest low-end PC triage). |
| `maintenance/MAINTENANCE.md` | **DDU Recovery & Routine Hygiene** (Safe-Mode DDU clean GPU driver reinstall, Windows Update regression recovery, quarterly 5-minute maintenance). |
| `LICENSE` / `.gitignore` / `.gitattributes` | MIT terms with the No Claude condition + safeguards preventing local generated scripts/backups from being committed and enforcing LF line endings for macOS `.sh` scripts. |

---

## Quick Start

### Option A — Local AI Agent *(Recommended: Claude Code, OpenAI Codex, Google Antigravity, Cursor, Gemini CLI)*

1. **Clone or download** this repository into a local folder:
   ```bash
   git clone https://github.com/inerthel-agi/ai-pc-optimizer.git
   cd ai-pc-optimizer
   ```
2. **Open the folder** in your preferred AI agent. It will automatically read `AGENTS.md` (or `CLAUDE.md` -> `AGENTS.md`).
3. **Start chatting in your language** — for example:
   - English: *"Help me optimize my PC."*
   - Français: *"Aide-moi à optimiser mon PC."*
   - Deutsch: *"Hilf mir, meinen PC zu optimieren."*
   - 中文: *"帮我优化我的电脑。"*
4. **Follow the guided flow**:
   - Answer **one quick question at a time** (symptoms, usage, timeline).
   - Approve the **100% read-only PowerShell audit**.
   - Review the plain-language diagnosis (**Already Healthy** vs. **Real Bottlenecks**).
   - Choose which fixes you want in your tailored `Optimize-MyPC.ps1`.
5. **Run your generated script as Administrator (UAC)**:
   - Right-click `Optimize-MyPC.ps1` -> **Run with PowerShell** (accept the Windows UAC prompt), **or** run:
     ```powershell
     powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\Optimize-MyPC.ps1"
     ```
   - Recommended order inside the menu: **`[1] Dry-Run / Preview`** -> **`[2] Apply all`** or **`[3] Step-by-step`** -> reboot & test!

---

### Option B — Web AI Chat *(ChatGPT, Claude.ai, Gemini)*

1. Start a new chat and **upload `AGENTS.md`** (or paste its contents).
2. Send a short message in your language describing what you want to improve.
3. Run the bundled **100% read-only, privacy-redacted audit** (no Admin/`sudo` needed — automatically hides username, computer name, SSID/MAC, and IP, and copies to your clipboard):
   - **Windows (PowerShell)**:
     ```powershell
     powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\audit\Audit-ReadOnly.ps1" -CopyToClipboard
     ```
   - **macOS (Terminal)**:
     ```bash
     bash ./audit/audit-readonly-macos.sh --copy
     ```
   Then press **`Ctrl + V`** / **`Cmd + V`** into your AI chat (or paste the short snippet the AI gives you).
4. Once you approve the recommended fixes, save the generated script (`Optimize-MyPC.ps1` UTF-8 BOM on Windows, or `optimize-my-mac.sh` on macOS) and run it starting with **`[1] Dry-Run`**.

---

## How the 5-Phase Workflow Works

```text
Phase 1: Profile (1 question/turn)
   -> Phase 2: 100% Read-Only Whole-PC Audit
      -> Phase 3: Plain-Language Diagnosis & Fix Selection
         -> Phase 4: Custom UAC Admin PowerShell Script (Dry-Run / Apply / Step-by-Step / Rollback)
            -> Phase 5: 10-Min Verification Test (Stop once solved; escalate only if needed)
```

---

## Whole-PC Coverage (AI-Selected Only)

The agent adapts strictly to your detected hardware (**AMD Ryzen / X3D**, **Intel Hybrid**, **Desktop vs. Laptop**, **NVIDIA / AMD / Intel Arc**, **Windows 10 / 11 / LTSC**) and picks only what your audit justifies:

- **Core Safe Modules (`A1`–`A8`)**: Deep privacy-safe audit ([`audit/Audit-ReadOnly.ps1`](audit/Audit-ReadOnly.ps1)) & physical pitfall checks (iGPU cable, RAM slots, PCIe link) · Power/CPU/RAM/thermals & safe BIOS ([`thermals/THERMALS_BIOS.md`](thermals/THERMALS_BIOS.md)) · GPU/display/overlays/ICC color · SSD/NTFS/TRIM & search indexing hygiene · Ethernet/Wi-Fi/Bufferbloat & DNS ([`network/NETWORK.md`](network/NETWORK.md)) · Startup/tasks/safe telemetry/browsers · Safe driver/`winget` updates & DDU playbook ([`maintenance/MAINTENANCE.md`](maintenance/MAINTENANCE.md)) · OS integrity (`DISM`/`sfc`), routine maintenance & Clear CMOS recovery.
- **Optional Profile-Driven Modules (`B1`–`B8`)**: **Peripherals, OLED/HDR, Hardware RGB Offload & Audio/DAC/DPC** ([`peripherals/PERIPHERALS_AUDIO.md`](peripherals/PERIPHERALS_AUDIO.md)) · **Streaming/Recording/OBS Studio** ([`obs/OBS.md`](obs/OBS.md)) · **Gaming Fluidity & Per-Game Profiles** ([`gaming/GAMING.md`](gaming/GAMING.md)) · **Creator, Audio/DAW, Laptop & Low-End Profiles** ([`profiles/CREATOR_LAPTOP.md`](profiles/CREATOR_LAPTOP.md)) · **macOS Whole-Mac Deep Productivity** ([`macos/MACOS.md`](macos/MACOS.md)) · Advanced opt-in latency/security (MSI Mode, MMCSS, VBS/HVCI, MPO) · Service recovery (fixing broken Firewall/`iphlpsvc`, Passkey, Xbox Gaming Services).

---

## Safety Guarantees & Rollback

- **100% read-only discovery**: Nothing is modified until you explicitly approve.
- **Mandatory safety net**: Every generated script creates a **Windows System Restore Point**, exports pre-change state into a timestamped `backups\optimize-mypc-YYYYMMDD-HHMMSS\` folder (`state.json` + `transcript.log`), and includes a built-in **`[4] Rollback / Undo`** mode.
- **Hard guardrails**: No mystery tweak packs, no placebo `bcdedit`/HPET/Pagefile-disabling hacks, no disabling Windows Defender/Firewall/anti-cheats (*Vanguard*, *BattlEye*, *EAC*), and no blind overclocking or BIOS flashing.

---

## License & Disclaimer

Licensed under the [MIT terms with the No Claude condition](LICENSE). This project provides transparent, reversible system guidance and scripts for educational and optimization purposes. Always review the `[1] Dry-Run` preview before applying changes and keep your System Restore Point enabled.
