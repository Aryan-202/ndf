#!/usr/bin/env sh
# Lightweight single-pass Linux telemetry collector for ndf (POSIX sh, no daemons).
# Outputs KEY=VALUE lines read by services/SystemStats.qml.

# 1. CPU cumulative ticks from /proc/stat
awk '/^cpu / { print "CPU=" $2 " " $3 " " $4 " " $5 " " $6 " " $7 " " $8 }' /proc/stat 2>/dev/null

# 2. Memory (kB) from /proc/meminfo
awk '
    /^MemTotal:/     { total = $2 }
    /^MemAvailable:/ { avail = $2 }
    END { if (total > 0) printf "MEM=%d %d\n", total, (total - avail) }
' /proc/meminfo 2>/dev/null

# 3. Uptime (seconds)
awk '{ printf "UPTIME=%d\n", $1 }' /proc/uptime 2>/dev/null

# 4. CPU thermal temperature (Celsius, best available zone)
temp=""
for z in /sys/class/thermal/thermal_zone*/temp; do
    [ -r "$z" ] || continue
    val=$(cat "$z" 2>/dev/null)
    case "$val" in
        ''|*[!0-9-]*) continue ;;
    esac
    if [ "$val" -gt 1000 ] 2>/dev/null; then
        c=$((val / 1000))
        if [ "$c" -gt 0 ] && [ "$c" -lt 130 ]; then
            temp="$c"
            break
        fi
    fi
done
echo "TEMP=${temp:--1}"

# 5. Root filesystem usage (bytes; index from NF to handle blank virtual fs names)
df -B1 -P / 2>/dev/null | awk 'NR==2 && NF>=5 { printf "DISK=%s %s %s\n", $(NF-4), $(NF-3), $(NF-1) }'

# 6. Network cumulative Rx/Tx bytes (all non-loopback interfaces)
awk '
    NR > 2 {
        iface = $1
        gsub(/:/, "", iface)
        if (iface == "lo" || iface ~ /^docker|^veth|^br-/) next
        rx += $2
        tx += $10
    }
    END { printf "NET=%d %d\n", rx, tx }
' /proc/net/dev 2>/dev/null

# 7. Optional GPU utilization % (AMD sysfs or NVIDIA CLI)
gpu="-1"
for g in /sys/class/drm/card*/device/gpu_busy_percent; do
    if [ -r "$g" ]; then
        gpu=$(cat "$g" 2>/dev/null)
        break
    fi
done
if [ "$gpu" = "-1" ] && command -v nvidia-smi >/dev/null 2>&1; then
    nv=$(nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits 2>/dev/null | head -n 1 | tr -d ' ')
    case "$nv" in
        ''|*[!0-9]*) ;;
        *) gpu="$nv" ;;
    esac
fi
echo "GPU=$gpu"
