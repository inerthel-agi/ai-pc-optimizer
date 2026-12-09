# network/NETWORK.md — Online Latency, Bufferbloat & Connection Optimization Module

> Loaded by the agent whenever the user reports **ping spikes, packet loss, rubber-banding, online hit-reg issues, Wi-Fi instability, or upload congestion during streaming** (Module `A5` in `AGENTS.md`).
> Follow all core rules from `AGENTS.md`: **no snake-oil TCP registry hacks**, never disable `iphlpsvc` / Windows Firewall / core networking services, and explain every change in plain language.

---

## 1. Local PC vs. Home Router vs. ISP Triage (1 Question at a Time)

Before touching Windows NIC settings, determine **where** the lag actually comes from:

1. **Connection type**: Wired **Ethernet** or **Wi-Fi** (or Powerline/CPL / 4G-5G / Starlink)?
2. **Symptom pattern**: Constant high ping everywhere, random ping spikes/packet loss when others use the internet (downloads, Netflix, streaming), or only in one specific game/server?
3. **Quick Bufferbloat & Ping Stability Check**:
   - Have the user run a 30-second **Waveform Bufferbloat Test** (or `ping -n 30 1.1.1.1` in PowerShell) to check **unloaded ping vs. loaded ping** and **jitter / packet loss**.
   - **High loaded ping spike (+50–300 ms under upload/download) = Bufferbloat** -> solved on the **router (QoS / SQM)** or by capping downloads/OBS upload bitrate, **NOT** by Windows registry tweaks!
   - **High jitter on Wi-Fi / Powerline (CPL)** -> switching to a Cat5e/Cat6 **Ethernet cable** is the single largest real latency improvement.
   - **Stable low ping to `1.1.1.1` / `9.9.9.9` but bad ping in one game** -> game server or ISP routing issue (not a local PC fault; do not break Windows networking trying to fix it).

---

## 2. Safe Windows Network Adapter (NIC) Tuning

Inspect adapter properties first (`Get-NetAdapter` and `Get-NetAdapterAdvancedProperty`, read-only) and apply **only** what applies to the user's detected hardware:

### Ethernet (Realtek 2.5GbE / Intel I225-V / I226-V / Killer)
- **Disable power-saving features** (prevents micro-stutters and wake-up ping spikes):
  - `Energy-Efficient Ethernet (EEE)` = **Disabled**
  - `Advanced EEE` / `Green Ethernet` / `Gigabit Lite` = **Disabled**
  - `Power Saving Mode` = **Disabled**
  - `Ultra Low Power Mode` = **Disabled**
- **Flow Control**: **Disabled** for competitive gaming (prevents pause frames adding jitter).
- **Interrupt Moderation**:
  - Default **Enabled / Adaptive** is safest for general use and heavy downloads/streaming.
  - **Disabled** can shave a fraction of a millisecond in pure competitive gaming, **but** increases CPU interrupt load during high-throughput downloads — only offer as an informed opt-in.
- **Driver check**: Flag outdated **Intel I225-V / I226-V** (known disconnect bugs on old firmware/drivers) or ancient **Realtek PCIe 2.5GbE** drivers; update cleanly from motherboard/vendor support page.
- **Speed & Duplex**: Keep **`Auto Negotiation`** (forcing `1.0 Gbps` or `2.5 Gbps` manually often causes duplex mismatch and packet drops!).

### Wi-Fi (Wi-Fi 5 / 6 / 6E / 7)
- Prefer **5 GHz or 6 GHz** over 2.4 GHz (far less interference and lower jitter; 2.4 GHz only when signal must pass thick walls).
- Check Windows Power Plan -> **Wireless Adapter Settings -> Power Saving Mode** = **Maximum Performance** (on AC power).
- In Device Manager / NIC Advanced Properties: set **Roaming Aggressiveness** to `Lowest` or `Medium-Low` on stationary desktops/laptops (prevents random micro-disconnects while hunting for other access points).
- Verify external motherboard **Wi-Fi antennas are actually screwed in** (very common desktop oversight!).

---

## 3. DNS & Router Best Practices (No Snake-Oil Tweaks)

- **Optional Clean DNS** (faster domain lookups, never lowers in-game ping once connected, 100% reversible):
  - **Cloudflare**: `1.1.1.1` / `1.0.0.1`
  - **Quad9 (security-filtered)**: `9.9.9.9` / `149.112.112.112`
  - **Google**: `8.8.8.8` / `8.8.4.4`
- **Router Bufferbloat Fix (QoS / SQM)**:
  - If loaded ping jumps sharply during uploads/streams/downloads, guide the user to enable **SQM (`CAKE` / `fq_codel`)** or **Smart QoS** in their router settings, capping upload/download to ~85–90% of line speed.
  - Also recommend capping **Steam / Epic / Battle.net** download speed (or disabling background downloads during gameplay).
- **Hard Guardrails (NEVER do these)**:
  - Never apply mystery `netsh int tcp` / `TcpAckFrequency` / `TCPNoDelay` / Nagle registry packs blindly (modern Windows 10/11 already auto-tunes TCP; legacy hacks often hurt download speed or break apps).
  - Never disable `iphlpsvc`, `NlaSvc`, `Dnscache`, or **Windows Firewall** (causes boot errors like Event 2042 / `NcaSvc 7001` and breaks IPv6/Xbox/multiplayer services).
