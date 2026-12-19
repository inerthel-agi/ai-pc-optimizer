#!/usr/bin/env bash
# ==============================================================================
# AI PC Optimizer — 100% Read-Only, Privacy-Safe macOS Whole-Mac Audit
# ==============================================================================
# Compatible with macOS built-in Bash 3.2+ and zsh. Requires ZERO sudo.
# Makes ZERO changes to macOS. Automatically redacts username, Mac name,
# Wi-Fi SSID/MAC, and IP addresses so output is safe to paste into any AI chat.
#
# Usage:
#   bash ./audit/audit-readonly-macos.sh             # Print report
#   bash ./audit/audit-readonly-macos.sh --copy      # Print + copy to clipboard
#   bash ./audit/audit-readonly-macos.sh --save      # Print + save ./audit-report-macos.txt
# ==============================================================================

set -u

COPY_CLIP=0
SAVE_FILE=0
for arg in "$@"; do
    case "$arg" in
        --copy|-c) COPY_CLIP=1 ;;
        --save|-s) SAVE_FILE=1 ;;
    esac
done

CURRENT_USER="${USER:-$(whoami 2>/dev/null || echo '')}"
HOST_SHORT="$(hostname -s 2>/dev/null || echo '')"
COMP_NAME="$(scutil --get ComputerName 2>/dev/null || echo '')"

redact() {
    local txt="$1"
    if [ -n "$CURRENT_USER" ]; then
        txt="$(printf '%s' "$txt" | sed "s|${CURRENT_USER}|<USER>|g")"
    fi
    if [ -n "$COMP_NAME" ]; then
        txt="$(printf '%s' "$txt" | sed "s|${COMP_NAME}|<MAC>|g")"
    fi
    if [ -n "$HOST_SHORT" ]; then
        txt="$(printf '%s' "$txt" | sed "s|${HOST_SHORT}|<MAC>|g")"
    fi
    # Redact IPv4 addresses except well-known public DNS (preserves whitespace & BSD awk safe)
    txt="$(printf '%s\n' "$txt" | awk '{
        line = $0
        out = ""
        while (match(line, /[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+/)) {
            ip = substr(line, RSTART, RLENGTH)
            out = out substr(line, 1, RSTART - 1)
            if (ip == "1.1.1.1" || ip == "1.0.0.1" || ip == "8.8.8.8" || ip == "8.8.4.4" || ip == "9.9.9.9" || ip == "149.112.112.112") {
                out = out ip
            } else {
                out = out "<IP>"
            }
            line = substr(line, RSTART + RLENGTH)
        }
        print out line
    }')"
    printf '%s\n' "$txt"
}

REPORT=""
add_line() {
    REPORT="${REPORT}$(redact "$1")
"
}
add_section() {
    REPORT="${REPORT}
=== $1 ===
"
}

add_line "# AI PC Optimizer — 100% Read-Only macOS Audit"
add_line "Generated: $(date '+%Y-%m-%d %H:%M') | UID: $(id -u)"

# 1. Hardware, Architecture & macOS Version
add_section "1. HARDWARE, ARCHITECTURE & OS"
ARCH="$(uname -m 2>/dev/null || echo 'unknown')"
MODEL="$(sysctl -n hw.model 2>/dev/null || echo 'unknown')"
CPU_BRAND="$(sysctl -n machdep.cpu.brand_string 2>/dev/null || echo 'Apple Silicon')"
CPU_CORES="$(sysctl -n hw.ncpu 2>/dev/null || echo '?')"
PERF_CORES="$(sysctl -n hw.perflevel0.logicalcpu 2>/dev/null || echo '')"
EFF_CORES="$(sysctl -n hw.perflevel1.logicalcpu 2>/dev/null || echo '')"
OS_VER="$(sw_vers -productVersion 2>/dev/null || echo '?')"
OS_BUILD="$(sw_vers -buildVersion 2>/dev/null || echo '?')"
UPTIME_STR="$(uptime 2>/dev/null | sed 's/^ *//')"

add_line "Architecture : ${ARCH} | Model: ${MODEL}"
add_line "Chip/CPU     : ${CPU_BRAND} (${CPU_CORES} logical cores${PERF_CORES:+, P-cores=${PERF_CORES}, E-cores=${EFF_CORES}})"
add_line "macOS        : ${OS_VER} (Build ${OS_BUILD})"
add_line "Uptime       : ${UPTIME_STR}"

# 2. Unified Memory, Memory Pressure & Swap
add_section "2. MEMORY PRESSURE & SWAP"
MEM_BYTES="$(sysctl -n hw.memsize 2>/dev/null || echo 0)"
MEM_GB="$(( MEM_BYTES / 1073741824 ))"
SWAP_INFO="$(sysctl -n vm.swapusage 2>/dev/null || echo 'N/A')"
MEM_PRESSURE="$(memory_pressure 2>/dev/null | grep -E 'System-wide memory free percentage|The system has' | tr '\n' ' ' || echo 'N/A')"
add_line "Total RAM    : ${MEM_GB} GB"
add_line "Swap Usage   : ${SWAP_INFO}"
add_line "Pressure     : ${MEM_PRESSURE}"

# 3. Battery Health & Power Management (pmset)
add_section "3. BATTERY & POWER MANAGEMENT"
BATT_NOW="$(pmset -g batt 2>/dev/null | tr '\n' ' ')"
if printf '%s' "$BATT_NOW" | grep -qi 'InternalBattery'; then
    add_line "FormFactor   : MacBook (Battery detected)"
    add_line "Battery Live : ${BATT_NOW}"
    BATT_HEALTH="$(system_profiler SPPowerDataType 2>/dev/null | grep -E 'Cycle Count|Condition|Maximum Capacity' | sed 's/^ *//' | tr '\n' ' | ')"
    add_line "Battery Health: ${BATT_HEALTH:-N/A}"
