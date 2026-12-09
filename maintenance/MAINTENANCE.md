# maintenance/MAINTENANCE.md — Safe DDU GPU Reinstall, Recovery & Routine PC Hygiene

> Loaded by the agent during **Level 3 diagnostic escalation** (driver regressions, persistent stuttering, Windows Update slowdowns) or when the user asks how to **keep their PC fast and healthy long-term**.
> Follow all core rules from `AGENTS.md`: **mirror the user's language**, beginner-friendly step-by-step guidance, and **always verify a System Restore Point exists first**.

---

## 1. Guided Safe-Mode DDU Clean GPU Driver Reinstall (Step-by-Step)

Use **only** when a GPU driver update causes stuttering, 1% low drops, black screens, `nvlddmkm` / `amdkmdag` Event Log crashes, or when switching GPU brands (e.g., AMD -> NVIDIA).

### Golden Rule: Avoid Day-1 GPU Drivers Unless Needed
Unless a brand-new game explicitly requires a Day-1 driver, wait **1–2 weeks** and check community/stability feedback before upgrading from a smooth, working WHQL driver.

### Beginner-Safe DDU Procedure (Zero Risk of Getting Stranded)
1. **Before disconnecting internet**:
   - Download the **verified stable WHQL GPU driver** directly from NVIDIA / AMD / Intel official site.
   - Download **Display Driver Uninstaller (DDU)** from its official Wagnardsoft source and extract it.
   - Create a **Windows System Restore Point** (`Pre-DDU-YYYY-MM-DD`).
   - Note your **Windows PIN / Password** (Safe Mode may ask for your account password instead of a PIN/fingerprint!).
2. **Disconnect from the internet** (unplug Ethernet cable or turn off Wi-Fi) — **critical** so Windows Update does NOT auto-install an outdated driver in the background!
3. **Boot into Windows Safe Mode**:
   - Hold `Shift` while clicking **Restart** -> *Troubleshoot* -> *Advanced options* -> *Startup Settings* -> *Restart* -> press **`4`** (*Enable Safe Mode*).
4. **Run DDU**:
   - Select Device Type = **GPU** -> Select your GPU brand (NVIDIA / AMD / Intel).
   - Click **Clean and restart** (recommended).
5. **Install the verified WHQL driver (still offline)**:
   - After normal Windows boots back up, run the downloaded installer.
   - Choose **Custom (Advanced)** -> install **Graphics Driver** (+ **PhysX** / **HD Audio** only if needed; skip optional telemetry/bloat apps if unused).
6. **Reconnect internet & reboot once more**.
7. **Post-install reminder**: Allow **5–10 minutes** of normal gameplay for games to rebuild their **shader cache** before judging smoothness!

---

## 2. Windows Update Regression & OS Integrity Recovery

If performance degraded right after a Windows Update or system crash:

1. **Read-only OS integrity check first**:
   ```powershell
   DISM /Online /Cleanup-Image /CheckHealth
   sfc /verifyonly
   ```
   *(Run repair `DISM /Online /Cleanup-Image /RestoreHealth` followed by `sfc /scannow` only if corruption is actually reported.)*
2. **Roll back a bad Windows Update** (*Settings -> Windows Update -> Update history -> Uninstall updates*) — reversible and keeps personal files untouched.
3. **System Restore**: Search `Create a restore point` -> **System Restore** -> pick the pre-change point (`Pre-PC-Optimization-...`). Never touches personal documents, photos, or games.

---

## 3. Simple Quarterly 5-Minute Maintenance Checklist

Prevent performance creep without installing "PC cleaner" apps:

- [ ] **Check SSD free space**: Keep **≥15–20% free** on the OS drive and active game/scratch SSDs (protects NVMe write speed and longevity).
- [ ] **Check Startup Apps** (*Task Manager -> Startup apps*): Disable newly installed apps that silently added themselves to boot.
- [ ] **Quick dust & thermal glance**: Clean case/laptop intake dust filters every 3–6 months; verify fans spin smoothly and idle temps/watts haven't crept up.
- [ ] **Clean temporary files safely**: Use built-in **Windows Storage Sense** (or `%TEMP%` >24 h cleanup) — never install third-party registry cleaners.
- [ ] **Selective updates**: Keep Windows Security updates current; update GPU/chipset/BIOS **only** when a verified stability/security fix or new game requires it.
