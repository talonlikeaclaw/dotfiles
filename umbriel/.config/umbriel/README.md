# Umbriel configuration

This directory is the live Umbriel config: it is stowed from
`~/.dotfiles/umbriel/.config/umbriel`, so the files you edit here are the files
in the repo. Two monitors, seven named workspaces, one layout per job.

Docs: <https://docs.noctalia.dev/umbriel/>

## Files and load order

| File           | Role                                                                                             | Written by                                               |
| -------------- | ------------------------------------------------------------------------------------------------ | -------------------------------------------------------- |
| `config.toml`  | Everything except per-output values: keybinds, workspaces, layout, effects, rules                | you                                                      |
| `outputs.toml` | Mode, position, transform, `sdr_white` per output                                                | the **umbriel-displays** plugin, on every display change |
| `display.toml` | Per-output policy the plugin does not manage: `vrr`, `tearing`, `hdr`, `sdr_white`, `workspaces` | you                                                      |

`config.toml` includes `outputs.toml`, then `display.toml`, then the bundled
pulse effect; **last wins**, so `display.toml` overrides the plugin. Because the
plugin rewrites `outputs.toml` on any display change, durable settings belong in
`display.toml`, never there.

`config.toml` must not declare `[output.*]` of its own — that overrides the
includes instead of merging with them.

## Displays

| Connector | Monitor                   | Mode              | Position      | Transform       | VRR          | HDR    |
| --------- | ------------------------- | ----------------- | ------------- | --------------- | ------------ | ------ |
| `DP-2`    | Microstep MAG 271QPX E2   | 2560x1440@239.992 | `0, 0`        | normal          | `fullscreen` | `off` (manual) |
| `DP-3`    | LG UltraGear 112MXWE23417 | 2560x1440@143.973 | `-1440, -560` | `90` (portrait) | `disabled`   | off    |

- `sdr_white = 203` on DP-2 (the plugin writes 195; `display.toml` wins).
- Tearing is off.
- HDR is off by default: `hdr = "off"` on DP-2. Flip it to `"on"` in
  `display.toml` when a game calls for it and back to `"off"` after; a save
  hot-reloads (`umbriel config validate` first). `"auto"` (HDR metadata in
  fullscreen) and `"fullscreen"` (any fullscreen) exist but are not used.
  One-off without editing: `umbriel config set
  'output."Microstep MAG 271QPX E2 Unknown".hdr' '"on"'`, and
  `umbriel config unset` that key (or a reload) to restore `"off"`.
  The umbriel-displays panel's HDR control writes `outputs.toml`, which this
  file overrides while `hdr` is set here.
- VRR works on DP-2: the monitor's OSD _Adaptive-Sync_ was enabled on 2026-12-12,
  and `vrr = "fullscreen"` then engages adaptive sync while a fullscreen window
  is on the active workspace. Without that OSD toggle the NVIDIA driver reports
  the output as unsupported and `umbriel outputs --json` says
  `adaptive_sync: null` with a `VRR requested but adaptive sync is not
supported` warning in the log.
- DP-3 is `vrr = "disabled"` by choice but capable: setting `always` flips it to
  `adaptive_sync: true`.
- The outputs are named by monitor identity in `display.toml` and by connector in
  `outputs.toml`; both are accepted, and `umbriel outputs` prints both.

## Workspaces

Named, not positional: a name exists once per session and is reachable from
either monitor. Each output is pinned to its own list
(`[output.DP-2] workspaces = [...]`), so no dynamic slots are created.

