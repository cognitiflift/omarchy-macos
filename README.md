<div align="center">

# omarchy-macos

**[Omarchy](https://omarchy.org)'s look and keyboard-driven workflow, rebuilt natively for macOS.**<br>
<sub>An unofficial, community port. Not affiliated with Omarchy or Basecamp.</sub>

Tiling workspaces · an Omarchy top bar with real panels · a Raycast-style launcher · 26 themes that recolor everything at once

[![CI](https://github.com/prashantkoirala465/omarchy-macos/actions/workflows/ci.yml/badge.svg)](https://github.com/prashantkoirala465/omarchy-macos/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/prashantkoirala465/omarchy-macos?sort=semver)](https://github.com/prashantkoirala465/omarchy-macos/releases)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-black?logo=apple)
![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-black)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

[Why](#why-i-made-this) · [Install](#install) · [Status](#status) · [Screenshots](#screenshots) · [What you get](#what-you-get) · [Make it yours](#make-it-yours) · [Keybindings](docs/keybindings.md) · [Themes](docs/themes.md) · [FAQ](docs/faq.md) · [Docs](docs/README.md)

<br>

<img src="docs/images/desktop.jpg" alt="The omarchy-macos desktop: a terminal with fastfetch, Neovim and btop tiled under the Omarchy top bar, in the Coolnight theme" width="100%">

</div>

## Why I made this

I've always loved Linux, and Arch Linux most of all. Then [Omarchy](https://omarchy.org) came along:
DHH's "beautiful, modern & opinionated" setup built on Arch and the
[Hyprland](https://hypr.land) tiling window manager. I fell for all of it: the tiling, the themes
that recolor everything at once, the top bar, the way the whole desktop is driven from the
keyboard. It's opinionated, and that's part of what makes it so beautiful.

I also love my Mac. Apple silicon is fast and silent, and macOS feels smooth in a way that's hard to
give up: the trackpad, the displays, the sound, the battery. What macOS isn't good at is letting
you make it your own: you get a wallpaper, an accent color and a few icon styles, but how windows
are arranged, what the menu bar shows and how the desktop looks are Apple's call.

So I tried running Omarchy natively on my MacBook Air M1, using the new
[Omarchy Mac Installer](https://github.com/omacom/omarchy-mac-installer), which is built on
[Asahi Linux](https://asahilinux.org). It's an amazing piece of work, and it's improving fast, but it wasn't
ready to be my daily computer. Sound and the display gave me trouble. Some hardware isn't supported
yet: Asahi's own [feature list](https://asahilinux.org/docs/platform/feature-support/m1/) for the M1
MacBook Air still lists external displays over USB-C as work in progress, and Touch ID as
not being worked on yet. And the trackpad never felt as smooth as it does on macOS.

That made me ask a different question: instead of bringing Linux to the Mac, how far could I bring
the Mac toward Omarchy? How close could macOS get to the Omarchy experience, without giving up what
makes it a Mac, and without turning off its security? omarchy-macos is my answer, and an attempt to
push past what default macOS lets you do: tiling windows on named workspaces, Omarchy's top bar and
panels, its launcher, prompt, shell and editor setup, and its themes, all switching together. The
bar, panels and launcher are native SwiftUI apps, not web views, and nothing needs System Integrity
Protection turned off.

None of this would exist without the people who built the real thing. Every bit of the design comes
from DHH, the Omarchy contributors and Basecamp, and it runs on tools made by others: Rift,
SketchyBar, JankyBorders, oma-cast, Alacritty and many more. They deserve the credit; see
[Acknowledgements](#acknowledgements). I've just put the pieces together for macOS.

> [!NOTE]
> The defaults are **opinionated**: a terminal on `T`, a browser on `B`, an editor on `P`, and so
> on. Everything is plain config you can change: see [Customizing](docs/customizing.md).

Looking for real Omarchy on a Mac? Omarchy's own [Try Omarchy](https://github.com/omacom/try-omarchy)
runs it in a virtual machine, and the [Omarchy Mac Installer](https://github.com/omacom/omarchy-mac-installer)
installs it next to macOS. omarchy-macos is different: it changes macOS itself, so you keep macOS,
your apps and your files, with no VM and no repartitioning.

## Status

> [!WARNING]
> **This is a young project, used daily on one machine:** a **MacBook Air M1 (13-inch, 2020,
> 8 GB)** on **macOS 27**, with its built-in display. The installer is also tested from scratch on
> fresh **macOS 15 and 26** Macs (GitHub's, without a person at the keyboard). macOS 14 is supported
> but untested, and **some things may break** on setups no one has tried yet: external and multiple
> displays, other screen sizes, notched MacBook Pros, or Macs with a lot of existing customization.
>
> The installer backs up every file it replaces, and `omarchy-macos uninstall` removes everything
> and restores macOS's defaults. If something breaks on your Mac, please
> [open an issue](https://github.com/prashantkoirala465/omarchy-macos/issues/new/choose) with your
> Mac model and macOS version: that's how support for more setups gets built.

## Install

You need a Mac with **Apple silicon** and **macOS 14 Sonoma or later**. One command does everything:

```sh
git clone https://github.com/prashantkoirala465/omarchy-macos.git ~/.local/share/omarchy-macos
~/.local/share/omarchy-macos/install.sh
```

It installs Homebrew (if needed) and the packages, builds the native apps, installs the configs and
themes, and starts everything at login. It also sets macOS up like Omarchy: the menu bar and Dock
are hidden, <kbd>⌘Space</kbd> opens the launcher, windows open and resize without animations, and
macOS's own window tiling, desktop icons, Mission Control and the Launchpad gesture are turned off. Then it walks you through the one-time
macOS permissions. It asks before each macOS change (just press Enter to accept, or use `--yes`), and
`omarchy-macos uninstall` puts all of it back. It takes
about 5–10 minutes, mostly downloads and compiling. It's safe to run again any time: it repairs
anything that's missing and backs up any file it would replace.

<details>
<summary>Options</summary>

```sh
./install.sh --theme catppuccin    # start with another theme (see docs/themes.md)
./install.sh --with-apps           # also install Google Chrome and Zed
./install.sh --no-wallpapers       # skip the ~70 MB of theme wallpapers
./install.sh --yes                 # don't ask questions; take the defaults
```

</details>

**After installing,** grant **Accessibility** to Rift when macOS asks (tiling and keybindings need
it). The [install guide](docs/install.md) covers every prompt.

| Command | Does |
|---|---|
| `omarchy-macos update` | pull the latest version and rebuild (your configs are kept) |
| `omarchy-macos doctor` | check every part is installed and running |
| `omarchy-macos restart` | restart the window manager, bar, panels, borders and launcher |
| `omarchy-macos uninstall` | remove it, restoring the menu bar and Spotlight |

## Screenshots

### The top bar and its panels

Every icon in the bar opens a native panel drawn with Omarchy's own sizes and colors.

<table>
  <tr>
    <td width="50%"><img src="docs/images/panels/network.png" alt="Wi-Fi panel"><br><sub><b>Wi-Fi</b>: networks, join with a password, forget, live speed and ping, DNS switcher, share as a QR code</sub></td>
    <td width="50%"><img src="docs/images/panels/clock.png" alt="Calendar panel"><br><sub><b>Calendar</b> with week numbers; arrow keys and scroll step through months</sub></td>
  </tr>
  <tr>
    <td><img src="docs/images/panels/audio.png" alt="Audio panel"><br><sub><b>Audio</b>: output and input devices and volume</sub></td>
    <td><img src="docs/images/panels/power.png" alt="Power panel"><br><sub><b>Power</b>: battery health, time left, power profile</sub></td>
  </tr>
  <tr>
    <td><img src="docs/images/panels/bluetooth.png" alt="Bluetooth panel"><br><sub><b>Bluetooth</b>: paired devices, connect in one click</sub></td>
    <td><img src="docs/images/panels/display.png" alt="Display panel"><br><sub><b>Display</b>: brightness, resolution, night light</sub></td>
  </tr>
  <tr>
    <td><img src="docs/images/panels/agents.png" alt="Agents panel"><br><sub><b>Agents</b>: Claude Code usage today and this week</sub></td>
    <td><img src="docs/images/panels/themes.png" alt="Theme picker"><br><sub><b>Theme picker</b>: every theme, previewed</sub></td>
  </tr>
  <tr>
    <td><img src="docs/images/panels/weather.png" alt="Weather panel"><br><sub><b>Weather</b>: now and the next three days; click the city to change it</sub></td>
    <td></td>
  </tr>
</table>

### OmaCast, the launcher (<kbd>⌘Space</kbd>)

<table>
  <tr>
    <td width="50%"><img src="docs/images/launcher/root.png" alt="OmaCast"><br><sub>Apps and commands, ranked by how often you use them</sub></td>
    <td width="50%"><img src="docs/images/launcher/calc.png" alt="OmaCast calculator"><br><sub>Calculator: math, percentages, units, dates and currencies</sub></td>
  </tr>
  <tr>
    <td><img src="docs/images/launcher/emoji.png" alt="OmaCast emoji picker"><br><sub>Emoji picker</sub></td>
    <td><img src="docs/images/launcher/themes.png" alt="OmaCast theme switcher"><br><sub>Theme switcher with a live preview</sub></td>
  </tr>
</table>

### Themes

`theme set <name>` recolors the terminal, bar, panels, launcher, borders, btop, Neovim, Zed, the
wallpaper and macOS's light/dark mode at once. A few of the 26:

<table>
  <tr>
    <td><img src="docs/images/themes/tokyo-night.jpg" alt="Tokyo Night"><br><sub>Tokyo Night</sub></td>
    <td><img src="docs/images/themes/catppuccin-latte.jpg" alt="Catppuccin Latte"><br><sub>Catppuccin Latte</sub></td>
    <td><img src="docs/images/themes/gruvbox.jpg" alt="Gruvbox"><br><sub>Gruvbox</sub></td>
  </tr>
  <tr>
    <td><img src="docs/images/themes/rose-pine.jpg" alt="Rosé Pine"><br><sub>Rosé Pine</sub></td>
    <td><img src="docs/images/themes/everforest.jpg" alt="Everforest"><br><sub>Everforest</sub></td>
    <td><img src="docs/images/themes/ristretto.jpg" alt="Ristretto"><br><sub>Ristretto</sub></td>
  </tr>
</table>

**[See all 26 themes →](docs/themes.md#gallery)**

## What you get

| | Omarchy (Linux) | omarchy-macos |
|---|---|---|
| **Tiling** | Hyprland | [Rift](https://github.com/acsandmann/rift): 16 named workspaces, dwindle-style tiles, 4-finger swipes |
| **Top bar** | Omarchy shell | [SketchyBar](https://github.com/FelixKratz/SketchyBar) + **BarPanel**, a native SwiftUI app that draws Omarchy's panels |
| **Launcher** | Walker / oma-cast | **OmaCast**: a native port of [oma-cast](https://github.com/typecraft-dev/oma-cast) on <kbd>⌘Space</kbd> |
| **Themes** | `omarchy-theme-set` | `theme set <name>`: 26 themes (Omarchy's 24 + 2), applied to everything live |
| **Window borders** | Hyprland borders | [JankyBorders](https://github.com/FelixKratz/JankyBorders), patched for current macOS, colored per theme |
| **Terminal** | Alacritty + Starship | Alacritty, JetBrains Mono Nerd Font, Omarchy's Starship prompt, themed |
| **Shell** | Omarchy's bash | Omarchy's shell ported to zsh: history, completion menu, fzf, zoxide, aliases |
| **Editor** | omarchy-nvim | Omarchy's LazyVim setup, switching themes live |

### Workspaces and tiling
- **16 workspaces:** `1`–`9` plus `B` (browser), `E` (media), `M` (messages), `N` (notes),
  `P` (programming), `T` (terminal), `V` (visual). Switch with <kbd>⌥</kbd>+key, cycle with
  <kbd>⌘Tab</kbd>.
- **Apps open on their workspace** and take you there. When a workspace's last window closes, you
  go back to where you were. Empty workspaces are skipped, as in Omarchy.
- **New terminals open straight into their tile** instead of appearing in the middle first.
- **Fullscreen stays inside the workspace** (<kbd>⌥⇧F</kbd>). The bar hides and swipes still work.

### The top bar
Workspaces on the left, the clock in the middle, status icons on the right, and a tray drawer
(hover <kbd>‹</kbd>) for the rest. Click the Omarchy logo to open OmaCast. As in Omarchy, the night
light and the weather sit either side of the clock, hidden until you hover their spot.

### OmaCast
- **Apps and commands:** fuzzy search, ranked by use
- **Calculator:** math, percentages, units and dates. **Currency:** type `25$` for your local currency at today's rate
- **Clipboard history:** text, links, colors, files and images, with pinning. Copies that password
  managers mark as secret are never recorded
- **Emoji** and **color** pickers, a floating **notes** window saved as Markdown, and the **theme switcher**

## Essential keys

| Keys | Action |
|---|---|
| <kbd>⌘Space</kbd> | OmaCast launcher |
| <kbd>⌘↩</kbd> / <kbd>⌘⇧↩</kbd> | new terminal / new browser window |
| <kbd>⌥1</kbd>…<kbd>⌥9</kbd>, <kbd>⌥B</kbd> <kbd>⌥T</kbd> <kbd>⌥P</kbd> … | go to a workspace (<kbd>⌥⇧</kbd> + key moves the window there) |
| <kbd>⌘Tab</kbd> | next workspace with windows |
| <kbd>⌥H</kbd> <kbd>⌥J</kbd> <kbd>⌥K</kbd> <kbd>⌥L</kbd> | move focus (<kbd>⌥⇧</kbd> moves the window) |
| <kbd>⌥⇧F</kbd> · <kbd>⌥⇧Space</kbd> · <kbd>⌥⇧Q</kbd> | fullscreen · float · close |

All of them: [docs/keybindings.md](docs/keybindings.md).

## Make it yours

This is my setup, and it's meant to become yours. Everything is plain text you can change, and
`omarchy-macos update` never overwrites your configs.

**By hand.** Each part has one file:

| To change | Edit |
|---|---|
| keybindings, workspaces, which app opens where, gaps | `~/.config/rift/config.toml` |
| the top bar | `~/.config/sketchybar/sketchybarrc` |
| terminal font and size | `~/.config/alacritty/alacritty.toml` |
| prompt | `~/.config/starship.toml` |
| shell aliases and functions | `~/.zshrc` (after the omarchy-macos lines) |
| Neovim | `~/.config/nvim` (LazyVim: add plugins in `lua/plugins/`) |
| themes | `~/.config/themes/<name>/` (see [making a theme](docs/themes.md#making-a-theme)) |

**With an AI agent.** The installer gives coding agents ([Claude Code](https://claude.com/claude-code),
Codex, Gemini CLI, pi) Omarchy's own skills, plus one that explains how this Mac version differs.
So you can just ask, in plain words:

```text
Make me a theme inspired by a rainy Tokyo night, with photo wallpapers.
Put Figma on the V workspace and open it with right ⌘ F.
Add a bar item that shows how much disk space is free.
Add a launcher command that empties the Trash.
```

The agent follows Omarchy's design rules, makes the change, rebuilds what needs rebuilding and
checks the result. More examples and tips: [Customizing](docs/customizing.md#with-an-ai-agent) and
[AI agent skills](docs/agents.md).

## Documentation

| | |
|---|---|
| [Install guide](docs/install.md) | requirements, every step and permission, a new-Mac walkthrough |
| [Keybindings](docs/keybindings.md) | all shortcuts and bar clicks |
| [Components](docs/components.md) | how the parts fit together, where everything lives |
| [Themes](docs/themes.md) | the gallery, using, adding and making themes |
| [OmaCast](docs/omacast.md) | launcher features and keys |
| [Customizing](docs/customizing.md) | by hand or with an AI agent: workspaces, keys, bar, shell, apps |
| [FAQ](docs/faq.md) | SIP, animations, macOS versions, Intel Macs, privacy |
| [AI agent skills](docs/agents.md) | Omarchy's skills for Claude Code and other agents, mapped to macOS |
| [Troubleshooting](docs/troubleshooting.md) | fixes for common problems |
| [Uninstall](docs/uninstall.md) | removing everything cleanly |

## Contributing

Bug reports, fixes, themes and docs are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for the
development setup, and [SECURITY.md](SECURITY.md) for reporting vulnerabilities.

## Acknowledgements

**omarchy-macos would not have been possible without these projects and the people behind them.**
It's mostly a careful assembly of their work for macOS, so all the credit for the hard parts goes
to them:

- **[Omarchy](https://github.com/basecamp/omarchy)** by DHH and its contributors: the whole design
  this project follows, the themes, wallpapers, prompt, shell, Neovim setup and logo font. If you
  like what you see here, it's Omarchy you like.
- **[Rift](https://github.com/acsandmann/rift)** by acsandmann (building on
  [Glide](https://github.com/tmandry/glide) by tmandry): the tiling window manager that makes the
  workspaces and keyboard workflow possible on macOS.
- **[SketchyBar](https://github.com/FelixKratz/SketchyBar)** and
  **[JankyBorders](https://github.com/FelixKratz/JankyBorders)** by Felix Kratz: the top bar and the
  window borders.
- **[oma-cast](https://github.com/typecraft-dev/oma-cast)** by typecraft: the launcher engine inside
  OmaCast.
- **[omarchy-plugin-media](https://github.com/sumdahl/omarchy-plugin-media)** by sumdahl: the Now
  Playing design.
- **[media-control](https://github.com/ungive/media-control)** by Jonas van den Berg: system-wide Now
  Playing on modern macOS.
- **[Alacritty](https://github.com/alacritty/alacritty)**, **[Starship](https://github.com/starship/starship)**,
  **[Neovim](https://github.com/neovim/neovim)** with **[LazyVim](https://github.com/LazyVim/LazyVim)**,
  **[btop](https://github.com/aristocratos/btop)**, **[fzf](https://github.com/junegunn/fzf)**,
  **[zoxide](https://github.com/ajeetdsouza/zoxide)**, **[eza](https://github.com/eza-community/eza)**,
  **[bat](https://github.com/sharkdp/bat)**, **[fd](https://github.com/sharkdp/fd)**,
  **[mise](https://github.com/jdx/mise)**, **[lazygit](https://github.com/jesseduffield/lazygit)**,
  **[fastfetch](https://github.com/fastfetch-cli/fastfetch)**, the **[zsh-users](https://github.com/zsh-users)**
  plugins, **[JetBrains Mono](https://github.com/JetBrains/JetBrainsMono)** and
  **[Nerd Fonts](https://github.com/ryanoasis/nerd-fonts)**, and **[Homebrew](https://brew.sh)**,
  which installs it all.

Every project, what's used from it and its license: [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## License

[MIT](LICENSE) © 2026 Prashant Koirala
