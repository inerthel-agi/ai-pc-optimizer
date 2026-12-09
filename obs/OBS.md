# obs/OBS.md — Adaptive OBS Studio Streaming & Recording Module

> Loaded by the agent whenever the user wants to **stream**, **record**, **multistream**, or troubleshoot **OBS Studio** (Module `B3` in `AGENTS.md`).
> Follow all core rules from `AGENTS.md`: **mirror the user's language**, ask **one short question at a time**, explain technical terms in plain language, **audit first**, and **always back up `%APPDATA%\obs-studio\basic\`** before modifying any OBS profile or scene collection.

---

## 1. Progressive OBS Profiling (1 Question per Turn)

Skip any item already answered in the main session:

1. **Goal**: Live streaming only, local recording only, or streaming + recording at the same time?
2. **Setup (Single-PC vs. Dual-PC)**: Are they running games and OBS on **one PC (Single-PC)**, or using a **second dedicated streaming/recording PC (Dual-PC)** via Capture Card (Elgato/AVerMedia) or network (NDI / OBS Teleport)?
3. **Platform(s) & Multistream**: Primary platform (**Twitch**, **YouTube**, **Kick**, **TikTok Live**, or other) — and do they want to **multistream** to several platforms simultaneously?
4. **Internet connection & upload**: Connection type (**Fiber**, **ADSL/VDSL**, **Cable**, **4G/5G/Starlink**), **Ethernet vs. Wi-Fi**, and approximate stable **upload speed (Mbps)** (offer a quick speed test if unknown).
5. **Game profile**: Pure competitive FPS (*CS2, Valorant, R6, Apex*), multigaming / high-motion AAA (*GTA, Arc Raiders, RPGs*), or desktop/creative/Just Chatting?
6. **Audience & hardware goals**: Do they want maximum visual quality, maximum in-game FPS/low latency, or viewer-friendly playback (for viewers on slower internet / channels without guaranteed transcoding)?
7. **If Recording — Storage path & Video Editor**:
   - **Where** should recordings be saved? Show their detected drives + free space from Phase 2 and ask for the exact folder path (e.g., `D:\Videos\OBS` or `F:\Recordings`).
   - **Which video editor** (if any) do they use (*DaVinci Resolve Free/Studio*, *Premiere Pro*, *VEGAS Pro*, *CapCut*, *none / direct upload*) so the encoder codec is 100% compatible?
8. **Optional — Scene layouts & black screen**: Would they like pre-configured **Scene Collections** (Stream and/or Record) generated for OBS, and are they experiencing any **Game Capture black screen** (e.g., with **RivaTuner / RTSS**, Single-PC only)?

---

## 2. Streaming Readiness Audit & Single-PC vs. Dual-PC Orientation

Before proposing settings, evaluate whether the PC and connection can stream smoothly and give an honest plain-language verdict (*e.g., "Ready for 1080p60 / 1440p60"*, *"Best at 936p60 / 720p60"*, or *"Local recording recommended until upload/hardware improves"*).

### Single-PC vs. Dual-PC Decision Matrix
| Aspect | Single-PC (Game + OBS on same PC) | Dual-PC (Gaming PC -> Dedicated Stream/Record PC) |
| :--- | :--- | :--- |
| **Core Priority** | Protect in-game FPS & input latency (keep GPU <90–95%, OBS Admin ON, disable Preview in competitive FPS). | Gaming PC has **zero** OBS load; dedicate Streaming PC to maximum visual quality & reliability. |
| **Encoder Choice** | Prefer **GPU hardware encoder** (`NVENC` / `AMF` / `QSV`) to keep CPU free for games. | Can push **NVENC `P6`/`P7` + Two Passes (Full Res) + Adaptive Quantization**, or **CPU `x264` (`medium`/`slow`)** if the Stream PC has a strong CPU and weaker GPU. |
| **Capture Method** | **Game Capture** (watch out for RTSS / anti-cheat hook conflicts). | **Capture Card** (Elgato/AVerMedia) on a dedicated USB 3.0+ controller — avoid cloning a 240 Hz gaming monitor with a 60 Hz capture card (breaks G-SYNC / causes tearing; use high-Hz passthrough or OBS Fullscreen Projector). Or **NDI / OBS Teleport** over **wired Gigabit Ethernet** (never Wi-Fi). |
| **Audio Routing** | **OBS Application Audio Capture** directly on the same PC. | Hardware mixer (*GoXLR, Rodecaster, audio interface*) or software routing (*Wave Link, VoiceMeeter, HDMI/NDI audio*) while keeping separate tracks for Twitch VOD & editing. |
| **Recording + Streaming** | Watch VRAM/GPU headroom; prefer single NVENC/AV1 pipeline or dual-NVENC GPU (RTX 40/50 high-end). | Effortless simultaneous stream + high-quality `CQP` local recording on the Stream PC. |

