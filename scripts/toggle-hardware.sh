#!/usr/bin/env bash

# ============================================================
# TOGGLE WAYBAR HARDWARE PANEL (SUPER + I)
# ============================================================

STATE_FILE="${XDG_RUNTIME_DIR:-/tmp}/waybar-hardware-visible"

if [[ -f "$STATE_FILE" ]]; then
    rm -f "$STATE_FILE"
else
    touch "$STATE_FILE"
fi

# Bangunkan hardware-toggle.sh yang sedang tidur
pkill -USR1 -f '^bash .*/waybar/scripts/hardware-toggle\.sh$'
