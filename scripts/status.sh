#!/usr/bin/env bash

# ============================================================
# STATUS DND & CAFFEINE — teks kosong = modul tersembunyi
# Pemakaian: status.sh dnd | caffeine
# ============================================================

case "$1" in
dnd)
    if makoctl mode 2>/dev/null | grep -qx dnd; then
        printf '{"text":"\U000f009b","tooltip":"Jangan ganggu aktif"}\n'
        exit
    fi
    ;;
caffeine)
    # Penanda dibuat oleh hypr/scripts/caffeine.sh
    if [[ -f "${XDG_RUNTIME_DIR:-/tmp}/caffeine" ]] && ! pgrep -x hypridle >/dev/null; then
        printf '{"text":"\uf0f4","tooltip":"Caffeine aktif: layar tidak akan mati"}\n'
        exit
    fi
    ;;
esac

printf '{"text":"","tooltip":""}\n'