- **GPU Hardware Encoder**:
  - **NVIDIA (NVENC)**: Best default (dedicated chip, minimal FPS hit). RTX 40/50 series support **AV1** (YouTube) and higher-end cards have dual NVENC encoders.
  - **AMD Radeon (AMF / VCN)**: Strong for **HEVC/AV1** on YouTube (RX 7000/9000). For Twitch H.264, compare AMF quality vs. CPU `x264` if the user has a strong multi-core CPU.
  - **Intel (QuickSync / QSV / Arc)**: Low-overhead hardware encoder (Arc supports **AV1/HEVC**; Intel iGPU can offload encoding cleanly).
  - **CPU (`x264`)**: Fallback only when no good GPU encoder exists (or GPU is saturated) AND the CPU has ample spare cores (12–16+ threads). Warn about CPU load and FPS drops in competitive games.
- **Upload Headroom Rule**:
  - **Wired Ethernet**: Never allocate more than **70–75% of stable upload speed** to video + audio combined (e.g., 10 Mbps upload -> max ~6500–7000 kbps total) so online games keep low, stable ping with zero dropped frames.
  - **Wi-Fi (Half-Duplex — Stricter Margin)**: Never allocate more than **50–60% of stable upload speed**, never run **local multistreaming** over Wi-Fi (use a single-upload cloud relay if needed), and follow the **Wi-Fi Streaming Matrix** below.

### Wi-Fi Streaming Diagnostic & Adaptive Matrix
When the audit (`netsh wlan show interfaces`, `ping -n 30 1.1.1.1`, upload/TwitchTest) shows the user is streaming over **Wi-Fi**, adapt OBS strictly to real radio & signal quality:

| Measured Wi-Fi State | Recommended OBS Preset | Mandatory Safeguards |
| :--- | :--- | :--- |
| **5 / 6 GHz (Wi-Fi 6/6E/7)**, Signal **≥85%**, 0% packet loss, ≥20 Mbps upload | `936p60` or `1080p60` @ **4500–6000 kbps** | **Dynamic Bitrate ON** + **Network Optimizations ON** + **TCP Pacing ON** |
| **5 GHz (Wi-Fi 5/6)**, Signal **70–84%**, 10–20 Mbps upload | `864p60` or **`720p60`** @ **3500–4500 kbps** | Same OBS network safeguards + cap background downloads/cloud sync |
| **2.4 GHz**, Signal **<70%**, jitter spikes or >0% packet loss | **`720p30`** @ **2500–3000 kbps** (or honestly recommend **Local Recording `CQP`** / Ethernet cable) | Check desktop **motherboard Wi-Fi antennas**; avoid live competitive gaming + streaming simultaneously |

- **Windows Wi-Fi Quick Wins (Reversible)**: Set Power Plan *Wireless Adapter -> Power Saving Mode* = **Maximum Performance (AC)**, NIC *Preferred Band* = **5/6 GHz**, and *Roaming Aggressiveness* = **Lowest / Medium-Low** (eliminates periodic AP-scan micro-disconnects).

### Low-Upload / ADSL / Unstable Connection Survival Mode (Honesty First)
No Windows tweak can create bandwidth that doesn't exist. When real stable upload is **<5 Mbps** or packet loss exceeds **2%**, classify honestly:

