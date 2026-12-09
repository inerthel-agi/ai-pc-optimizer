# thermals/THERMALS_BIOS.md — Thermals, Fan Curves, Cooling & Safe BIOS Beginner Guide

> Loaded by the agent whenever the user reports **high temperatures, loud fans, thermal throttling, or asks about BIOS / EXPO / undervolting** (Modules `A2`, `A8`, and Phase 5 Level 4 in `AGENTS.md`).
> Follow all core rules from `AGENTS.md`: **mirror the user's language**, explain terms in one plain sentence, **never flash BIOS or apply blind undervolts without explicit need and warnings**, and fix software idle-heat culprits first!

---

## 1. Idle Heat vs. Load Heat Triage

Always separate **idle/desktop heat** from **under-load gaming/render heat** before touching hardware or BIOS:

| Symptom | Most Likely Cause | First Fix |
| :--- | :--- | :--- |
| **High idle temps / fans spinning on desktop** | Software keeping CPU/GPU awake: Windows `High Performance` (100% min CPU on Ryzen), **NVIDIA Broadcast** locking GPU in `P0` (50–70 W), *Wallpaper Engine*, or global NVCP *Prefer Maximum Performance*. | Fix power plan (`Balanced`), disable GPU-compute background apps, set NVCP global power to `Normal`. |
| **Normal idle, hot/throttling under load** | Dust-clogged filters/radiator, weak fan curve, choked case airflow, dried thermal paste, or failing/air-locked AIO pump. | Verify real temps under load (short HWiNFO64 check), clean dust filters, tune fan curve with hysteresis, inspect paste/cooler. |
| **Fans constantly revving up and down** | Steep fan curve with **zero hysteresis** reacting to normal Ryzen/Intel 1-second boost spikes. | Add **3–5 °C hysteresis** (or a 2–3 s step-up delay) on CPU & case fan curves. |

---

## 2. Normal vs. Throttling Temperature Reference

Teach the user what is actually safe so they don't panic over modern boost behavior:

- **AMD Ryzen 7000 / 9000 & X3D**: Designed to boost dynamically up to **89–95 °C** (`TjMax`) under heavy all-core load. Typical gaming temps: **55–78 °C** (good cooler). Investigate cooling if hitting **88–95 °C** in light gaming or throttling below base clock.
- **Intel 12th–14th Gen / Core Ultra**: `TjMax` is **100 °C** (`105 °C` on some laptops). Typical gaming temps: **60–82 °C**. Investigate cooling or motherboard power limits (`PL1/PL2`) if hitting **95–100 °C** regularly.
- **GPUs (NVIDIA / AMD / Intel Arc)**:
  - **GPU Core**: **55–78 °C** = healthy · **83–88 °C+** = thermal throttling territory.
  - **GPU Hotspot vs. Core Delta ($\Delta T$)**: Normal gap is **10–18 °C**. If **Hotspot − Core > 20–25 °C** (e.g., Core 72 °C but Hotspot 102 °C) with fans screaming at 100%, thermal paste pump-out or poor cooler contact is likely — no Windows tweak can fix it.
- **NVMe SSDs**: Healthy under **70 °C** (throttling typically starts around **75–80 °C**; ensure motherboard M.2 heatsink protective plastic film was removed!).

---

## 3. Clean Fan Control Without Bloated Suites

- **BIOS Fan Curves (Zero CPU/RAM overhead)**: Best default for CPU cooler, AIO pump (run pump at steady 70–85% fixed speed rather than fluctuating), and case fans. Use a flat/quiet curve up to ~55–60 °C, ramping smoothly to 75–85% by 80 °C, with **hysteresis enabled**.
- **GPU Fan Curve**: Keep stock VBIOS curve unless temperatures or acoustics require adjustment. If the user already relies on **MSI Afterburner (`SwAutoFanControl=1`)**, **preserve it**; otherwise recommend lightweight open-source **FanControl** over heavy vendor suites (*iCUE, Gigabyte Control Center, Armoury Crate, MSI Center*).

---

## 4. Safe BIOS Manual Checklist (Level 4 — Manual Only)

Treat BIOS changes conservatively. Always advise taking a phone photo of current BIOS settings before changing anything:

1. **RAM Profile (`XMP` for Intel / `EXPO` or `DOCP` for AMD)**: Enable the rated profile (for AMD Ryzen 7000/9000, **6000 MT/s** is the safest 1:1 sweet spot; >6200–6400 MT/s can drop to 1:2 mode or cause instability).
2. **Resizable BAR / Smart Access Memory**: Enable **Above 4G Decoding** + **Resizable BAR Support** (**mandatory** on Intel Arc, beneficial on NVIDIA RTX 30/40/50 & AMD RX 6000/7000/9000).
3. **Security / Anti-Cheat Requirements**: Keep **TPM 2.0 (fTPM/PTT)** and **Secure Boot** enabled if playing games with strict anti-cheats (*Valorant Vanguard*, *FACEIT*, *EA AntiCheat*).
4. **CPU Power Limits / Undervolting (Informed Opt-In Only)**:
   - *Intel 13th/14th Gen*: Ensure **Intel Default Settings** (proper `PL1`/`PL2`/`ICCMAX` limits) and recent microcode (`0x129`/`0x12B`+) to prevent instability/voltage degradation.
   - *AMD Ryzen PBO / Curve Optimizer*: Never recommend aggressive blind negative offsets (e.g., `-30` all-core causes silent WHEA errors or idle reboots!). If an advanced user asks, warn that stability testing (CoreCycler/OCCT) is mandatory.
5. **When NOT to Flash BIOS**: Do **not** flash a BIOS solely because a newer beta exists (e.g., Gigabyte lowercase letter suffix like `F14e`). Flash **only** to fix a documented stability/security/AGESA/microcode bug or add new CPU support — never during a power outage risk, and always via official motherboard USB flashback/Q-Flash.
6. **Recovery Safety Net (If PC Fails to Boot After a RAM/BIOS Change)**: Explain **Clear CMOS** simply (unplug PC -> press power button 5 s to discharge -> use Clear CMOS button/jumper or remove motherboard coin battery for 2 minutes -> boot back to safe defaults).
