#!/bin/sh
# The bar stays visible over Rift-fullscreen windows. To hide it there again (Omarchy's behaviour),
# create ~/.config/sketchybar/hide-in-fullscreen.
if [ -e "$HOME/.config/sketchybar/hide-in-fullscreen" ] &&
   /opt/homebrew/bin/rift-cli query layout 2>/dev/null | grep -q '"is_fullscreen": *true'; then
  sketchybar --bar hidden=on
else
  sketchybar --bar hidden=off
fi
