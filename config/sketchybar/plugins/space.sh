#!/bin/zsh
# Click a workspace to switch; click the active one to cycle its layout.
# Scroll over workspaces to step through them.
if [[ $1 == click ]]; then
  : >| /tmp/omarchy-space-click   # tells BarPanel this click was delivered (see SpaceClicks)
  i=$2
  active=$(rift-cli query workspaces | jq -r '.[] | select(.is_active) | "\(.index) \(.layout_mode)"')
  if [[ ${active%% *} == $i ]]; then
    case ${active#* } in
      traditional|bsp|stack|master_stack) next=scrolling ;;
      scrolling) next=floating ;;
      *) next=traditional ;;
    esac
    rift-cli execute workspace set-layout $next >/dev/null
    sketchybar --trigger rift_update
  else
    rift-cli execute workspace switch $i >/dev/null
    # Clicking the bar activates it (macOS), which can steal the focus Rift just gave to the
    # new workspace's window when another app was frontmost: that was the second click.
    # Give that window the focus again once the click has settled.
    sleep 0.1
    win=$(rift-cli query workspaces | jq -c --argjson i "$i" \
      '[.[] | select(.index == $i) | .windows[]?] | (map(select(.is_focused))[0] // .[0]) | .id // empty')
    [[ -n $win ]] && rift-cli execute window focus --window-id "$win" >/dev/null
  fi
elif [[ $SENDER == mouse.scrolled ]]; then
  (( SCROLL_DELTA > 0 )) && rift-cli execute workspace prev >/dev/null || rift-cli execute workspace next >/dev/null
fi
