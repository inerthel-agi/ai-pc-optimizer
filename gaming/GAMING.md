# gaming/GAMING.md — Adaptive Gaming Optimization & Display Fluidity Module

> Loaded by the agent whenever the user's primary goal includes **gaming performance, input latency, or stuttering** (Module `B4` in `AGENTS.md`).
> Follow all core rules from `AGENTS.md`: **mirror the user's language**, ask **one question at a time**, explain technical terms in one plain sentence, and **always save a `.bak` backup** before editing any game config (`.ini`/`.cfg`).

---

## 1. CPU-Bound vs. GPU-Bound Diagnosis (Teach Before Tweaking)

Before changing graphics settings, help the user identify which component is limiting their game (using a short in-game check):

| Signal | Diagnosis | What Actually Helps |
| :--- | :--- | :--- |
| **GPU usage 95–99%** | **GPU-bound** (normal for AAA / 1440p / 4K) | Enable **Upscaling (DLSS / FSR / XeSS)**, lower heavy GPU settings (*Shadows, Volumetrics, Ray Tracing, Reflections*), check VRAM budget. |
| **GPU usage <85–90%** (without FPS cap) | **CPU-bound** (common in CS2, Valorant, R6, GTA, MMOs) | Lowering textures/resolution will **not** boost FPS. Focus on RAM Dual-Channel/EXPO, Balanced power plan (Ryzen X3D / Intel Hybrid), background polling/overlays, CPU-heavy settings (*Draw Distance, Crowd Density, Physics, RT BVH*). |
| **High Avg FPS, low 1% Lows / spiky frametime** | **Stuttering** (not a raw FPS problem) | Check VRAM overflow, background GPU/CPU polling (*NVIDIA Broadcast*, *MSI Afterburner* power sensors, *RTSS*, *Wallpaper Engine*, cloud sync), shader compilation, mixed-Hz secondary monitor animations, or driver regressions. |

---

## 2. Competitive FPS vs. AAA / Open-World / UE5 Matrix

| Setting | Competitive FPS (*CS2, Valorant, R6, Apex, Overwatch*) | AAA / Solo / Open-World / UE5 (*GTA, Arc Raiders, Cyberpunk, RPGs*) |
| :--- | :--- | :--- |
| **Top Priority** | Lowest mouse-to-screen latency & rock-solid 1% lows | Tear-free smoothness, flat frametimes & sharp visuals |
| **NVIDIA Reflex / AMD Anti-Lag 2** | **ON** (or **ON + Boost** if CPU-bound) | **ON** (auto-caps FPS cleanly with G-SYNC + V-Sync) |
| **G-SYNC / FreeSync + V-Sync** | Optional: either **G-SYNC ON + NVCP V-Sync ON + Reflex** (zero tearing, ~0–1 ms delta) OR uncapped / stable FPS cap with **V-Sync OFF** for pure esports preference | **Recommended**: **G-SYNC/FreeSync ON** + **Driver V-Sync ON** + **In-Game V-Sync OFF** + **FPS Cap ~3–5% below Hz** (e.g., `230` for 240 Hz, `141` for 144 Hz, `160` for 165 Hz) |
| **Display Mode** | **Fullscreen Exclusive** or **Borderless Windowed** on Windows 11 (*Optimizations for Windowed Games* / Flip Model gives near-identical latency + fast Alt-Tab) | **Borderless Windowed** (Windows 11 Flip Model) or **Fullscreen** |
| **Upscaling (DLSS / FSR / XeSS)** | **Quality / Balanced** if GPU-bound (improves FPS *and* lowers latency) | **Quality** (1440p) or **Balanced/Performance** (4K) — huge FPS gain with minimal visual loss |
| **Frame Generation (DLSS FG / FSR FG)** | **OFF — NEVER use in competitive FPS** (adds noticeable input latency) | **Optional ON** only when **base FPS is already ≥60 FPS** and **Reflex / Anti-Lag** is enabled |
| **Overlays & Hooks** | Disable Discord/NVIDIA/Steam/Overwolf overlays; disable/close **RTSS** if anti-cheat friction occurs | Keep overlays minimal; never stack 2+ overlays simultaneously |

---

## 3. VRAM Overflow & Shader Compilation Stutter

### VRAM Budget Reality Check
When a game exceeds physical GPU VRAM, Windows spills textures into system RAM over PCIe, causing severe micro-freezes:
- **8 GB VRAM**: Stay at **1080p** (or 1440p with Upscaling), keep **Textures Medium–High** (not Ultra), avoid Ray Tracing in modern UE5/AAA titles.
- **12 GB VRAM**: Great for **1440p High/Ultra**; watch Ultra Textures + Frame Gen + Ray Tracing combined.
- **16 GB+ VRAM**: Comfortable headroom for **1440p/4K Ultra + RT + Frame Gen**.

### Shader Compilation Stutter (DX12 / Unreal Engine 5)
- **Normal behavior**: After a GPU driver update or first launch of a DX12/UE5 game, micro-stutters for the first 5–10 minutes (or during the shader pre-compilation screen) are normal as shaders compile. **Never skip shader pre-compilation.**
- **NVIDIA Shader Cache Size**: Setting **Shader Cache Size = `10 GB`** (or `Unlimited` on spacious NVMe drives) in NVIDIA Control Panel prevents older game shaders from being evicted when playing multiple games (multigaming!).
- **Corrupted cache only**: Clear `%LOCALAPPDATA%\NVIDIA\DXCache` / `GLCache` (or AMD Adrenalin *Reset Shader Cache*) **only** when persistent stuttering starts immediately after a game patch or driver change.

---

## 4. Anti-Cheat & Per-Game Config Safety Rules

- **Never disable or tamper with anti-cheat services** (*Riot Vanguard `vgc`/`vgtray`*, *BattlEye*, *Easy Anti-Cheat*, *FACEIT AC*, *EA AntiCheat*) — disabling them breaks game launches and can trigger integrity errors.
- **Secure Boot / TPM 2.0 / HVCI awareness**: Some anti-cheats (e.g., *Vanguard* on Windows 11, *FACEIT*) require **TPM 2.0 + Secure Boot** (and occasionally **VBS/HVCI** on specific platforms). Warn the user before touching security toggles if they play those titles.
- **Mandatory `.bak` backups**: Before modifying any game `.ini`/`.cfg` file (e.g., *CS2 `cs2_video.txt`*, *Valorant `GameUserSettings.ini`*, *UE5 `Engine.ini`*), copy the original to a timestamped `.bak` file and document how to restore it.
