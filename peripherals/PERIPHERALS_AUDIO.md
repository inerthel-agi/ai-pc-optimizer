# peripherals/PERIPHERALS_AUDIO.md — Mouse, Monitor/OLED, Hardware RGB Offload & Audio Hygiene

> Loaded by the agent whenever the user wants to optimize **mouse feel/input latency, monitor/HDR/OLED calibration, RGB software bloat, or audio/DAC/microphone quality** (Modules `A3`, `B1`, and `B2` in `AGENTS.md`).
> Follow all core rules from `AGENTS.md`: **mirror the user's language**, **one question at a time**, never break active audio/DAC drivers or Equalizer APO presets without consent.

---

## 1. Mouse, Polling Rate & USB Input Hygiene

- **Windows Pointer Basics**:
  - Disable **Enhance Pointer Precision** (*Mouse Properties -> Pointer Options*) so mouse acceleration does not ruin muscle memory.
  - Keep Windows pointer speed at **6/11 (middle notch)** and adjust sensitivity via DPI + in-game sensitivity only.
- **High Polling Rate Trap (`1000 Hz` vs. `4000 Hz` / `8000 Hz`)**:
  - While `2000–8000 Hz` reduces click/motion latency slightly, **4k–8k Hz dramatically increases CPU/USB interrupt load** and causes **severe stuttering / FPS drops** in older engines or CPU-bound titles (and drains wireless mouse batteries rapidly).
  - **Rule**: Recommend **`1000 Hz`** (or **`2000 Hz`**) as the rock-solid default; if a user experiencing mouse-movement stuttering is running **4k/8k Hz**, test dropping to **1000 Hz** immediately!
- **2.4 GHz Wireless Dongle Interference (Very Common Stutter/Dropout Cause!)**:
  - **USB 3.0 ports emit 2.4 GHz RF noise** that disrupts wireless mice, keyboards, and headsets.
  - Always plug wireless dongles into a **rear motherboard USB 2.0 port** (usually black) or use the included **USB extension cable** placed ~15–30 cm from the mousepad — away from USB 3.0 drives and Wi-Fi routers.
- **USB Selective Suspend**: Disable on **desktops** (prevents USB mice/DACs/controllers from micro-sleeping); keep enabled on **laptop DC (battery)** mode.

---

## 2. Monitor, HDR & OLED Calibration Hygiene

- **Refresh Rate & Bandwidth Check**: Confirm Windows *Advanced Display Settings* matches native resolution & max Hz; verify **RGB / YCbCr 4:4:4 Full** (not `4:2:0` chroma subsampling caused by an older HDMI 1.4/2.0 cable).
- **Windows HDR Setup (Only on True HDR / OLED / Mini-LED Monitors)**:
  - Skip HDR on cheap edge-lit IPS/VA monitors without local dimming (looks washed out).
  - On OLED / Mini-LED: run the free **Windows HDR Calibration** app, and tune the **SDR Content Brightness** slider in Windows HDR settings so desktop apps aren't blinding or dim.
  - Toggle HDR quickly with **`Win + Alt + B`** when switching between SDR desktop and HDR games.
- **OLED Burn-In Hygiene (Zero Performance Impact)**:
  - Enable **Auto-hide taskbar**, use a dark/rotating/blank wallpaper (avoid static bright icons), set screen turn-off timeout to **3–5 minutes**, and allow the monitor's automatic **Pixel Refresh / Image Cleaning** cycle to run when prompted.
- **ICC Color Profiles**: Optional install via Windows Color Management when using a calibrated monitor profile; never stack conflicting GPU color overrides on top of an ICC profile.

---

## 3. Hardware RGB & Peripheral Suite Offload

Vendor suites (*Corsair iCUE, Gigabyte Control Center / GCC, ASUS Armoury Crate, Razer Synapse, Logitech G HUB, SteelSeries GG*) often consume 2–8% CPU continuously and inject polling spikes:

- **Best Fix — Onboard / Hardware Memory Mode**: Save the user's DPI stages, keybinds, lighting (or LEDs off), and fan profiles directly into the device's **Onboard Memory / Hardware Lighting**, then **disable auto-start** for the vendor suite so it uses **0% CPU/RAM during gaming**.
- **Lightweight Open-Source Alternatives**: Suggest **OpenRGB** (one-shot static lighting profile, then close) and **FanControl** for fans instead of running 2–3 competing OEM suites simultaneously.

---

## 4. Audio, DAC & Microphone Chain Hygiene

- **Sample Rate Alignment**: Set primary playback & recording devices to **`24-bit, 48000 Hz (Studio Quality)`** (matches Windows mixer, OBS, Discord, and virtually all modern games without constant resampling).
- **Disable Unused Endpoints**: Disable unused monitor HDMI audio outputs and unused virtual audio devices in *Sound Control Panel* (reduces audio stack clutter).
- **HD Audio MSI Mode**: If an audit shows the onboard/GPU HD Audio controller running on legacy IRQ instead of **Message Signaled Interrupts (MSI)**, switching to MSI Mode helps prevent audio pops/DPC spikes.
- **EQ & Microphone Filters**:
  - Preserve working **Equalizer APO / Peace** configurations; never wipe them blindly.
  - Avoid running GPU-heavy AI mic filters (**NVIDIA Broadcast** locking GPU to `P0` at 50–70 W) 24/7 — prefer lightweight **Discord Krisp**, **OBS RNNoise**, or launching Broadcast only when actively needed.
