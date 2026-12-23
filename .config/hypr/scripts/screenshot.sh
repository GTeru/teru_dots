#!/usr/bin/env bash
# Screenshot a selected area: save it, copy it, and offer to draw on it.
# Escape during the selection cancels: nothing is saved and the clipboard is left alone.
region=$(slurp) || exit 0
dir="$HOME/Pictures/Screenshots"
mkdir -p "$dir"
f="$dir/$(date +%F_%H-%M-%S).png"
grim -g "$region" "$f" || exit 1
wl-copy --type image/png <"$f"

command -v satty >/dev/null || exit 0
# Waits until the Draw button is clicked or the notification is dismissed.
action=$(notify-send -a Screenshot -i "$f" -A draw=Draw "Screenshot copied" "${f##*/}")
[[ $action == draw ]] || exit 0

# Enter (or the copy button) copies the drawing, saves it next to the original and closes.
exec satty --filename "$f" --output-filename "${f%.png}_drawn.png" \
  --copy-command 'wl-copy --type image/png' --save-after-copy --early-exit copy
