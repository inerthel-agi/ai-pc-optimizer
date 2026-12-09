# profiles/CREATOR_LAPTOP.md — Non-Gaming, Creator, Audio/DAW, Laptop & Low-End PC Profiles

> Loaded by the agent whenever the user's primary goal is **creative work (video/photo/3D), audio/DAW production, laptop battery/acoustics, or reviving an older/low-end PC** instead of (or alongside) gaming.
> Follow all core rules from `AGENTS.md`: **mirror the user's language**, **one question at a time**, **audit first**, and **honest hardware reality checks**.

---

## 1. Video Editing & Content Creation (*DaVinci Resolve, Premiere Pro, VEGAS Pro, After Effects, Blender*)

- **GPU Driver Choice**: Recommend **NVIDIA Studio Drivers** (validated for creative stability; still fully capable for gaming) over bleeding-edge Day-1 Game Ready drivers when stability and zero render crashes matter most.
- **Storage & Scratch Disk Layout** (audit detected drives first):
  - Separate **OS/Apps** (Drive 1), **Active Project Media & Cache/Proxy** (fast NVMe Drive 2), and **Exports / Archives** (Drive 3) whenever multiple SSDs are present.
  - Keep **≥15–20% free space** on NVMe scratch drives so SLC write caching stays fast during timeline scrubbing and renders.
- **Hardware Decode & Codec Check**:
  - Verify GPU hardware acceleration is enabled in the editor (**NVDEC/NVENC**, **Intel QuickSync** — note Intel iGPUs with QuickSync excel at 10-bit 4:2:2 H.264/HEVC decoding alongside a dedicated NVIDIA/AMD GPU!).
  - Warn **DaVinci Resolve Free** users on Windows about limited 10-bit HEVC/H.265 hardware decode (suggest H.264, DNxHR/ProRes proxies, or Studio if needed).
- **RAM & Pagefile**: Keep Windows Pagefile **System Managed** on an NVMe SSD (never disable — After Effects / Resolve / Premiere crash on heavy timelines when commit memory runs out).

---

## 2. Audio Production / DAW (*Ableton, FL Studio, Reaper, Cubase, Pro Tools*)

- **Audio Driver**: Always use native **ASIO** drivers (from the audio interface vendor: Focusrite, Audient, Motu, Universal Audio, RME) rather than Windows MME/DirectSound; align sample rate (`48 kHz` or `44.1 kHz`) consistently between Windows Sound settings and the DAW.
- **Power & USB Hygiene**:
  - Disable **USB Selective Suspend** (prevents USB audio interface dropouts/clicks).
  - Plug audio interfaces directly into **motherboard rear USB ports** (avoid unpowered hubs or sharing bandwidth with high-bitrate webcams/capture cards).
  - Enable **MSI Mode** on HD Audio / USB / GPU controllers if legacy IRQ contention shows up.
- **DPC Latency Triage**:
  - If audio crackles/pops persist despite a clean ASIO buffer (e.g., 128–256 samples), guide a 3-minute **LatencyMon** read-only check to pinpoint the offending driver (common culprits: Wi-Fi adapters, Realtek NICs, NVIDIA power-state transitions, RGB/monitoring software, laptop ACPI drivers).
  - Disable unused audio endpoints (monitor HDMI audio, unused virtual mics) to prevent Windows audio engine overhead.

---

## 3. Productivity, Student & Gaming Laptops (Thermals, Silence & Battery Health)

Detect battery via `Win32_Battery` during Phase 2. **Never treat a laptop like a desktop!**

- **Split AC (Plugged-In) vs. DC (Battery) Tuning**:
  - **On AC (plugged in)**: `Balanced` power plan + vendor performance/balanced mode; check **MUX Switch / Advanced Optimus** so games/creative apps run on the dedicated GPU (dGPU) instead of the integrated GPU (iGPU).
  - **On DC (battery)**: Keep CPU boost conservative, allow panel refresh rate drop (e.g., 60 Hz on battery via Dynamic Refresh Rate), enable **Battery Saver** threshold, and avoid disabling USB/PCIe power savings on DC.
- **Battery Longevity**: Recommend enabling the OEM **80% Charge Limit / Conservation Mode** (Lenovo Vantage, Asus MyASUS, Dell Power Manager, HP BIOS, MSI Center) if the laptop stays plugged in most of the time — dramatically slows battery wear!
- **Thermals & Fan Noise**:
  - Never block bottom intake vents (use on a hard desk or slight rear elevation, never on a bed/blanket).
  - Check for dust buildup if idle temps >55–60°C or fans ramp constantly; avoid leaving heavy background apps (*RGB suites, browsers with 40 open tabs, cloud sync loops*) running on battery.
- **Modern Standby (`S0`) Drain Check**: If the laptop gets hot in a backpack or drains overnight, check `powercfg /a` and `powercfg /sleepstudy` (read-only) and recommend unplugging before closing the lid or using **Hibernate** for travel.

---

## 4. Older / Low-End PC Honest Triage

Be transparent and respectful — **never pretend registry tweaks will double FPS on physically bottlenecked hardware**:

- **Hard Reality Checks (Explain Plainly)**:
  - **OS or games on a mechanical HDD** -> Biggest possible upgrade is moving Windows/games to an SSD; software tweaks only offer marginal relief.
  - **8 GB RAM (or Single-Channel 1×8 / 1×16 GB)** -> Heavy stuttering in modern games & browsers; trim background apps/startup/browser tabs first, and mention adding a matching second RAM stick as a high-impact upgrade.
  - **4–6 GB VRAM GPU** -> Keep resolution at 1080p/900p, Low–Medium textures, and enable FSR/XeSS/DLSS upscaling.
- **High-Impact Free Wins for Older PCs**:
  - Trim startup apps & browser background processes, disable visual transparency/animations (*Adjust for best performance* keeping font smoothing), clean `%TEMP%` and free up ≥15–20% disk space, verify thermal throttling/dust, and stick to lightweight tools (no heavy overlays or animated wallpapers).
