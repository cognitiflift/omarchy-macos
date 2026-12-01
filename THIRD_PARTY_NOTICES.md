# Third-party notices

omarchy-macos stands on the work of many open-source projects. It would not exist without them.
This file lists everything it includes, adapts or installs, with each project's license.

omarchy-macos is an independent, unofficial project. It isn't affiliated with or endorsed by
Omarchy, Basecamp or 37signals, or by any of the projects below.

## Included or adapted in this repository

These files carry their original license, which travels with them. The copyright notices are kept
in the linked license files.

| Project | What omarchy-macos uses | License | Notice |
|---|---|---|---|
| [Omarchy](https://github.com/basecamp/omarchy) © David Heinemeier Hansson | the design of everything: bar, panels, layout, keybindings and workflow. Theme palettes (`themes/*/colors.toml`, `hyprland.lua`, `btop.theme`, `chromium.theme`, `neovim.lua`, `preview.png`). The Starship prompt (`config/starship.toml`), the shell (`config/omarchy-macos/shell.zsh`, a zsh port of `default/bash`), git defaults (`config/git/config`), and the theme templates for Neovim and Claude Code (`share/theme/templates/`) | MIT | [themes/LICENSE-omarchy](themes/LICENSE-omarchy) |
| [omarchy-nvim](https://github.com/omacom/omarchy-pkgs/tree/master/pkgbuilds/omarchy-nvim) (omacom/omarchy-pkgs) | Omarchy's Neovim files in `share/nvim/` | MIT | [themes/LICENSE-omarchy](themes/LICENSE-omarchy) |
| [oma-cast](https://github.com/typecraft-dev/oma-cast) © typecraft and contributors | the launcher engine (`src/omacast/Resources/js`) and emoji data; OmaCast's design | MIT | [src/omacast/Resources/LICENSE-omacast](src/omacast/Resources/LICENSE-omacast) |
| [omarchy-plugin-media](https://github.com/sumdahl/omarchy-plugin-media) © sumdahl | the design of the Now Playing panel (rebuilt in Swift; no code copied) | MIT | — |
| [JankyBorders](https://github.com/FelixKratz/JankyBorders) © Felix Kratz | `patches/jankyborders-*.patch`: two fixes applied when JankyBorders is built from source at install | GPL-3.0 | the patches are GPL-3.0, like the code they modify |

## Downloaded at install (not stored here)

| Project | Used for | License |
|---|---|---|
| [omarchy-themes-backgrounds](https://github.com/omacom/omarchy-themes-backgrounds) | theme wallpapers | MIT ([notice](themes/LICENSE-omarchy-backgrounds)) |
| [Omarchy](https://github.com/basecamp/omarchy) agent skills, templates and stock themes | sparse-checked-out into `~/.local/share/omarchy` for the AI agent skills | MIT |
| [Omarchy](https://github.com/basecamp/omarchy) logo font | the Omarchy logo in the bar | MIT |
| [LazyVim starter](https://github.com/LazyVim/starter) | the base of the Neovim config, pinned to the commit Omarchy uses | Apache-2.0 |
| [JankyBorders](https://github.com/FelixKratz/JankyBorders) | window borders, built from source with the patches above; not redistributed | GPL-3.0 |

## Installed with Homebrew

The installer installs these from their own sources. None of them is redistributed here.

| Project | Role | License |
|---|---|---|
| [Rift](https://github.com/acsandmann/rift) by acsandmann (with code from [Glide](https://github.com/tmandry/glide) by tmandry) | the tiling window manager | Apache-2.0 |
| [SketchyBar](https://github.com/FelixKratz/SketchyBar) by Felix Kratz | the top bar | GPL-3.0 |
| [media-control](https://github.com/ungive/media-control) by Jonas van den Berg | system-wide Now Playing | BSD-3-Clause |
| [Alacritty](https://github.com/alacritty/alacritty) | the terminal | Apache-2.0 |
| [Starship](https://github.com/starship/starship) | the prompt | ISC |
| [Neovim](https://github.com/neovim/neovim), [LazyVim](https://github.com/LazyVim/LazyVim), [lazy.nvim](https://github.com/folke/lazy.nvim), [aether.nvim](https://github.com/omacom/aether.nvim), [tree-sitter](https://github.com/tree-sitter/tree-sitter) | the editor | Apache-2.0 / Vim, Apache-2.0, Apache-2.0, MIT, MIT |
| [btop](https://github.com/aristocratos/btop) | system monitor | Apache-2.0 |
| [fzf](https://github.com/junegunn/fzf), [fd](https://github.com/sharkdp/fd), [zoxide](https://github.com/ajeetdsouza/zoxide), [eza](https://github.com/eza-community/eza), [bat](https://github.com/sharkdp/bat) | the shell's search, jumping, listing and paging | MIT, MIT/Apache-2.0, MIT, EUPL-1.2, MIT/Apache-2.0 |
| [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions), [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting), [zsh-history-substring-search](https://github.com/zsh-users/zsh-history-substring-search) | the shell's suggestions, colors and history search | MIT, BSD-3-Clause, BSD-3-Clause |
| [mise](https://github.com/jdx/mise), [lazygit](https://github.com/jesseduffield/lazygit), [fastfetch](https://github.com/fastfetch-cli/fastfetch), [jq](https://github.com/jqlang/jq) | tools Omarchy ships | MIT |
| [JetBrains Mono](https://github.com/JetBrains/JetBrainsMono) patched by [Nerd Fonts](https://github.com/ryanoasis/nerd-fonts) | the font and icons | OFL-1.1 (font), MIT (patcher) |
| [Homebrew](https://github.com/Homebrew/brew) | installs everything | BSD-2-Clause |

Optional, with `--with-apps`: [Google Chrome](https://www.google.com/chrome/) and
[Zed](https://github.com/zed-industries/zed).

## Services used at runtime

Free public APIs, called only when the feature is used: exchange rates from
[open.er-api.com](https://www.exchangerate-api.com/docs/free) (the launcher's currency converter),
speed tests against [Cloudflare](https://speed.cloudflare.com), and weather from
[Open-Meteo](https://open-meteo.com), with the city from Omarchy's [geo.omarchy.org](https://geo.omarchy.org)
when you haven't set one. The weather panel's design, icons and wording are Omarchy's
(`shell/plugins/panels/weather`, MIT).
