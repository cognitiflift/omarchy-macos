# Customizing

Everything here is my setup. Make it yours. `omarchy-macos update` never overwrites your configs
unless you pass `--configs`, and even then it backs them up first.

There are two ways to change things: [ask an AI agent](#with-an-ai-agent), or edit the files
yourself (the rest of this page).

## With an AI agent

The installer links Omarchy's agent skills, and an `omarchy-macos` skill that maps them to macOS,
into the skills folders of [Claude Code](https://claude.com/claude-code), Codex, Gemini CLI and pi
(see [AI agent skills](agents.md)). Install one of those agents, open a terminal (<kbd>⌘↩</kbd>), start
it, and describe what you want. The skills tell it where every file is, which commands to run, and
Omarchy's rules for how things should look.

Things to try:

| You want | Ask |
|---|---|
| a new theme | "Make me a theme inspired by a rainy Tokyo night, with photo wallpapers." |
| a tweak to a theme | "Make the current theme's accent a warmer orange." |
| an app on its own workspace | "Put Figma on the V workspace and open it with right ⌘ F." |
| a different key | "Move the launcher from ⌘ Space to ⌥ Space." |
| a bar item | "Add a bar item that shows how much disk space is free." |
| a panel | "Make a bar panel that lists my Homebrew packages that have updates." |
| a launcher command | "Add a launcher command that empties the Trash." |
| a shell shortcut | "Add an alias `gs` for `git status` to my shell." |
| a fix | "The Wi-Fi icon in the bar disappeared. Find out why and fix it." |

Tips:

- **Be specific about what you see.** "The battery item is too far right" works better than "fix the bar".
- **Let it look.** The skills tell the agent to take a screenshot and check its work, and to try a light and
  a dark theme for anything visual. Expect it to switch themes for a moment.
- **Review before you approve.** Agents ask before running commands; read what they're about to do,
  especially anything with `sudo`.
- **Keep what you like.** Config changes (in `~/.config`) survive updates. Changes to the bar panels or
  the launcher are edits to this repo's source; fork it and commit them there, because
  `omarchy-macos update` stops rather than overwrite local source changes.
- **Share it.** Made a theme or a fix others would like? See [CONTRIBUTING.md](../CONTRIBUTING.md).

## By hand

## Workspaces and app routing
`~/.config/rift/config.toml`

- **Send an app to a workspace:** add a line to `app_rules`. Find an app's id with
  `osascript -e 'id of app "Figma"'`.
  ```toml
  { app_id = "com.figma.Desktop", workspace = "V", focus = true },
  ```
  `focus = true` switches to the workspace when the app opens. Use `floating = true` for apps that
  shouldn't tile.
- **Which display a workspace lives on:** `workspace_rules`. `"builtin"` is the laptop screen;
  `"right"` / `"left"` is an external display. If your monitor sits on the left, swap `right` for
  `left`.
- **Gaps:** `[settings.layout.gaps]`. The outer top gap is 38 (28 for the bar + 10).
- **Shortcuts:** `[keys]`. Rift reloads the file on save.

Rift's options are documented at [acsandmann.github.io/rift-docs](https://acsandmann.github.io/rift-docs/).

## Opening apps with right ⌘
`"MetaRight + <key>"` bindings in the same file. Uncomment or add your own:
```toml
"MetaRight + F" = { exec = ["/usr/bin/open", "-a", "Figma"] }
```

## The bar
`~/.config/sketchybar/sketchybarrc`

- **Reorder or remove right-side items.** They're added right to left: battery, Wi-Fi, volume,
  media, agents, then the tray drawer.
- **Tray drawer:** list the items to hide in `~/.config/sketchybar/tray.conf`, one per line. To
  hide a new item, also give it the tray hover handling: `script="$PLUGIN_DIR/tray.sh"` and
  `--subscribe <item> mouse.entered mouse.exited`.
- **Other apps' icons in the tray:** SketchyBar can mirror macOS menu-bar extras with
  `sketchybar --add alias "<App>" right`. This needs Screen Recording permission. On macOS 27 the
  system draws every extra inside a single window, so there's nothing to mirror; it works on earlier
  versions.
- After editing, run `sketchybar --reload`.

## Window borders
The width and style are in `borders()` in `~/.local/bin/theme` (`width=4.0`, `style=round`), because
`theme` regenerates `bordersrc` on every theme change.

## Terminal
`~/.config/alacritty/alacritty.toml`. Don't edit `themes/current.toml`; `theme` writes it.

## Shell and prompt
`~/.zshrc` sources Omarchy's shell (`~/.config/omarchy-macos/shell.zsh`) first, so anything you add
after it wins: aliases, functions, `export`s. The prompt is Omarchy's Starship config,
`~/.config/starship.toml`.

## Neovim
`~/.config/nvim` is LazyVim with Omarchy's files. Add plugins as files in `lua/plugins/`, options in
`lua/config/options.lua`, keymaps in `lua/config/keymaps.lua`. Updates refresh only Omarchy's own
files, and the colorscheme follows `theme set`.

## Themes
Make your own in `~/.config/themes/<name>/`: see [Making a theme](themes.md#making-a-theme).

## Panels and launcher
Both are SwiftUI apps in this repo. Launcher commands are `Cmd(…)` entries in
`src/omacast/Sources/Catalog.swift`; each panel is a SwiftUI view in `src/barpanel/Sources/`. Edit the
source, then rebuild:
```sh
zsh ~/.local/share/omarchy-macos/src/barpanel/build.sh && launchctl kickstart -k gui/$(id -u)/local.barpanel
zsh ~/.local/share/omarchy-macos/src/omacast/build.sh  && launchctl kickstart -k gui/$(id -u)/local.omacast
```
Only the Command Line Tools are needed, not Xcode. Note that the SwiftUI macros (`@State`,
`@Observable`) aren't available with the CLT alone. Use `@Published` on an `ObservableObject`, or
the `@Local` wrapper in BarPanel's `UI.swift`.

## Agents widget
It reads local Claude Code transcripts (`~/.claude/projects`). `CLAUDE_CONFIG_DIR` is honored.
Middle-click the icon to refresh it.