| Stable Upload / Line Quality | Honest Verdict & Exact Setup |
| :--- | :--- |
| **3–5 Mbps upload** (low VDSL / decent 4G) | **`720p30` @ 2000–2500 kbps** (dropping `60 -> 30 fps` doubles bits per frame!) + **`128 kbps` audio** + **Dynamic Bitrate + TCP Pacing + Network Optimizations**. No multistreaming. |
| **1.5–3 Mbps upload** (weak VDSL / unstable 4G) | **`540p30` or `480p30` @ 1000–1600 kbps** + **`96–128 kbps` audio** — workable for *Just Chatting* or slow/turn-based games; avoid online competitive FPS (ping will spike). |
| **<1.5 Mbps (classic ADSL ~0.8 Mbps)** or **>2% packet loss** | **Live gaming stream impractical.** Recommend honestly: **(1) Local Recording (`CQP 20–22`)** + overnight YouTube/TikTok upload, **(2) 4G/5G Phone USB Tethering** (wired USB is far more stable than Wi-Fi hotspot and often yields 15–50 Mbps upload), or **(3) Wired Ethernet** if the ISP line is fast and only Wi-Fi is poor. |

- **Low-Bitrate Survival Tips**:
  - **YouTube `AV1` / `HEVC` advantage**: On GPUs supporting AV1 (RTX 40/50, RX 7000/9000, Intel Arc) or HEVC, streaming to **YouTube at 2000–2500 kbps in AV1/HEVC** looks ~35–40% sharper than Twitch `H.264` at the same bitrate.
  - **Kill competing upload traffic**: Pause OneDrive/Google Drive sync, phone photo backups on Wi-Fi, Discord webcam/screen-share, and Steam/Windows downloads; enable router **QoS/SQM** if Bufferbloat spikes ping.

---

## 3. Platform Bitrate, Codec & Multistream Matrix

| Platform | Recommended Bitrate | Codec / Rate Control | Notes |
| :--- | :--- | :--- | :--- |
| **Twitch** | **4500–6000 kbps** (6000 max standard; up to ~7500–8000 unofficial/Enhanced Broadcasting) | `H.264` · `CBR` · Keyframe `2s` | At 6000 kbps, **936p60** or **864p60** looks cleaner than 1080p60 in fast games and helps viewers without transcoding. |
| **YouTube Live** | **8000–12000 kbps** (1080p60) · **13000–25000 kbps** (1440p60) | `AV1` / `HEVC` (best) or `H.264` · `CBR` · Keyframe `2s` | Outputting **1440p60** triggers YouTube's superior VP9/AV1 transcoder for much sharper streams. |
| **Kick** | **6000–8000 kbps** (1080p60) | `H.264` · `CBR` · Keyframe `2s` | Good 1080p60 quality at 8000 kbps on stable Fiber. |
| **TikTok Live / Vertical** | **4000–6000 kbps** (1080×1920 @ 60fps) | `H.264` · `CBR` · Keyframe `2s` | Pair with vertical canvas plugin. |
| **Local Recording** | Variable quality (not CBR!) | `CQP` **18–22** (NVENC/AMF) or `CRF` **18–22** (`x264`) | Record in **MKV** or **Hybrid MP4** (crash-safe) with auto-remux to `.mp4`. |

### Multistreaming Recommendations
- **Local plugins (free, full control — requires enough upload bandwidth for N × bitrate)**:
  - **Aitum Multistream** (multi-platform RTMP outputs) + **Aitum Vertical** (dedicated 9:16 vertical scenes for TikTok/Shorts/Reels).
  - **StreamElements SE.Live** (integrated multistream + alerts/activity feed).
- **Cloud relay (best when upload speed is limited, e.g., ADSL / <15 Mbps upload)**:
  - Upload **one** stream to a relay service (e.g., **Restream**) which fans out to Twitch/YouTube/Kick without multiplying local upload usage.

---

## 4. Game-Type Adaptive OBS Settings

Adapt encoder and capture checkboxes to the user's actual games:

