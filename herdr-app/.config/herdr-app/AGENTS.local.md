# This machine's Herdr setup

Migrated from the Herdr TUI config (`herdr/.config/herdr/config.toml`) after
switching to the desktop app. Herdr never writes this file.

## Prefix: `ctrl-space`

`ctrl-space` opens the vendored **tmux-prefix** mod: a popup that waits for
one key, tmux-style. The next key runs `tab.new`, splits (`v` right, `-`
down), close, tab/space navigation, focus (`h/j/k/l` or arrows, repeatable),
tab selection, zoom, minimize; `?` shows every binding and pauses the repeat
timer; Esc cancels.
Pressing `ctrl-space` again (`^Space send prefix` in the heading) sends a
literal Ctrl+Space to the focused terminal.

- Upstream: `herdr.dev/mods/herdrdev/tmux-prefix`
  (github.com/herdrdev/herdr-layout-examples, `tmux-prefix/`).
- Adapted locally: upstream uses Ctrl+B; the labels, the key check and the
  literal send use Ctrl+Space. Everything else follows upstream.
- Source lives in `herdr-app/mod-sources/tmux-prefix/` and is **copied** to
  `~/.config/herdr-app/mods/tmux-prefix/` by `install.sh`; the app ignores
  symlinked mod folders/files. After editing it, copy again and run
  `herdr-app check mods/tmux-prefix`.
- The mod runs `hc keys` to send the literal prefix; it has no network or
  file access beyond its own folder.

The chord bindings still work alongside the prefix; the popup duplicates
focus, tabs, spaces and zoom, so use whichever fits.

## Kept from the TUI

- **Theme**: Catppuccin Mocha, as `themes/catppuccin.json`; `settings.json`
  sets `"theme": "catppuccin"` (the main layout leaves its look unset, so
  this applies there; Terminals and Herdr 98 keep their own looks).
- **Pane focus**: `alt-h/j/k/l` and `alt+arrows` (desktop defaults, same as
  the TUI's `focus_pane_*`).
- **Resize**: `alt-shift+arrows` runs `pane.resize` directly (TUI: resize
  mode on `prefix+shift+r` and `ctrl+arrows` plugin actions).
- **Files**: `alt-shift-f` toggles the Files/Changes side panel
  (`layout.toggle:panel`), approximating the TUI's `prefix+f` file viewer.
- **Updates**: `"updates": "off"` matches the TUI's `version_check = false`;
  `app.check_updates` still works on demand.
- **New terminals** start in the focused pane's folder (`new_cwd = "follow"`
  in the TUI) and terminals/agents stay alive when the window closes — both
  are built into herdr-core, no setting needed.

## Adapted for the desktop app

- Plain `ctrl` letters stay with the shell (`ctrl-h/j/k/l`) instead of being
  taken for pane navigation; the prefix mod and `alt-h/j/k/l` cover that.
- **Tabs**: desktop defaults (`alt-[`, `alt-]`, `ctrl-tab`, `ctrl+1..9`,
  `f2` to rename) plus the prefix's `n/p/1..0`; the TUI's `prefix+p/n` lives
  on in the popup.
- **Spaces**: `ctrl+shift+pageup/pagedown` plus `alt+1..9`; the prefix's
  `J/K` repeat.
- `alt-shift-h/j/k/l` **swaps** panes (desktop default) instead of switching
  tabs as in the TUI; tab switching lives on `alt-[`/`alt-]`.
- "Previous Sesh workspace" (`prefix+shift+b`) has no desktop equivalent.
