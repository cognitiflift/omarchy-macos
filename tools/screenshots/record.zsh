#!/bin/zsh
# record.zsh [out.mp4] — a ~30-second video of the demo desktop: themes, the bar's panels and the
# launcher, for social posts.
# Stages the same desktop as capture.zsh (demo terminals on workspace 3, BarPanel's demo mode), then
# records the screen while `theme set` steps through contrasting themes. Your theme and workspace
# are restored at the end, even if it's interrupted.
#
# Needs Screen Recording for the terminal you run it from and your hands off the Mac for about
# a minute. Turn on Do Not Disturb and pause any media first, and watch the video before posting.
setopt no_nomatch
zmodload zsh/datetime
CAP=${0:A:h}
OUT=${1:-$PWD/omarchy-macos.mp4}
TMP=$(mktemp -d)
A=/Applications/Alacritty.app/Contents/MacOS/alacritty
REPO=${CAP:h:h}
WS=2   # workspace "3"
# Dark themes, the bar's panels and the launcher, then one light theme last (a dark/light flip
# makes macOS redraw every app for ~10 seconds). The agents panel and OmaCast's app list are left
# out: they show your own usage and apps.
FIRST=(tokyo-night gruvbox kanagawa everforest)
PANELS=(clock weather audio network power themes)
LAST=(ristretto nord catppuccin-latte)
HOLD=2.0
log() { print -r -- "[$(date +%T)] $*"; }
wid() { rift-cli query windows | python3 -c "import json,sys;print(next((str(w['id']['idx']) for w in json.load(sys.stdin) if w['title']=='$1'),''))"; }

start_theme=$(theme current)
start_ws=$(rift-cli query workspaces | python3 -c "import json,sys;print([w['index'] for w in json.load(sys.stdin) if w['is_active']][0])")

restore() {
  log "restoring theme $start_theme"
    barpanel close 2>/dev/null; omacast hide 2>/dev/null
  pkill -f 'alacritty -T omx-demo' 2>/dev/null
  barpanel demo off >/dev/null
  [[ $(theme current) != $start_theme ]] && theme set $start_theme >/dev/null 2>&1
  rift-cli execute workspace switch $start_ws >/dev/null
  rm -rf $TMP
}
trap restore EXIT INT TERM

barpanel demo on >/dev/null
theme set coolnight >/dev/null 2>&1
rift-cli execute workspace switch $WS >/dev/null; sleep 0.5

open_term() {   # title, command…
  local t=$1; shift
  local extra=(); [[ -n $BTOP_FONT ]] && extra=(-o 'font.size=12')
  (cd ~ && $A -T $t -o 'window.dimensions={columns=100,lines=30}' $extra -e zsh -lic "$*" >/dev/null 2>&1 &!)
  local id=""; for i in {1..40}; do id=$(wid $t); [[ -n $id ]] && break; sleep 0.15; done
  [[ -n $id ]] && rift-cli execute workspace move-window $WS $id >/dev/null
  rift-cli execute workspace switch $WS >/dev/null
  sleep 0.6
}
FF="fastfetch -s OS:Host:Kernel:Uptime:Packages:Shell:Terminal:CPU:GPU:Memory:Break:Colors"
open_term omx-demo-ff "sleep 2.5; clear; $FF; exec zsh -i"
open_term omx-demo-nvim "cd $REPO && nvim src/barpanel/Sources/Osd.swift"
BTOP_FONT=1 open_term omx-demo-btop "btop"
sleep 4   # Neovim plugins, btop's first samples
# park the pointer in a corner so it isn't in the shot
osascript -l JavaScript -e 'ObjC.import("CoreGraphics"); $.CGWarpMouseCursorPosition({x: 4000, y: 4000})' >/dev/null 2>&1

log "recording"
screencapture -v -x -V 45 $TMP/raw.mov &   # can't be stopped early; trimmed below
rec=$!
t0=$EPOCHREALTIME
sleep 2
for t in $FIRST; do theme set $t >/dev/null 2>&1; sleep $HOLD; done
for p in $PANELS; do ~/.local/bin/bp toggle $p; sleep 1.8; done
~/.local/bin/bp close; sleep 0.3
omacast show; sleep 0.2; omacast query '2^10 + 15%'; sleep 2.2
omacast hide; sleep 0.4
for t in $LAST; do theme set $t >/dev/null 2>&1; sleep $HOLD; done
len=$(( EPOCHREALTIME - t0 ))
wait $rec
log "converting (${len%.*}s)"
avconvert --source $TMP/raw.mov --output $OUT --preset Preset1920x1080 --duration ${len} --replace >/dev/null 2>&1 \
  || cp $TMP/raw.mov ${OUT:r}.mov
log "saved ${OUT}"