| Setting | Pure Competitive FPS (*CS2, Valorant, R6, Apex*) | Multigaming / AAA / High-Motion (*GTA, Arc Raiders, RPGs*) |
| :--- | :--- | :--- |
| **Priority** | Minimum input latency & max stable FPS | Balanced smoothness & sharp stream image |
| **OBS Admin Mode** | **ON** (prevents GPU rendering lag) | **ON** |
| **OBS Preview Window** | **Disable Preview** while live (saves GPU/DWM load) | Optional (disable if GPU >90%) |
| **Capture Method** | **Game Capture** (lowest latency) | **Game Capture** (Window Capture fallback) |
| **NVENC Preset** | `P5` (Slow — Good Quality) | `P5` or `P6` (Slower — Better Quality) |
| **Multipass Mode** | `Single Pass` (lowest overhead) or `Two Passes (Quarter Res)` | `Two Passes (Quarter Resolution)` |
| **Look-ahead** | **UNCHECKED** (uses extra CUDA cores, adds latency) | **UNCHECKED** for fast games; **CHECKED** only for slow/mixed games with spare GPU |
| **Adaptive Quantization** *(formerly Psycho Visual Tuning)* | **UNCHECKED** on mid-tier/maxed GPUs; **CHECKED** only on high-end GPUs with headroom | **CHECKED** (sharper foliage, shadows & fast camera pans) |
| **Max B-frames** | `2` | `2` (up to `4` for slow games / AV1) |
| **In-Game FPS Cap** | Cap slightly below max load so GPU stays **<90–95%** (zero OBS rendering lag) | Cap ~3–5% below Hz or stable target (e.g., 120/144/230 FPS) |

---

## 5. Resolution, Downscaling & Visual Quality

1. **Base (Canvas) Resolution**: Match the user's native monitor resolution (e.g., `2560×1440` or `1920×1080`).
2. **Output (Scaled) Resolution**:
   - **Strong PC + Fiber + YouTube**: `2560×1440 @ 60fps` (HEVC/AV1) or `1920×1080 @ 60fps`.
   - **Twitch (6000 kbps cap) + Fast Games / Viewer-Friendly**: **`1664×936 @ 60fps` (936p60)** or **`1536×864 @ 60fps`** — sweet spot for higher bits-per-pixel clarity AND easier playback for viewers when Twitch transcoding is unavailable.
   - **Lower-End PC or Limited Upload (<5–6 Mbps)**: **`1280×720 @ 60fps`** (3500–4500 kbps) or **`1280×720 @ 30fps`** (2500–3000 kbps) — always prefer crisp, smooth 720p over pixelated, stuttering 1080p.
3. **Downscale Filter**: **Lanczos (36 samples)** for sharpest text/UI when scaling down (or **Bicubic** on weaker GPUs).
4. **Color Settings (Avoid Washed-Out / Crushed Blacks)**:
   - Color Format: **`NV12`** (8-bit 4:2:0) · Color Space: **`Rec. 709`** · Color Range: **`Limited`** (standard for Twitch/YouTube players).
   - If the user plays in **HDR**, add OBS **HDR Tone Mapping** (or stream in SDR unless targeting YouTube HDR specifically).

---

## 6. Local Recording Guide (Storage, Rate Control, Editor Compatibility & Audio Tracks)

### 6.1 Rate Control & Disk Space (`CQP` vs. `CRF` vs. `CBR` vs. `VBR`)
Never use **CBR** for local recording (wastes gigabytes on static screens and still looks blocky in fast scenes). Recommend **CQP** (GPU) or **CRF** (CPU):

| Rate Control | Best For | Recommended Value | Approximate Size (1440p60) |
| :--- | :--- | :--- | :--- |
| **CQP (`Constant QP`)** *(NVIDIA NVENC / AMD AMF / Intel QSV)* | **Default for local recording** (adapts bitrate automatically to scene complexity) | **`20`** (sweet spot: `18` = ultra-sharp/archival · `20–22` = YouTube/editing balance · `24–26` = low disk space) | ~8–18 GB/h at CQP 20 (~20–40 GB/h at CQP 16–18) |
| **CRF** (`x264` CPU) | Fallback when no suitable GPU encoder exists | **`18–22`** (`veryfast` / `faster`) | Similar to CQP |
| **VBR** | Only when a strict max file-size cap is needed | Target + Max bitrate (e.g., 25–40 Mbps) | Predictable ceiling |
| **CBR** | **Live streaming only** (not recommended for local recording) | Platform cap | Constant |

