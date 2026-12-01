# Install guide

## Requirements

- A Mac with **Apple silicon** (M1 or later). Intel Macs aren't supported: Homebrew paths and the
  native builds assume `/opt/homebrew`.
- **macOS 14 Sonoma or later.** Used daily on a MacBook Air M1 (13-inch, 2020) with macOS 27, and installs
  are tested on fresh macOS 15 and 26; macOS 14 and other setups are untested, so some things may break (see the [README](../README.md#status)).
- About **1.5 GB** free (Homebrew packages, Command Line Tools, ~70 MB of wallpapers).
- An admin account (Homebrew asks for your password once).

## New Mac, start to finish

1. **Open Terminal** (⌘Space, type "Terminal").
2. **Get the repo.** While the repository is private, sign in to GitHub first:
   ```sh
   xcode-select --install                      # Command Line Tools: git + compilers (skip if installed)
   brew install gh && gh auth login            # or use an SSH key / personal access token
   gh repo clone prashantkoirala465/omarchy-macos ~/.local/share/omarchy-macos
   ```
   Once it's public, a plain clone works:
   ```sh
   git clone https://github.com/prashantkoirala465/omarchy-macos.git ~/.local/share/omarchy-macos
   ```
3. **Run the installer:**
   ```sh
   ~/.local/share/omarchy-macos/install.sh
   ```
4. **Answer the questions** (the defaults are recommended):
   - *Hand ⌘Space to OmaCast?* Turns off Spotlight's ⌘Space shortcut so the launcher can have it.
   - *Auto-hide the menu bar and Dock?* The top bar replaces the menu bar, and Spaces stop
     rearranging themselves, which tiling depends on. The Dock never slides out, and is emptied
     of pinned apps and shrunk to a sliver, because Mission Control always shows it. The old layout
     is saved to `~/.local/state/omarchy-macos/dock-backup.plist`.
   - *Make windows snappy and keep macOS's own tiling and desktop out of the way?* No zoom animation
     when windows open or resize, no Dock bounce, macOS's edge-drag tiling off (it would fight Rift),
     clicking the wallpaper no longer sweeps windows aside, desktop icons and widgets hidden, and the
     Quick Note hot corner off (only if you haven't set your own).
   - *Turn off Mission Control and Launchpad?* Omarchy has neither. Swipe up, swipe down, the
     Launchpad pinch, <kbd>⌃↑</kbd> and <kbd>⌃↓</kbd> stop doing anything (the F3 key still works);
     your old gesture settings are saved, and uninstall restores them and the shortcuts. Fully applies after logging out and back in.
   - *Recolor Chrome too?* Only asked if Chrome is installed. Needs your password once.
5. **Grant permissions** when macOS asks (see below), then **log out and back in** once so every
   service starts cleanly.

## What the installer does

`install.sh` clones or uses the repo at `~/.local/share/omarchy-macos`, then runs
`omarchy-macos install`, which works through these steps in order:

| Step | What happens |
|---|---|
| Preflight | checks the Mac, installs Command Line Tools and Homebrew if missing |
| Packages | `brew bundle` ([Brewfile](../Brewfile)): Rift, SketchyBar, Starship, media-control, Python, jq, btop, JetBrains Mono Nerd Font. Downloads the official Alacritty release (Homebrew's cask is disabled) and the Omarchy logo font |
| Build | clones JankyBorders, applies [its patches](../patches/), builds it. Compiles **BarPanel** and **OmaCast** into `~/Applications` |
| Commands | `theme`, `omarchy-macos`, `omarchy-dns`, the workspace helpers and `agent-usage` go to `~/.local/bin` (added to `PATH`) |
| Themes | 26 themes go to `~/.config/themes`; the wallpapers are downloaded from [omarchy-themes-backgrounds](https://github.com/omacom/omarchy-themes-backgrounds) |
| Configs | Rift, SketchyBar, Alacritty and Starship configs go to `~/.config`; the Starship prompt is enabled in `~/.zshrc`. **Existing files are backed up** to `~/.local/state/omarchy-macos/backups/<date>/` first |
| Services | LaunchAgents for BarPanel, OmaCast and borders; `brew services` for SketchyBar; `rift service` for Rift. All start at login |
| macOS | the questions above |
| Theme | applies your theme (default `tokyo-night`) |

Everything goes into your home folder. The only exception is the optional Chrome helper, which
installs `/usr/local/libexec/theme-chrome-policy` and a sudoers rule that allows exactly that one
command.

## Permissions

macOS asks the first time each part needs something. You can also grant them up front in
**System Settings → Privacy & Security**:

| Permission | For | Needed? |
|---|---|---|
| Accessibility | **Rift** (moving windows, keybinds) | **required** |
| Accessibility | **OmaCast** (pasting from clipboard history and emoji) | recommended |
| Bluetooth | **BarPanel** (the bar's Bluetooth icon and panel); asked the first time it starts | recommended |
| Location | **BarPanel** (Wi-Fi network names) | optional |
| Automation | **BarPanel** → System Events (dark mode, restart/shut down), Music/Spotify | asked when used |
| Screen Recording | **SketchyBar** (only to mirror other apps' menu-bar icons in the tray) | optional |

**Alacritty** isn't notarized. The first time you open it, macOS blocks it: go to **System Settings
→ Privacy & Security** and click **Open Anyway** (one time only).

## Updating

```sh
omarchy-macos update             # pull, rebuild apps, update commands + themes; keeps your configs
omarchy-macos update --configs   # also reset configs to the repo's (yours are backed up first)
```

## Checking an install

```sh
omarchy-macos doctor
```

It lists every part and what to do about anything missing. See also
[troubleshooting.md](troubleshooting.md).