| Chord   | Name    | Output | Layout                                 | Why                                                                            |
| ------- | ------- | ------ | -------------------------------------- | ------------------------------------------------------------------------------ |
| `Mod+1` | `main`  | DP-2   | `scrolling`, extents 0.5 / 0.667 / 1.0 | General use; columns keep readable widths at any window count                  |
| `Mod+2` | `code`  | DP-2   | `master` left, master 0.65             | Editor owns the wide area, terminals and docs stack on the right               |
| `Mod+3` | `game`  | DP-2   | `stacking`                             | Launchers, Proton popups and overlays float; fullscreen ignores layout         |
| `Mod+4` | `create` | DP-2   | `dwindle`                              | Bitwig, Blender and references split and fill the screen                       |
| `Mod+5` | `media` | DP-3   | `scrolling`, extent 1.0                | Full-width pages for streams, TIDAL and video                                  |
| `Mod+6` | `term`  | DP-3   | `dwindle`                              | Panes stack at full width; dwindle splits along the longer edge, vertical here |
| `Mod+7` | `docs`  | DP-3   | `scrolling`, extent 1.0                | One tall page at a time at full 1440 px width; scroll to the next document     |
| `Mod+8` | `capture` | DP-3 | `dwindle`                              | OBS and capture helpers: OBS full-area alone, extra panels split below it      |

**Portrait layouts.** DP-3 is 1440x2560, so width is the scarce axis: every
layout there gives windows the full width. `dwindle` on `term` splits
horizontally (1420x1247 per pane) instead of into two cramped 700 px columns,
and `media`/`docs` use extent 1.0 so each window is a full-width page. A
left/right `master` split is right for the landscape panel and wrong here.

All eight are `persistent = true`, so they exist whether or not they hold a
window. `Mod+Shift+<n>` moves the focused window to that workspace.

### The four layouts

- **scrolling** — columns sit in a strip that scrolls; `extent 1.0` means one
  window per full-width page, `0.5` means two columns side by side.
- **dwindle** — every new window splits the focused tile along its longer edge.
- **master** — a big main area plus a stack; `position = "left"` is used here.
- **stacking** — windows overlap at their own size, floating-style, with drop
  zones on drag.

`Mod+Alt+1..4` switches the current workspace's layout at runtime for
experimentation; it does not persist. The declared `layout.mode` in each
`[[workspace]]` block is the one that comes back on reload.

## Keymaps

`[keybinds]` **replaces** the built-in set, so anything not listed is unbound.

### Applications and session

| Chord              | Action                                                |
| ------------------ | ----------------------------------------------------- |
| `Mod+Return`       | Spawn WezTerm                                         |
| `Mod`              | Noctalia launcher                                     |
| `Mod+Q`            | Close window                                          |
| `Mod+Shift+Q`      | Kill window (destructive, no save prompts)            |
| `Mod+Escape`       | Quit the session                                      |
| `Mod+Shift+Escape` | Toggle shortcut inhibition                            |
| `Mod+Ctrl+L`       | Lock the session                                      |
| `Mod+F12`          | DPMS off — dark screens, session unlocked and running |
| `Mod+Shift+F12`    | DPMS on                                               |

### Noctalia panels and screenshots

| Chord                            | Action                            |
| -------------------------------- | --------------------------------- |
| `Mod+V` / `Mod+Shift+V`          | Clipboard panel / wallpaper panel |
| `Mod+Ctrl+S` / `Mod+Ctrl+Escape` | Control center / session panel    |
| `Mod+Shift+P` / `Mod+Shift+A`    | Region screenshot / annotate      |

### Media and brightness keys

Routed through Noctalia so its OSDs show, and allowed while the session is
locked: `XF86AudioRaiseVolume`, `XF86AudioLowerVolume`, `XF86AudioMute`,
`XF86AudioPlay`, `XF86AudioNext`, `XF86AudioPrev`, `XF86MonBrightnessUp`,
`XF86MonBrightnessDown`.

### Focus and movement

| Chord                                   | Action                                        |
| --------------------------------------- | --------------------------------------------- |
| `Mod+Left/Down/Up/Right`, `Mod+H/J/K/L` | Focus left/down/up/right                      |
| `Mod+F1`                                | Focus next window                             |
| `Mod+Shift+Left/Right`                  | Move column left/right                        |
| `Mod+Shift+Down/Up`                     | Move window down/up                           |
| `Mod+Shift+H/J/K/L`                     | Swap window left/down/up/right                |
| `Mod+grave` / `Mod+Shift+grave`         | Last window / last workspace                  |
| `Mod+Ctrl+Tab`, `Mod+Ctrl+Shift+Tab`    | Focus next/previous output                    |
| `Alt+Tab`, `Alt+Shift+Tab`              | Noctalia window switcher (reverse with `all`) |

