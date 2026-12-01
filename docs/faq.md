# FAQ

### How is this different from Try Omarchy or the Omarchy Mac Installer?
Those are Omarchy's own projects, and they run real Omarchy (Linux).
[Try Omarchy](https://github.com/omacom/try-omarchy) runs it in a virtual machine, and the
[Omarchy Mac Installer](https://github.com/omacom/omarchy-mac-installer) installs it next to macOS on
its own partition. omarchy-macos doesn't run Linux at all: it gives macOS itself Omarchy's look and
workflow, so you keep macOS, your apps and your files.

### Has it been tested on my Mac?
Probably not yet. It's used daily on a MacBook Air M1 (13-inch, 2020, 8 GB) on macOS 27 with its
built-in display, and the installer is tested from scratch on fresh macOS 15 and 26 Macs. Other
Apple silicon Macs should work, but macOS 14, external displays and notched screens are untested,
and some things may break. Please
[report what you find](https://github.com/prashantkoirala465/omarchy-macos/issues/new/choose).

### Do I have to turn off System Integrity Protection (SIP)?
No. Nothing in omarchy-macos needs SIP turned off or any other security setting lowered. Rift moves
windows through the Accessibility API, the bar and panels are ordinary apps, and everything installs
into your home folder. The one optional exception is the Chrome toolbar theming, which installs a
single root helper and a sudoers rule for exactly that command (see [install.md](install.md)).

### Why don't windows animate like they do in Hyprland?
On Linux, Hyprland is also the compositor: it knows about a window before its first frame and can
place it, fade it and scale it in. On macOS the system draws every window itself, and a window
manager like Rift only hears about a new window after it's already on screen, wherever the app put
it. Rift can then move it instantly or step it there frame by frame, and the step-by-step version
looks laggy because every frame waits for the app to redraw.

Hyprland-style motion on macOS needs code injected into the system's window server, which requires
SIP to be turned off. So windows snap into place instantly, which is also the snappiest option.
Terminals opened with <kbd>⌘↩</kbd> are the exception: Alacritty accepts a starting position, so
`term-new` opens them directly in the tile Rift is about to give them.

### Which Macs and macOS versions are supported?
Apple silicon Macs with **macOS 14 Sonoma or later**. It's developed and used daily on a MacBook
Air M1 with macOS 27; other models and versions are untested so far. Intel Macs aren't supported: the installer and the built apps assume Apple silicon and
Homebrew in `/opt/homebrew`.

### What does it change about macOS itself?
The installer asks before each of these:
- <kbd>⌘Space</kbd> opens OmaCast instead of Spotlight.
- The menu bar and Dock hide, since the top bar replaces the menu bar. The Dock shrinks to a sliver
  that never slides out, and its pinned apps are cleared (the launcher opens apps); its old layout
  is saved first.
- Windows open and resize without macOS's zoom animation, apps don't bounce in the Dock, macOS's own
  edge-drag tiling is turned off (Rift tiles), clicking the wallpaper no longer sweeps windows away,
  desktop icons and widgets are hidden, and the Quick Note hot corner is turned off.
- Mission Control is turned off, since Omarchy has none: its trackpad gestures (swipe up, and swipe
  down for App Exposé), its shortcuts (<kbd>⌃↑</kbd>, <kbd>⌃↓</kbd>) and the Launchpad pinch. The F3
  Mission Control key still works, for when you need it.
- Chrome's toolbar follows the theme (only if Chrome is installed; needs your password once).

While Rift runs, <kbd>⌘Tab</kbd> cycles workspaces instead of apps. `omarchy-macos uninstall` puts
all of it back. Your existing config files are backed up before anything replaces them.

### Which permissions does it need?
Only **Accessibility for Rift** is required (tiling and keybindings). OmaCast's Accessibility (for
pasting) is recommended, and Location (Wi-Fi network names) is optional. See the full table in
[install.md](install.md#permissions).

### Does it collect any data?
No telemetry. The only network calls are the install itself (Homebrew, GitHub), currency rates for
the launcher's converter, the speed test when you run one, and the weather every 15 minutes: Open-Meteo
for the forecast, and Omarchy's geo.omarchy.org to find your city unless you set one (like any
website, both see your IP address). The agents panel reads Claude Code's
usage from local files and never sends it anywhere. Clipboard history is stored locally, and copies
that password managers mark as secret are never recorded.

### Can I use a different terminal, editor or browser?
Yes, but the defaults assume Alacritty, Neovim/Zed and Chrome: app routing sends them to their
workspaces, and themes are generated for them. Change the app rules and keybindings in
`~/.config/rift/config.toml` (see [customizing.md](customizing.md)).

### Does it work with an external display?
Rift manages each display separately, and <kbd>⌥⇧Tab</kbd> moves the current workspace to the
other display. SketchyBar draws the bar on every display.

### How do I update or remove it?
`omarchy-macos update` pulls the latest version and rebuilds, keeping your configs.
`omarchy-macos uninstall` removes everything and restores the macOS defaults listed above. See
[uninstall.md](uninstall.md).

### Is this affiliated with Omarchy?
No. It's an independent, unofficial port of Omarchy's design to macOS, with credit to the original projects in
the [README](../README.md#acknowledgements) and [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md).
