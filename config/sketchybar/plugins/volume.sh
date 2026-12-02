#!/bin/zsh
# Scroll on the volume icon: ±5%. BarPanel sets the icon itself (Omarchy's speaker glyphs,
# headphones for headphone outputs) whenever the volume, mute or output changes.
[[ $SENDER == mouse.scrolled ]] || exit 0
(( SCROLL_DELTA > 0 )) && "$HOME/.local/bin/bp" volume 5 || "$HOME/.local/bin/bp" volume -5