### Window state and layout

| Chord                                     | Action                                                 |
| ----------------------------------------- | ------------------------------------------------------ |
| `Mod+T` / `Mod+Shift+T`                   | Toggle floating / focus another floating window        |
| `Mod+P`                                   | Toggle pinned                                          |
| `Mod+M`                                   | Maximize to edges (fills the usable area)              |
| `Mod+F`                                   | Fullscreen                                             |
| `Mod+Ctrl+F`                              | Layout maximize                                        |
| `Mod+Alt+F`                               | Windowed fullscreen                                    |
| `Mod+W`                                   | Tab the focused window with its column neighbours      |
| `Mod+C`                                   | Center the focused column                              |
| `Mod+Alt+Left/Right`                      | Previous/next tab in the group                         |
| `Mod+R`, `Mod+Shift+R`                    | Cycle primary extent forward/back through the presets  |
| `Mod+Minus` / `Mod+Equal`                 | Primary extent −/+ 0.02                                |
| `Mod+Ctrl+Minus` / `Mod+Ctrl+Equal`       | Secondary extent −/+ 0.02                              |
| `Mod+Comma` / `Mod+Period`                | Consume next window into this column / release         |
| `Mod+Ctrl+Comma` / `Mod+Ctrl+Period`      | Consume from the previous column / release             |
| `Mod+Alt+1..4`                            | Workspace layout: scrolling, dwindle, master, stacking |
| `Mod+WheelUp` / `Mod+WheelDown`           | Focus left/right                                       |
| `Mod+Ctrl+WheelUp` / `Mod+Ctrl+WheelDown` | Zoom in/out                                            |
| `Mod+O` / `Mod+Shift+O`                   | Overview / spread overview                             |
| `Mod+Shift+E`                             | Cheatsheet                                             |

Global extent presets are `[0.333, 0.5, 0.667]`; `main` overrides them with
`[0.5, 0.667, 1.0]`. New scrolling windows start at half the output width.

### Workspaces and scratchpad

| Chord                             | Action                                                       |
| --------------------------------- | ------------------------------------------------------------ |
| `Mod+1..4`                        | Switch to a DP-2 workspace: main, code, game, create        |
| `Mod+5..8`                        | Switch to a DP-3 workspace: media, term, docs, capture      |
| `Mod+Shift+1..8`                  | Move the focused window there, same numbering                |
| `Mod+Page_Down` / `Mod+Page_Up`   | Next / previous workspace on this output                     |
| `Mod+Shift+Page_Down` / `Page_Up` | Move window to next/previous workspace                       |
| `Mod+Ctrl+Page_Down` / `Page_Up`  | Move the whole workspace to the next/previous output         |
| `Mod+Space`                       | Toggle the `term` scratchpad                                 |
| `Mod+Shift+Space`                 | Send the focused window to the scratchpad                    |
| `Mod+Ctrl+Space`                  | Restore a window from the scratchpad                         |
| `Mod+Tab`                         | Cycle scratchpad windows                                     |

The scratchpad is named `term` and runs `spawn_when_empty = "wezterm"`, so the
first toggle launches WezTerm and it hides again when its last window closes.
An existing kitty pad window is unaffected until it is closed.

### App routing

Window rules place these apps on their workspace whenever a window opens
(`default_workspace`), instead of wherever the launch happened. Placement is
one-shot: a window already on screen stays put until it is closed and reopened.

| Apps (`match.app_id`)           | Opens on                    |
| ------------------------------- | --------------------------- |
| Zen, Firefox, Files             | `main`                      |
| Zed, herdr                      | `code`                      |
| Steam and `steam_app_*` games   | `game`                      |
| Bitwig Studio                   | `create`                    |
| TIDAL, mpv                      | `media`                     |
| Obsidian, LibreOffice           | `docs`                      |
| OBS, pavucontrol                | `capture`                   |

`capture` is the second monitor's production space: OBS alone fills it, and
utilities like the audio mixer split in below without touching the main
monitor's game, DAW, or editor.