- **Recording Format (Crash Safety)**: Use **Hybrid MP4** (OBS 30.2+, crash-safe AND opens directly in editors) **OR** **Matroska Video (`.mkv`)** + *Automatically remux to MP4*. Never record directly to standard `.mp4` (a crash corrupts the entire file).
- **Exact Storage Location**: Always present the user's detected drives and free space, recommend a **secondary SSD/NVMe** (or drive with >100–200 GB free, separate from OS if possible), and ask for the **exact recording folder path** before configuring OBS.

### 6.2 GPU vs. CPU Encoder & Video Editor Compatibility
Before choosing **H.264**, **HEVC (H.265)**, or **AV1** (NVIDIA NVENC / AMD AMF / Intel QSV), check the user's editing software:

| Codec / Encoder | Quality & Size | Video Editor Compatibility Warning |
| :--- | :--- | :--- |
| **H.264** (`NVENC H.264`, `AMD HW H.264`, `QSV H.264`) | Good quality, larger files | **100% universal** — works smoothly in **DaVinci Resolve (Free & Studio)**, **Premiere Pro**, **VEGAS Pro**, **CapCut**, and all players. **Safest default when unsure.** |
| **HEVC / H.265** (`NVENC HEVC`, `AMD HW H.265`) | ~25–35% smaller files at same quality | Requires modern editor & Windows HEVC support. **DaVinci Resolve Free** on Windows has limited/no 10-bit HEVC hardware decode, and older VEGAS/Premiere versions can lag when scrubbing. |
| **AV1** (`NVENC AV1` RTX 40/50, `AMD HW AV1` RX 7000/9000, `Intel Arc AV1`) | Best quality-per-GB | Requires recent editors (**DaVinci Resolve 18.5+**, **Premiere Pro 24.2+**, **VEGAS Pro 21+**) and hardware AV1 decode; incompatible with older tools/devices. |
| **CPU `x264`** | High compatibility, high CPU load | Fallback only if GPU encoder is unavailable/incompatible and CPU has ample spare cores. |

### 6.3 Reference NVENC Recording Preset (Balanced High Quality)
- **Rate Control**: `Constant QP` -> **`20`**
- **Keyframe Interval**: `0 s` (auto) — or **`2 s`** for faster timeline scrubbing in video editors
- **Preset**: `P5: Slow (Good Quality)` · **Tuning**: `High Quality`
- **Multipass Mode**: `Two Passes (Quarter Resolution)` · **Profile**: `high` (H.264) / `main` (HEVC/AV1)
- **Look-ahead**: `Unchecked` · **Adaptive Quantization**: `Checked` · **B-Frames**: `2`

---

## 7. Audio Routing, Twitch VOD Track & Recording Track Map

Explain and configure separated audio tracks instead of dumping everything into a single Desktop Audio channel:

1. **Separated Sources**: Use **Application Audio Capture (BETA)** per source (*Game*, *Discord/Voice*, *Music/Spotify*, *Browser/Alerts*) + *Microphone*.
2. **Twitch VOD Track Setup** (*Settings -> Output -> Streaming*):
   - Set **Audio Track = `1`** (Live Stream: check **Game + Mic + Discord + Alerts + Music**).
   - Check **Twitch VOD Track** and set it to **Track `2`** (VOD/Clips: check **Game + Mic + Alerts** [+ Discord if desired], and **UNCHECK Music/Spotify** so copyrighted music plays live without muting or flagging VODs).
3. **Standard Recording Audio Track Map** (*Settings -> Output -> Recording* — check Tracks **`1`–`5`** as needed, `160–320 kbps` AAC):
   - **Track 1 — Full Mix** (*Game + Mic + Discord + Music*): lets you preview the video normally in VLC/Windows Media Player.
   - **Track 2 — Microphone only**: clean voice EQ, volume boost, or muting in edits.
   - **Track 3 — Game Audio only**: adjust game volume independently.
   - **Track 4 — Discord / Voice Chat only**: easily mute/lower teammates while editing.
   - **Track 5 *(optional)* — Music / Browser / Alerts only**: keep or remove cleanly in post-production.
