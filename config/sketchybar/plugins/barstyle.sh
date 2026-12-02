#!/bin/zsh
# Bar background: theme color → frosted (dark glass) → black, cycled by right-clicking the bar.
# `barstyle.sh cycle` advances; `barstyle.sh` re-applies the saved style (used at startup).
source "${CONFIG_DIR:-$HOME/.config/sketchybar}/colors.sh"
STATE="$HOME/.cache/barpanel/bar_style"
styles=(theme transparent black)
cur=$(cat "$STATE" 2>/dev/null); (( ${styles[(Ie)$cur]} )) || cur=theme
if [[ $1 == cycle ]]; then
  cur=${styles[$(( ${styles[(Ie)$cur]} % ${#styles} + 1 ))]}
  mkdir -p "${STATE:h}"; print $cur > "$STATE"
fi
case $cur in
  theme)       c=$BG; blur=0 ;;
  transparent) c=0x66000000; blur=40 ;;
  black)       c=0xff000000; blur=0 ;;
esac
sketchybar --bar color=$c blur_radius=$blur
