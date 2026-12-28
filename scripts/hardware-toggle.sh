#!/usr/bin/env bash

# ============================================================
# WAYBAR HARDWARE PANEL — CPU, RAM, suhu
#
# Satu proses yang berjalan terus (bukan dipanggil berulang):
#   tersembunyi -> tidur sampai menerima SIGUSR1
#   tampil      -> cetak data tiap 2 detik
# Di-toggle oleh toggle-hardware.sh (SUPER + I).
# ============================================================

STATE_FILE="${XDG_RUNTIME_DIR:-/tmp}/waybar-hardware-visible"
HWMON_ROOT="${HWMON_ROOT:-/sys/class/hwmon}"
sleeper=""

trap ':' USR1
trap '[[ -n $sleeper ]] && kill "$sleeper" 2>/dev/null' EXIT
trap 'exit 0' TERM INT HUP

# Tidur yang bisa disela sinyal
nap() {
    sleep "$1" &
    sleeper=$!
    wait "$sleeper"
    kill "$sleeper" 2>/dev/null
    sleeper=""
}

# Pemakaian CPU = selisih dua sampel /proc/stat
read_cpu() {
    local _ user nice system idle iowait irq softirq steal
    read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
    CPU_TOTAL=$((user + nice + system + idle + iowait + irq + softirq + steal))
    CPU_IDLE=$((idle + iowait))
}

read_mem() {
    local key value _ total=1 avail=0
    while read -r key value _; do
        case "$key" in
            MemTotal:) total=$value ;;
            MemAvailable:) avail=$value; break ;;
        esac
    done < /proc/meminfo
    MEM=$((100 * (total - avail) / total))
}

# Pilih sensor CPU berdasarkan NAMA (nomor hwmon bisa berubah antar boot):
# k10temp/zenpower = AMD, coretemp = Intel
SENSOR=""
for dir in "$HWMON_ROOT"/hwmon*; do
    read -r name < "$dir/name" || continue
    case "$name" in
        k10temp|coretemp|zenpower) SENSOR="$dir/temp1_input"; break ;;
    esac
done

while true; do
    if [[ ! -f "$STATE_FILE" ]]; then
        printf '{"text":"","tooltip":""}\n' || exit 0
        nap infinity
        PREV_TOTAL=""
        continue
    fi

    if [[ -z "$PREV_TOTAL" ]]; then
        read_cpu
        PREV_TOTAL=$CPU_TOTAL PREV_IDLE=$CPU_IDLE
        nap 0.25
    fi
    read_cpu
    delta=$((CPU_TOTAL - PREV_TOTAL))
    cpu=0
    (( delta > 0 )) && cpu=$((100 * (delta - CPU_IDLE + PREV_IDLE) / delta))
    PREV_TOTAL=$CPU_TOTAL PREV_IDLE=$CPU_IDLE

    read_mem

    temp="N/A"
    if [[ -r "$SENSOR" ]] && read -r value < "$SENSOR" && [[ "$value" =~ ^[0-9]+$ ]]; then
        temp="$((value / 1000))°C"
    fi

    printf '{"text":"\uf2db %s%%   \uf0c9 %s%%   \uf2c9 %s","tooltip":"CPU: %s%%\\nRAM: %s%%\\nTemperature: %s"}\n' \
        "$cpu" "$MEM" "$temp" "$cpu" "$MEM" "$temp" || exit 0
    nap 2
done
