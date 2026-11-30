#!/bin/sh
# Screenshot helper for sway: saves a PNG and copies it to the clipboard.
#
# Usage: screenshot.sh [full|area|window]
#   full    whole screen (default)
#   area    drag-select a region with slurp (Escape cancels)
#   window  the currently focused window
set -eu

dir="${SCREENSHOT_DIR:-$HOME/Pictures/Screenshots}"
mkdir -p "$dir"
file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"

case "${1:-full}" in
    full)
        grim "$file"
        ;;
    area)
        # slurp exits non-zero when the selection is cancelled
        geom=$(slurp) || exit 0
        grim -g "$geom" "$file"
        ;;
    window)
        geom=$(swaymsg -t get_tree | jq -r \
            '.. | select(.focused? == true) | .rect | "\(.x),\(.y) \(.width)x\(.height)"')
        grim -g "$geom" "$file"
        ;;
    *)
        echo "usage: $0 [full|area|window]" >&2
        exit 1
        ;;
esac

wl-copy --type image/png < "$file"
notify-send -t 3000 -i "$file" "Screenshot copied to clipboard" "Saved to ~/${file#"$HOME"/}"