Terminals are intentionally unrouted: `Mod+Return` and other spawns open on the
current workspace, and the `term` scratchpad covers quick shells. Dialogs follow
their parent window, so a rule matching the parent also covers its dialogs.

### Effects

`Mod+Alt+B` toggles the `pulse` border preset, included from
`/usr/share/umbriel/effects/border/pulse/effect.toml`.

## Appearance and behavior

- `prefer_no_csd = true`, `border_width = 2`, `corner_radius = 10`.
- Blur radius 3; a catch-all window rule sets `blur = true`.
- Noctalia layers blur the live content behind panels, notifications and OSDs,
  while the bar and desktop widgets keep the cheaper cached wallpaper blur.
- `client_maximize = "edges"`: a window's own maximize button fills the usable
  area without struts, gaps or borders.
- Tabs: middle click closes a tab.
- Hot corner: top-left, 500 ms hold, opens the overview.
- Floating by default with fixed sizes: the Noctalia panel, the Umbriel share
  picker and the shortcuts window; picture-in-picture windows pin bottom-right;
  notification toasts are unfocused and pinned.

## Session and Noctalia integration

`[general] autostart` launches `noctalia` and the polkit KDE agent. **mako is
not started** — Noctalia owns `org.freedesktop.Notifications` and keeps the
notification history; use its panel instead of `makoctl`.

The Noctalia bar sits at the bottom, 34 px thick, always visible
(`auto_hide = false`) and reserving its space (`reserve_space = true`), so the
usable area of each output is 34 px shorter than the panel: 2560x1406 on DP-2
and 1440x2526 on DP-3. Set `reserve_space = false` to have the bar float over
windows instead.

Idle policy (in `~/.config/noctalia/config.toml`):

| Behavior         | At     | Enabled |
| ---------------- | ------ | ------- |
| lock             | 600 s  | yes     |
| screen-off       | 660 s  | yes     |
| lock-and-suspend | 1800 s | **no**  |

Auto-suspend is off on purpose: herdr is used remotely and rsync backups run
against this machine. Suspend by hand when you want it. logind is not a second
suspender — its `IdleAction` is left at the default `ignore`.

`Mod+F12` is the manual version of screen-off. It blanks the outputs and locks
nothing, so it is darkness, not privacy; `Mod+Ctrl+L` is the lock.

## Commands worth knowing

```bash
umbriel config validate          # check edits before reloading
umbriel msg config-reload        # apply without restarting
umbriel config get output.DP-2.workspaces
umbriel workspaces               # name, output and layout of every workspace
umbriel outputs                  # modes, positions, VRR, HDR, active workspace
umbriel windows --json           # per-window state, workspace and geometry
umbriel effects                  # compiled / inert / failed presets
umbriel tearing                  # tearing control state per output
noctalia config validate; noctalia msg config-reload
```

From another TTY, prefix any of these with `WAYLAND_DISPLAY=wayland-0` — a
stale shell may still export `wayland-1`.

## Gotchas

- **Never `rm` inside `~/.config/umbriel`.** The directory is a Stow _fold_:
  one symlink to the package, so deleting a file there deletes the tracked file
  in `~/.dotfiles`. Edit and commit in the repo.
- `outputs.toml` is regenerated by the plugin; `display.toml` is where policy
  survives. Expect `outputs.toml` to show up dirty after any display change.
- Renaming or re-homing a **workspace** does not fully apply on reload: live
  workspace state persists, so the old name can linger beside the new one until
  the next login. Same for anything that recreates an output.
- A config reload also leaves an empty positional workspace behind on each
  output. Harmless, unbound, gone after a login.
- Autostart changes need a logout; a reload does not re-run it.
- `Mod+Shift+Q` kills without asking, and `Mod+Escape` quits the session
  immediately.

## Environment quirks (not this file's fault)

- Umbriel has no X11 ↔ Wayland clipboard bridge: XWayland apps see a different
  selection than Wayland apps.
- herdr's own clipboard path (OSC 52, copy-on-select) does not reach the
  compositor here, while `wl-copy`/`wl-paste` and pane paste work normally.
