#!/bin/zsh
# Weather icon, Omarchy-style next to the clock: hidden until you hover its spot, like the night
# light. Hover shows the current conditions (faint until the first report arrives). BarPanel
# keeps the icon itself up to date and shows it while the panel is open.
source "${CONFIG_DIR:-$HOME/.config/sketchybar}/colors.sh"
[[ -s ~/.cache/barpanel/weather ]] && have=1 || have=0
case $SENDER in
  mouse.entered) (( have )) && c=$FG || c="0x73${FG:4}" ;;
  mouse.exited)
    # stay visible while the weather panel is open (its bar item is highlighted)
    [[ $(sketchybar --query weather 2>/dev/null | /opt/homebrew/bin/jq -r .geometry.background.drawing) == on ]] && exit 0
    c=0x00000000 ;;
  *) exit 0 ;;
esac
sketchybar --set $NAME icon.color=$c label.drawing=off