4. **Lightweight Mic Filter Chain**: `Noise Suppression (RNNoise)` (avoid heavy GPU AI like NVIDIA Broadcast while gaming if GPU headroom is tight) -> `Noise Gate / Expander` -> `Compressor` -> `Limiter` (`-1` to `-3 dB` ceiling).

---

## 8. OBS External & Advanced Settings (`Settings -> Advanced`)

Always audit and recommend clean system-level OBS settings:

- **General**:
  - **Process Priority**: **`Above Normal`** (prevents OBS frame drops when games push CPU usage high).
  - **Show active outputs warning on exit**: **Checked** (prevents accidentally closing OBS mid-stream or mid-recording).
- **Video**:
  - **Renderer**: `Direct3D 11`
  - **Color Format**: `NV12 (8-bit, 4:2:0, 2 planes)` · **Color Space**: `Rec. 709` · **Color Range**: `Limited`
  - **HDR Calibration** *(only if playing in HDR)*: `SDR White Level = 300 nits`, `HDR Nominal Peak Level = 1000 nits`.
- **Recording**:
  - **Filename Formatting**: `%CCYY-%MM-%DD_%hh-%mm-%ss` (clean chronological sorting).
  - **Overwrite if file exists**: **Unchecked** recommended (safer — avoids accidental clip loss).
  - **Automatically remux to mp4**: **Checked** if recording in `.mkv` (leave unchecked if using **Hybrid MP4**).
  - **Replay Buffer Filename Prefix**: `Replay_` (if Replay Buffer is enabled for instant clips).
- **Stream Delay**: **Disabled** by default (enable e.g. `20 s` only when anti-stream-sniping is needed in competitive matches).
- **Network**: On **Wi-Fi**, ADSL, or unstable connections, enable all three: **Dynamically change bitrate to manage congestion** (*Dynamic Bitrate*), **Enable network optimizations**, and **Enable TCP pacing** (smooths bursty packet spikes that cause Wi-Fi dropped frames).

---

## 9. Pre-Configured OBS Scene Layouts (AI-Generated)

When the user wants ready-made scenes, the agent can generate a clean, importable **OBS Scene Collection (`.json`)** (or apply it after backing up `%APPDATA%\obs-studio\basic\scenes\`):

- **Streaming Layout**:
  1. `01 - Starting Soon` (background/timer + music audio source, mic muted)
  2. `02 - Just Chatting` (full-screen webcam + chat/alerts overlay + mic + music)
  3. `03 - In-Game` (Game Capture + webcam frame + alerts + separated Game/Mic/Discord/Music audio)
  4. `04 - BRB / Intermission` (intermission screen, mic muted)
  5. `05 - Ending` (outro screen + music)
- **Recording-Only Layout (Clean / Zero Clutter)**:
  1. `01 - Clean Gameplay` (Game Capture + separated multi-track audio `1–5`, no overlays/alerts)
  2. `02 - Gameplay + Facecam` (optional corner webcam)

---

## 10. Optional Fix — RivaTuner (`RTSS`) & Game Capture Black Screen

If the user has **RivaTuner Statistics Server (RTSS)** / **MSI Afterburner** active and sees a **black screen** in OBS Game Capture:

1. **In OBS Game Capture Properties**: Check **Use anti-cheat compatibility hook** (and run OBS as Administrator).
2. **In RTSS**:
   - Either set **Application Detection Level = `None`** for `obs64.exe` and enable **Stealth mode** + **Use Microsoft Detours API hooking** in RTSS global settings,
   - **OR** close RTSS during streaming/competitive play (keeping MSI Afterburner open if needed for fan curves).
3. **Conflicting Overlays**: Disable competing hooks (Discord Overlay, Overwolf, NVIDIA Overlay, Steam Overlay) if the black screen persists.
4. **Laptops (Hybrid GPU / Optimus)**: Set `obs64.exe` and the game to the **same GPU** in Windows *Settings -> System -> Display -> Graphics* (High Performance GPU for Game Capture; Power Saving iGPU only if Display Capture is required).
5. **Backup & Rollback**: Always copy `%APPDATA%\obs-studio\basic\` to a timestamped `backups\obs-YYYYMMDD-HHMMSS\` folder before editing OBS config/profile/scene files so everything can be restored in one click.