else
    add_line "FormFactor   : Desktop Mac (No internal battery)"
fi
PM_CUSTOM="$(pmset -g custom 2>/dev/null | grep -E 'Battery Power|AC Power|lowpowermode|powernap|displaysleep|sleep |tcpkeepalive|womp' | sed 's/^ */  /')"
if [ -n "$PM_CUSTOM" ]; then
    add_line "pmset custom:"
    add_line "$PM_CUSTOM"
fi

# 4. Storage, Free Space & APFS Snapshots
add_section "4. STORAGE & APFS SNAPSHOTS"
DF_OUT="$(df -H / 2>/dev/null | tail -n 1)"
add_line "Root Volume  : ${DF_OUT}"
SNAP_COUNT="$(tmutil listlocalsnapshots / 2>/dev/null | grep -c 'com.apple.TimeMachine' || echo 0)"
add_line "Local Time Machine APFS Snapshots: ${SNAP_COUNT}"

# 5. Displays & Scaling
add_section "5. DISPLAYS & SCALING"
DISP_INFO="$(system_profiler SPDisplaysDataType 2>/dev/null | grep -E 'Chipset Model|Resolution|UI Looks like|Main Display|Refresh Rate|Retina' | sed 's/^ */  /')"
add_line "${DISP_INFO:-N/A}"

# 6. Rosetta 2 (Intel x86_64) Processes on Apple Silicon
add_section "6. ROSETTA 2 (NON-NATIVE) APPS CHECK"
if [ "$ARCH" = "arm64" ]; then
    ROSETTA_PROCS="$(ps -ax -o pid=,comm= 2>/dev/null | while read -r pid comm; do
        case "$comm" in
            /Applications/*|/Users/*/Applications/*)
                if file "$comm" 2>/dev/null | grep -q 'x86_64' && ! file "$comm" 2>/dev/null | grep -q 'arm64'; then
                    basename "$comm"
                fi
                ;;
        esac
    done | sort -u | tr '\n' ', ' | sed 's/, $//')"
    if [ -n "$ROSETTA_PROCS" ]; then
        add_line "Intel-only running apps (Rosetta 2): ${ROSETTA_PROCS}"
    else
        add_line "Intel-only running apps (Rosetta 2): None detected (all active apps native/universal)"
    fi
else
    add_line "Intel Mac (x86_64) — Rosetta check not applicable"
fi

# 7. Background Startup (LaunchAgents / LaunchDaemons) & Top Processes
add_section "7. LAUNCH AGENTS & TOP PROCESSES"
for dir in "$HOME/Library/LaunchAgents" "/Library/LaunchAgents" "/Library/LaunchDaemons"; do
    if [ -d "$dir" ]; then
        ITEMS="$(ls -1 "$dir" 2>/dev/null | grep -v '^com\.apple\.' | head -n 20 | tr '\n' ', ' | sed 's/, $//')"
        add_line "3rd-party in ${dir}: ${ITEMS:-None}"
    fi
done
add_line "Top 10 CPU processes:"
add_line "$(ps -arcwwwxo '%cpu,%mem,rss,comm' 2>/dev/null | head -n 11 | sed 's/^ */  /')"
add_line "Top 10 Memory processes:"
add_line "$(ps -amcwwwxo '%mem,%cpu,rss,comm' 2>/dev/null | head -n 11 | sed 's/^ */  /')"

# 8. Network & DNS (Privacy-Safe: SSID & MAC omitted)
add_section "8. NETWORK & DNS (PRIVACY-SAFE)"
ACTIVE_SVC="$(networksetup -listallnetworkservices 2>/dev/null | tail -n +2 | grep -v '^\*' | head -n 6 | tr '\n' ', ' | sed 's/, $//')"
add_line "Network Services: ${ACTIVE_SVC:-N/A}"
DNS_SERVERS="$(scutil --dns 2>/dev/null | grep 'nameserver\[[0-9]*\]' | head -n 4 | sed 's/^ */  /')"
add_line "DNS Resolvers:"
add_line "${DNS_SERVERS:-  N/A}"
if command -v wdutil >/dev/null 2>&1; then
    WIFI_IF="$(networksetup -listallhardwareports 2>/dev/null | awk '/Wi-Fi|AirPort/{getline; print $2; exit}')"
    add_line "Wi-Fi Interface : ${WIFI_IF:-None}"
fi

# 9. Security, Spotlight & Tooling (Read-Only)
add_section "9. SECURITY, SPOTLIGHT & TOOLING"
SIP_ST="$(csrutil status 2>/dev/null || echo 'N/A')"
FV_ST="$(fdesetup status 2>/dev/null || echo 'N/A')"
FW_ST="$(/usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate 2>/dev/null || echo 'N/A')"
BREW_ST="$(command -v brew >/dev/null 2>&1 && brew --version | head -n 1 || echo 'Not installed')"
add_line "SIP       : ${SIP_ST}"
add_line "FileVault : ${FV_ST}"
add_line "Firewall  : ${FW_ST}"
add_line "Homebrew  : ${BREW_ST}"

printf '%s' "$REPORT"

if [ "$SAVE_FILE" -eq 1 ]; then
    printf '%s' "$REPORT" > "./audit-report-macos.txt"
    printf '\n[OK] Saved redacted report to ./audit-report-macos.txt\n' >&2
fi

if [ "$COPY_CLIP" -eq 1 ] && command -v pbcopy >/dev/null 2>&1; then
    printf '%s' "$REPORT" | pbcopy
    printf '\n[OK] Redacted report copied to clipboard — paste it into your AI chat (Cmd+V).\n' >&2
fi
