#!/bin/bash
# Focus-time logger. Subscribes to the Hyprland event socket and appends one row
# per window-focus change: epoch,class,title
#
# ponytail: log raw events, compute durations at read time. No state, no daemon logic.
# Report with:
#   awk -F, 'NR>1{t[c]+=$1-p} {p=$1; c=$2} END{for(k in t) printf "%8.1f min  %s\n", t[k]/60, k}' \
#     ~/.local/share/hypr/focus.csv | sort -rn

log=~/.local/share/hypr/focus.csv
mkdir -p "$(dirname "$log")"

sock="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"
[ -S "$sock" ] || { echo "no event socket at $sock" >&2; exit 1; }

# Hyprland re-emits activewindow on every TITLE change too (a spinner in a terminal
# title fires it once a second). Only log when the CLASS actually changes.
last=
socat -U - "UNIX-CONNECT:$sock" |
while read -r line; do
    case $line in
        activewindow\>\>*)
            payload=${line#activewindow>>}
            class=${payload%%,*}
            [ "$class" = "$last" ] && continue
            last=$class
            printf '%s,%s\n' "$(date +%s)" "$payload" >> "$log"
            ;;
    esac
done
